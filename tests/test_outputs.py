import json
from pathlib import Path

REPORT_PATH = Path("/app/report.json")
EXPECTED = {
    "total_requests": 6,
    "unique_ips": 3,
    "top_path": "/index.html",
}


def test_report_exists():
    """The agent produced a report file."""
    assert REPORT_PATH.exists(), "no report.json found"


def test_report_schema():
    """The report is valid JSON with exactly the required keys."""
    data = json.loads(REPORT_PATH.read_text())
    assert isinstance(data, dict)
    assert set(data) == set(EXPECTED)


def test_total_requests():
    """The report counts every non-empty log line."""
    data = json.loads(REPORT_PATH.read_text())
    assert data["total_requests"] == EXPECTED["total_requests"]


def test_unique_ips():
    """The report counts distinct client IP addresses."""
    data = json.loads(REPORT_PATH.read_text())
    assert data["unique_ips"] == EXPECTED["unique_ips"]


def test_top_path():
    """The report identifies the most frequently requested path."""
    data = json.loads(REPORT_PATH.read_text())
    assert data["top_path"] == EXPECTED["top_path"]
