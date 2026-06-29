#!/bin/bash
set +e

mkdir -p /logs/verifier

pytest /tests/test_outputs.py -rA --junitxml=/logs/verifier/junit.xml
status=$?

if [ "$status" -eq 0 ]; then
  echo 1 > /logs/verifier/reward.txt
else
  echo 0 > /logs/verifier/reward.txt
fi

python3 - <<'PY'
import time
import xml.etree.ElementTree as ET
from pathlib import Path
import json

junit_path = Path("/logs/verifier/junit.xml")
ctrf_path = Path("/logs/verifier/ctrf.json")

root = ET.parse(junit_path).getroot()
suite = root if root.tag == "testsuite" else root.find("testsuite")
cases = suite.findall("testcase") if suite is not None else []

tests = []
for case in cases:
    name = case.attrib.get("name", "unknown")
    duration = float(case.attrib.get("time", 0.0))
    failure = case.find("failure")
    error = case.find("error")
    skipped = case.find("skipped")
    if failure is not None or error is not None:
        status = "failed"
        detail = failure if failure is not None else error
        message = detail.attrib.get("message", "")
    elif skipped is not None:
        status = "skipped"
        message = skipped.attrib.get("message", "")
    else:
        status = "passed"
        message = ""
    test = {
        "name": name,
        "status": status,
        "duration": round(duration * 1000),
    }
    if message:
        test["message"] = message
    tests.append(test)

passed = sum(1 for test in tests if test["status"] == "passed")
failed = sum(1 for test in tests if test["status"] == "failed")
skipped = sum(1 for test in tests if test["status"] == "skipped")
now = round(time.time() * 1000)

ctrf = {
    "results": {
        "tool": {"name": "pytest"},
        "summary": {
            "tests": len(tests),
            "passed": passed,
            "failed": failed,
            "skipped": skipped,
            "pending": 0,
            "other": 0,
            "start": now,
            "stop": now,
        },
        "tests": tests,
    }
}
ctrf_path.write_text(json.dumps(ctrf, indent=2) + "\n")
PY

exit "$status"
