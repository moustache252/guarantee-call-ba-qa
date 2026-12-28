# Guarantee Call Management: business analysis and test pack

A sample project. I took one lending process, the guarantee call, and carried it from the business need to user stories, a data model, a test plan, manual test cases and SQL checks, the way a Business Analyst and Manual Tester would on a banking application.

> **Everything here is fictional**: the application, the institution, the rules and the data. The rules are simplified on purpose and are not those of any real bank. There is no application behind this pack. The test cases are designed from the requirements and have not been executed against a system. The SQL part does run, see below.

## The process in one paragraph

A development bank (the guarantor) covers a share of the losses on loans granted by partner banks (the intermediaries). When a covered loan defaults, the intermediary submits a **guarantee call**: a request to be paid the guaranteed share of its loss. An operations officer reviews the call, a second person approves or rejects it, and an approved call is paid.

## What is in the repository

| Step | File | Content |
|---|---|---|
| 1. Understand the need | [docs/01-business-context.md](docs/01-business-context.md) | Actors, glossary, process, 12 business rules, scope, 6 questions for the first workshop |
| 2. Write the requirements | [docs/02-user-stories.md](docs/02-user-stories.md) | 8 user stories with priorities and acceptance criteria (Given / When / Then) |
| | [docs/03-status-lifecycle.md](docs/03-status-lifecycle.md) | Statuses of a call, allowed changes, who can do what |
| 3. Model the data | [docs/04-data-model.md](docs/04-data-model.md) | Entity relationship diagram, 8 tables, the choices I made and why |
| | [sql/01_schema.sql](sql/01_schema.sql) | The tables |
| | [sql/02_test_data.sql](sql/02_test_data.sql) | Test data with limit values and three seeded defects |
| 4. Plan the tests | [tests/test-plan.md](tests/test-plan.md) | Scope, test types, entry and exit criteria, defect lifecycle, load scenarios, risks |
| 5. Write the tests | [tests/test-cases-xray.csv](tests/test-cases-xray.csv) | 23 manual test cases, 72 steps, one row per step |
| | [tests/traceability-matrix.md](tests/traceability-matrix.md) | Every story and every rule linked to its test cases and SQL checks |
| 6. Check the data | [sql/03_validation_queries.sql](sql/03_validation_queries.sql) | 14 queries that look for rows breaking a rule, and 1 report |
| 7. Report defects | [tests/defect-reports.md](tests/defect-reports.md) | 3 defect reports with steps, expected, actual and evidence |

## Run the SQL checks

Python 3 is enough, nothing to install.

```
python run_checks.py
```

The script builds the database in memory (SQLite), loads the test data and runs the 14 checks. A check passes when it returns no row. Eleven pass and three fail, on the three defects I seeded in the data:

```
FAIL  CHK-06  BR-06  Requested amount different from claimed loss x guarantee rate: 1 row(s)  (seeded defect D-001)
    call_id | reference | guarantee_rate | claimed_loss | requested_amount | expected_amount
    8 | GA-2024-002 | 0.8 | 70000 | 35000 | 56000.0
FAIL  CHK-07  BR-07  Agreement whose approved calls exceed its cap: 1 row(s)  (seeded defect D-003)
    reference | cap_amount | approved_total | excess
    GA-2024-001 | 250000 | 271250 | 21250
FAIL  CHK-10  BR-09  Four-eyes rule broken or decision taken by a user without the approver role: 1 row(s)  (seeded defect D-002)
    call_id | status | reviewed_by | decided_by | decider_role
    9 | APPROVED | Farid, approver | Farid, approver | APPROVER

14 checks, 11 passed, 3 failed.
The failed checks are the three seeded defects, as expected.
```

Each of the three is written up in [tests/defect-reports.md](tests/defect-reports.md).

## The test cases and Xray

[tests/test-cases-xray.csv](tests/test-cases-xray.csv) follows the layout that the Test Case Importer of Xray (the test management app for Jira) reads for manual tests: one row per step, the steps of a test share the same test case identifier, and the columns Action, Data and Expected Result hold the step. The summary, priority, labels and precondition are on the first row of each test.

I have not imported the file into a live Jira project. That is the first thing I would do on a real one, then link each test to its story.

## How I worked

- **Rules before screens.** Each business rule has a number and one sentence. Stories, test cases and SQL checks all point back to these numbers, so a change of rule shows at once what to update.
- **An example with figures for every amount rule.** "Rounded to the cent" is an opinion until 33 333.33 at 50 % gives 16 666.67.
- **Test the limits.** For each date and amount: the value on the limit, just before and just after.
- **Check the database, not only the screen.** A screen can show 56 000.00 while the table stores 35 000.00.
- **Write down what I do not know.** The six open questions in the business context are part of the work, not a gap in it.

## What a real project would add

- A workshop with the business to settle the open questions and confirm the rules
- The import of the test cases into Jira and Xray, linked to the stories, then test executions
- The execution of the load scenarios of the test plan
- Stories for what is out of scope here: recoveries, other currencies, interfaces with payment and accounting

## Author

Mustapha Mohamed Yusuf, Business Analyst.
