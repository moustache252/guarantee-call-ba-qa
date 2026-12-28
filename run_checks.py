"""Build the sample database in memory and run every validation query.

Usage:  python run_checks.py
Needs Python 3 only (sqlite3 is in the standard library).

A check passes when its query returns no row. Three checks are expected to fail,
because three defects are seeded in sql/02_test_data.sql (see tests/defect-reports.md).
"""
import re
import sqlite3
import sys
from pathlib import Path

SQL = Path(__file__).parent / "sql"
EXPECTED_TO_FAIL = {"CHK-06": "D-001", "CHK-07": "D-003", "CHK-10": "D-002"}
MARKER = re.compile(r"^-- (CHECK|REPORT): (\S+) \| (\S+) \| (.+)$")


def load_blocks(text):
    """Split the query file into (kind, id, rule, title, sql) blocks."""
    blocks, current = [], None
    for line in text.splitlines():
        m = MARKER.match(line)
        if m:
            current = [m.group(1), m.group(2), m.group(3), m.group(4), []]
            blocks.append(current)
        elif current is not None and not line.startswith("--"):
            current[4].append(line)
    return [(k, i, r, t, "\n".join(s).strip()) for k, i, r, t, s in blocks]


def show(cursor, rows):
    names = [d[0] for d in cursor.description]
    print("    " + " | ".join(names))
    for row in rows:
        print("    " + " | ".join("" if v is None else str(v) for v in row))


def main():
    db = sqlite3.connect(":memory:")
    db.execute("PRAGMA foreign_keys = ON")
    db.executescript((SQL / "01_schema.sql").read_text(encoding="utf-8"))
    db.executescript((SQL / "02_test_data.sql").read_text(encoding="utf-8"))

    failed = set()
    blocks = load_blocks((SQL / "03_validation_queries.sql").read_text(encoding="utf-8"))
    for kind, ident, rule, title, sql in blocks:
        cursor = db.execute(sql)
        rows = cursor.fetchall()
        if kind == "REPORT":
            print(f"\n{ident}  {rule}  {title}")
            show(cursor, rows)
            continue
        if rows:
            failed.add(ident)
            note = f"  (seeded defect {EXPECTED_TO_FAIL[ident]})" if ident in EXPECTED_TO_FAIL else ""
            print(f"FAIL  {ident}  {rule}  {title}: {len(rows)} row(s){note}")
            show(cursor, rows)
        else:
            print(f"PASS  {ident}  {rule}  {title}")

    checks = [b for b in blocks if b[0] == "CHECK"]
    print(f"\n{len(checks)} checks, {len(checks) - len(failed)} passed, {len(failed)} failed.")
    if failed == set(EXPECTED_TO_FAIL):
        print("The failed checks are the three seeded defects, as expected.")
        return 0
    print("Unexpected result: expected to fail " + ", ".join(sorted(EXPECTED_TO_FAIL)))
    return 1


if __name__ == "__main__":
    sys.exit(main())
