-- Guarantee Call Management: test data (fictional)
-- 2 intermediaries, 2 agreements, 10 loans, 9 calls.
-- Boundary values are placed on purpose:
--   loan 201 is signed on the first day of the inclusion period (valid)
--   call 1 claims exactly the amount outstanding at default (valid)
--   call 8 is submitted on the last day before the call deadline (valid)
-- Three defects are seeded on purpose (see tests/defect-reports.md):
--   D-001  call 8: requested amount calculated with 50 % instead of the agreement rate of 80 %
--   D-002  call 9: reviewed and approved by the same person
--   D-003  call 5: its approval takes agreement GA-2024-001 above its cap

INSERT INTO intermediary (intermediary_id, name, country_code) VALUES
    (1, 'Bank A (fictional)', 'LU'),
    (2, 'Bank B (fictional)', 'DE');

INSERT INTO app_user (user_id, full_name, role, intermediary_id) VALUES
    (1, 'Ana, Bank A',       'INTERMEDIARY_USER',  1),
    (2, 'Ben, Bank B',       'INTERMEDIARY_USER',  2),
    (3, 'Clara, operations', 'OPERATIONS_OFFICER', NULL),
    (4, 'David, operations', 'OPERATIONS_OFFICER', NULL),
    (5, 'Eva, approver',     'APPROVER',           NULL),
    (6, 'Farid, approver',   'APPROVER',           NULL);

INSERT INTO guarantee_agreement
    (agreement_id, intermediary_id, reference, currency, guarantee_rate, cap_amount,
     inclusion_start, inclusion_end, call_deadline) VALUES
    (1, 1, 'GA-2024-001', 'EUR', 0.50, 250000.00, '2024-01-01', '2025-12-31', '2027-12-31'),
    (2, 2, 'GA-2024-002', 'EUR', 0.80, 100000.00, '2024-07-01', '2025-06-30', '2026-11-30');

INSERT INTO loan
    (loan_id, agreement_id, borrower_ref, principal_amount, signature_date, status,
     default_date, outstanding_at_default) VALUES
    (101, 1, 'BRW-0101', 100000.00, '2024-03-15', 'DEFAULTED',  '2025-09-01',  80000.00),
    (102, 1, 'BRW-0102',  50000.00, '2024-06-10', 'DEFAULTED',  '2025-11-20',  42500.00),
    (103, 1, 'BRW-0103', 200000.00, '2025-02-01', 'PERFORMING', NULL,          NULL),
    (104, 1, 'BRW-0104',  60000.00, '2024-09-05', 'DEFAULTED',  '2026-01-15',  60000.00),
    (105, 1, 'BRW-0105', 300000.00, '2025-05-20', 'DEFAULTED',  '2026-03-10', 280000.00),
    (106, 1, 'BRW-0106', 150000.00, '2025-08-12', 'DEFAULTED',  '2026-06-01', 140000.00),
    (201, 2, 'BRW-0201',  40000.00, '2024-07-01', 'DEFAULTED',  '2025-10-05',  30000.00),
    (202, 2, 'BRW-0202',  75000.00, '2025-01-15', 'DEFAULTED',  '2026-02-01',  70000.00),
    (203, 2, 'BRW-0203',  20000.00, '2025-03-03', 'REPAID',     NULL,          NULL),
    (204, 2, 'BRW-0204',  90000.00, '2025-04-22', 'DEFAULTED',  '2026-05-12',  85000.00);

INSERT INTO guarantee_call
    (call_id, loan_id, status, claimed_loss, requested_amount, approved_amount,
     created_by, submitted_at, reviewed_by, decided_by, decided_at, rejection_reason) VALUES
    -- agreement GA-2024-001, rate 50 %, cap 250 000
    (1, 101, 'PAID',          80000.00,  40000.00,  40000.00, 1, '2025-10-01', 3, 5, '2025-10-10', NULL),
    (2, 102, 'APPROVED',      42500.00,  21250.00,  21250.00, 1, '2025-12-05', 4, 6, '2025-12-12', NULL),
    (3, 104, 'REJECTED',      55000.10,  27500.05,  NULL,     1, '2026-02-02', 3, 5, '2026-02-09', 'Evidence of default is missing'),
    (4, 105, 'APPROVED',     280000.00, 140000.00, 140000.00, 1, '2026-04-01', 3, 6, '2026-04-08', NULL),
    (5, 106, 'APPROVED',     140000.00,  70000.00,  70000.00, 1, '2026-06-20', 4, 5, '2026-06-27', NULL),  -- D-003
    (6, 104, 'DRAFT',         55000.10,  27500.05,  NULL,     1, NULL,         NULL, NULL, NULL,   NULL),
    -- agreement GA-2024-002, rate 80 %, cap 100 000
    (7, 201, 'PAID',          30000.00,  24000.00,  24000.00, 2, '2025-11-03', 3, 5, '2025-11-10', NULL),
    (8, 202, 'UNDER_REVIEW',  70000.00,  35000.00,  NULL,     2, '2026-11-30', 4, NULL, NULL,     NULL),  -- D-001
    (9, 204, 'APPROVED',      85000.00,  68000.00,  68000.00, 2, '2026-06-01', 6, 6, '2026-06-08', NULL);  -- D-002

INSERT INTO payment (payment_id, call_id, amount, value_date) VALUES
    (1, 1, 40000.00, '2025-10-20'),
    (2, 7, 24000.00, '2025-11-20');

INSERT INTO status_transition (from_status, to_status) VALUES
    ('NEW',          'DRAFT'),
    ('DRAFT',        'SUBMITTED'),
    ('SUBMITTED',    'UNDER_REVIEW'),
    ('UNDER_REVIEW', 'APPROVED'),
    ('UNDER_REVIEW', 'REJECTED'),
    ('APPROVED',     'PAID');

INSERT INTO call_status_history (history_id, call_id, from_status, to_status, changed_by, changed_at) VALUES
    ( 1, 1, 'NEW',          'DRAFT',        1, '2025-09-28'),
    ( 2, 1, 'DRAFT',        'SUBMITTED',    1, '2025-10-01'),
    ( 3, 1, 'SUBMITTED',    'UNDER_REVIEW', 3, '2025-10-03'),
    ( 4, 1, 'UNDER_REVIEW', 'APPROVED',     5, '2025-10-10'),
    ( 5, 1, 'APPROVED',     'PAID',         3, '2025-10-20'),
    ( 6, 7, 'NEW',          'DRAFT',        2, '2025-11-01'),
    ( 7, 7, 'DRAFT',        'SUBMITTED',    2, '2025-11-03'),
    ( 8, 7, 'SUBMITTED',    'UNDER_REVIEW', 3, '2025-11-05'),
    ( 9, 7, 'UNDER_REVIEW', 'APPROVED',     5, '2025-11-10'),
    (10, 7, 'APPROVED',     'PAID',         3, '2025-11-20'),
    (11, 2, 'NEW',          'DRAFT',        1, '2025-12-04'),
    (12, 2, 'DRAFT',        'SUBMITTED',    1, '2025-12-05'),
    (13, 2, 'SUBMITTED',    'UNDER_REVIEW', 4, '2025-12-08'),
    (14, 2, 'UNDER_REVIEW', 'APPROVED',     6, '2025-12-12'),
    (15, 3, 'NEW',          'DRAFT',        1, '2026-02-01'),
    (16, 3, 'DRAFT',        'SUBMITTED',    1, '2026-02-02'),
    (17, 3, 'SUBMITTED',    'UNDER_REVIEW', 3, '2026-02-04'),
    (18, 3, 'UNDER_REVIEW', 'REJECTED',     5, '2026-02-09'),
    (19, 4, 'NEW',          'DRAFT',        1, '2026-03-30'),
    (20, 4, 'DRAFT',        'SUBMITTED',    1, '2026-04-01'),
    (21, 4, 'SUBMITTED',    'UNDER_REVIEW', 3, '2026-04-03'),
    (22, 4, 'UNDER_REVIEW', 'APPROVED',     6, '2026-04-08'),
    (23, 9, 'NEW',          'DRAFT',        2, '2026-05-30'),
    (24, 9, 'DRAFT',        'SUBMITTED',    2, '2026-06-01'),
    (25, 9, 'SUBMITTED',    'UNDER_REVIEW', 6, '2026-06-03'),
    (26, 9, 'UNDER_REVIEW', 'APPROVED',     6, '2026-06-08'),
    (27, 5, 'NEW',          'DRAFT',        1, '2026-06-18'),
    (28, 5, 'DRAFT',        'SUBMITTED',    1, '2026-06-20'),
    (29, 5, 'SUBMITTED',    'UNDER_REVIEW', 4, '2026-06-22'),
    (30, 5, 'UNDER_REVIEW', 'APPROVED',     5, '2026-06-27'),
    (31, 6, 'NEW',          'DRAFT',        1, '2026-07-02'),
    (32, 8, 'NEW',          'DRAFT',        2, '2026-11-28'),
    (33, 8, 'DRAFT',        'SUBMITTED',    2, '2026-11-30'),
    (34, 8, 'SUBMITTED',    'UNDER_REVIEW', 4, '2026-12-02');
