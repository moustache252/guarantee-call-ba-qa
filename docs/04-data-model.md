# 4. Data model

Eight tables. The SQL is in [../sql/01_schema.sql](../sql/01_schema.sql).

```mermaid
erDiagram
    INTERMEDIARY ||--o{ GUARANTEE_AGREEMENT : signs
    INTERMEDIARY ||--o{ APP_USER : employs
    GUARANTEE_AGREEMENT ||--o{ LOAN : covers
    LOAN ||--o{ GUARANTEE_CALL : "is called by"
    GUARANTEE_CALL ||--o| PAYMENT : "is paid by"
    GUARANTEE_CALL ||--o{ CALL_STATUS_HISTORY : "is traced in"
    APP_USER ||--o{ GUARANTEE_CALL : "creates, reviews, decides"
    APP_USER ||--o{ CALL_STATUS_HISTORY : "is the author of"

    INTERMEDIARY {
        int intermediary_id PK
        text name
        text country_code
    }
    APP_USER {
        int user_id PK
        text full_name
        text role
        int intermediary_id FK
    }
    GUARANTEE_AGREEMENT {
        int agreement_id PK
        int intermediary_id FK
        text reference
        text currency
        decimal guarantee_rate
        decimal cap_amount
        date inclusion_start
        date inclusion_end
        date call_deadline
    }
    LOAN {
        int loan_id PK
        int agreement_id FK
        text borrower_ref
        decimal principal_amount
        date signature_date
        text status
        date default_date
        decimal outstanding_at_default
    }
    GUARANTEE_CALL {
        int call_id PK
        int loan_id FK
        text status
        decimal claimed_loss
        decimal requested_amount
        decimal approved_amount
        int created_by FK
        date submitted_at
        int reviewed_by FK
        int decided_by FK
        date decided_at
        text rejection_reason
    }
    PAYMENT {
        int payment_id PK
        int call_id FK
        decimal amount
        date value_date
    }
    CALL_STATUS_HISTORY {
        int history_id PK
        int call_id FK
        text from_status
        text to_status
        int changed_by FK
        date changed_at
    }
    STATUS_TRANSITION {
        text from_status PK
        text to_status PK
    }
```

## Tables

| Table | One row is | Notes |
|---|---|---|
| `intermediary` | A partner bank | |
| `app_user` | A person who logs in | `intermediary_id` is filled only for intermediary users |
| `guarantee_agreement` | A contract with one intermediary | Carries the rate, the cap, the inclusion period and the call deadline |
| `loan` | A loan covered by an agreement | Loaded from the portfolio system. A defaulted loan always has its default date and outstanding amount |
| `guarantee_call` | A call on one loan | Carries the amounts, the people involved and the decision |
| `payment` | The payment of one call | `call_id` is unique: one payment per call (BR-10) |
| `call_status_history` | One status change of one call | The audit trail (BR-11) |
| `status_transition` | One allowed status change | Reference data, six rows |

## Choices I made, and why

**The requested amount is stored on the call, not recalculated each time.** It is the amount the intermediary signed off when submitting. If the rate of an agreement were ever amended, old calls must keep the amount they were submitted with. The price is a risk of inconsistency, which check CHK-06 covers.

**The approved amount is a separate column.** The approver may approve less than requested when the cap is nearly reached (BR-07), so the two amounts can differ.

**The allowed status changes are data, not code.** With the table `status_transition`, the check for a forbidden change is a simple join (CHK-12), and adding a status such as "returned for correction" is one new row plus its rules.

**The history is its own table.** The call keeps only its current status. The history answers "who did what and when", which auditors ask first. Check CHK-13 confirms that both stay in line.

**The database enforces structure, the application enforces the business rules.** Keys, mandatory columns and lists of allowed values are constraints. Rules that need several tables (cap, four-eyes, deadline) are application logic. That is exactly why they need tests, and why the validation queries exist.

**Dates only, no times.** Enough for this sample. A real system would store timestamps with a time zone in the history.

## What a real project would add

- An `evidence_document` table (file name, type, size, upload date) for the documents attached to a call
- Currency handling if calls can be made in another currency than the agreement
- A `recovery` table for the amounts collected after payment
