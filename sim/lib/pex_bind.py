#!/usr/bin/env python3
"""PDK-independent post-layout extraction binding and verification helpers.

Names no PDK path, device model prefix, or corner; callers supply those.
Stdlib only (optional `verify-cell` subcommand imports `klayout.db` lazily).
"""

import argparse
import hashlib
import json
import math
import re
import sys
from collections import Counter
from decimal import Decimal
from pathlib import Path


class PinMapMismatchError(ValueError):
    pass


DIODE_CARD_RE = re.compile(
    r"^D(\S+)\s+(\S+)\s+(\S+)\s+(\S+)\s+A=([0-9.eE+-]+)P\s+P=([0-9.eE+-]+)U$"
)


def _join_continuations(spice_text):
    joined = []
    for raw in spice_text.splitlines():
        line = raw.strip()
        if not line or line.startswith("*"):
            continue
        if line.startswith("+") and joined:
            joined[-1] = joined[-1] + " " + line[1:].strip()
        else:
            joined.append(line)
    return joined


def parse_subckt_pins(spice_text, cell_name):
    target = cell_name.lower()
    for line in _join_continuations(spice_text):
        toks = line.split()
        if (
            len(toks) >= 2
            and toks[0].lower() == ".subckt"
            and toks[1].lower() == target
        ):
            pins = [t for t in toks[2:] if "=" not in t]
            if not pins:
                raise ValueError(f".SUBCKT {cell_name} declares no pins")
            if len(set(pins)) != len(pins):
                raise ValueError(f".SUBCKT {cell_name} has duplicate pins: {pins}")
            return pins
    raise ValueError(f".SUBCKT {cell_name} not found in netlist")


def validate_pin_binding(emitted_pins, canonical_pins, bound_args, expected_map=None):
    emitted = list(emitted_pins)
    canonical = list(canonical_pins)
    bound = list(bound_args)
    if len(set(canonical)) != len(canonical):
        raise PinMapMismatchError(f"duplicate canonical pins: {canonical}")
    emitted_set = set(emitted)
    canonical_set = set(canonical)
    if emitted_set != canonical_set:
        missing = sorted(canonical_set - emitted_set)
        extra = sorted(emitted_set - canonical_set)
        raise PinMapMismatchError(f"pin set mismatch: missing={missing}, extra={extra}")
    if len(bound) != len(emitted):
        raise PinMapMismatchError(
            f"pin count mismatch: header has {len(emitted)}, adapter passes {len(bound)}"
        )
    if len(set(bound)) != len(bound):
        raise PinMapMismatchError(f"duplicate pin in adapter call: {bound}")
    pin_map = {p: p for p in emitted} if expected_map is None else dict(expected_map)
    mismatches = []
    for idx, (formal, actual) in enumerate(zip(emitted, bound)):
        want = pin_map.get(formal, formal)
        if actual != want:
            mismatches.append(
                f"pin[{idx}]: header declares {formal!r} (expected {want!r}), adapter binds {actual!r}"
            )
    if mismatches:
        raise PinMapMismatchError(
            "pin-map mismatch rejected before simulation: " + "; ".join(mismatches)
        )


def build_adapter(
    spice_text, subckt_name, adapter_name, canonical_pins, call_args=None
):
    emitted = parse_subckt_pins(spice_text, subckt_name)
    bound = list(emitted) if call_args is None else list(call_args)
    validate_pin_binding(emitted, canonical_pins, bound)
    header = " ".join(canonical_pins)
    args = " ".join(bound)
    adapter = f".subckt {adapter_name} {header}\nX1 {args} {subckt_name}\n.ends\n"
    return adapter, emitted


def _count_parasitic_spice_cards(spice_text):
    r_cnt = c_cnt = cc_cnt = 0
    for line in _join_continuations(spice_text):
        toks = line.split()
        if not toks:
            continue
        name = toks[0]
        if name.lower() == "rvsubs_dctie":
            continue
        if name.startswith("R") and len(toks) == 4:
            try:
                float(toks[3])
                r_cnt += 1
            except ValueError:
                pass
        elif name.startswith("Ccc_") and len(toks) == 4:
            cc_cnt += 1
        elif name.startswith("C") and len(toks) == 4:
            c_cnt += 1
    return {"r": r_cnt, "c": c_cnt, "cc": cc_cnt}


def verify_parasitics(extract_report, spice_text, required_nets=()):
    para = extract_report.get("parasitics")
    if para is None:
        raise ValueError("extract report contains no parasitics block")
    if not isinstance(para, dict):
        raise TypeError("extract report parasitics field must be a dict")
    r_count = int(para.get("r_count", 0))
    c_count = int(para.get("c_count", 0))
    cc_count = int(para.get("cc_count", 0))
    total_r = float(para.get("total_resistance_ohm", 0.0))
    total_c = float(para.get("total_capacitance_ff", 0.0))
    total_cc = float(para.get("total_coupling_capacitance_ff", 0.0))
    if r_count <= 0 or c_count <= 0 or total_r <= 0.0 or total_c <= 0.0:
        raise ValueError(
            f"extracted deck lacks parasitics (r={r_count}, c={c_count}, total_r={total_r}, total_c={total_c})"
        )
    integrity = para.get("integrity")
    nets_with_findings = (
        integrity.get("nets_with_findings") if isinstance(integrity, dict) else None
    )
    if type(nets_with_findings) is not int:
        raise ValueError(
            "parasitics integrity must report an integer nets_with_findings"
        )
    if nets_with_findings != 0:
        raise ValueError(f"parasitics integrity findings: {integrity}")
    card_counts = _count_parasitic_spice_cards(spice_text)
    if (card_counts["r"], card_counts["c"], card_counts["cc"]) != (
        r_count,
        c_count,
        cc_count,
    ):
        raise ValueError(
            f"SPICE parasitic card counts {card_counts} != report {(r_count, c_count, cc_count)}"
        )
    nets_by_name = {n["net"]: n for n in para.get("nets", [])}
    net_summary = {}
    for net in required_nets:
        entry = nets_by_name.get(net)
        if entry is None:
            raise ValueError(f"required net {net!r} missing from parasitics.nets")
        if entry["resistance_ohm"] <= 0 or entry["capacitance_ff"] <= 0:
            raise ValueError(f"required net {net!r} has zero parasitic R or C")
        net_summary[net] = {
            "resistance_ohm": entry["resistance_ohm"],
            "capacitance_ff": entry["capacitance_ff"],
            "terminal_count": len(entry.get("terminals", [])),
        }
    return {
        "r_count": r_count,
        "c_count": c_count,
        "cc_count": cc_count,
        "total_resistance_ohm": total_r,
        "total_capacitance_ff": total_c,
        "total_coupling_capacitance_ff": total_cc,
        "spice_card_counts": card_counts,
        "integrity_nets_with_findings": nets_with_findings,
        "substrate_dc_tie": para.get("substrate_dc_tie"),
        "required_net_parasitics": net_summary,
    }


def _is_body_class(cls):
    return cls in ("nfet", "pfet") or cls.startswith("res")


def _check_expected_ties(counts_by_width, expected):
    """Compare rail counts per (leaf cell, class, length) across instance paths.

    A group with width-specific rules must match every listed width and rail.
    Other groups pool all widths.
    """
    want = Counter()
    width_groups = set()
    for rule in expected:
        group = (rule["cell"], rule["class"], rule.get("l_um"))
        width = rule.get("w_um")
        if width is not None:
            width_groups.add(group)
        for rail, cnt in rule["ties"].items():
            want[group, width, rail] += int(cnt)
    observed = Counter()
    for (group, width, rail), count in counts_by_width.items():
        observed[group, width if group in width_groups else None, rail] += count
    problems = []
    for key in sorted(set(want) | set(observed), key=str):
        if want[key] != observed[key]:
            (leaf, cls, l_um), width, rail = key
            width_detail = f" w={width}" if width is not None else ""
            problems.append(
                f"{leaf} {cls} l={l_um}{width_detail} body={rail}: "
                f"expected {want[key]}, found {observed[key]}"
            )
    if problems:
        raise ValueError(
            "body-tie mismatch against expected map: " + "; ".join(problems)
        )


def audit_body_ties(
    extract_report, allowed_rails=("VSS", "VDD", "VDDIO"), expected_ties=None
):
    allowed = set(allowed_rails)
    devices = extract_report.get("devices", [])
    by_block = Counter()
    by_leaf = Counter()
    diodes = []
    checked_body = 0
    unbiased = []
    missing = []
    for dev in devices:
        cls = dev["class"]
        nets = dev["nets"]
        params = dev.get("params", {})
        path = [p["cell"] for p in dev.get("instance_path", [])]
        block = "/".join(path)
        leaf = path[-1] if path else ""
        if _is_body_class(cls):
            term = "w" if cls.startswith("res") else "b"
            if term not in nets:
                missing.append({"name": dev["name"], "class": cls, "terminal": term})
                continue
            body = nets[term]
            checked_body += 1
            if body not in allowed:
                unbiased.append(
                    {"name": dev["name"], "class": cls, "body": body, "block": block}
                )
            by_block[(block, cls, params.get("l_um"), body)] += 1
            group = (leaf, cls, params.get("l_um"))
            by_leaf[group, params.get("w_um"), body] += 1
        elif "a" in nets and "c" in nets:
            diodes.append(
                {
                    "name": dev["name"],
                    "class": cls,
                    "anode": nets["a"],
                    "cathode": nets["c"],
                    "area_um2": params.get("area_um2"),
                    "perimeter_um": params.get("perimeter_um"),
                    "block": block,
                }
            )
    if missing:
        raise ValueError(f"body-bearing devices without a body terminal: {missing}")
    if unbiased:
        raise ValueError(f"unbiased or non-rail device bodies detected: {unbiased}")
    if expected_ties is not None:
        _check_expected_ties(by_leaf, expected_ties)
    rows = [
        {"block": b, "class": c, "l_um": l_um, "body_net": body, "count": cnt}
        for (b, c, l_um, body), cnt in sorted(
            by_block.items(),
            key=lambda kv: (kv[0][0], kv[0][1], str(kv[0][2]), kv[0][3]),
        )
    ]
    return {
        "total_devices": len(devices),
        "checked_body_devices": checked_body,
        "unbiased_device_count": len(unbiased),
        "allowed_rails": list(allowed_rails),
        "body_ties_by_block": rows,
        "diodes": sorted(diodes, key=lambda d: d["name"]),
    }


def bind_diode_cards(spice_text, extract_report, model_prefix):
    expected_diodes = {}
    for dev in extract_report.get("devices", []):
        if (
            "a" in dev["nets"]
            and "c" in dev["nets"]
            and dev["class"].startswith("diode_")
        ):
            expected_diodes[dev["name"]] = dev
    out_lines = []
    bound = []
    seen = set()
    for line in spice_text.splitlines():
        m = DIODE_CARD_RE.match(line.strip())
        if not m:
            if line.strip().startswith("D$"):
                raise ValueError(f"unexpected unbound diode card format: {line}")
            out_lines.append(line)
            continue
        name, n1, n2, cls, area_s, perim_s = m.groups()
        if name not in expected_diodes:
            raise ValueError(f"diode instance {name!r} missing from extract report")
        dev = expected_diodes[name]
        if dev["class"] != cls:
            raise ValueError(f"diode {name}: class {cls!r} != report {dev['class']!r}")
        area_val = float(area_s)
        perim_val = float(perim_s)
        rep_a = float(dev["params"]["area_um2"])
        rep_p = float(dev["params"]["perimeter_um"])
        if not (
            math.isclose(area_val, rep_a, rel_tol=1e-6)
            and math.isclose(perim_val, rep_p, rel_tol=1e-6)
        ):
            raise ValueError(
                f"diode {name}: SPICE A={area_val} P={perim_val} != report area_um2={rep_a} perimeter_um={rep_p}"
            )
        seen.add(name)
        rewritten = (
            f"X{name} {n1} {n2} {model_prefix}{cls} area={area_s} perim={perim_s}"
        )
        out_lines.append(rewritten)
        bound.append(
            {
                "instance": name,
                "class": cls,
                "bound_subckt": f"{model_prefix}{cls}",
                "original": line.strip(),
                "rewritten": rewritten,
                "area_um2": rep_a,
                "perimeter_um": rep_p,
            }
        )
    if seen != set(expected_diodes):
        missing = sorted(set(expected_diodes) - seen)
        raise ValueError(f"report diodes not found in SPICE netlist: {missing}")
    return "\n".join(out_lines) + "\n", bound


def slice_output_path_deck(gpio_measurements_text, extra_lines=()):
    lines = gpio_measurements_text.splitlines()
    preamble = []
    tb_out = []
    xo_line = None
    in_tb_out = False
    control_lines = []
    in_edge_section = False
    for line in lines:
        s = line.strip()
        if s.startswith((".csparam ", "Vddio ", "Vdd ")):
            preamble.append(line)
        elif s == ".subckt gpio_tb_out y pad vddio vdd":
            in_tb_out = True
            tb_out.append(line)
        elif in_tb_out:
            tb_out.append(line)
            if s == ".ends":
                in_tb_out = False
        elif s.startswith("Xo ") and "gpio_tb_out" in s:
            xo_line = line
        elif s == "tran 20p 60n 0 20p":
            in_edge_section = True
            control_lines.append(line)
        elif in_edge_section:
            if s.startswith("meas tran din_r"):
                in_edge_section = False
            else:
                control_lines.append(line)
    if len(preamble) < 4 or not tb_out or xo_line is None or not control_lines:
        raise ValueError(
            "failed to slice gpio_tb_out / delay_output_path_10pF from gpio_measurements.sp"
        )
    out = [
        "* Sliced verbatim from sim/lib/gpio_measurements.sp (gpio_tb_out: GE.3, GE.4, GE.7)",
        *preamble,
        *extra_lines,
        "",
        *tb_out,
        "",
        xo_line,
        "",
        ".control",
        "set noaskquit",
        *control_lines,
        "quit",
        ".endc",
    ]
    return "\n".join(out) + "\n"


def verify_lvs_hashes(lvs_report, layout_sha256, reference_sha256):
    if lvs_report.get("status") != "match":
        raise ValueError(
            f"LVS report status is {lvs_report.get('status')!r}, expected 'match'"
        )
    bv = (lvs_report.get("body_verification") or {}).get("status")
    if bv != "verified":
        raise ValueError(f"LVS body_verification.status is {bv!r}, expected 'verified'")
    env = lvs_report.get("environment") or {}
    if env.get("layout_sha256") != layout_sha256:
        raise ValueError(
            f"layout SHA-256 {layout_sha256} != LVS report {env.get('layout_sha256')}"
        )
    if env.get("reference_sha256") != reference_sha256:
        raise ValueError(
            f"reference SHA-256 {reference_sha256} != LVS report {env.get('reference_sha256')}"
        )


def compute_paired_delta(
    schematic_results,
    extracted_results,
    specs,
    baseline_label="schematic",
    candidate_label="extracted",
):
    rows = []
    for res_name, field, unit in specs:
        sch = float(schematic_results[res_name][field])
        ext = float(extracted_results[res_name][field])
        delta = float(Decimal(str(ext)) - Decimal(str(sch)))
        delta_pct = (delta / sch * 100.0) if sch != 0.0 else None
        rows.append(
            {
                "result": res_name,
                "field": field,
                "unit": unit,
                baseline_label: sch,
                candidate_label: ext,
                "delta": delta,
                "delta_pct": round(delta_pct, 4) if delta_pct is not None else None,
            }
        )
    return rows


def verify_cell_against_ring(standalone_gds, ring_gds, cell_name, ring_top):
    from klayout import db

    ly_s = db.Layout()
    ly_s.read(str(standalone_gds))
    c_s = ly_s.cell(cell_name)
    if c_s is None:
        raise ValueError(f"cell {cell_name!r} not found in {standalone_gds}")

    ly_r = db.Layout()
    ly_r.read(str(ring_gds))
    c_r = ly_r.cell(cell_name)
    top_r = ly_r.cell(ring_top)
    if c_r is None or top_r is None:
        raise ValueError(
            f"cell {cell_name!r} or top {ring_top!r} not found in {ring_gds}"
        )

    inst_count = sum(1 for i in top_r.each_inst() if i.cell_index == c_r.cell_index())
    if inst_count <= 0:
        raise ValueError(f"{ring_top!r} does not instantiate {cell_name!r}")

    def collect_texts(ly, cell, li):
        if li is None:
            return []
        out = []
        it = cell.begin_shapes_rec(li)
        while not it.at_end():
            sh = it.shape()
            if sh.is_text():
                t = sh.text.transformed(it.trans())
                out.append((t.string, t.x, t.y, ly.cell(it.cell_index()).name))
            it.next()
        return sorted(out)

    def subcell_tree(ly, cell):
        seen = {}

        def walk(c):
            if c.name in seen:
                return
            seen[c.name] = sorted(ly.cell(ci).name for ci in c.each_child_cell())
            for ci in c.each_child_cell():
                walk(ly.cell(ci))

        walk(cell)
        return seen

    all_layers = {
        (ly_r.get_info(li).layer, ly_r.get_info(li).datatype)
        for li in ly_r.layer_indexes()
    } | {
        (ly_s.get_info(li).layer, ly_s.get_info(li).datatype)
        for li in ly_s.layer_indexes()
    }
    diffs = []
    geom_layers = 0
    labels = []
    for layer, dt in sorted(all_layers):
        li_r = ly_r.find_layer(layer, dt)
        li_s = ly_s.find_layer(layer, dt)
        reg_r = (
            db.Region(c_r.begin_shapes_rec(li_r)).merged()
            if li_r is not None
            else db.Region()
        )
        reg_s = (
            db.Region(c_s.begin_shapes_rec(li_s)).merged()
            if li_s is not None
            else db.Region()
        )
        if reg_r.count() or reg_s.count():
            geom_layers += 1
        if (reg_r ^ reg_s).count() > 0:
            diffs.append({"layer": f"{layer}/{dt}", "kind": "geometry"})
        txt_r = collect_texts(ly_r, c_r, li_r)
        txt_s = collect_texts(ly_s, c_s, li_s)
        if txt_r != txt_s:
            diffs.append({"layer": f"{layer}/{dt}", "kind": "text"})
        for text_s, x, y, owner in txt_s:
            labels.append(
                {
                    "name": text_s,
                    "layer": f"{layer}/{dt}",
                    "x_um": round(x * ly_s.dbu, 3),
                    "y_um": round(y * ly_s.dbu, 3),
                    "owner_cell": owner,
                }
            )

    if (
        diffs
        or ly_r.dbu != ly_s.dbu
        or str(c_r.bbox()) != str(c_s.bbox())
        or subcell_tree(ly_r, c_r) != subcell_tree(ly_s, c_s)
    ):
        raise ValueError(f"standalone cell differs from ring definition: diffs={diffs}")

    return {
        "cell": cell_name,
        "ring_top": ring_top,
        "ring_instance_count": inst_count,
        "standalone_sha256": hashlib.sha256(
            Path(standalone_gds).read_bytes()
        ).hexdigest(),
        "ring_sha256": hashlib.sha256(Path(ring_gds).read_bytes()).hexdigest(),
        "dbu_um": ly_s.dbu,
        "bbox_dbu": [
            c_s.bbox().left,
            c_s.bbox().bottom,
            c_s.bbox().right,
            c_s.bbox().top,
        ],
        "subcell_count": len(subcell_tree(ly_s, c_s)),
        "geometry_layers_compared": geom_layers,
        "text_labels_compared": len(labels),
        "geometry_and_text_diffs": 0,
        "labels": sorted(labels, key=lambda item: (item["owner_cell"], item["name"])),
    }


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    sub = ap.add_subparsers(dest="cmd", required=True)

    p_bind = sub.add_parser("bind")
    p_bind.add_argument("--spice", required=True)
    p_bind.add_argument("--subckt", required=True)
    p_bind.add_argument("--adapter", required=True)
    p_bind.add_argument("--canonical-pins", required=True)
    p_bind.add_argument("--call-args")
    p_bind.add_argument("--out")

    p_audit = sub.add_parser("audit")
    p_audit.add_argument("--report", required=True)
    p_audit.add_argument("--spice", required=True)
    p_audit.add_argument("--required-nets", default="")
    p_audit.add_argument("--allowed-rails", default="VSS,VDD,VDDIO")
    p_audit.add_argument(
        "--expected-ties", help="JSON list of per-cell expected body-tie rules"
    )

    p_diode = sub.add_parser("bind-diodes")
    p_diode.add_argument("--spice", required=True)
    p_diode.add_argument("--report", required=True)
    p_diode.add_argument("--model-prefix", required=True)
    p_diode.add_argument("--out", required=True)

    p_slice = sub.add_parser("slice-output-deck")
    p_slice.add_argument("--deck", required=True)
    p_slice.add_argument("--extra-line", action="append", default=[])
    p_slice.add_argument("--out", required=True)

    p_cell = sub.add_parser("verify-cell")
    p_cell.add_argument("--standalone-gds", required=True)
    p_cell.add_argument("--ring-gds", required=True)
    p_cell.add_argument("--cell", required=True)
    p_cell.add_argument("--ring-top", required=True)
    p_cell.add_argument("--lvs-report")
    p_cell.add_argument("--schematic")

    p_cmp = sub.add_parser("compare-logs")
    p_cmp.add_argument("--schematic-log", required=True)
    p_cmp.add_argument("--extracted-log", required=True)
    p_cmp.add_argument("--baseline-label", default="schematic")
    p_cmp.add_argument("--candidate-label", default="extracted")
    p_cmp.add_argument(
        "--spec", action="append", required=True, metavar="RESULT:FIELD:UNIT"
    )

    args = ap.parse_args(argv)
    try:
        if args.cmd == "bind":
            canonical = [p.strip() for p in args.canonical_pins.split(",") if p.strip()]
            call_args = (
                [p.strip() for p in args.call_args.split(",") if p.strip()]
                if args.call_args
                else None
            )
            adapter, emitted = build_adapter(
                Path(args.spice).read_text(),
                args.subckt,
                args.adapter,
                canonical,
                call_args=call_args,
            )
            if args.out:
                Path(args.out).write_text(adapter)
            print(
                json.dumps(
                    {
                        "subckt": args.subckt,
                        "emitted_pins": emitted,
                        "adapter_pins": canonical,
                    }
                )
            )
            return 0
        if args.cmd == "audit":
            rep = json.loads(Path(args.report).read_text())
            sp = Path(args.spice).read_text()
            req = [n.strip() for n in args.required_nets.split(",") if n.strip()]
            rails = [r.strip() for r in args.allowed_rails.split(",") if r.strip()]
            out = {
                "parasitics": verify_parasitics(rep, sp, required_nets=req),
                "body_ties": audit_body_ties(
                    rep,
                    allowed_rails=rails,
                    expected_ties=(
                        json.loads(Path(args.expected_ties).read_text())
                        if args.expected_ties
                        else None
                    ),
                ),
            }
            print(json.dumps(out, indent=2, sort_keys=True))
            return 0
        if args.cmd == "bind-diodes":
            rep = json.loads(Path(args.report).read_text())
            bound_sp, recs = bind_diode_cards(
                Path(args.spice).read_text(), rep, args.model_prefix
            )
            Path(args.out).write_text(bound_sp)
            print(
                json.dumps(
                    {"bound_count": len(recs), "diodes": recs}, indent=2, sort_keys=True
                )
            )
            return 0
        if args.cmd == "slice-output-deck":
            sliced = slice_output_path_deck(
                Path(args.deck).read_text(), extra_lines=args.extra_line
            )
            Path(args.out).write_text(sliced)
            return 0
        if args.cmd == "verify-cell":
            res = verify_cell_against_ring(
                args.standalone_gds, args.ring_gds, args.cell, args.ring_top
            )
            if args.lvs_report:
                if not args.schematic:
                    raise ValueError("--lvs-report requires --schematic")
                sch_hash = hashlib.sha256(Path(args.schematic).read_bytes()).hexdigest()
                lvs = json.loads(Path(args.lvs_report).read_text())
                verify_lvs_hashes(lvs, res["standalone_sha256"], sch_hash)
                res["schematic_sha256"] = sch_hash
                res["lvs_status"] = lvs["status"]
                res["lvs_body_verification"] = lvs["body_verification"]["status"]
            print(json.dumps(res, indent=2, sort_keys=True))
            return 0
        if args.cmd == "compare-logs":
            sys.path.insert(0, str(Path(__file__).resolve().parent))
            import simrec

            sch_res, sch_err = simrec.parse_log(Path(args.schematic_log).read_text())
            ext_res, ext_err = simrec.parse_log(Path(args.extracted_log).read_text())
            if sch_err or ext_err:
                raise ValueError(
                    f"log errors prevent comparison: schematic={sch_err}, extracted={ext_err}"
                )
            specs = []
            for item in args.spec:
                parts = item.split(":")
                if len(parts) != 3:
                    raise ValueError(
                        f"invalid --spec {item!r}, expected RESULT:FIELD:UNIT"
                    )
                specs.append(tuple(parts))
            print(
                json.dumps(
                    compute_paired_delta(
                        sch_res,
                        ext_res,
                        specs,
                        baseline_label=args.baseline_label,
                        candidate_label=args.candidate_label,
                    ),
                    indent=2,
                    sort_keys=True,
                )
            )
            return 0
    except (PinMapMismatchError, ValueError) as exc:
        print(f"pex_bind: {exc}", file=sys.stderr)
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main())
