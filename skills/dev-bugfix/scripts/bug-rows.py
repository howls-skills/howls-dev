#!/usr/bin/env python3
"""bug-rows.py — rows to fix in one bug batch, ordered block → major → minor (SKILL.md "Steps for batch" 1).

Reads .howl/tester/batches/bug-NN.md and its answer .howl/dev/fixes/fix-NN.md through howls-lib batch_table.py
(table format: pm-orchestrate references/handoff.md). Read-only.

  bug-rows.py <bug-NN|NN|path> [--root DIR] [--json]
  bug-rows.py --self-check
Rows with Status open / reopened are "todo"; "last fix" shows the fix-NN status (a reopened row was fixed once).
Exit 0 · 2 bad arguments, batch or howls-lib missing.
"""
import argparse
import json
import os
import re
import sys
import tempfile
from pathlib import Path

ORDER = {"block": 0, "blocker": 0, "major": 1, "minor": 2}


def clean(s):
    return (s or "").strip("` ").lower()


def find_lib():
    """HOWLS_LIB → <skills>/howls-lib/scripts (realpath) → ~/.agents/skills → ~/.claude/skills."""
    here = Path(os.path.abspath(__file__))
    env = os.environ.get("HOWLS_LIB")
    cands = ([Path(env) / "scripts", Path(env)] if env else []) + [
        here.parents[2] / "howls-lib/scripts", here.resolve().parents[2] / "howls-lib/scripts",
        Path.home() / ".agents/skills/howls-lib/scripts",
        Path.home() / ".claude/skills/howls-lib/scripts"]
    for c in cands:
        if (c / "batch_table.py").is_file():
            return c
    sys.exit("bug-rows: howls-lib batch_table.py not found — set HOWLS_LIB or install howls-lib beside this skill")


def load_bt():
    sys.path.insert(0, str(find_lib()))
    import batch_table
    return batch_table


def todo_rows(root, nn, bt):
    rows = [r for r in bt.collect(root) if r["Batch"] == f"bug-{nn:02d}"]
    todo = [r for r in rows if clean(r.get("Status")) in ("open", "reopened")]
    todo.sort(key=lambda r: ORDER.get(clean(r.get("Severity")), 3))
    return rows, todo


def batch_number(arg):
    p = Path(arg)
    m = re.search(r"bug-(\d+)", p.name) if p.is_file() else re.fullmatch(r"(?:bug-)?(\d+)(?:\.md)?", arg)
    if not m:
        sys.exit(f"bug-rows: not a batch: {arg}")
    return int(m.group(1))


def report(root, nn, rows, todo):
    fix = Path(f".howl/dev/fixes/fix-{nn:02d}.md")
    sev = {}
    for r in todo:
        s = clean(r.get("Severity")) or "?"
        sev[s] = sev.get(s, 0) + 1
    out = [f"bug-{nn:02d} · {len(rows)} rows · todo {len(todo)}"
           + (" (" + " · ".join(f"{k} {v}" for k, v in sev.items()) + ")" if sev else "")
           + f" · answer {fix} {'exists' if (Path(root) / fix).is_file() else 'absent'}"]
    for r in todo:
        ev = r.get("Evidence", "").replace("\n", " ")[:60] or "-"
        out.append(f"  {r.get('Severity', '?'):6} {r.get('Testcase_ID', '?'):10} {r.get('Title', '')[:60]}"
                   f" · evidence {ev} · last fix {r.get('Fix status') or '-'}")
    out.append(f"bug-rows: {len(todo)} to fix in bug-{nn:02d}")
    return "\n".join(out)


BUG = """# Bug batch bug-02 — login
| Testcase_ID | Severity | Title | Steps | Expected | Actual | Evidence path | Status |
| --- | --- | --- | --- | --- | --- | --- | --- |
| TC-1 | minor | label typo | 1. open | a | b | e1.png | open |
| TC-2 | block | crash on save | 1. save | ok | 500 | e2.png | reopened |
| TC-3 | major | slow | 1. list | fast | slow | - | verified |
| TC-4 | major | wrong total | 1. sum | 3 | 4 | e4.png | open |
"""
FIX = """# Fix batch fix-02
| Testcase_ID | Root cause | Fix (files) | Regression unit test | Status |
| --- | --- | --- | --- | --- |
| TC-2 | null id | a.ts | a.test.ts | fixed |
"""


def self_check():
    bt = load_bt()
    with tempfile.TemporaryDirectory() as d:
        root = Path(d)
        (root / ".howl/tester/batches").mkdir(parents=True)
        (root / ".howl/dev/fixes").mkdir(parents=True)
        (root / ".howl/tester/batches/bug-02.md").write_text(BUG, encoding="utf-8")
        rows, todo = todo_rows(root, 2, bt)
        assert len(rows) == 4 and [r["Testcase_ID"] for r in todo] == ["TC-2", "TC-4", "TC-1"], todo
        head = report(root, 2, rows, todo).splitlines()[0]
        assert head == "bug-02 · 4 rows · todo 3 (block 1 · major 1 · minor 1) · answer .howl/dev/fixes/fix-02.md absent", head
        (root / ".howl/dev/fixes/fix-02.md").write_text(FIX, encoding="utf-8")
        rows, todo = todo_rows(root, 2, bt)
        assert todo[0]["Fix status"] == "fixed" and "last fix fixed" in report(root, 2, rows, todo).splitlines()[1]
        assert batch_number("bug-02") == 2 and batch_number("7") == 7
        assert batch_number(str(root / ".howl/tester/batches/bug-02.md")) == 2
    print("bug-rows self-check: ok (open/reopened filter, severity order, fix-NN join, batch arg forms)")


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("batch", nargs="?")
    ap.add_argument("--root", default=".")
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--self-check", action="store_true")
    a = ap.parse_args()
    if a.self_check:
        return self_check()
    if not a.batch:
        ap.error("batch required")
    root = Path(a.root).resolve()
    nn = batch_number(a.batch)
    if not (root / f".howl/tester/batches/bug-{nn:02d}.md").is_file():
        sys.exit(f"bug-rows: .howl/tester/batches/bug-{nn:02d}.md not found under {root}")
    rows, todo = todo_rows(root, nn, load_bt())
    print(json.dumps(todo, ensure_ascii=False, indent=1) if a.json else report(root, nn, rows, todo))


if __name__ == "__main__":
    try:
        main()
    except SystemExit as e:
        if isinstance(e.code, str):
            print(e.code, file=sys.stderr)
            sys.exit(2)
        raise
