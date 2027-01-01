# ALIGN database design | Phase 5

**Academic Literacy Improvement through Guided Monitoring and Nurturing Reading Development**

[PRD baseline](Project-ALIGN-PRD.md#31-phase-1-classroom-baseline-and-phase-5-handoff) · [Technical architecture](Technical-Architecture.md) · [PostgreSQL design DDL](database/classroom.sql) · [Rollback-only checks](database/checks.sql)

This schema is a reviewable PostgreSQL model for the teacher assessment cycle. Apply it to a disposable empty database before running the checks. Production migrations depend on Phase 2 access policies and Phase 4 synchronization decisions. FastAPI owns writes. Grant no client direct table access.

## Roster and permissions

All record keys are UUIDs scoped by school. A school membership maps an opaque staff identity to a role. A teacher assignment links an authorized teacher to a class and academic year. Enrollment links a learner to that class. Transfers close the old enrollment and create a new one. Close assignments instead of deleting history. Check active membership, role, assignment and enrollment on lookup and save. Quarantine delayed operations after revocation for authorized review.

| Principal | Scope | Allowed action |
| --- | --- | --- |
| Assigned teacher | Assigned classes within valid policy | Find learner, score, correct, plan interventions and review classroom history |
| School administrator | Own school, connected | Manage configuration and approved aggregate reports. Require an explicit teacher assignment for assessments |
| System administrator | Operational scope | Manage devices and service health. No classroom data grant by default |
| Learner | Teacher-presented prompt | No database identity or session |

Use encrypted name and LRN fields with a unique school-scoped keyed LRN index. For name search decrypt only the authorized roster. Confirm matches with an encrypted roster detail. Keep passwords outside the classroom schema. Each sealed bytea value encodes a version, key reference, nonce, ciphertext and tag as defined in the architecture. Routing UUIDs, dates, revisions and workflow states reveal metadata and require Phase 2 review. No plaintext identity, responses or clinical labels in indexes.

## Assessment history

Each attempt references an enrollment and a teacher assignment in the same class. The approved rubric version includes the scoring scale, item definitions and printed card or prompt references. An exercise package is optional for paper-based work. Store the source and date, immutable rubric version, capture and receipt times, encrypted observations and teacher-confirmed score. Each encrypted item includes the rubric item ID, response status and mark. Distinguish skipped, unanswered and incorrect responses. Keep an interrupted draft on the device until confirmed.

FastAPI validates rubric membership, item completeness and totals before committing all responses with the attempt. A correction is a new full attempt pointing to the preceding version with an encrypted reason. Keep the learner and rubric fixed. A concurrent correction of the same version requires review. A new assessment on another date starts a new chain.

## Interventions and reporting

A teacher opens a plan from an assessed learner's history. Each revision records an encrypted objective, planned activities, responsible teacher, due date, observations and outcome. Link a reassessment to the same enrollment. A transfer requires an authorized handover and a new plan for the receiving class. Retain the old plan for historical review.

For each reporting cutoff select the latest authorized correction available at that cutoff, then apply the date filter to the original assessment date. Count distinct learner UUIDs for headcounts and distinct assessment chains for attempts. Compare only compatible rubrics. A missing follow-up is pending. Derive overdue plans from the current plan revision and approved school calendar. Decrypt and aggregate inside the authorized service or unlocked classroom workspace. Mark offline snapshots with scope, last pull and pending count.

Example acceptance fixture: two learners called Sam, two baseline attempts, one correction and one follow-up yield two learners, three effective assessments and four historical attempts. Replaying the same sync batch must preserve these counts.

## Synchronization

Persist the encrypted local draft separately from the committed attempt. In one IndexedDB transaction write the attempt, results, earned rewards and pending operation. Use the same UUIDs in PostgreSQL. In a server transaction verify scope and expected revision, reserve the operation ID, write the domain rows, append audit and feed records and commit the receipt. Replay identical authorized retries. Reject changed payloads. Serialize revision allocation per school. Use a separate cursor per staff member and device. For plan updates compare the expected head and append the next revision atomically.

## Remaining schema work

The SQL covers classroom relationships and integrity checks. Phase 2 must define RLS, key custody, retention and controlled deletion. Phase 4 must finalize cursor expiry and local unlock. Before migration add staff identity integration, device provisioning, audit and feed tables, package and reward catalogs, backup manifests and any approved speech extensions. Phase 6 should run the checks in CI and exercise permissions through FastAPI.
