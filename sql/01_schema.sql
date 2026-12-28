-- Guarantee Call Management: data model (sample project, fictional)
-- Written in standard SQL and tested on SQLite 3. Dates are ISO text (YYYY-MM-DD).
-- The database enforces structure only (keys, types, allowed values).
-- The business rules BR-01 to BR-12 are enforced by the application, which is why
-- sql/03_validation_queries.sql checks them after a test run.

CREATE TABLE intermediary (
    intermediary_id   INTEGER PRIMARY KEY,
    name              TEXT    NOT NULL,
    country_code      TEXT    NOT NULL CHECK (length(country_code) = 2)
);

CREATE TABLE app_user (
    user_id           INTEGER PRIMARY KEY,
    full_name         TEXT    NOT NULL,
    role              TEXT    NOT NULL
                      CHECK (role IN ('INTERMEDIARY_USER', 'OPERATIONS_OFFICER', 'APPROVER')),
    -- filled only for intermediary users: the bank they work for
    intermediary_id   INTEGER REFERENCES intermediary (intermediary_id),
    CHECK ((role = 'INTERMEDIARY_USER') = (intermediary_id IS NOT NULL))
);

CREATE TABLE guarantee_agreement (
    agreement_id      INTEGER PRIMARY KEY,
    intermediary_id   INTEGER NOT NULL REFERENCES intermediary (intermediary_id),
    reference         TEXT    NOT NULL UNIQUE,
    currency          TEXT    NOT NULL CHECK (length(currency) = 3),
    guarantee_rate    DECIMAL(5, 4)  NOT NULL CHECK (guarantee_rate > 0 AND guarantee_rate <= 1),
    cap_amount        DECIMAL(15, 2) NOT NULL CHECK (cap_amount > 0),
    inclusion_start   DATE    NOT NULL,
    inclusion_end     DATE    NOT NULL,
    call_deadline     DATE    NOT NULL,
    CHECK (inclusion_start <= inclusion_end AND inclusion_end <= call_deadline)
);

CREATE TABLE loan (
    loan_id                INTEGER PRIMARY KEY,
    agreement_id           INTEGER NOT NULL REFERENCES guarantee_agreement (agreement_id),
    borrower_ref           TEXT    NOT NULL,
    principal_amount       DECIMAL(15, 2) NOT NULL CHECK (principal_amount > 0),
    signature_date         DATE    NOT NULL,
    status                 TEXT    NOT NULL CHECK (status IN ('PERFORMING', 'DEFAULTED', 'REPAID')),
    default_date           DATE,
    outstanding_at_default DECIMAL(15, 2),
    -- a defaulted loan always carries its default date and the amount outstanding that day
    CHECK ((status = 'DEFAULTED') = (default_date IS NOT NULL)),
    CHECK ((status = 'DEFAULTED') = (outstanding_at_default IS NOT NULL))
);

CREATE TABLE guarantee_call (
    call_id           INTEGER PRIMARY KEY,
    loan_id           INTEGER NOT NULL REFERENCES loan (loan_id),
    status            TEXT    NOT NULL
                      CHECK (status IN ('DRAFT', 'SUBMITTED', 'UNDER_REVIEW', 'APPROVED', 'REJECTED', 'PAID')),
    claimed_loss      DECIMAL(15, 2) NOT NULL CHECK (claimed_loss > 0),
    requested_amount  DECIMAL(15, 2) NOT NULL CHECK (requested_amount > 0),
    approved_amount   DECIMAL(15, 2),
    created_by        INTEGER NOT NULL REFERENCES app_user (user_id),
    submitted_at      DATE,
    reviewed_by       INTEGER REFERENCES app_user (user_id),
    decided_by        INTEGER REFERENCES app_user (user_id),
    decided_at        DATE,
    rejection_reason  TEXT
);

CREATE TABLE payment (
    payment_id        INTEGER PRIMARY KEY,
    call_id           INTEGER NOT NULL UNIQUE REFERENCES guarantee_call (call_id),
    amount            DECIMAL(15, 2) NOT NULL CHECK (amount > 0),
    value_date        DATE    NOT NULL
);

-- Reference table: the only status changes the application may perform (BR-11).
-- 'NEW' stands for "the call does not exist yet".
CREATE TABLE status_transition (
    from_status       TEXT NOT NULL,
    to_status         TEXT NOT NULL,
    PRIMARY KEY (from_status, to_status)
);

-- Audit trail: one row per status change of a call.
CREATE TABLE call_status_history (
    history_id        INTEGER PRIMARY KEY,
    call_id           INTEGER NOT NULL REFERENCES guarantee_call (call_id),
    from_status       TEXT    NOT NULL,
    to_status         TEXT    NOT NULL,
    changed_by        INTEGER NOT NULL REFERENCES app_user (user_id),
    changed_at        DATE    NOT NULL
);

CREATE INDEX idx_loan_agreement ON loan (agreement_id);
CREATE INDEX idx_call_loan      ON guarantee_call (loan_id);
CREATE INDEX idx_history_call   ON call_status_history (call_id);
