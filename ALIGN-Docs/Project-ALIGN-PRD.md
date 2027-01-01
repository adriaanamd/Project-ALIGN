# Project ALIGN — Read Tracker Plus
## Product Requirements Document

| Property | Value |
|---|---|
| Version | 0.4.0 — Phase 1 engineering baseline, pending school review |
| Date | December 18, 2026 |
| Project | Academic Literacy Improvement through Guided Monitoring and Nurturing Reading Development |
| Beneficiary | Mabayuan Elementary School |
| Institution | Gordon College — College of Computer Studies |
| Classification | Community Extension (CSP422) |
| Proposed technical lead | Adriaan M. Dimate |
| Proposed team | 6–9 developers |
| Operating model | Offline-first with online synchronization |
| Status | Requirements engineering; pending stakeholder approval |

## 1. Executive summary

Read Tracker Plus is a proposed literacy intervention and reading monitoring platform. It combines teacher-led assessments, interactive reading exercises, optional validated on-device speech assessment, intervention management and institutional reporting. Core workflows must remain usable without internet connectivity after provisioning. Online services provide synchronization, centralized administration, content distribution and consolidated reporting.

The formal school request establishes recording reading proficiency, identifying learners needing intervention and generating monitoring reports as core deliverables. The earlier project initiation brief proposes mobile reading exercises, letter blending, CVC words, consonant clusters, speech assessment and supportive rewards. Advanced features remain subject to stakeholder approval and feasibility validation.

## 2. Objectives

- OBJ-01: Improve engagement with foundational reading activities.
- OBJ-02: Assist teachers in identifying reading difficulties without replacing professional judgment.
- OBJ-03: Reduce manual recording and reporting workloads.
- OBJ-04: Preserve longitudinal learner progress.
- OBJ-05: Support learning without mandatory internet connectivity.
- OBJ-06: Enable evidence-informed interventions.
- OBJ-07: Deliver a maintainable system with institutional turnover documentation.

## 3. Scope and priorities

P0 denotes essential release functionality; P1 denotes advanced functionality subject to validation; P2 denotes optional enhancements. The initial release must remain useful even if automatic speech assessment is not ready.

In scope: learner profiles, teacher assessments, curriculum packages, offline learning, progress tracking, intervention management, reporting, secure synchronization, backups and administration. Validated speech inference is a conditional deliverable. Out of scope: clinical diagnosis, unrestricted conversational AI, mandatory cloud inference, foundation-model training from scratch, guaranteed publication and multi-school production rollout.

### 3.1 Phase 1 classroom baseline and Phase 5 handoff

The first release candidate must demonstrate a complete monitoring cycle. A teacher assesses two learners offline, reconnects, identifies a learner for review, records an intervention and compares the follow-up result with the baseline. A second authorized teacher must be able to interpret the history from the saved rubric and observations. Use synthetic data until school approval.

| Classroom decision | Required evidence | Database design |
|---|---|---|
| Staff control the device. Learners respond orally. | FR-01/02, QA-08/17. A teacher can distinguish same-name learners within the assigned class without asking a child to say an LRN publicly. | [Roster and permissions](Database-Design.md#roster-and-permissions) |
| Printed material and manual scoring work independently of speech, audio capture and rewards. | FR-06, QA-02/14/16/18. Save two learners in airplane mode, restart and verify each result. | [Assessment history](Database-Design.md#assessment-history) |
| Teacher review determines intervention and follow-up. | FR-07/08/10. Compare baseline, correction and reassessment with a dated class report. | [Interventions and reporting](Database-Design.md#interventions-and-reporting) |
| Classroom saves survive retries. | FR-11, QA-03/04/05. Reconnect twice and reconcile counts and ownership. | [Synchronization](Database-Design.md#synchronization) |

Acceptance fixture: assess two same-name learners, correct one score, open a plan for that learner and record one reassessment. After two sync retries expect two learners, three effective assessments, four historical attempts and one plan. Retain the original score for audit. A missing follow-up remains pending.

The school request establishes monitoring, intervention and reporting. Teacher-only device handling and manual LRN entry are project decisions from classroom planning. Treat provisional engineering targets separately from school acceptance. Record walkthrough results and approvals in §§21–22.

## 4. Users and permissions

| Role | Permissions |
|---|---|
| Learner | Reads aloud and receives teacher-guided feedback while the teacher operates the device |
| Teacher | Manage assigned learners, assess reading, assign interventions and export authorized classroom reports |
| School administrator | Manage school configuration and authorized school-wide reports |
| System administrator | Maintain infrastructure, accounts, devices and packages; no unrestricted educational-record access by default |

All permissions must be enforced at the API and local data-access layers, not merely through hidden interface elements.

## 5. Operating modes

| Capability | Online | Offline |
|---|---|---|
| Reading exercises and audio playback | Yes | Installed content |
| Speech assessment | Validated local model | Validated local model |
| Gamification and progress recording | Yes | Yes |
| Learner profiles | Yes | Provisioned records |
| Teacher assessment and interventions | Yes | Authorized local records |
| Classroom reporting | Yes | Available local data |
| School-wide reporting | Current synchronized data | Cached snapshot, clearly dated |
| Account registration | Yes | No |
| Cross-device synchronization | Yes | Queued |
| Model and curriculum updates | Download | Signed manual package |
| Central backup | Yes | Pending connectivity |
| Local backup and restore | Yes | Yes |

Offline operation must not require live authentication, remote assets, CDN fonts, cloud inference or server-side scoring. Offline authorization has a school-approved validity policy; revocation cannot be guaranteed until reconnection. First-time provisioning may require connectivity or an authorized offline provisioning package.

## 6. Functional requirements

### FR-01 — Authentication and access management (P0)

Teachers and administrators share a staff sign-in page. Verify school membership and roles on the server and route staff to their respective dashboards. Classroom access requires teacher assignment. Only teachers handle classroom devices. Find student selects an assigned learner within the teacher session without opening a student account or creating a learner session. Rate-limit authentication and lookup attempts. Register devices, protect local keys, isolate staff workspaces and enforce provisioned offline access limits.

Acceptance: a provisioned teacher can reopen the app offline. An unassigned staff member cannot retrieve another class's records. Returning from a learner-facing prompt requires teacher control. Recheck revocation on reconnection before displaying refreshed records.

### FR-02 — Learner information management (P0)

Require the Learner Reference Number (LRN) at authorized online enrollment. Use a stable internal UUID for record links. Validate imports, report rejected rows and support grade, section and teacher assignments, academic-year transitions and assessment history. Archive transferred records. Teachers can find assigned learners by name or manually entered LRN online and offline. Preserve leading zeros and confirm duplicate names using a school-approved roster detail.

Acceptance: transferring a learner preserves assessment history; repeated imports do not create unintended duplicates.

### FR-03 — Interactive literacy learning (P0)

Provide teacher-approved letter recognition, letter-sound association, CVC word reading, blending and consonant-cluster activities. Sentence reading and comprehension may follow as P1. Support audio instructions, visual prompts, repetition, progressive difficulty and accessible feedback. Curriculum and language must be approved by educators. All installed activities must work offline.

Acceptance: in airplane mode the teacher presents an installed activity, records the learner’s oral response and retrieves the saved result after restart.

### FR-04 — AI-assisted speech assessment (conditional P0/P1)

Capture speech with explicit microphone permission, process audio locally and evaluate against the expected exercise. Provide confidence-aware feedback. When the model is uncertain, allow a retry or teacher review rather than automatically penalizing the learner.

| ID | Capability | Priority |
|---|---|---|
| AI-01 | Voice activity detection | P0 for AI module |
| AI-02 | Expected-word recognition | P0 for AI module |
| AI-03 | Confidence estimation | P0 for AI module |
| AI-04 | Silence/noise detection | P0 for AI module |
| AI-05 | Phoneme-level assessment | P1 |
| AI-06 | Blending assessment | P1 |
| AI-07 | Fluency estimation | P1 |
| AI-08 | Mispronunciation identification | P1 |
| AI-09 | Accent-aware evaluation | P1 |
| AI-10 | Personalized recommendations | P2 |

Pipeline: microphone capture → audio preprocessing → voice activity detection → acoustic inference → expected-word/phoneme alignment → confidence and scoring → supportive feedback or teacher review.

Acceptance: uncertain, silent and noisy inputs do not produce authoritative proficiency classifications. Manual assessment remains available when the microphone or model is unavailable.

### FR-05 — Gamification (P0/P1)

Support stars, positive feedback and progression (P0); badges, experience points, varied objectives and unlockable activities (P1). Avoid public rankings, punitive streaks and rewards based solely on uncertain AI outputs. Vary activities to reduce repetition fatigue.

Acceptance: rewards are durable offline and synchronization does not duplicate rewards.

### FR-06 — Reading assessment management (P0)

From the teacher dashboard, choose **Assess a student**, select a class and use **Find student** by name or LRN. Confirm the learner and select a baseline, formative, periodic or post-intervention assessment. The teacher presents a printed card or displays a prompt while holding the device, records each response manually and reviews the score. Support configurable rubrics, proficiency classifications, observations, dates and audited corrections. Record learner UUID, class, assessor, rubric version and date. Require educator approval for the reading framework.

Acceptance: with the microphone disabled and the device offline, a teacher saves an assessment, selects **Assess next student** and assesses a second learner under the same teacher session. Clear the prior selection, responses and score. A failed save retains the draft against the original learner. Corrections preserve the original assessment and audit history.

### FR-07 — Progress monitoring (P0)

Display longitudinal assessment scores, proficiency classifications, activity completion, retries, intervention outcomes and teacher observations. Show validated word/phoneme mastery and fluency metrics where available. Distinguish practice scores from formal assessments and missing data from zero scores.

Acceptance: reports reconcile with underlying assessment records and clearly indicate data freshness.

### FR-08 — Intervention management (P0)

Identify learners requiring review using teacher-approved rules; create individualized plans, assign activities, set objectives, record follow-up dates and evaluate outcomes. Recommendations require teacher approval and must not be presented as diagnoses.

Acceptance: a teacher can create and update an intervention offline, then synchronize without losing history.

### FR-09 — Curriculum and content management (P0/P1)

Support versioned modules containing words, phonemes, passages, illustrations, audio, questions, scoring rules and difficulty levels. Authorized educators can update content without source-code changes. Validate package manifests, integrity and compatibility before activation. Retain prior versions needed to interpret historical attempts. Advanced visual authoring is P1.

### FR-10 — Reporting engine (P0)

Provide individual reading profiles, assessment histories, intervention outcomes, classroom proficiency distributions, learners requiring review, comparative assessments, consolidated school reports and academic-year summaries. Support date filters and school-approved printable PDF, CSV and XLSX outputs. Offline reports use local data and display their scope and synchronization timestamp. Exports require authorization.

### FR-11 — Synchronization (P0)

Use durable operation queues, incremental pull/push, idempotency keys, record versions, conflict detection, bounded exponential backoff, interruption recovery and manual retry. Display pending, syncing, synchronized, failed and conflict states. Network connectivity alone does not establish successful server access.

### FR-12 — Backup and recovery (P0)

Support encrypted local backups, centralized backups, integrity checks and authorized restore. Restoration must not silently overwrite newer records. Define retention, recovery point and recovery time objectives with the school. Test restore procedures before deployment.

### FR-13 — Administration and auditing (P0)

Support account and device management, configuration, access logs, assessment changes, model versions, synchronization diagnostics and health monitoring. Audit events must exclude passwords, tokens and unnecessary raw audio.

## 7. Logical architecture

```mermaid
flowchart TD
    T[Teacher-operated offline PWA] --> B[Shared domain logic]
    B --> D[Encrypted local database]
    B --> M[On-device speech inference]
    B --> C[Local curriculum packages]
    D <--> S[Durable synchronization engine]
    S <-->|When connected| A[Backend API]
    W[School administration portal] --> A
    A --> P[(Central PostgreSQL database)]
    A --> O[Content and backup storage]
    A --> R[Consolidated reporting]
```

Use a modular monolith with optional speech inference behind an interface. Share validation rules, contracts and identifiers across the PWA and connected portal. See the [technical architecture](Technical-Architecture.md) for the proposed implementation and pilot criteria.

## 8. Proposed technology stack

| Layer | Candidate technology |
|---|---|
| Teacher PWA and connected portal | React, TypeScript, Vite and service worker for offline assets |
| Device integration | Browser playback and optional teacher-controlled microphone |
| Offline records | Dexie and IndexedDB with Web Crypto AES-256-GCM |
| Native fallback | Capacitor if browser durability or key protection fails pilot tests |
| Inference | Trial ONNX Runtime Web in a worker after manual scoring is available |
| Model development | Python, PyTorch |
| API | FastAPI |
| Central database | PostgreSQL / Supabase |
| Authentication | Staff identity provider subject to encryption review, with scoped offline teacher access |
| Object storage | Supabase Storage or S3-compatible storage |
| CI/CD | GitHub Actions |
| Testing | Playwright, Vitest, pytest and physical device trials |
| Deployment | Versioned HTTPS PWA and Docker backend |

Technology choices are provisional. Benchmark school devices and validate model compatibility before locking the stack. Never embed privileged backend credentials in clients.

## 9. Data architecture

Core entities: schools, academic years, users, roles, teachers, class sections, learners, enrollments, curriculum packages, modules, exercises, assessment attempts, speech evaluations, intervention plans, intervention activities, reward transactions, registered devices, model versions, synchronization operations and audit events.

```mermaid
erDiagram
    SCHOOL ||--o{ CLASS_SECTION : contains
    ACADEMIC_YEAR ||--o{ CLASS_SECTION : defines
    TEACHER ||--o{ TEACHING_ASSIGNMENT : holds
    CLASS_SECTION ||--o{ TEACHING_ASSIGNMENT : authorizes
    CLASS_SECTION ||--o{ ENROLLMENT : includes
    LEARNER ||--o{ ENROLLMENT : has
    ENROLLMENT ||--o{ ASSESSMENT_ATTEMPT : receives
    TEACHING_ASSIGNMENT ||--o{ ASSESSMENT_ATTEMPT : records
    RUBRIC_VERSION ||--o{ ASSESSMENT_ATTEMPT : governs
    ASSESSMENT_ATTEMPT ||--|{ ITEM_RESPONSE : contains
    ENROLLMENT ||--o{ INTERVENTION_PLAN : receives
    INTERVENTION_PLAN ||--o{ INTERVENTION_ACTIVITY : contains
    CURRICULUM_PACKAGE ||--o{ MODULE : contains
    MODULE ||--o{ EXERCISE : contains
    EXERCISE |o--o{ ASSESSMENT_ATTEMPT : supports
    ASSESSMENT_ATTEMPT ||--o{ SPEECH_EVALUATION : may_have
    MODEL_VERSION ||--o{ SPEECH_EVALUATION : produces
```

Use globally unique identifiers, schema migrations, explicit foreign keys, UTC timestamps and server-assigned revision numbers. Preserve device capture time separately from server receipt time. Assessment attempts should be append-only; corrections reference prior records.

## 10. Synchronization protocol

1. Commit domain changes and outbox operations in one local transaction.
2. Authenticate and verify server reachability when connectivity returns.
3. Push queued operations with unique operation IDs and expected record revisions.
4. Validate authorization and payloads on the server; commit idempotently.
5. Acknowledge only durable server commits.
6. Pull authorized changes using a durable cursor; apply changes transactionally.
7. Retry transient failures and surface permanent failures or conflicts.

Append-only attempts merge by unique ID. Profile and intervention edits use optimistic concurrency; incompatible changes require authorized review. Curriculum versions are immutable after publication. Deletions use controlled tombstones where appropriate. Never use unconditional last-write-wins for assessment records.

## 11. Non-functional requirements

| ID | Requirement | Proposed acceptance target |
|---|---|---|
| NFR-01 | Startup | ≤5 seconds on supported devices |
| NFR-02 | Ordinary UI response | ≤200 ms |
| NFR-03 | Speech inference | ≤2 seconds after capture |
| NFR-04 | Offline learning | No fixed connectivity deadline for core provisioned learner workflows, subject to access policy |
| NFR-05 | Durability | No committed assessment loss in tested interruption scenarios |
| NFR-06 | Synchronization | No duplicate committed assessment records in retry tests |
| NFR-07 | Accessibility | WCAG 2.2 AA where applicable; child-friendly usability validation |
| NFR-08 | Security | Zero unresolved critical/high release-blocking vulnerabilities |
| NFR-09 | Online availability | Proposed 99.5% monthly target |
| NFR-10 | Maintainability | Reproducible builds and documented architecture |
| NFR-11 | Testing | ≥80% coverage of critical business logic |
| NFR-12 | Cloud independence | No mandatory cloud inference for supported offline activities |

Targets are provisional, not measured performance or contractual guarantees. Define benchmark devices, workloads and measurement procedures during requirements validation.

## 12. Security and child data privacy

Apply the Philippine Data Privacy Act of 2012 and applicable DepEd and institutional policies, subject to school privacy review. Require AES-256-GCM for persisted teacher, administrator and learner data including names, LRNs, offline records, backups and exports. Hash passwords with a salted password hashing algorithm. Verify provider-managed identity coverage before approval. Use TLS, least privilege, separate key management and synthetic test data. Use a school-scoped keyed lookup index for exact LRN matching and a separate encrypted offline index for assigned learners. Keep raw LRNs out of offline storage, URLs, logs, sync queues and routine reports.

Raw learner audio is not retained or uploaded by default. Research or review recordings require an approved purpose, appropriate authorization, applicable consent and a defined retention/deletion policy. Never use production learner records in public repositories, external AI coding prompts or ordinary CI fixtures. Establish incident response, device-loss procedures and data-subject request handling with the school. Offline revocation and browser storage limitations must be explicitly assessed.

## 13. AI research and validation

Evaluate constrained-vocabulary ASR, CTC acoustic models, forced phoneme alignment, pronunciation scoring and quantization. Do not equate word recognition with pronunciation correctness. Validate against teacher judgments and the target learner population. Split datasets by speaker where applicable to prevent leakage; document languages, accents, age ranges, noise conditions and model licenses.

| Metric | Purpose |
|---|---|
| Word Error Rate | Word recognition |
| Phoneme Error Rate | Phoneme recognition |
| False acceptance rate | Incorrect readings accepted |
| False rejection rate | Correct readings rejected |
| Teacher-model agreement | Educational assessment validity |
| Abstention rate | Frequency of uncertain outputs |
| Inference latency | Responsiveness |
| Peak RAM and model size | Deployment feasibility |

Establish acceptance thresholds with educators after feasibility experiments. Report performance across relevant learner groups where sample sizes permit. Model releases require versioned evaluation reports, integrity checks and rollback capability. If validation fails, release teacher-assisted assessments without automatic grading.

## 14. UX requirements

Staff share a sign-in page. Teacher screens include the dashboard, class roster, Find student, assessment entry, intervention planner, content library, reports and synchronization status. Provide a prompt-only display for teacher-held devices that hides names, scores, roster and staff controls. Administrators use connected management, audit, backup and reporting screens.

Use large touch targets, simple language, audio guidance, high contrast, non-color-only feedback and clear offline indicators. Validate teacher operation and learner comprehension with educators and age-appropriate usability sessions.

## 15. Quality assurance and CI/CD

Require pull requests, peer review, linting, type checks, unit/integration tests, E2E tests, security scans and passing release gates. Protect the main branch. Use synthetic test fixtures and separate staging environments. Model evaluation is an independent release gate.

| Test ID | Scenario | Expected result |
|---|---|---|
| QA-01 | Offline cold start | Provisioned workflows available |
| QA-02 | App killed after local commit | Assessment survives restart |
| QA-03 | Connection lost during push | Safe retry without duplicates |
| QA-04 | Server commits but acknowledgement lost | Idempotent replay |
| QA-05 | Concurrent profile edits | Conflict detected and surfaced |
| QA-06 | Corrupted content/model package | Rejected; previous version remains usable |
| QA-07 | Low storage | Clear failure without false success |
| QA-08 | Unauthorized record access | Denied locally and remotely |
| QA-09 | Backup restoration | Integrity verified; no silent overwrite |
| QA-10 | Microphone denied or noisy input | Manual assessment or retry available |
| QA-11 | Device clock incorrect | Record ordering uses revisions, not device clock alone |
| QA-12 | Repeated reward synchronization | No duplicate rewards |
| QA-13 | Offline report | Correct local scope and freshness label |
| QA-14 | Assess next student on a shared device | Previous learner details cleared and teacher remains signed in |
| QA-15 | Schema upgrade with pending operations | Queue preserved or safely migrated |
| QA-16 | Teacher assesses by name then LRN offline | Two distinct records, same assessor, no student session or microphone required |
| QA-17 | Unassigned learner or expired teacher access | Lookup denied without disclosing profile details |
| QA-18 | Local assessment save fails | Draft remains bound to original learner until saved or discarded |

## 16. Team composition

| Role | Proposed personnel |
|---|---:|
| Technical lead / architect | 1 |
| Teacher PWA developers | 2 |
| Teacher/admin frontend developer | 1 |
| Backend and synchronization engineer | 1 |
| AI/ML engineers | 2 |
| QA automation engineer | 1 |
| UX, curriculum integration and documentation | 1 |
| Total | 9 |

A six-member team requires overlapping responsibilities. Teachers retain curriculum and educational validation responsibilities.

## 17. Roadmap and effort

| Workstream | Proposed weeks | Person-hours |
|---|---|---:|
| Requirements | 1–2 | 60–100 |
| Architecture/infrastructure | 2–4 | 80–140 |
| Teacher PWA and guided exercises | 4–10 | 180–300 |
| Reporting and administration portal | 4–11 | 160–260 |
| AI feasibility and development | 1–12 | 300–600 |
| Offline storage/sync | 4–12 | 180–320 |
| Reporting | 7–12 | 80–140 |
| QA/security/validation | 3–15 | 180–300 |
| Documentation/turnover | 15–16 | 60–100 |
| Total | Proposed 16-week calendar | 1,280–2,260 |

Estimates exclude extensive original dataset collection and annotation. Nine members working 20 productive hours weekly provide 180 person-hours per week; six provide 120. Calendar duration also depends on sequential dependencies and approvals. The full vision exceeds a simple 100-hour individual CommEx allocation; confirm credit and delivery arrangements with faculty.

## 18. Risk register

| Risk | Severity | Mitigation |
|---|---|---|
| Insufficient child speech data | Critical | Early feasibility and approved data collection |
| Inaccurate pronunciation scoring | Critical | Abstention, teacher review and validation gates |
| Learner data exposure | Critical | Privacy-by-design and access tests |
| Synchronization conflicts | High | Revisions, idempotency and explicit conflict handling |
| Low-end device limitations | High | Benchmarking and quantization |
| Curriculum misalignment | High | Teacher-led validation |
| Scope exceeds CommEx allocation | High | Phased releases and core monitoring MVP |
| Post-turnover maintenance | High | Ownership, training and reproducible deployment |
| Learner disengagement | Medium | Varied activities and usability testing |
| Hosting costs or service interruption | High | Budget approval, backups and offline continuity |

## 19. Release strategy

| Version | Deliverable |
|---|---|
| v0.1 | Speech feasibility and device benchmarking |
| v0.2 | Authentication, learner profiles, curriculum and local database |
| v0.3 | Literacy MVP, rewards and teacher-assisted assessment |
| v0.4 | Hybrid operation, backend, synchronization and reporting |
| v0.5 | Validated AI integration, if approved |
| v0.9 | Security testing, teacher UAT and approved classroom pilot |
| v1.0 | Approved production scope, deployment, documentation and turnover |

Production acceptance requires stakeholder sign-off, passing critical workflows, successful offline and recovery tests, approved privacy arrangements, validated content, and trained designated maintainers. AI features are included only if their separate validation gate passes.

## 20. Deployment and turnover

Provide a versioned PWA release, documented backend deployment, database migrations, configuration templates without secrets, installation guides, teacher training, administrator manuals, backup/restore instructions, source repository access and a maintenance ownership agreement. Establish hosting costs, credentials ownership, update procedures and a support escalation contact before production. The school must be able to export its authorized data without relying on the original developers.

## 21. Outstanding stakeholder decisions

- Target grades, languages, accents and approved reading assessment framework.
- Device inventory, operating systems, storage, microphone quality and connectivity.
- Teacher representatives demonstrate class selection, duplicate-name confirmation, printed prompts, scoring, interruption recovery and handoff between teachers using two synthetic records. Record any need for shared staff devices and reassignment.
- Curriculum lead supplies a versioned rubric, sample printed card, rules for skipped responses, correction reasons, review criteria and follow-up expectations. Leave proficiency thresholds unconfigured until approved.
- Reporting lead reconciles a sample classroom register and intervention summary against the two records. Confirm required columns, recipients, formats and handling of printed copies.
- Approved curriculum content and content ownership.
- Expected automated assessment granularity and validation thresholds.
- Data controller responsibilities, consent, retention and deletion policies.
- Offline access validity, provisioning, device revocation and backup procedures.
- Hosting budget, maintenance ownership, CommEx credit and delivery schedule.
- Whether research publication or classroom action research is separately authorized.

## 22. Requirement provenance and approval

Primary inputs: `Letter Request from MES.pdf` (formal request for Project ALIGN — Read Tracker Plus) and `COMMEX_PROJECT_INITIATION.md` (December 11, 2026 exploratory brief). The formal request establishes monitoring, intervention identification and reporting. The exploratory brief supports proposed reading exercises and speech assessment. Architecture, technology stack, numerical targets, staffing, schedule and advanced features in this PRD are engineering proposals, not confirmed school commitments.

| Approval role | Status |
|---|---|
| School principal / beneficiary | Pending |
| Designated teacher representatives | Pending |
| Gordon College CommEx / practicum adviser | Pending |
| Technical lead | Engineering baseline prepared for review |

Record reviewer, date, evidence link and disposition for each decision. Keep unresolved classroom changes open for revision. Phase 1 documentation can enter database review while school acceptance remains pending.

## 23. Initial system flowchart

The following preliminary flowchart describes provisioning, role-specific workflows, assessment, durable local storage and eventual synchronization. Offline access is limited to previously provisioned identities and authorized records.

```mermaid
flowchart TD
    A([Start]) --> B[Launch application]
    B --> C{Provisioned device and valid access?}
    C -- No --> D{Online?}
    D -- No --> E[Request authorized provisioning]
    E --> Z([End])
    D -- Yes --> F[Authenticate and provision device]
    F --> G{Authentication successful?}
    G -- No --> D
    G -- Yes --> H{Authorized role}
    C -- Yes --> H
    H -- Teacher --> I[Assess a student: select class and find by name or LRN]
    I --> Match{Active assigned learner confirmed?}
    Match -- No --> I
    Match -- Yes --> Choose[Select exercise or assessment and rubric]
    Choose --> J[Present printed card or local prompt]
    J --> K[Teacher records oral response]
    K --> L{Teacher opts into validated speech assistance?}
    L -- Yes --> M[Run local inference]
    M --> N{Sufficient confidence?}
    N -- Yes --> O[Generate provisional score and feedback]
    N -- No --> P[Retry or request teacher review]
    L -- No --> Manual[Teacher marks response using rubric]
    Manual --> Q
    P --> Q[Record pending or teacher-reviewed assessment]
    O --> R[Update progress and rewards]
    Q --> R
    H -- Teacher --> S[Manage learners and assessments]
    S --> T[Review results and assign interventions]
    T --> U[Generate authorized classroom reports]
    H -- School administrator --> V[Manage school and review consolidated reports]
    H -- System administrator --> W[Manage devices, packages and recovery]
    R --> Save{Assessment and outbox committed together?}
    Save -- No --> Draft[Keep draft for same learner and retry save]
    Draft --> Save
    Save -- Yes --> Next{Assess next student?}
    Next -- Yes --> Clear[Clear previous learner and responses]
    Clear --> I
    Next -- No --> Y
    X[Commit authorized changes and outbox atomically]
    U --> X
    V --> X
    W --> X
    X --> Y{Connectivity and valid server session?}
    Y -- No --> AA[Keep pending operations locally]
    Y -- Yes --> AB[Exchange incremental changes]
    AB --> AC{Conflict or failure?}
    AC -- Yes --> AD[Preserve records and retry or resolve conflict]
    AC -- No --> AE[Commit acknowledgments and checkpoint]
    AA --> AF{Continue session?}
    AD --> AF
    AE --> AF
    AF -- Yes --> H
    AF -- No --> Z
```

Read-only actions do not create outbox mutations. Administrative actions requiring server authorization remain unavailable offline. Pending speech results are not automatically treated as incorrect responses.

## 24. Initial Gane & Sarson data flow diagrams

### 24.1 Notation and conventions

**Classroom interpretation of the existing Draw.io and PNG set.** The context and Level 1 learner access arrows represent identification relayed through an assigned teacher. The teacher supplies the authorization context to Level 2 assessment. A printed card supplies the prompt and the teacher enters marks directly into the attempt store. Level 3 speech applies only when explicitly enabled. Synchronization and reconciliation receive teacher-authored operations. The earlier learner access labels are superseded by FR-01 and FR-06.

These are logical DFDs, not control-flow diagrams. The PNG diagrams use partitioned rounded processes, double-outline external entities and open-ended data stores with identifier compartments. Neighboring processes retain process symbols. Editable source: [Draw.io diagrams](diagrams/dfd/Project-ALIGN-DFD.drawio). Arrows represent named data, never control transitions. D0 denotes a logical store group that is decomposed into D1–D8 below; these are logical stores, not new ERD tables. The context diagram is called Level 0 in this document. Level 3 decomposes selected Level 2 processes rather than duplicating the entire system.

### 24.2 Level 0 — Context diagram

![Gane & Sarson DFD — context](diagrams/dfd/context.png)

[Open PNG](diagrams/dfd/context.png)


### 24.3 Level 1 — Major system processes

![Gane & Sarson DFD — level-1](diagrams/dfd/level-1.png)

[Open PNG](diagrams/dfd/level-1.png)


### 24.4 Level 2 — Decomposition of 2.0 (literacy and assessment)

![Gane & Sarson DFD — level-2-assessment](diagrams/dfd/level-2-assessment.png)

[Open PNG](diagrams/dfd/level-2-assessment.png)


### 24.5 Level 2 — Decomposition of 5.0 (synchronization and maintenance)

![Gane & Sarson DFD — level-2-synchronization](diagrams/dfd/level-2-synchronization.png)

[Open PNG](diagrams/dfd/level-2-synchronization.png)


### 24.6 Level 3 — Decomposition of 2.2 (speech response evaluation)

![Gane & Sarson DFD — level-3-speech](diagrams/dfd/level-3-speech.png)

[Open PNG](diagrams/dfd/level-3-speech.png)


Audio is transient by default. Non-speech exercises may use deterministic scoring in 2.2.4 instead of the acoustic path; their response context passes directly from 2.2.1 to 2.2.4. Low confidence produces a retry or review outcome, not a definitive reading failure.

### 24.7 Level 3 — Decomposition of 5.2 (exchange and reconciliation)

![Gane & Sarson DFD — level-3-reconciliation](diagrams/dfd/level-3-reconciliation.png)

[Open PNG](diagrams/dfd/level-3-reconciliation.png)


D0 spans local and central replicas; the API is a component inside the system boundary, not an external actor. Checkpoints advance only after durable local application of the corresponding deltas. Failed operations remain queued; conflicts retain both versions for authorized resolution.

### 24.8 Balancing and review notes

- Level 0 actor inputs and outputs are allocated across Level 1 processes.
- Level 2 preserves the interfaces of processes 2.0 and 5.0; compound store flows are refined into named records.
- Level 3 preserves the external interfaces of 2.2 and 5.2. Internal intermediate results are not new parent-level flows.
- The grouped store D0 is shorthand for D1–D6, not a ninth persistent store.
- Numbered neighboring processes in decompositions are not external actors.
- Remaining Level 1 branches may be decomposed further after teacher workflow validation. The diagrams are preliminary logical models, not a formally audited physical DFD set.

## 25. Initial UML use case diagram (UCD)

Mermaid flowchart syntax approximates UML use case ellipses and the system boundary for GitHub rendering. Actor rectangles substitute for stick figures. Solid lines represent actor associations; dashed labeled arrows represent UML include/extend dependencies. An include arrow points to required reused behavior; an extend arrow points from optional behavior to its base use case.

```mermaid
flowchart LR
    L[Learner responding orally]
    T[Teacher]
    A[School administrator]
    S[System administrator]
    subgraph SYS[Read Tracker Plus system boundary]
        direction TB
        U1([Access authorized session])
        U2([Guide reading exercise])
        U3([Capture response])
        U4([Evaluate response using validated AI])
        U5([Receive feedback and rewards])
        U6([Review progress with learner])
        U7([Manage assigned learners])
        U8([Conduct teacher assessment])
        U9([Review uncertain AI assessment])
        U10([Monitor reading progress])
        U11([Manage intervention plans])
        U12([Manage curriculum content])
        U13([Generate authorized reports])
        U14([Export reports])
        U15([Manage school configuration])
        U16([Manage accounts and devices])
        U17([Synchronize records])
        U18([Resolve synchronization conflicts])
        U19([Backup and restore data])
        U20([Manage model and content packages])
        U21([Review diagnostics and audit records])
        U22([Persist assessment and progress])
    end
    L --- U3 & U5 & U6
    T --- U1 & U2 & U6 & U7 & U8 & U9 & U10 & U11 & U12 & U13 & U17 & U18
    A --- U1 & U13 & U15 & U17
    S --- U1 & U16 & U17 & U18 & U19 & U20 & U21
    U2 -. "«include»" .-> U3
    U2 -. "«include»" .-> U5
    U2 -. "«include»" .-> U22
    U4 -. "«extend»" .-> U2
    U9 -. "«extend»" .-> U8
    U8 -. "«include»" .-> U3
    U8 -. "«include»" .-> U22
    U14 -. "«extend»" .-> U13
    U18 -. "«extend»" .-> U17
```

### 25.1 Use case specifications

| Use case | Primary actor | Preconditions | Success outcome | Alternate outcome |
|---|---|---|---|---|
| Guide reading exercise | Teacher | Authorized teacher workspace and installed content | Teacher saves attempt and presents feedback | Retry or manual scoring |
| Assess a student | Teacher | Assigned class and approved rubric | Teacher confirms learner by name or LRN, records responses and saves under teacher identity | Retain draft on failure and clear selection before next learner |
| Manage intervention plans | Teacher | Authorized learner records | Targeted plan and activities recorded | Plan remains draft pending review |
| Generate authorized reports | Teacher / school administrator | Authorized records available | Report generated with scope and data freshness | Cached report marked with synchronization date |
| Synchronize records | Teacher / administrator | Valid server session and connectivity | Changes reconciled and checkpoint committed | Pending changes retained; conflicts surfaced |
| Backup and restore data | System administrator | Authorized operation and valid backup | Verified recovery with audit record | Restore rejected without destructive overwrite |

All protected use cases require authorization as a precondition rather than depicting login as a mandatory include on every interaction. AI evaluation extends the reading exercise only when a validated model and suitable speech input are available. Automated synchronization may also be triggered internally; the diagram depicts human-initiated synchronization and maintenance.

---

**End of document — v0.2.0**
