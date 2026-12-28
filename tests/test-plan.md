# Test plan: Guarantee Call Management, release 1

Sample project on a fictional application. The plan describes how I would test this release. There is no application behind it, so nothing below has been executed except the SQL checks on the sample database.

## 1. What is tested

The eight user stories of release 1 ([../docs/02-user-stories.md](../docs/02-user-stories.md)) on the web application, plus the tracking pages on a phone (US-07).

Not tested in this release, because not built: recoveries, other currencies, partial payments, interfaces with the payment and accounting systems.

## 2. How it is tested

| Type | What I do | Where it is |
|---|---|---|
| Functional, manual | One or more test cases per acceptance criterion, with the expected result written before execution | [test-cases-xray.csv](test-cases-xray.csv), 23 test cases, 72 steps |
| Limit values | For every date and amount rule, the value on the limit and the values just before and after | TC-04, TC-05, TC-06, TC-09, TC-15, TC-16 |
| Roles and access | Each role tries the actions of the other roles, through the screen and through the address of the page | TC-02, TC-11, TC-14, TC-19, TC-20 |
| Data checks in SQL | After the cycle, fourteen queries look for rows that break a rule. The screen can show the right thing while the database stores the wrong one | [../sql/03_validation_queries.sql](../sql/03_validation_queries.sql), TC-23 |
| Web and mobile | Current versions of Chrome, Firefox, Edge and Safari on a desktop. Chrome on Android and Safari on iOS at 390 px for US-07 | TC-21 |
| Regression | Before each release, the 19 high priority test cases are run again | [traceability-matrix.md](traceability-matrix.md) |
| Performance and load | See section 6 | Planned |

## 3. Test data

The base set is [../sql/02_test_data.sql](../sql/02_test_data.sql): 2 intermediaries, 2 agreements with different rates and caps, 10 loans in the three loan statuses, 6 users over the three roles.

- A test case starts from the agreements and loans of the base set. Its precondition says which calls must already exist.
- The limit cases need loans and agreements with specific dates (TC-04, TC-09). They are created before the cycle and listed in the precondition.
- No real borrower or bank data. Borrowers are references such as BRW-0101.

## 4. When testing starts and when it is finished

Start (entry criteria)
- The story is accepted by the product owner with its acceptance criteria
- The build is deployed on the test environment and the smoke test passes: log in with each role, open a call
- The base data set is loaded

Finished (exit criteria)
- All high priority test cases executed, 100 % passed
- All test cases executed at least once
- No open defect of severity critical or major. Minor defects are accepted by the product owner one by one
- The fourteen SQL checks return no row
- The traceability matrix shows no story and no rule without a passed test

## 5. Defects

A defect is logged as soon as the actual result differs from the expected result. Three examples are in [defect-reports.md](defect-reports.md).

What every defect report contains: a title that says what is wrong and where, the environment and build, the precondition and the data, numbered steps, the expected result with the rule or criterion it comes from, the actual result, the evidence (screenshot, SQL result), severity and priority.

Lifecycle

```mermaid
stateDiagram-v2
    [*] --> New: tester logs the defect
    New --> Open: triage confirms it
    New --> Rejected: not a defect, or duplicate
    Open --> InProgress: developer starts
    InProgress --> Fixed: fix delivered on the test environment
    Fixed --> Retest: tester runs the failed test again
    Retest --> Closed: test passes
    Retest --> Reopened: test still fails
    Reopened --> InProgress
    Rejected --> [*]
    Closed --> [*]
```

Severity

| Severity | Meaning | Example on this application |
|---|---|---|
| Critical | Wrong money, lost data or a control that does not work, with no way around | A call is approved above the cap of the agreement |
| Major | A main function fails or gives a wrong result, a way around exists | The requested amount is calculated with the wrong rate, the officer can still see and correct it |
| Minor | A secondary function fails, or the display is wrong | The history is sorted newest first instead of oldest first |
| Trivial | Spelling, alignment | A label is cut on a phone in landscape |

Severity says how bad the defect is. Priority says how soon it must be fixed, and the product owner sets it.

After a fix, the failed test case is run again, then the high priority test cases of the same story, because a fix in one rule can break the rule next to it.

## 6. Performance and load

Planned only. There is no system to put under load in this sample, so this section fixes what I would measure and agree with the team before the first run.

| Scenario | Load | Target |
|---|---|---|
| Intermediary users submit calls at the end of a quarter | 50 users at the same time, 500 calls in one hour | 95 % of submissions answered in less than 2 seconds, no error |
| Operations officers work the review queue | 10 users, queue of 5 000 calls | The queue opens in less than 2 seconds |
| Two approvers decide at the same moment on two calls of an agreement that has capacity for one | 2 users, repeated 100 times | The cap is never exceeded (check CHK-07 returns no row) |
| Report on the use of the agreements | 200 agreements, 50 000 calls | The report opens in less than 5 seconds |

The third scenario is the one I would run first. It is less about speed than about correctness under load: a cap check that reads the total and then writes can let two approvals through together.

The targets above are proposals to confirm with the business. The tool (JMeter or k6, for example) is chosen with the developers.

## 7. Risks

| Risk | What I do about it |
|---|---|
| The rules on amounts are understood differently by the business and the developers | Every amount rule has an example with figures in its acceptance criteria |
| The test environment has no way to change the date | Deadline tests use agreements whose deadline is today or yesterday (TC-09) |
| The cap check fails only when two people approve at the same time | Covered by the load scenario above and by CHK-07 |
| Late change of a rule during the sprint | The traceability matrix shows at once which test cases and checks to update |

## 8. Where testing sits in a sprint

1. Backlog refinement: I read each story as a tester and ask the question that the acceptance criteria do not answer yet.
2. Sprint planning: test design and test data are part of the estimate of each story.
3. During the sprint: test cases are written while the story is developed, and executed as soon as it reaches the test environment.
4. End of the sprint: regression on the high priority test cases, SQL checks, summary of open defects for the review.
