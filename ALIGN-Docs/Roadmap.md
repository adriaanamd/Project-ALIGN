# Project ALIGN | Delivery roadmap and checklist

**Academic Literacy Improvement through Guided Monitoring and Nurturing Reading Development**

**Current position:** Phase 1 has an engineering baseline. School acceptance is pending. Phase 5 has a tested classroom schema prototype. Phases 2–4 inform that design and can still change it. The repository contains design material and database checks. The application and its CI pipeline remain to be built.

Use this checklist at each review. Check an item when its stated evidence exists. A completed document establishes a proposal. A trial requires observed results, and approval requires a named reviewer and date. If a decision changes, reopen the affected items and record the revision in the decision log below.

| Phase | Accountable role | Exit decision |
| --- | --- | --- |
| 1. PRD reconstruction | Teacher lead and project manager | School accepts classroom workflow and scope |
| 2. Security architecture | Security and privacy leads | Approve data handling, staff access and recovery |
| 3. System architecture | Technical lead | Select client and hosting from pilot evidence |
| 4. Offline architecture | Client and API leads | Demonstrate safe operation through interruptions |
| 5. Database design | Database lead | Approve scoped schema and migration rehearsal |
| 6. QA infrastructure | QA lead | Reproduce acceptance checks in CI and on devices |
| 7. Implementation | Teacher workflow lead | Teacher completes a supervised end-to-end trial |

These roles are proposed. Assign a person and reviewer before starting each work item. Use the [PRD schedule](Project-ALIGN-PRD.md#17-roadmap-and-effort) for capacity planning. The phases describe dependencies. Device trials, QA setup and schema prototypes can overlap.

## 1. PRD reconstruction

- [x] Identify school deliverables, project decisions and conditional research in [PRD §§1–3 and 22](Project-ALIGN-PRD.md#31-phase-1-classroom-baseline-and-phase-5-handoff).
- [x] Replace child-operated sign-in with a shared staff page, teacher assignment checks and **Find student** by name or LRN. Document why the LRN identifies a profile and grants no access.
- [x] Describe manual scoring with printed cards, same-name learners, interrupted saves, next-student clearing, corrections, interventions and follow-up.
- [x] Map requirements to QA cases, database entities, system flow, use cases and [six editable DFD pages](diagrams/dfd/Project-ALIGN-DFD.drawio).
- [ ] Teacher representatives walk through two synthetic learners. Record how they distinguish names, score skipped items, recover from interruptions and handle teacher reassignment.
- [ ] Obtain the approved rubric, sample printed prompt, report templates, intervention rules, teacher device list and offline expectations. Record decisions and sign-offs in PRD §§21–22.

**Walkthrough record:** date ___ · teacher representative ___ · class and device ___ · rubric version ___ · observed exceptions ___ · requested changes ___ · disposition and evidence ___

## 2. Security architecture

- [x] Specify AES-256-GCM for stored personal records, separate keyed LRN lookup, offline roster scope and one-way password hashing in the [identity design](Technical-Architecture.md#identity-and-mandatory-encryption).
- [x] Draft a [role and assignment matrix](Database-Design.md#roster-and-permissions) for teachers, school administrators and system administrators.
- [ ] Approve personal data inventory, metadata exceptions, retention by record type, deletion, lost-device procedure and key custody with school privacy staff.
- [ ] Verify provider coverage for identities, sessions, backups and logs. Record the staff authentication decision and supporting evidence.
- [ ] Specify PostgreSQL RLS and service-role privileges. Test cross-school and out-of-class denial, revoked accounts, offline key isolation, key rotation and recovery.
- [ ] Verify that URLs, logs, diagnostics, exports and offline queues exclude raw LRNs. Approve handling of printed reports and exceptional disclosures.

## 3. System architecture

- [x] Compare PWA, Capacitor and native Android in [ADR-001](Technical-Architecture.md). Propose React, TypeScript, Vite, FastAPI, PostgreSQL and private object storage.
- [x] Define client, portal, domain, API, generated contract and speech research responsibilities. Keep optional speech behind a separate validation decision.
- [ ] Run the architecture trial on the weakest supported school devices. Record browser, storage, startup, interaction times, export behavior and recovery measurements.
- [ ] Select hosting, cost ceiling, environment boundaries, key service, deployment topology, rollback owner and supported devices. Record the stack decision in ADR-001.

## 4. Offline architecture

- [x] Describe encrypted IndexedDB storage, atomic outbox writes, operation IDs, receipts, revision checks, scoped pulls and teacher conflict review in the [architecture](Technical-Architecture.md).
- [ ] Set the offline authorization lifetime, inactivity lock, unlock attempts, revocation behavior and assignment refresh rules. Agree on maximum tolerable loss and restoration time.
- [ ] Verify foreground synchronization on iOS, Android and desktop. Test denied persistence, browser data loss, low storage, interrupted upgrades, stale cursors and replacement-device recovery.
- [ ] Rehearse simultaneous corrections, lost acknowledgements and reassignment while unsynced. Show pending work and preserve both conflicting versions for authorized review.

## 5. Database design paired with Phase 1

- [x] Trace enrollment, assignment, versioned rubrics, response marks, corrections, interventions and reassessments to the [classroom model](Database-Design.md).
- [x] Create [review DDL](database/classroom.sql) and [transactional checks](database/checks.sql). PostgreSQL 18.7 standalone verification produced four historical attempts and three effective results. Duplicate LRN, wrong class, cross-learner correction and repeated operation ID were rejected.
- [ ] Exercise the same fixture through the service. Verify two learner identities, one plan, one reassessment, original and corrected scores, and stable counts after two retries. Database uniqueness covers only part of this scenario.
- [ ] Complete staff identity, school years, packages, rewards, device registry, scoped change feed, audit and backup schemas. Apply Phase 2 policies and Phase 4 cursor decisions.
- [ ] Rehearse migrations, rollback and replacement-device restoration with pending changes. Review query plans for roster, history, reporting and sync.

**Recheck the prototype** in a disposable empty PostgreSQL database from the repository root. The first command commits the schema. The second rolls back its synthetic rows. The SQL uses synthetic byte strings and exercises relational constraints only.

```powershell
psql -X -v ON_ERROR_STOP=1 -d align_review -f ALIGN-Docs/database/classroom.sql
psql -X -v ON_ERROR_STOP=1 -d align_review -f ALIGN-Docs/database/checks.sql
```

## 6. QA infrastructure

- [x] Define [QA-01 through QA-18](Project-ALIGN-PRD.md) and propose Vitest, Playwright, pytest and physical device trials.
- [ ] For each requirement write a failing example first, implement the smallest passing behavior, then refactor and retain the regression case.
- [ ] Set up reproducible CI for formatting, types, contract drift, PostgreSQL integration, coverage, security scans and builds. Exercise a failing check before enforcing the merge gate.
- [ ] Run the classroom fixture with synthetic identities and denied microphone access. Preserve device results, accessibility findings and recovery evidence.
- [ ] Rehearse staging deployment, rollback and backup restoration. Require human review of access, scoring, sync and schema changes.

## 7. First end-to-end assessment

- [ ] Provision a teacher and two same-name learners. Verify that administrator-only access cannot enter the classroom workflow.
- [ ] Disconnect, find one learner by name and the other by typed LRN. Confirm the match before scoring. Keep the device in the teacher's hands.
- [ ] Score a printed prompt manually. Interrupt a save, recover the same draft, save successfully and select **Assess next student**. Verify that the prior learner's answers disappear.
- [ ] Restart offline, correct one baseline, open an intervention and record a follow-up. Restore connectivity, drop one acknowledgement and retry twice.
- [ ] Reconcile the Phase 5 fixture with a dated teacher report, verify assessor attribution and collect the teacher's decision. Record deferred items and defects before pilot approval.

## Change control and handoff

Use this sequence for Codex, OpenCode, Antigravity and human contributors. Each issue has one accountable person. A reviewer checks the result against the classroom example.

- [ ] Record the request, PRD IDs, role, school scope, expected offline result, owner and reviewer.
- [ ] Identify affected contracts, database constraints, privacy decisions, diagrams and acceptance cases. Agree on contract and migration ownership before parallel work.
- [ ] Use separate branches and worktrees for concurrent work. Share synthetic fixtures only. Keep production credentials, student records and recordings outside prompts and CI.
- [ ] Update the PRD and architecture with the decision. Edit the [Draw.io source](diagrams/dfd/Project-ALIGN-DFD.drawio) and export each changed page as a PNG with the same basename. Check the actor, flow direction, page references and readability at classroom scale.
- [ ] Inspect status and diff, run relevant checks and commit each coherent change as `type(scope): description`. Record the commit, test evidence, failures and next dependency in the issue.
- [ ] Mark the affected checklist item complete only after its reviewer accepts the evidence. Record scope changes and reopen downstream checks as needed.

### Decision log

| Decision | Reason | Evidence or review point |
| --- | --- | --- |
| Teacher holds the device throughout | Classroom operating rule | [Staff and assessment workflow](Technical-Architecture.md#staff-sign-in-and-teacher-led-assessment), 8158824 |
| Use name or LRN under staff authorization | School IDs lack barcodes and learners may remember the LRN | FR-01, FR-02 and QA-16/17 |
| Keep printed prompts and manual scoring usable offline | Microphone permission and model accuracy vary | FR-06, QA-10 and QA-16 |
| Model corrections and interventions alongside requirements | Preserve teacher decisions and reconcile historical counts | 665d0a5 and c15a917 |
| Trial the PWA before committing to native storage | Teachers may use different operating systems | ADR-001 device and recovery gate |

For new decisions record date, proposer, approver, rationale, affected requirements, evidence and any superseded decision. Revisit Phase 1 when actual classroom evidence changes the workflow.
