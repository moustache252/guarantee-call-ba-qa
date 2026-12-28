# 3. Status lifecycle of a guarantee call

```mermaid
stateDiagram-v2
    [*] --> DRAFT: intermediary user creates the call
    DRAFT --> SUBMITTED: intermediary user submits
    SUBMITTED --> UNDER_REVIEW: operations officer starts the review
    UNDER_REVIEW --> APPROVED: approver approves
    UNDER_REVIEW --> REJECTED: approver rejects with a reason
    APPROVED --> PAID: operations officer records the payment
    REJECTED --> [*]
    PAID --> [*]
```

## Allowed changes (BR-11)

| From | To | Who | Conditions |
|---|---|---|---|
| (new) | Draft | Intermediary user | BR-01, BR-02, BR-03, BR-05, BR-08 |
| Draft | Submitted | Intermediary user who belongs to the same bank | Evidence attached, BR-04 |
| Submitted | Under review | Operations officer or approver | Becomes the reviewer |
| Under review | Approved | Approver, not the reviewer | BR-07, BR-09 |
| Under review | Rejected | Approver, not the reviewer | BR-09, BR-12 |
| Approved | Paid | Operations officer | BR-10 |

Every other change is refused. Rejected and Paid are final. After a rejection the intermediary can create a new call for the same loan (BR-08).

## What each role can do, by status

| Status | Intermediary user | Operations officer | Approver |
|---|---|---|---|
| Draft | Edit, attach, submit | Nothing (not visible) | Nothing (not visible) |
| Submitted | Read | Start review | Start review |
| Under review | Read | Read | Approve or reject, unless reviewer |
| Approved | Read | Record payment | Read |
| Rejected | Read, with the reason | Read | Read |
| Paid | Read, with the payment | Read | Read |

Each change writes one line to the history: call, previous status, new status, author and date. In the data model this is the table `call_status_history`, and the list of allowed changes is the table `status_transition` (see [04-data-model.md](04-data-model.md)).
