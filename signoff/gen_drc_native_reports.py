#!/usr/bin/env python3
"""Run the PDK's own KLayout DRC deck on committed streams (`klt drc --engine klayout`).

Sibling of gen_drc_reports.py, which runs klt's curated deck and needs no PDK.
This one needs the pinned PDK (the revision in sim/pdk.json) and a standalone
`klayout` application. It writes one report per stream under the output
directory (the ring report is ring.json, the others <cell>.json).

PDK-independent half: the flow below. The sky130 half is the constants: the
deck file name, its `-rd` variables and the stream list.

All-or-nothing: every stream is run into a scratch directory first, and the
committed reports are replaced only if all of them produced a usable report. A
missing PDK, deck or `klayout` application, or any failed run, exits 1 and
leaves the committed reports as they were.

The only edit to klt's envelope is that `deck_output` (the deck's log, with
elapsed times and memory use that differ from run to run) is removed. `klt
--portable-paths` keeps host paths out. Status is kept as klt gives it: with
this deck a run with no items reads `coverage_unknown`, not `clean`.

Exit 0: all reports written, no items (klt exit 0 or 4). Exit 3: all reports
written, at least one has violations. Exit 1: nothing written.

For the pinned command, see "Regenerate the native-deck DRC reports" in
signoff/README.md.
"""
import argparse
import hashlib
import json
import os
import shlex
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

STREAMS = ["ring", "gpio", "vddio", "vdd"]
DECK_REL = "libs.tech/klayout/drc/sky130A_mr.drc"
DECK_VARS = ["feol", "beol", "offgrid"]


def die(msg):
    print(f"gen_drc_native_reports: {msg}; no report written", file=sys.stderr)
    sys.exit(1)


def resolve_deck(pdk_root):
    """Return (pdk_root, variant, deck path) for the pinned PDK, or die."""
    pin = json.loads((ROOT / "sim/pdk.json").read_text(encoding="utf-8"))
    root = Path(pdk_root or os.environ.get("PDK_ROOT") or pin["default_pdk_root"]).expanduser()
    variant_dir = root / pin["variant"]
    deck = variant_dir / DECK_REL
    if not deck.is_file():
        die(f"deck not found: {deck} (install the pin: {pin['install']})")
    sources = variant_dir / "SOURCES"
    found = sources.read_text().split() if sources.is_file() else []
    if pin["open_pdks_revision"] not in found:
        die(f"{sources} does not name the pinned open_pdks revision {pin['open_pdks_revision']}")
    return root.resolve(), pin["variant"], deck.resolve()


def check_envelope(rep, cell, deck_hash):
    """Return why `rep` is not a usable native-deck report, or None."""
    prov = rep.get("provenance") or {}
    if rep.get("engine") != "klayout" or rep.get("top") != cell:
        return "wrong engine or top cell"
    if (prov.get("deck") or {}).get("content_hash") != deck_hash:
        return "report does not carry the hash of the requested deck"
    if not prov.get("klayout_version"):
        return "report does not record the klayout application version"
    if rep.get("status") is None or rep.get("violation_count") is None:
        return "report has no verdict"
    return None


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--klt", default="klt", help="klt command (may be a quoted uvx line)")
    ap.add_argument("--pdk-root", help="default: $PDK_ROOT, else sim/pdk.json default_pdk_root")
    ap.add_argument("--klayout-binary", help="standalone klayout application (default: "
                    "$KLT_KLAYOUT_BINARY, else `klayout` on PATH)")
    ap.add_argument("--gds-dir", default="layout/gds")
    ap.add_argument("--out-dir", default="signoff/evidence/drc-native")
    ap.add_argument("--prefix", default="sky130_ioring_", help="cell/stream name prefix")
    ap.add_argument("--streams", nargs="+", default=STREAMS)
    a = ap.parse_args()

    pdk_root, variant, deck = resolve_deck(a.pdk_root)
    binary = a.klayout_binary or os.environ.get("KLT_KLAYOUT_BINARY") or "klayout"
    if shutil.which(binary) is None:
        die(f"klayout application not found: {binary}")
    deck_hash = "sha256:" + hashlib.sha256(deck.read_bytes()).hexdigest()

    base = shlex.split(a.klt) + [
        "drc", "--engine", "klayout", "--backend", "local",
        "--pdk", variant, "--pdk-root", str(pdk_root), "--deck-file", str(deck),
        "--klayout-binary", binary, "--portable-paths", "--format", "json"]
    for var in DECK_VARS:
        base += ["--deck-var", f"{var}=true"]

    violations = False
    with tempfile.TemporaryDirectory() as tmp:
        staged = []
        for s in a.streams:
            cell = a.prefix + s
            gds = f"{a.gds_dir}/{cell}.gds"
            name = f"{'ring' if s == 'ring' else cell}.json"
            try:
                p = subprocess.run(base + ["--top", cell, gds], capture_output=True, text=True)
            except OSError as exc:
                die(f"cannot run klt: {exc}")
            # 0 clean, 3 violations, 4 coverage_unknown: the native verdicts
            if p.returncode not in (0, 3, 4):
                die(f"klt drc failed on {gds} (rc={p.returncode}): "
                    f"{(p.stderr or p.stdout).strip()[-2000:]}")
            try:
                rep = json.loads(p.stdout)
            except ValueError:
                die(f"klt drc on {gds} did not print JSON: {p.stderr.strip()[-2000:]}")
            why = check_envelope(rep, cell, deck_hash)
            if why:
                die(f"{gds}: {why}")
            rep.pop("deck_output", None)
            Path(tmp, name).write_text(json.dumps(rep, indent=2) + "\n", encoding="utf-8")
            violations = violations or p.returncode == 3
            staged.append((name, f"{rep['status']}, {rep['violation_count']} item(s) "
                                 f"{rep.get('rule_counts') or ''}".rstrip()))
        os.makedirs(a.out_dir, exist_ok=True)
        for name, summary in staged:
            out = f"{a.out_dir}/{name}"
            shutil.copyfile(Path(tmp, name), out)
            print(f"{out}: {summary}")
    sys.exit(3 if violations else 0)


if __name__ == "__main__":
    main()
