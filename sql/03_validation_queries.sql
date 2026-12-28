-- Guarantee Call Management: validation queries (sample project, fictional)
-- Each check returns the rows that break a business rule. A clean database returns 0 rows.
-- A tester runs them after a test cycle to confirm what the screens showed.
-- Line format read by run_checks.py:   -- CHECK: id | rule | title    or    -- REPORT: id | story | title
-- Amounts are compared with a tolerance of half a cent.

-- CHECK: CHK-01 | BR-01 | Call created by a user of another intermediary
SELECT c.call_id, c.loan_id, u.full_name AS created_by, u.intermediary_id AS user_bank,
       a.intermediary_id AS agreement_bank
FROM guarantee_call c
JOIN loan l                ON l.loan_id = c.loan_id
JOIN guarantee_agreement a ON a.agreement_id = l.agreement_id
JOIN app_user u            ON u.user_id = c.created_by
WHERE u.role <> 'INTERMEDIARY_USER'
   OR u.intermediary_id <> a.intermediary_id;

-- CHECK: CHK-02 | BR-02 | Call on a loan that is not in default
SELECT c.call_id, c.loan_id, l.status AS loan_status
FROM guarantee_call c
JOIN loan l ON l.loan_id = c.loan_id
WHERE l.status <> 'DEFAULTED';

-- CHECK: CHK-03 | BR-03 | Call on a loan signed outside the inclusion period
SELECT c.call_id, c.loan_id, l.signature_date, a.inclusion_start, a.inclusion_end
FROM guarantee_call c
JOIN loan l                ON l.loan_id = c.loan_id
JOIN guarantee_agreement a ON a.agreement_id = l.agreement_id
WHERE l.signature_date < a.inclusion_start
   OR l.signature_date > a.inclusion_end;

-- CHECK: CHK-04 | BR-04 | Call submitted after the call deadline of the agreement
SELECT c.call_id, c.submitted_at, a.reference, a.call_deadline
FROM guarantee_call c
JOIN loan l                ON l.loan_id = c.loan_id
JOIN guarantee_agreement a ON a.agreement_id = l.agreement_id
WHERE c.submitted_at > a.call_deadline;

-- CHECK: CHK-05 | BR-05 | Claimed loss above the amount outstanding at default
SELECT c.call_id, c.loan_id, c.claimed_loss, l.outstanding_at_default
FROM guarantee_call c
JOIN loan l ON l.loan_id = c.loan_id
WHERE c.claimed_loss > l.outstanding_at_default + 0.005;

-- CHECK: CHK-06 | BR-06 | Requested amount different from claimed loss x guarantee rate
SELECT c.call_id, a.reference, a.guarantee_rate, c.claimed_loss, c.requested_amount,
       ROUND(c.claimed_loss * a.guarantee_rate, 2) AS expected_amount
FROM guarantee_call c
JOIN loan l                ON l.loan_id = c.loan_id
JOIN guarantee_agreement a ON a.agreement_id = l.agreement_id
WHERE ABS(c.requested_amount - c.claimed_loss * a.guarantee_rate) > 0.005;

-- CHECK: CHK-07 | BR-07 | Agreement whose approved calls exceed its cap
SELECT a.reference, a.cap_amount,
       SUM(c.approved_amount)                AS approved_total,
       SUM(c.approved_amount) - a.cap_amount AS excess
FROM guarantee_agreement a
JOIN loan l           ON l.agreement_id = a.agreement_id
JOIN guarantee_call c ON c.loan_id = l.loan_id
WHERE c.status IN ('APPROVED', 'PAID')
GROUP BY a.agreement_id, a.reference, a.cap_amount
HAVING SUM(c.approved_amount) > a.cap_amount + 0.005;

-- CHECK: CHK-08 | BR-07 | Approved amount above the requested amount
SELECT c.call_id, c.requested_amount, c.approved_amount
FROM guarantee_call c
WHERE c.approved_amount > c.requested_amount + 0.005;

-- CHECK: CHK-09 | BR-08 | Loan with more than one active call
SELECT c.loan_id, COUNT(*) AS active_calls
FROM guarantee_call c
WHERE c.status <> 'REJECTED'
GROUP BY c.loan_id
HAVING COUNT(*) > 1;

-- CHECK: CHK-10 | BR-09 | Four-eyes rule broken or decision taken by a user without the approver role
SELECT c.call_id, c.status, r.full_name AS reviewed_by, d.full_name AS decided_by, d.role AS decider_role
FROM guarantee_call c
JOIN app_user d      ON d.user_id = c.decided_by
LEFT JOIN app_user r ON r.user_id = c.reviewed_by
WHERE c.decided_by = c.reviewed_by
   OR c.decided_by = c.created_by
   OR d.role <> 'APPROVER';

-- CHECK: CHK-11 | BR-10 | Payment and call do not match
SELECT c.call_id, c.status, c.approved_amount, p.payment_id, p.amount AS paid_amount
FROM guarantee_call c
LEFT JOIN payment p ON p.call_id = c.call_id
WHERE (c.status = 'PAID'  AND p.payment_id IS NULL)
   OR (c.status <> 'PAID' AND p.payment_id IS NOT NULL)
   OR (p.payment_id IS NOT NULL AND ABS(p.amount - c.approved_amount) > 0.005);

-- CHECK: CHK-12 | BR-11 | Status change that is not allowed
SELECT h.history_id, h.call_id, h.from_status, h.to_status, h.changed_at
FROM call_status_history h
LEFT JOIN status_transition t
       ON t.from_status = h.from_status
      AND t.to_status   = h.to_status
WHERE t.from_status IS NULL;

-- CHECK: CHK-13 | BR-11 | Current status of a call different from the last line of its history
SELECT c.call_id, c.status AS current_status, h.to_status AS last_history_status
FROM guarantee_call c
JOIN call_status_history h ON h.call_id = c.call_id
WHERE h.history_id = (SELECT MAX(h2.history_id)
                      FROM call_status_history h2
                      WHERE h2.call_id = c.call_id)
  AND h.to_status <> c.status;

-- CHECK: CHK-14 | BR-12 | Decision data incomplete (rejection without a reason, decision without a decider or a date)
SELECT c.call_id, c.status, c.decided_by, c.decided_at, c.approved_amount, c.rejection_reason
FROM guarantee_call c
WHERE (c.status = 'REJECTED' AND (c.rejection_reason IS NULL OR TRIM(c.rejection_reason) = ''))
   OR (c.status IN ('APPROVED', 'REJECTED', 'PAID') AND (c.decided_by IS NULL OR c.decided_at IS NULL))
   OR (c.status IN ('APPROVED', 'PAID') AND c.approved_amount IS NULL);

-- REPORT: RPT-01 | US-08 | Use of each agreement: cap, approved, paid, remaining
SELECT a.reference,
       i.name                                                                  AS intermediary,
       a.cap_amount,
       COALESCE(SUM(CASE WHEN c.status IN ('APPROVED', 'PAID') THEN c.approved_amount END), 0) AS approved_total,
       COALESCE(SUM(CASE WHEN c.status = 'PAID' THEN c.approved_amount END), 0)                AS paid_total,
       a.cap_amount
         - COALESCE(SUM(CASE WHEN c.status IN ('APPROVED', 'PAID') THEN c.approved_amount END), 0) AS remaining,
       ROUND(100.0
         * COALESCE(SUM(CASE WHEN c.status IN ('APPROVED', 'PAID') THEN c.approved_amount END), 0)
         / a.cap_amount, 1)                                                    AS used_pct
FROM guarantee_agreement a
JOIN intermediary i        ON i.intermediary_id = a.intermediary_id
LEFT JOIN loan l           ON l.agreement_id = a.agreement_id
LEFT JOIN guarantee_call c ON c.loan_id = l.loan_id
GROUP BY a.agreement_id, a.reference, i.name, a.cap_amount
ORDER BY a.reference;
