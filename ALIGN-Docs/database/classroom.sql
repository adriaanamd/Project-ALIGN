-- Phase 5 classroom design. Run in an empty review database.
BEGIN;
CREATE SCHEMA align;
SET LOCAL search_path = align, pg_catalog;

CREATE TABLE school (
    id uuid PRIMARY KEY,
    name_enc bytea NOT NULL
);

CREATE TABLE staff (
    school_id uuid NOT NULL REFERENCES school,
    id uuid NOT NULL,
    identity_id uuid NOT NULL,
    role text NOT NULL CHECK (role IN ('teacher','school_admin','system_admin')),
    profile_enc bytea NOT NULL,
    active boolean NOT NULL DEFAULT true,
    UNIQUE (school_id, identity_id, role),
    UNIQUE (school_id, id, role),
    PRIMARY KEY (school_id, id)
);

CREATE TABLE section (
    school_id uuid NOT NULL REFERENCES school,
    id uuid NOT NULL,
    academic_year_start smallint NOT NULL,
    details_enc bytea NOT NULL,
    PRIMARY KEY (school_id, id)
);

CREATE TABLE assignment (
    school_id uuid NOT NULL REFERENCES school,
    id uuid NOT NULL,
    section_id uuid NOT NULL,
    teacher_id uuid NOT NULL,
    role text GENERATED ALWAYS AS ('teacher'::text) STORED,
    ended_at timestamptz,
    FOREIGN KEY (school_id, section_id) REFERENCES section,
    FOREIGN KEY (school_id, teacher_id, role) REFERENCES staff(school_id, id, role),
    UNIQUE (school_id, section_id, id),
    PRIMARY KEY (school_id, id)
);

CREATE TABLE learner (
    school_id uuid NOT NULL REFERENCES school,
    id uuid NOT NULL,
    name_enc bytea NOT NULL,
    lrn_enc bytea NOT NULL,
    lrn_lookup bytea NOT NULL CHECK (octet_length(lrn_lookup) = 32),
    revision bigint NOT NULL DEFAULT 1 CHECK (revision > 0),
    UNIQUE (school_id, lrn_lookup),
    PRIMARY KEY (school_id, id)
);

CREATE TABLE enrollment (
    school_id uuid NOT NULL REFERENCES school,
    id uuid NOT NULL,
    section_id uuid NOT NULL,
    learner_id uuid NOT NULL,
    roster_detail_enc bytea NOT NULL,
    ended_at timestamptz,
    FOREIGN KEY (school_id, section_id) REFERENCES section,
    FOREIGN KEY (school_id, learner_id) REFERENCES learner,
    UNIQUE (school_id, section_id, id),
    PRIMARY KEY (school_id, id)
);

CREATE TABLE rubric_version (
    school_id uuid NOT NULL REFERENCES school,
    id uuid NOT NULL,
    definition_enc bytea NOT NULL,
    approved_at timestamptz NOT NULL,
    PRIMARY KEY (school_id, id)
);

CREATE TABLE attempt (
    school_id uuid NOT NULL REFERENCES school,
    id uuid NOT NULL,
    section_id uuid NOT NULL,
    enrollment_id uuid NOT NULL,
    assignment_id uuid NOT NULL,
    rubric_id uuid NOT NULL,
    device_id uuid NOT NULL,
    captured_at timestamptz NOT NULL,
    received_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    result_enc bytea NOT NULL,
    corrects uuid,
    reason_enc bytea,
    CHECK ((corrects IS NULL) = (reason_enc IS NULL)),
    CHECK (corrects <> id),
    FOREIGN KEY (school_id, section_id, enrollment_id) REFERENCES enrollment(school_id, section_id, id),
    FOREIGN KEY (school_id, section_id, assignment_id) REFERENCES assignment(school_id, section_id, id),
    FOREIGN KEY (school_id, rubric_id) REFERENCES rubric_version,
    UNIQUE (school_id, enrollment_id, id),
    UNIQUE (school_id, enrollment_id, rubric_id, id),
    UNIQUE (school_id, corrects),
    FOREIGN KEY (school_id, enrollment_id, rubric_id, corrects)
        REFERENCES attempt(school_id, enrollment_id, rubric_id, id),
    PRIMARY KEY (school_id, id)
);

CREATE TABLE item_response (
    school_id uuid NOT NULL REFERENCES school,
    id uuid NOT NULL,
    attempt_id uuid NOT NULL,
    position integer NOT NULL CHECK (position > 0),
    response_enc bytea NOT NULL,
    FOREIGN KEY (school_id, attempt_id) REFERENCES attempt,
    UNIQUE (school_id, attempt_id, position),
    PRIMARY KEY (school_id, id)
);

CREATE TABLE intervention_plan (
    school_id uuid NOT NULL REFERENCES school,
    id uuid NOT NULL,
    enrollment_id uuid NOT NULL,
    baseline_id uuid NOT NULL,
    FOREIGN KEY (school_id, enrollment_id, baseline_id) REFERENCES attempt(school_id, enrollment_id, id),
    UNIQUE (school_id, enrollment_id, id),
    PRIMARY KEY (school_id, id)
);

CREATE TABLE plan_revision (
    school_id uuid NOT NULL REFERENCES school,
    id uuid NOT NULL,
    section_id uuid NOT NULL,
    enrollment_id uuid NOT NULL,
    assignment_id uuid NOT NULL,
    plan_id uuid NOT NULL,
    revision bigint NOT NULL CHECK (revision > 0),
    follow_up_id uuid,
    details_enc bytea NOT NULL,
    recorded_at timestamptz NOT NULL DEFAULT now(),
    FOREIGN KEY (school_id, section_id, enrollment_id) REFERENCES enrollment(school_id, section_id, id),
    FOREIGN KEY (school_id, section_id, assignment_id) REFERENCES assignment(school_id, section_id, id),
    FOREIGN KEY (school_id, enrollment_id, plan_id) REFERENCES intervention_plan(school_id, enrollment_id, id),
    FOREIGN KEY (school_id, enrollment_id, follow_up_id) REFERENCES attempt(school_id, enrollment_id, id),
    UNIQUE (school_id, plan_id, revision),
    PRIMARY KEY (school_id, id)
);

CREATE TABLE sync_receipt (
    school_id uuid NOT NULL REFERENCES school,
    id uuid NOT NULL,
    staff_id uuid NOT NULL,
    device_id uuid NOT NULL,
    request_tag bytea NOT NULL,
    outcome_enc bytea NOT NULL,
    server_revision bigint NOT NULL CHECK (server_revision > 0),
    FOREIGN KEY (school_id, staff_id) REFERENCES staff,
    UNIQUE (school_id, server_revision),
    PRIMARY KEY (school_id, id)
);

CREATE INDEX roster_by_class ON enrollment (school_id, section_id) WHERE ended_at IS NULL;
CREATE INDEX history_by_enrollment ON attempt (school_id, enrollment_id, captured_at);
CREATE INDEX classes_by_teacher ON assignment (school_id, teacher_id) WHERE ended_at IS NULL;

COMMIT;
