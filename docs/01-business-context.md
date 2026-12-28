# 1. Business context and rules

Fictional case, simplified on purpose. The rules below were written for this sample and are not those of any real institution.

## The need

A development bank (the **guarantor**) signs guarantee agreements with partner banks (the **intermediaries**). Under an agreement, the guarantor covers a share of the losses on the loans the intermediary grants to small businesses.

When a covered loan defaults, the intermediary sends a **guarantee call**: a request to be paid the guaranteed share of its loss.

Today (in this fictional case) calls arrive by email with a spreadsheet. The operations team retypes the figures, checks them by hand and tracks approvals in a shared file. The business asks for a web application where intermediaries submit their calls and the operations team reviews, approves and pays them, with a history of every step. Intermediaries also want to follow their calls from a phone.

## Who uses it

| Actor | What they do |
|---|---|
| Intermediary user | Works for a partner bank. Creates and submits calls, follows their status. Sees only the loans and calls of their own bank. |
| Operations officer | Works for the guarantor. Reviews submitted calls and records payments. |
| Approver | Works for the guarantor. Approves or rejects a reviewed call. May also review, but never decides on a call they reviewed. |
| Operations manager | Reads the report on the use of each agreement. |

## Glossary

| Term | Meaning in this project |
|---|---|
| Guarantee agreement | Contract between the guarantor and one intermediary. It fixes the guarantee rate, the cap, the inclusion period and the call deadline. |
| Guarantee rate | Share of a loss covered by the guarantor, for example 50 %. |
| Cap | Maximum total the guarantor can approve under one agreement. |
| Inclusion period | Dates between which a loan must be signed to be covered. |
| Call deadline | Last day on which a call can be submitted under the agreement. |
| Default | The borrower has stopped repaying. The loan carries a default date and the amount outstanding that day. |
| Claimed loss | The loss the intermediary declares on a defaulted loan. |
| Requested amount | Claimed loss multiplied by the guarantee rate. |
| Four-eyes rule | Two different people must look at a call: one reviews, another decides. |

## The process

1. The intermediary user creates a call for a defaulted loan and enters the claimed loss. The application calculates the requested amount.
2. The user attaches the evidence of default and submits the call.
3. An operations officer opens the call from the review queue and checks it.
4. An approver, who is not the reviewer, approves or rejects it. A rejection needs a reason.
5. For an approved call, an operations officer records the payment. The call is then paid.

The statuses and the allowed changes are in [03-status-lifecycle.md](03-status-lifecycle.md).

## Business rules

| ID | Rule |
|---|---|
| BR-01 | A user can create a call only for a loan covered by an agreement of their own intermediary. |
| BR-02 | A call can be created only for a loan in default. |
| BR-03 | The loan must have been signed within the inclusion period of its agreement, first and last day included. |
| BR-04 | A call can be submitted up to the call deadline of the agreement, that day included. |
| BR-05 | The claimed loss is greater than zero and cannot exceed the amount outstanding at default. |
| BR-06 | Requested amount = claimed loss x guarantee rate of the agreement, rounded to the cent (half up). The user cannot edit it. |
| BR-07 | The approved amount cannot exceed the requested amount, and the total approved under an agreement cannot exceed its cap. The approver may approve a lower amount, up to the capacity that remains. |
| BR-08 | A loan can have only one active call. A call is active in every status except rejected. |
| BR-09 | The person who approves or rejects a call is an approver and is neither the person who reviewed it nor the person who created it. |
| BR-10 | A payment can be recorded only for an approved call, for exactly the approved amount. Recording it moves the call to paid. One payment per call. |
| BR-11 | Only the status changes listed in the lifecycle are possible, and every change is written to the history with its author and date. |
| BR-12 | A rejection needs a reason of at least 10 characters. Every decision stores who decided and when. |

## Out of scope for this first version

- Recoveries after payment (money collected from the borrower later and shared with the guarantor)
- Calls in a currency other than the currency of the agreement
- Partial payments and payment in several instalments
- Interfaces with the payment system and the accounting system (the payment is recorded by hand)
- Creation and maintenance of agreements and loans (they are loaded from the existing portfolio system)

## Assumptions

- Loans and agreements already exist in a portfolio system and are loaded every night.
- One currency per agreement.
- An intermediary user belongs to one intermediary only.

## Questions I would bring to the first workshop

1. Can the officer send a call back to the intermediary for correction, or is rejection the only way? A "returned" status would avoid rejecting calls for a missing document.
2. Is the claimed loss only the outstanding principal, or does it include unpaid interest? This changes BR-05.
3. When the cap is nearly reached and two calls wait for approval, which one is served first?
4. Is there a time limit between the default date and the call, in addition to the call deadline of the agreement?
5. Who can see the borrower's identity? The sample stores only a borrower reference.
6. Which documents count as evidence of default, and in which formats and sizes?
