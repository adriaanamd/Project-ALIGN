# Project ALIGN | Read Tracker Plus

## Technical architecture and delivery decision

| Control | Baseline |
| --- | --- |
| Decision | ADR-001 · Proposed for feasibility work · 1 January 2027 |
| Accountable owner | Technical lead, appointment pending |
| Reviewers | Teacher representative, school IT and privacy leads, faculty adviser |
| Requirements | [Product requirements](Project-ALIGN-PRD.md), especially §§5–12, 15, 17 and 21 |
| Commitment point | End of week 4, after device, recovery and access trials |

**Adopt one Android application with learner and teacher modes, a browser portal for connected administration, and one FastAPI service backed by PostgreSQL.** A teacher should be able to record an assessment, reopen it after a power interruption, plan an intervention and print a classroom report while the school connection is down. Prove that sequence before investing in speech scoring.

### Decision rationale

The school request prioritizes monitoring, intervention and reporting. The largest unresolved question is where teachers actually do those tasks. This design assumes every teacher who needs offline access can use a provisioned Android device. Confirm screen size, keyboard needs, printer access and device sharing with teachers in week 1. Keep teacher access online through the portal as well.

| Option | Strongest argument | Cost or failure condition | Decision |
| --- | --- | --- | --- |
| React and Capacitor for both offline roles | Share forms, validation, reports and one recovery path across roles | Native bridge must handle encrypted transactions, audio and large exports on the weakest device | First trial |
| Kotlin and Compose for Android | Direct control over microphone lifecycle, storage and background work | Separate web UI and duplicated client rules | Switch if the bridge fails durability or timing trials after profiling |
| Android learner app plus teacher PWA as proposed in PRD §8 | Teachers can work on existing computers | Second offline store requires independent protection, eviction, restore and upgrade tests | Reopen immediately if offline desktop use is essential |
| Flutter for both roles | Shared mobile widgets and compiled app logic | Requires Dart ownership and a separate evaluation of printable web reports and native integrations | Reconsider if maintainers have stronger Flutter experience |

Use Vite for the signed app bundle and the authenticated portal. Neither workflow benefits enough from server rendering to justify a second application server. A static portal needs a network connection for records. If desktop offline work is required, prototype encrypted IndexedDB on managed devices, test eviction and key recovery, and obtain privacy approval before storing records. Evaluate a packaged desktop client if browser persistence fails. Re-estimate that work before committing to the pilot.

Prefer a single Python API over direct client database writes. One transaction can enforce assignment, revision checks, audit history and retry behavior. A TypeScript API would share more types directly with React and is a reasonable substitute if the maintenance team lacks Python expertise. Use generated contracts to limit drift. Keep speech research independently deployable from the API.

### Implementation baseline

| Area | Choice and responsibility |
| --- | --- |
| Client | React, strict TypeScript, Vite, pnpm workspace. Bundle fonts, prompts, playback assets and initial approved lessons. Capacitor packages Android. |
| Device | Kotlin plugin owns SQLCipher for SQLite, Android Keystore key wrapping, AudioRecord and WorkManager retry scheduling. Invoke named operations from the UI. Keep transaction boundaries native. |
| Service | Python, FastAPI, Pydantic, SQLAlchemy and Alembic. One Docker image with identity, literacy, assessment, intervention, reporting, content and sync modules. |
| Hosting | Pilot with managed Supabase PostgreSQL, Auth for staff and private Storage for signed packages and authorized backups. Use a restricted server database role. Keep privileged keys server-side. |
| Reports | Shared TypeScript aggregation and template code, pdf-lib with embedded fonts, ExcelJS and escaped CSV. Test Filipino text, formula injection, page breaks and memory usage offline. |
| Speech | Start with teacher scoring. Trial PyTorch export to ONNX Runtime Mobile behind a Kotlin interface. Compare LiteRT if export fidelity, size or latency fails. |
| Delivery | GitHub Actions, Vitest, Playwright, pytest against PostgreSQL and Android instrumentation. Pin toolchains, dependencies and image digests after the trial. |

### Boundaries and ownership

| Proposed path | Maintainer | Public contract |
| --- | --- | --- |
| apps/android | Mobile lead | Role navigation, native operations, local migrations and retry worker |
| apps/portal | Web lead | Scoped teacher views, account administration and school reporting |
| packages/domain | Literacy lead | Versioned rubrics, activity rules, reward eligibility and report calculations |
| packages/contracts | API lead | Generated TypeScript client from FastAPI OpenAPI and synthetic examples |
| services/api | Backend lead | Access checks, central migrations, operation receipts, change feed and audit |
| research/speech | Research lead | Evaluation protocol, export scripts and approved model manifest |

Use the same fixtures for TypeScript rules and Python validation. The API checks submitted facts against the referenced rubric and recomputes derived totals. Keep prior rubric versions readable. Record a correction as a linked event with actor, reason and revision so a report can reproduce the original assessment.

### First end-to-end workflow

1. A staff member signs in online and registers the device. The service issues scoped access for assigned classes and provisions the approved roster, content and policy. Verify the staff token and current school membership on every server request.
2. Unlock the local staff workspace under the approved offline policy. Learner selection opens a restricted session for one profile. Check scope inside native data operations, clear cached views on switch and require staff reauthentication to return. Rate-limit PIN attempts. Keep staff tokens outside WebView storage.
3. Save an attempt, its reward entitlement and pending operation atomically. Show success after commit. Derive progress from unique attempts and teacher decisions. Keep uncertain speech pending for review and allow manual assessment.
4. A teacher records baseline, target skill, planned action and follow-up date. Append observations and reassessments to the intervention history. Generate class reports from a consistent local snapshot showing class, filters, last successful pull and pending count. Label cached school summaries with their snapshot date.
5. Require export permission and audit each export. Use the Android document picker for approved destinations. Compare PDF, CSV and XLSX totals with the same fixture. Central reports include synchronized records only.

### Persistence and reconciliation

Use client-generated UUIDs for offline entities. Scope records by school and assignment. Keep learner identity separate from attempts, assessments, interventions and rewards. Reference immutable curriculum, rubric and optional model versions. Track author, device, revision and timestamps. Use server revisions for ordering. Enforce unique operation IDs and unique reward entitlements per learner, source attempt and reward rule.

| Proposed endpoint | Contract |
| --- | --- |
| POST /v1/devices/register | Bind an authenticated staff member to a device and return authorized provisioning scope |
| POST /v1/sync/push | Receive operation ID, entity ID, kind, expected revision, schema version and payload. Return committed revision, conflict or rejection per operation |
| GET /v1/sync/pull | Accept opaque cursor and bounded page size. Return authorized changes, tombstones, next cursor and continuation flag |
| GET /v1/packages | Return authorized version manifests, sizes, digests and signatures |

Use the same write handlers for portal edits. Within each server transaction check current access, reserve the operation ID, validate the request, persist the change, audit entry, change feed entry and receipt. Replay the stored outcome for an identical authorized retry. Reject changed payloads under the same ID. Serialize feed revision allocation per school until commit to prevent a later commit from skipping an earlier transaction.

Apply each pull page and its cursor in one local transaction. Preserve pending edits separately during refresh. On assignment changes refresh the scope and reconcile removed access before displaying data. Quarantine unsent work for authorized recovery after revocation. Reprovision expired cursors with a scoped snapshot while preserving pending operations.

Retry timeouts and temporary failures with jittered exponential delays capped at five minutes. Offer manual retry. Pause for expired credentials. Show pending, syncing, synchronized, failed and conflict states. A teacher reviews both versions of conflicting profile or intervention edits and submits a new revision. Merge independent attempts by ID. Preserve assessment history through explicit corrections.

### Operations and privacy

Verify signed curriculum and model packages in staging storage before atomic activation, including manual import. Retain the previous compatible package. Process microphone input in memory and discard it after evaluation. Separate any approved research collection from classroom operation under PRD §§12–13.

Encrypt local snapshots with a recoverable school-controlled backup key independent of the original device. Include pending operations, schema version and integrity metadata. Restore into a temporary database, validate, compare revisions and replay missing operations through reconciliation. Test on a replacement device. School IT owns central database and object backups, restore drills and documented recovery time and data loss targets.

Track queue age, rejection counts, service errors and backup completion using minimized diagnostics. Log account and device actions, corrections and access decisions. Exclude secrets, audio and learner names from telemetry. School IT handles device loss and revocation. The privacy lead approves retention, deletion, offline validity and incident procedures before real data enters the pilot.

### Delivery plan and acceptance

Use the provisional 16-week, 1,280–2,260 person-hour envelope from PRD §17. Confirm faculty credit, capacity and named owners in week 1. Each milestone depends on the preceding acceptance evidence. Speech research runs in parallel.

| Window | Responsible role | Exit evidence |
| --- | --- | --- |
| Weeks 1–2 | Project manager and teacher lead | Device inventory, classroom workflow walkthrough, approved sample rubric, report and privacy decisions |
| Weeks 2–4 | Technical lead and QA | Signed prototype on weakest device, offline save and restart, lost acknowledgement replay, replacement-device restore and sample export |
| Weeks 4–8 | Mobile and API leads | Provisioning, learner isolation, installed activity, teacher assessment, durable reward and sync demonstrated |
| Weeks 8–12 | Web and curriculum leads | Intervention history, required reports, admin controls, signed updates and conflict review accepted by teachers |
| Weeks 13–15 | QA and school IT | PRD QA-01 through QA-15, accessibility review, recovery drill and pilot sign-off recorded |
| Week 16 | Project manager and school maintainer | Signed build, deployment and rollback rehearsal, school-owned credentials, manuals, training and independent data export |

For the week 4 trial record device model, OS, WebView, free storage, dataset size and build hash. Run 20 offline cold starts and 100 ordinary interactions on each candidate device. Report median, p95 and maximum against PRD targets of 5 seconds startup and 200 ms UI response. Seek agreement on the acceptance percentile. Kill the app after save, drop the server acknowledgement and repeat synchronization. Require zero lost or duplicated committed assessments. Block stack approval on failed durability or isolation tests.

For speech, measure capture-end to result against two seconds on the same hardware. Require educator-approved accuracy and subgroup criteria, speaker-independent evaluation and noisy classroom trials under PRD §13. If validation fails, release teacher scoring and record the research outcome.

### Coordination across Codex, OpenCode and Antigravity

Treat all three as implementation tools. Assign each issue a human owner, PRD IDs, acceptance examples, allowed paths, dependencies and reviewer. Use separate branches and worktrees for concurrent sessions. Agree on a contract change first, merge it, then regenerate clients before dependent work. One migration owner sequences database changes. Record handoffs in the issue with commit, tests run, open failures and next dependency.

Use synthetic fixtures in prompts, logs and CI. Keep real learner records, recordings, signing keys and production credentials outside coding sessions. Require human review of access control, migrations, grading and synchronization. CI checks formatting, types, contract drift, critical logic coverage of at least 80%, integration tests, dependency scans and release builds. Attach device evidence to release candidates. Block release on unresolved critical or high vulnerabilities.

### Decisions required before commitment

| Risk or dependency | Owner and deadline | Response |
| --- | --- | --- |
| Teachers require offline Windows access | Teacher lead, week 1 | Trigger desktop trial and revise staffing before platform approval |
| Hosting and maintenance costs exceed budget | School IT, week 2 | Price compute, storage, transfer, backup retention, domain and support. Compare managed hosting with school-operated Docker and PostgreSQL including staff time |
| Device loss or prolonged disconnection | Privacy lead, week 2 | Approve offline validity, recovery custody, retention and revocation workflow |
| Native bridge or encrypted storage fails | Mobile lead, week 4 | Benchmark the same workflow in Kotlin and record the switch decision |
| Speech evidence falls short | Research lead, week 12 | Keep manual assessment available for pilot and turnover |

Record the selected device matrix, benchmark results, cost estimate, reviewer names and decision date here at review. Reopen ADR-001 if platform access, privacy constraints or maintenance ownership changes.
