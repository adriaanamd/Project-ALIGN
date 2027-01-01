# Project ALIGN | Read Tracker Plus

**Academic Literacy Improvement through Guided Monitoring and Nurturing Reading Development**

## Technical architecture and delivery decision

| Control | Baseline |
| --- | --- |
| Decision | ADR-001 · Proposed for feasibility work · 1 January 2027 |
| Accountable owner | Technical lead, appointment pending |
| Reviewers | Teacher representative, school IT and privacy leads, faculty adviser |
| Requirements | [Product requirements](Project-ALIGN-PRD.md), especially §§5–12, 15, 17 and 21 |
| Commitment point | End of week 4, after device, recovery and access trials |

**Adopt a teacher-operated React PWA across iOS, Android and desktop.** Only teachers handle classroom devices. Administrators use connected management screens. Students respond orally or on paper. A teacher selects the learner, presents a prompt or printed card, records the response and confirms the score. Provide a prompt-only view that hides the roster, prior results and staff controls from students. Attribute every assessment to both the learner and the acting teacher.

### Decision rationale

The teacher workflow implements [PRD FR-01, FR-02, FR-03 and FR-06](Project-ALIGN-PRD.md#6-functional-requirements). Retain literacy exercises, audio playback and per-learner rewards under teacher control. Confirm teacher-led pacing and scoring with educators.

| Option | Benefit | Decision trigger |
| --- | --- | --- |
| Installable PWA | One teacher workflow across phones, tablets and computers | First trial on actual teacher devices |
| Capacitor with native storage for iOS and Android | Reuse React screens with platform key custody and native persistence | Adopt where browser protection, durability or recovery fails |
| Kotlin Android app | Direct control over local audio and storage | Consider only for a confirmed Android-only deployment with failed web trials |

Cache the application shell and approved public assets with a service worker. Keep private responses out of HTTP and service worker caches. Request persistent storage, check the result and show storage readiness before offline work. Sync on open, resume, reconnection and manual request while active. Display the pending count until acknowledgement. Browser data clearing can destroy unsynced work. Verify the recoverable backup interval with school IT before enabling offline capture.

### Staff sign-in and teacher-led assessment

**Staff sign-in** is one shared page for teachers and administrators. After authentication, FastAPI verifies active school membership and derives permissions from the staff account. Route teachers to their classroom dashboard and administrators to the administration dashboard. Enforce permissions on every request. Administrative access alone does not grant classroom access.

**Assess a student** opens from the teacher dashboard within the existing teacher session. Select a class, then use **Find student** to search the assigned roster by name or type the LRN from memory or a school ID. Preserve leading zeros. Both paths select a learner UUID for this assessment only. The student account stays closed throughout. No student session, credentials, barcode or device interaction is required.

1. Online, search the authorized class roster by name or submit the LRN in the body of POST /v1/learners/lookup. Exclude search input from logs, analytics and URLs. FastAPI verifies teacher assignment, class scope and active enrollment before returning minimal confirmation details. Rate-limit lookups and give the same response for unknown, inactive and out-of-scope learners.
2. Offline, require an unlocked teacher workspace and a valid provisioned assignment. During online provisioning, FastAPI builds a separate lookup index for each teacher and device using a dedicated random HMAC key and the assigned roster only. Encrypt the index and protect its key under the local unlock policy. Match the typed LRN in memory. Keep the central lookup secret on the server. Refresh the index on assignment changes and block offline lookup when authorization expires.
3. Clear the search input. For duplicate names show an approved distinguishing detail such as a classroom roster number. Require confirmation of the learner and selection of an approved assessment and rubric. Clear the selection on cancellation or lookup failure. Enrollment requires an authorized online workflow.
4. The teacher holds the device while the learner reads aloud from a printed card or the prompt-only view. The teacher marks each response manually, reviews the score and saves it. Manual scoring must work with the microphone disabled.
5. Bind the attempt to the confirmed learner UUID, class, acting teacher and rubric version. Recheck scope on save and synchronization. On failure keep the draft bound to its original learner and block switching until saved or explicitly discarded. After a successful local commit, **Assess next student** clears the name, responses and score and returns to Find student in the same class. Lock or sign-out hides all learner details.

Test both dashboard routes and deny classroom access without teacher permission. Run two consecutive assessments online and offline, one by name and one by LRN, with microphone access denied. Verify distinct learner IDs, the same assessor, no student session and no carryover. Test duplicate names, failed saves, expired access and out-of-class denial. Check that raw LRNs stay out of browser storage, logs and sync operations.

### Identity and mandatory encryption

Create a school-scoped learner profile with a required LRN. Use a random UUID for relationships, URLs, operations and reporting joins. Restrict enrollment to connected authorized staff. Validate and encrypt the LRN at enrollment. Resolve duplicates centrally using a school-scoped keyed HMAC-SHA-256 lookup with a separate secret and a unique database constraint. Apply the same LRN normalization during enrollment and online and offline lookup. Mask displayed values and audit exceptional disclosure. Exclude raw LRNs from offline rosters and routine reports.

**AES-256-GCM is mandatory for all persisted teacher, student and administrator data.** Cover identity and contact fields, assignments, scores, interventions, audit payloads, pending operations, cached reports, backups and exports. Inventory sensitive metadata too. Document any clear routing identifiers, revisions and derived indexes for explicit review. Use TLS in transit. Keep decrypted values in authorized active sessions only.

| Boundary | Required control |
| --- | --- |
| FastAPI and PostgreSQL | Encrypt before persistence using a maintained AEAD library. Use envelope encryption with versioned data keys wrapped by a separately managed key service. Authorize before decryption. Include receipts, change feeds and object payloads. |
| PWA | Use Web Crypto AES-GCM with 256-bit keys for IndexedDB records. Provision separate device and staff keys. Require approved offline unlock and test key isolation across users. Keep unwrapped keys out of persistent plaintext storage. Lock on inactivity and clear views on sign-out. |
| Every write | Generate a fresh 96-bit nonce per encryption under a key, enforce uniqueness and use a 128-bit authentication tag. Bind school, record ID, field and schema version as authenticated data. Store nonce, ciphertext, tag and key version. Reject failed authentication before applying data. |
| Recovery | Test key rotation, revoked devices and replacement-device recovery with school-controlled key custody. Restore historical key versions only through authorized recovery. Verify tampered ciphertext and swapped records fail closed. |
| Reports | Generate PDF, CSV and XLSX in memory. Save only inside an AES-256-GCM encrypted container with an authorized reader. Confirm printing and any plaintext release exception with the school before enabling it. |
| Managed services | Supabase Auth remains conditional. Verify coverage for provider-held account details, sessions, logs and backups before approval. Application encryption cannot establish provider compliance. Require an approved identity alternative if the provider cannot meet the requirement. |

Treat education records as sensitive under the [Philippine Data Privacy Act, section 3](https://privacy.gov.ph/data-privacy-act/). The algorithm is a project requirement. Obtain school privacy review of collection, access, retention, key recovery and teacher-owned device use before processing actual records.

### Implementation baseline

| Area | Choice and responsibility |
| --- | --- |
| Client | React, strict TypeScript, Vite, pnpm workspace. Bundle fonts, prompts, playback assets and approved lessons. |
| Device | IndexedDB via Dexie. Commit encrypted records and outbox entries together. Use browser audio playback and optional teacher-controlled microphone capture. |
| Service | Python, FastAPI, Pydantic, SQLAlchemy and Alembic. One Docker image with identity, literacy, assessment, intervention, reporting, content and sync modules. |
| Hosting | Pilot with managed Supabase PostgreSQL and private Storage for signed packages and authorized backups. Supabase Auth for staff requires the encryption review above. Use a restricted server database role. Keep privileged keys server-side. |
| Reports | Shared TypeScript aggregation and template code, pdf-lib with embedded fonts, ExcelJS and escaped CSV. Test Filipino text, formula injection, page breaks and memory usage offline. |
| Speech | Start with teacher scoring. Trial PyTorch export to ONNX Runtime Web in a worker. Compare native inference if export fidelity, size or latency fails. |
| Delivery | GitHub Actions, Vitest, Playwright, pytest against PostgreSQL and physical iOS and Android browser trials. Pin toolchains, dependencies and image digests after the trial. |

### Boundaries and ownership

| Proposed path | Maintainer | Public contract |
| --- | --- | --- |
| apps/teacher | Client lead | Teacher navigation, local migrations and foreground sync |
| apps/portal | Web lead | Scoped teacher views, account administration and school reporting |
| packages/domain | Literacy lead | Versioned rubrics, activity rules, reward eligibility and report calculations |
| packages/contracts | API lead | Generated TypeScript client from FastAPI OpenAPI and synthetic examples |
| services/api | Backend lead | Access checks, central migrations, operation receipts, change feed and audit |
| research/speech | Research lead | Evaluation protocol, export scripts and approved model manifest |

Use the same fixtures for TypeScript rules and Python validation. The API checks submitted facts against the referenced rubric and recomputes derived totals. Keep prior rubric versions readable. Record a correction as a linked event with actor, reason and revision so a report can reproduce the original assessment.

### First end-to-end workflow

1. A staff member signs in online and registers the device. The service issues scoped access for assigned classes and provisions the approved roster, content and policy. Verify the staff token and current school membership on every server request.
2. From Assess a student, the teacher finds the learner by name or LRN, confirms the match, selects a rubric and records oral responses under the teacher's own session.
3. Save an attempt, its reward entitlement and pending operation atomically. Show success after commit. Derive progress from unique attempts and teacher decisions. Keep uncertain speech pending for review and allow manual assessment.
4. A teacher records baseline, target skill, planned action and follow-up date. Append observations and reassessments to the intervention history. Generate class reports from a consistent local snapshot showing class, filters, last successful pull and pending count. Label cached school summaries with their snapshot date.
5. Require export permission and audit each export. Use the approved browser download flow for approved destinations. Compare PDF, CSV and XLSX totals with the same fixture. Central reports include synchronized records only.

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
| Weeks 2–4 | Technical lead and QA | Installed PWA on weakest device, offline save and restart, lost acknowledgement replay, replacement-device restore and sample export |
| Weeks 4–8 | Mobile and API leads | Provisioning, profile isolation, installed activity, teacher assessment, durable reward and sync demonstrated |
| Weeks 8–12 | Web and curriculum leads | Intervention history, required reports, admin controls, signed updates and conflict review accepted by teachers |
| Weeks 13–15 | QA and school IT | PRD QA-01 through QA-18, accessibility review, recovery drill and pilot sign-off recorded |
| Week 16 | Project manager and school maintainer | Versioned PWA build, deployment and rollback rehearsal, school-owned credentials, manuals, training and independent data export |

For the week 4 trial record device model, OS, browser version, free storage, dataset size and build hash. Record a synthetic day of assessments offline, close the browser, reboot, verify records, restore an encrypted backup on another device and reconcile without duplicates. Test denied persistence, low storage and failed unlock. Run 20 offline cold starts and 100 ordinary interactions on each candidate device. Report median, p95 and maximum against PRD targets of 5 seconds startup and 200 ms UI response. Seek agreement on the acceptance percentile. Kill the app after save, drop the server acknowledgement and repeat synchronization. Require zero lost or duplicated committed assessments. Block stack approval on failed durability or isolation tests.

For speech, measure capture-end to result against two seconds on the same hardware. Require educator-approved accuracy and subgroup criteria, speaker-independent evaluation and noisy classroom trials under PRD §13. If validation fails, release teacher scoring and record the research outcome.

### Coordination across Codex, OpenCode and Antigravity

Treat all three as implementation tools. Assign each issue a human owner, PRD IDs, acceptance examples, allowed paths, dependencies and reviewer. Use separate branches and worktrees for concurrent sessions. Agree on a contract change first, merge it, then regenerate clients before dependent work. One migration owner sequences database changes. Record handoffs in the issue with commit, tests run, open failures and next dependency.

Use synthetic fixtures in prompts, logs and CI. Keep real learner records, recordings, signing keys and production credentials outside coding sessions. Require human review of access control, migrations, grading and synchronization. CI checks formatting, types, contract drift, critical logic coverage of at least 80%, integration tests, dependency scans and release builds. Attach device evidence to release candidates. Block release on unresolved critical or high vulnerabilities.

### Decisions required before commitment

| Risk or dependency | Owner and deadline | Response |
| --- | --- | --- |
| Teacher device compatibility | Teacher lead, week 1 | Inventory teacher browsers and confirm offline access needs |
| Hosting and maintenance costs exceed budget | School IT, week 2 | Price compute, storage, transfer, backup retention, domain and support. Compare managed hosting with school-operated Docker and PostgreSQL including staff time |
| Device loss or prolonged disconnection | Privacy lead, week 2 | Approve offline validity, recovery custody, retention and revocation workflow |
| Browser persistence or key protection fails | Mobile lead, week 4 | Benchmark the same workflow in Capacitor and record the switch decision |
| Speech evidence falls short | Research lead, week 12 | Keep manual assessment available for pilot and turnover |

Record the selected device matrix, benchmark results, cost estimate, reviewer names and decision date here at review. Reopen ADR-001 if platform access, privacy constraints or maintenance ownership changes.
