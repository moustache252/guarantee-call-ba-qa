# Defect reports

Three defects are seeded on purpose in the sample data ([../sql/02_test_data.sql](../sql/02_test_data.sql)) to show how I write a defect report. The SQL checks find all three (run `python run_checks.py` at the root). The steps describe how each one would be reproduced in the application, which does not exist in this sample.

| ID | Title | Severity | Found by | Status |
|---|---|---|---|---|
| D-001 | Requested amount calculated with 50 % instead of the rate of the agreement | Major | TC-06, CHK-06 | New |
| D-002 | An approver can approve a call they reviewed themselves | Critical | TC-14, CHK-10 | New |
| D-003 | Approval accepted above the cap of the agreement | Critical | TC-15, CHK-07 | New |

---

## D-001 Requested amount calculated with 50 % instead of the rate of the agreement

| | |
|---|---|
| Severity | Major |
| Priority | To be set by the product owner. My proposal: high, the amount is the core of the call |
| Story and rule | US-02, BR-06 |
| Test case | TC-06, step 2 |
| Environment | Test, sample database |

**Precondition.** Agreement GA-2024-002 of Bank B has a guarantee rate of 80 %. Loan 202 is in default with 70 000.00 outstanding.

**Steps**
1. Log in as an intermediary user of Bank B.
2. Create a call for loan 202.
3. Enter a claimed loss of 70 000.00 and save.

**Expected.** Requested amount 56 000.00 (70 000.00 x 80 %), as BR-06 and criterion 2 of US-02 state.

**Actual.** Requested amount 35 000.00, which is 70 000.00 x 50 %.

**Evidence.** Check CHK-06:

```
call_id | reference   | guarantee_rate | claimed_loss | requested_amount | expected_amount
8       | GA-2024-002 | 0.8            | 70000        | 35000            | 56000.0
```

**What I noticed.** The calls under GA-2024-001, whose rate is 50 %, are correct. The calculation may use a fixed 50 % or the rate of another agreement. To confirm with a third agreement at another rate. The intermediary would be paid 21 000.00 less than it is owed if nobody saw it at review.

**Retest.** TC-06 in full, then TC-01 and TC-13.

---

## D-002 An approver can approve a call they reviewed themselves

| | |
|---|---|
| Severity | Critical |
| Priority | To be set by the product owner. My proposal: highest, a control does not work |
| Story and rule | US-05, BR-09 |
| Test case | TC-14, step 1 |
| Environment | Test, sample database |

**Precondition.** A submitted call exists for loan 204. Farid has the approver role.

**Steps**
1. Log in as Farid and start the review of the call from the review queue.
2. Open the same call again.
3. Click "Approve".

**Expected.** No approve or reject action for Farid on this call, and the message that a different person must decide (BR-09, criterion 2 of US-05).

**Actual.** The call is approved. The reviewer and the decider are the same person.

**Evidence.** Check CHK-10:

```
call_id | status   | reviewed_by     | decided_by      | decider_role
9       | APPROVED | Farid, approver | Farid, approver | APPROVER
```

**What I noticed.** The calls reviewed by an operations officer and decided by an approver are correct. The defect appears when the reviewer has the approver role. The four-eyes check may compare roles and not people.

**Retest.** TC-14 in full, then TC-13 and TC-16.

---

## D-003 Approval accepted above the cap of the agreement

| | |
|---|---|
| Severity | Critical |
| Priority | To be set by the product owner. My proposal: highest, the guarantor commits more than the agreement allows |
| Story and rule | US-05, BR-07 |
| Test case | TC-15, step 1 |
| Environment | Test, sample database |

**Precondition.** Agreement GA-2024-001 has a cap of 250 000.00. Calls 1, 2 and 4 are approved for a total of 201 250.00, so 48 750.00 of capacity is left. Call 5 on loan 106 is under review and requests 70 000.00.

**Steps**
1. Log in as an approver who did not review call 5.
2. Open call 5 and approve the full requested amount, 70 000.00.

**Expected.** Refused, with the capacity left (48 750.00) in the message (BR-07, criterion 3 of US-05).

**Actual.** The call is approved for 70 000.00. The total approved under the agreement is 271 250.00, which is 21 250.00 above the cap.

**Evidence.** Check CHK-07, and the report RPT-01 that shows a negative capacity:

```
reference   | cap_amount | approved_total | excess
GA-2024-001 | 250000     | 271250         | 21250

reference   | intermediary       | cap_amount | approved_total | paid_total | remaining | used_pct
GA-2024-001 | Bank A (fictional) | 250000     | 271250         | 40000      | -21250    | 108.5
```

**What I noticed.** Each call taken alone is below the cap. The check may compare the call with the cap and not the total of the agreement with the cap.

**Retest.** TC-15 in full, TC-13, then the load scenario with two approvals at the same moment (test plan, section 6).
