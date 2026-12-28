# 2. User stories and acceptance criteria

Eight stories for a first release. Priority uses MoSCoW (Must, Should, Could). Each acceptance criterion is written as Given / When / Then so that it can become a test without rewriting. The business rules (BR) are in [01-business-context.md](01-business-context.md).

| ID | Story | Priority | Rules |
|---|---|---|---|
| US-01 | Create a guarantee call for a defaulted loan | Must | BR-01, BR-02, BR-03 |
| US-02 | See the requested amount calculated for me | Must | BR-05, BR-06 |
| US-03 | Submit the call with its evidence | Must | BR-04, BR-08 |
| US-04 | Review submitted calls | Must | BR-11 |
| US-05 | Approve or reject a reviewed call | Must | BR-07, BR-09, BR-12 |
| US-06 | Record the payment of an approved call | Must | BR-10 |
| US-07 | Follow my calls and their history, also on a phone | Should | BR-01, BR-11 |
| US-08 | Report on the use of each agreement | Could | BR-07 |

---

## US-01 Create a guarantee call for a defaulted loan

**As an** intermediary user, **I want** to create a call for one of my defaulted loans, **so that** my bank can claim the guaranteed share of its loss.

Acceptance criteria

1. **Given** I am logged in as a user of Bank A, **when** I search for a loan covered by an agreement of Bank A, **then** I see its agreement, status, default date and amount outstanding at default.
2. **Given** a loan covered by an agreement of another bank, **when** I search for it or open its address directly, **then** I get no result and no call is created.
3. **Given** a loan that is performing or repaid, **when** I open it, **then** I cannot create a call and I read "Only loans in default can be called".
4. **Given** a defaulted loan signed outside the inclusion period of its agreement, **when** I try to create a call, **then** it is refused with the inclusion period shown in the message.
5. **Given** a defaulted loan signed on the first or the last day of the inclusion period, **when** I create a call, **then** it is accepted.
6. **Given** a valid loan, **when** I save the call, **then** its status is Draft and the history shows its creation with my name and the date.

## US-02 See the requested amount calculated for me

**As an** intermediary user, **I want** the application to calculate the requested amount from the claimed loss, **so that** I do not make a calculation error and the guarantor does not have to correct it.

Acceptance criteria

1. **Given** an agreement with a guarantee rate of 50 %, **when** I enter a claimed loss of 80 000.00, **then** the requested amount shows 40 000.00.
2. **Given** an agreement with a guarantee rate of 80 %, **when** I enter a claimed loss of 70 000.00, **then** the requested amount shows 56 000.00.
3. **Given** a claimed loss of 33 333.33 at 50 %, **when** the amount is calculated, **then** it shows 16 666.67 (rounded to the cent, half up).
4. **Given** the call form, **when** I try to type in the requested amount, **then** the field cannot be edited.
5. **Given** an amount outstanding at default of 80 000.00, **when** I enter a claimed loss of 80 000.00, **then** it is accepted; **when** I enter 80 000.01, **then** it is refused with the maximum shown.
6. **Given** the call form, **when** I enter zero, a negative amount or text as claimed loss, **then** it is refused and nothing is saved.

## US-03 Submit the call with its evidence

**As an** intermediary user, **I want** to attach the evidence of default and submit my call, **so that** the guarantor can start its review.

Acceptance criteria

1. **Given** a draft call with at least one evidence document attached, **when** I submit it, **then** its status is Submitted, the submission date is today and I can no longer edit it.
2. **Given** a draft call with no document, **when** I submit it, **then** it is refused and I read which document is missing.
3. **Given** an agreement whose call deadline is today, **when** I submit a call, **then** it is accepted.
4. **Given** an agreement whose call deadline was yesterday, **when** I submit a call, **then** it is refused and the deadline is shown.
5. **Given** a loan that already has a call in any status except Rejected, **when** I try to create a second call for it, **then** it is refused with a link to the existing call.
6. **Given** a loan whose only call was rejected, **when** I create a new call, **then** it is accepted.

## US-04 Review submitted calls

**As an** operations officer, **I want** a queue of submitted calls with everything I need on one screen, **so that** I can review them in order without opening the spreadsheet.

Acceptance criteria

1. **Given** several submitted calls, **when** I open the review queue, **then** I see them oldest first, with intermediary, agreement, requested amount and submission date.
2. **Given** a submitted call, **when** I start its review, **then** its status is Under review and I am stored as its reviewer.
3. **Given** a call under review, **when** I open it, **then** I see the loan, the agreement (rate, cap, capacity that remains, call deadline), the amounts and the attached documents.
4. **Given** I am an intermediary user, **when** I open the address of the review queue, **then** access is denied.
5. **Given** a call in any status, **when** anyone tries a status change that is not in the lifecycle (approve a draft, reopen a rejected call, edit a paid call), **then** it is refused and nothing is written to the history.

## US-05 Approve or reject a reviewed call

**As an** approver, **I want** to approve or reject a call that a colleague reviewed, **so that** no call is paid on the judgement of one person.

Acceptance criteria

1. **Given** a call under review that I did not review, **when** I approve it, **then** its status is Approved, the approved amount is the requested amount unless I lowered it, and my name and the date are stored.
2. **Given** a call that I reviewed myself, **when** I open it, **then** I cannot approve or reject it and I read that a different person must decide.
3. **Given** an agreement with 48 750.00 of capacity left and a call requesting 70 000.00, **when** I approve the full amount, **then** it is refused and the remaining capacity is shown.
4. **Given** the same call, **when** I approve 48 750.00, **then** it is accepted; **when** I approve 48 750.01, **then** it is refused.
5. **Given** a call under review, **when** I reject it without a reason or with a reason shorter than 10 characters, **then** it is refused.
6. **Given** a call under review, **when** I reject it with a valid reason, **then** its status is Rejected and the intermediary can read the reason.
7. **Given** I am an operations officer without the approver role, **when** I open a call under review, **then** I have no approve or reject action.

## US-06 Record the payment of an approved call

**As an** operations officer, **I want** to record the payment of an approved call, **so that** the intermediary and my manager can see that it was paid and when.

Acceptance criteria

1. **Given** an approved call, **when** I record its payment with a value date, **then** the payment amount is the approved amount, I cannot change it, and the call becomes Paid.
2. **Given** a call that is draft, submitted, under review or rejected, **when** I open it, **then** there is no action to record a payment.
3. **Given** a paid call, **when** I open it, **then** I cannot record a second payment or change the first.

## US-07 Follow my calls and their history, also on a phone

**As an** intermediary user, **I want** to see the status and the history of my calls, including from my phone, **so that** I do not have to email the guarantor to know where a call stands.

Acceptance criteria

1. **Given** I am a user of Bank A, **when** I open "My calls", **then** I see only the calls of Bank A with status, requested amount, approved amount and last change.
2. **Given** one of my calls, **when** I open its history, **then** I see every status change with its date and author, oldest first.
3. **Given** a rejected call, **when** I open it, **then** I read the reason for the rejection.
4. **Given** a phone screen 390 pixels wide, **when** I open "My calls" and a call, **then** I can read the status and the amounts without scrolling sideways.

## US-08 Report on the use of each agreement

**As an** operations manager, **I want** a report of the cap, the approved total, the paid total and the capacity left for each agreement, **so that** I can see which agreements are close to their cap.

Acceptance criteria

1. **Given** approved and paid calls under an agreement, **when** I open the report, **then** the approved total, the paid total, the capacity left and the percentage used match the calls of that agreement.
2. **Given** an agreement with no call, **when** I open the report, **then** it is listed with zero approved and its full cap left.
3. **Given** the report, **when** I export it, **then** I get a CSV file with the same lines and figures.
