#!/usr/bin/env python3
"""Binding check over signoff/evidence/drc-native/*.json. Stdlib only.

The native-deck reports come from the PDK's own KLayout deck, which CI (no PDK,
no klayout) cannot rerun. This checks that each committed report still belongs
to the committed stream: one report per stream in STREAMS, naming that stream's
current SHA-256, the pinned deck and PDK revision, the run options, and holding
no host path. A stream change therefore fails here until the reports are
regenerated (signoff/gen_drc_native_reports.py).

It also pins the verdict (EXPECTED_STATUS, no items), so regenerated reports
with violations do not pass silently. It does not rerun the deck.

  check_drc_native_reports.py [REPO_ROOT]
"""
import hashlib
import json
import sys
from pathlib import Path

REPORT_REL = "signoff/evidence/drc-native"
GDS_REL = "layout/gds"

# report file -> cell (the stream is <cell>.gds)
STREAMS = {
    "ring.json": "sky130_ioring_ring",
    "sky130_ioring_gpio.json": "sky130_ioring_gpio",
    "sky130_ioring_vddio.json": "sky130_ioring_vddio",
    "sky130_ioring_vdd.json": "sky130_ioring_vdd",
}

DECK_NAME = "sky130A_mr.drc"
# sha256 of the deck in open_pdks at the revision pinned in sim/pdk.json
DECK_HASH = "sha256:caf4a6b08cb12f78d6bb2d120737424c786b3bae8d6489234b9b269e91107bfc"
OPTIONS = ("feol", "beol", "offgrid")
# What klt gives for a zero-item run of a native deck: it cannot measure which
# rules ran, so this is not `clean`.
EXPECTED_STATUS = "coverage_unknown"
HOST_PATHS = ("/home/", "/Users/", "/root/", "/tmp/")


def block(value):
    return value if isinstance(value, dict) else {}


def check_report(text, where, cell, gds_sha256, revision):
    """Return a list of error strings for one native report's JSON text."""
    errors = [f"{where}: contains a host path ({p})" for p in HOST_PATHS if p in text]
    try:
        rep = json.loads(text)
    except ValueError as exc:
        return errors + [f"{where}: not valid JSON ({exc})"]
    if not isinstance(rep, dict):
        return errors + [f"{where}: top level must be a JSON object"]
    prov = block(rep.get("provenance"))
    deck = block(prov.get("deck"))

    def want(label, got, expected):
        if got != expected:
            errors.append(f"{where}: {label} {got!r} != {expected!r}")

    want("engine", rep.get("engine"), "klayout")
    want("top", rep.get("top"), cell)
    want("input SHA-256", block(prov.get("input")).get("content_hash"), f"sha256:{gds_sha256}")
    want("deck name", deck.get("name"), DECK_NAME)
    want("deck content hash", deck.get("content_hash"), DECK_HASH)
    want("deck path basename", str(rep.get("deck")).rsplit("/", 1)[-1], DECK_NAME)
    for opt in OPTIONS:
        want(f"deck option {opt}", block(deck.get("options")).get(opt), "true")
    want("open_pdks revision", block(prov.get("pdk")).get("version"), f"open_pdks {revision}")
    for key in ("klt_version", "klayout_version"):
        if not prov.get(key):
            errors.append(f"{where}: provenance lacks {key}")
    want("status", rep.get("status"), EXPECTED_STATUS)
    want("violation_count", rep.get("violation_count"), 0)
    return errors


def check_tree(root):
    root = Path(root)
    out = root / REPORT_REL
    revision = json.loads((root / "sim/pdk.json").read_text(encoding="utf-8"))["open_pdks_revision"]
    errors = []
    for name, cell in STREAMS.items():
        rel = f"{REPORT_REL}/{name}"
        report, gds = out / name, root / GDS_REL / f"{cell}.gds"
        if not report.is_file():
            errors.append(f"{rel}: report file absent")
        elif not gds.is_file():
            errors.append(f"{GDS_REL}/{cell}.gds: stream absent")
        else:
            digest = hashlib.sha256(gds.read_bytes()).hexdigest()
            errors += check_report(report.read_text(encoding="utf-8"), rel, cell, digest, revision)
    for p in sorted(out.glob("*.json")) if out.is_dir() else []:
        if p.name not in STREAMS:
            errors.append(f"{REPORT_REL}/{p.name}: unexpected report (add it to STREAMS)")
    return errors


def main(argv=None):
    root = (argv or sys.argv[1:] or ["."])[0]
    errors = check_tree(root)
    if errors:
        print("native-drc report check FAILED:", file=sys.stderr)
        for e in errors:
            print(f"  - {e}", file=sys.stderr)
        return 1
    print(f"native-drc report check passed: {len(STREAMS)} report(s) bound to their streams.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
