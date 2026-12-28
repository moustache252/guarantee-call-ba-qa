# Traceability matrix

Every story and every business rule is covered by at least one test case. The SQL checks are a second line of control on the data.

## Story to test cases

| Story | Title | Test cases |
|---|---|---|
| US-01 | Create a guarantee call for a defaulted loan | TC-01, TC-02, TC-03, TC-04 |
| US-02 | See the requested amount calculated for me | TC-05, TC-06 |
| US-03 | Submit the call with its evidence | TC-07, TC-08, TC-09, TC-10 |
| US-04 | Review submitted calls | TC-11, TC-12, TC-19, TC-23 |
| US-05 | Approve or reject a reviewed call | TC-13, TC-14, TC-15, TC-16 |
| US-06 | Record the payment of an approved call | TC-17, TC-18 |
| US-07 | Follow my calls and their history, also on a phone | TC-20, TC-21 |
| US-08 | Report on the use of each agreement | TC-22 |

## Business rule to test cases and SQL checks

| Rule | Subject | Test cases | SQL checks |
|---|---|---|---|
| BR-01 | Own intermediary only | TC-01, TC-02, TC-20, TC-23 | CHK-01 |
| BR-02 | Loan in default | TC-01, TC-03, TC-23 | CHK-02 |
| BR-03 | Inclusion period | TC-04, TC-23 | CHK-03 |
| BR-04 | Call deadline | TC-07, TC-09, TC-23 | CHK-04 |
| BR-05 | Claimed loss within the outstanding amount | TC-05, TC-23 | CHK-05 |
| BR-06 | Requested amount = loss x rate | TC-06, TC-23 | CHK-06 |
| BR-07 | Cap of the agreement, approved not above requested | TC-13, TC-15, TC-22, TC-23 | CHK-07, CHK-08 |
| BR-08 | One active call per loan | TC-10, TC-23 | CHK-09 |
| BR-09 | Four-eyes rule | TC-13, TC-14, TC-23 | CHK-10 |
| BR-10 | Payment equals approved amount | TC-17, TC-18, TC-23 | CHK-11 |
| BR-11 | Allowed status changes and history | TC-11, TC-19, TC-23 | CHK-12, CHK-13 |
| BR-12 | Rejection reason and decision data | TC-16, TC-23 | CHK-14 |

## Test cases by priority

| Priority | Count | Test cases |
|---|---|---|
| High | 19 | TC-01, TC-02, TC-03, TC-04, TC-05, TC-06, TC-07, TC-09, TC-10, TC-11, TC-13, TC-14, TC-15, TC-16, TC-17, TC-18, TC-19, TC-20, TC-23 |
| Medium | 4 | TC-08, TC-12, TC-21, TC-22 |

Total: 23 test cases, 72 steps.
