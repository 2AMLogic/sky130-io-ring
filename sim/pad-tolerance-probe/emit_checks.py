#!/usr/bin/env python3
"""Emit the ngspice range checks for every 5 V MOS and every diode of a cell.

    emit_checks.py deck  DIR NAME INST TOP NODEMAP FILE...   control-block lines
    emit_checks.py names DIR NAME INST TOP NODEMAP FILE...   RESULT names, comma-separated

DIR is `up` (PAD swept 0 to 5.5 V; also prints the values at 3.3 and 5.5 V) or
`down`. NAME prefixes the RESULT names, INST is the deck's instance name, TOP
its subcircuit and NODEMAP the deck node of each TOP pin, comma-separated, in
order. The device list is read from the netlist, so no device can be left out
by hand: a primitive this file does not know is an error, not a skip.

sky130 half of the harness: LIMITS holds the ranges of decision 0004,
"Validity ranges, confirmed against the page". Stdlib only.
"""
import re
import sys
from pathlib import Path

PR = "sky130_fd_pr__"
# model -> ((quantity, low, high), ...); a diode has the one quantity v = V(anode) - V(cathode)
DIODE = (("v", -5.0, 5.0),)
LIMITS = {
    PR + "nfet_g5v0d10v5": (("vds", 0.0, 11.0), ("vgs", 0.0, 5.5), ("vbs", -5.5, 0.0)),
    PR + "pfet_g5v0d10v5": (("vds", -11.0, 0.0), ("vgs", -5.5, 0.0), ("vbs", 0.0, 5.5)),
    PR + "diode_pd2nw_05v5": DIODE,
    PR + "diode_pw2nd_05v5": DIODE,
    PR + "diode_pd2nw_11v0": DIODE,     # decision 0004 gives the 11 V variants the same range
    PR + "model__parasitic__diode_ps2nw": DIODE,
}
# in these cells, but not a 5 V MOS or a diode: no range adopted in this repo
NOT_JUDGED = {PR + "nfet_01v8", PR + "pfet_01v8", PR + "res_high_po_1p41"}
TOL = "1e-6"  # V; a leakage-sized offset at an endpoint is not an excursion
PAD_NORMAL, I_NORMAL, I_STRETCH = "3.3", 66, 110  # sample index at 3.3 and 5.5 V, 0.05 V step


def read(files):
    """{subckt: (pins, [(instance, nodes, model)])} from ngspice netlists."""
    text = "\n".join(Path(f).read_text() for f in files)
    lines = re.sub(r"\n\+", " ", text).splitlines()
    cells, cur = {}, None
    for line in lines:
        tok = line.split()
        if not tok or tok[0].startswith("*"):
            continue
        key = tok[0].lower()
        if key == ".subckt":
            cur = tok[1]
            cells[cur] = (tok[2:], [])
        elif key == ".ends":
            cur = None
        elif cur and key[0] in "xd":
            args = [t for t in tok[1:] if "=" not in t]
            cells[cur][1].append((tok[0].lower(), args[:-1], args[-1]))
        else:
            sys.exit(f"emit_checks: cannot read line: {line}")
    return cells


def devices(cells, cell, path, nodes):
    """Yield (path, model, deck nodes) of every judged primitive under cell."""
    pins, insts = cells[cell]
    if len(pins) != len(nodes):
        sys.exit(f"emit_checks: {cell} has {len(pins)} pins, got {len(nodes)} nodes")
    net = dict(zip(pins, nodes))
    for inst, args, model in insts:
        outer = [net.get(n, f"{path}.{n}".lower()) for n in args]
        if model in cells:
            yield from devices(cells, model, f"{path}.{inst}", outer)
        elif model in LIMITS:
            yield f"{path}.{inst}", model, outer
        elif model not in NOT_JUDGED:
            sys.exit(f"emit_checks: unknown primitive {model} at {path}.{inst}")


def volt(node):
    return "0*v(pad)" if node == "0" else f"v({node})"


def emit(direction, rname, model, nodes):
    if len(nodes) == 4:
        d, g, s, b = map(volt, nodes)
        expr = {"vds": f"{d} - {s}", "vgs": f"{g} - {s}", "vbs": f"{b} - {s}"}
    else:
        expr = {"v": f"{volt(nodes[0])} - {volt(nodes[1])}"}
    out, bad, fields = [], [], [f"model={model[len(PR):]}"]
    for q, lo, hi in LIMITS[model]:
        out.append(f"let {q} = {expr[q]}")
        bad.append(f"({q} < {lo}-{TOL}) | ({q} > {hi}+{TOL})")
        if direction == "up":
            out += [f"let {q}n = {q}[{I_NORMAL}]", f"let {q}s = {q}[{I_STRETCH}]"]
            fields += [f"{q}_at_3p3_V=$&{q}n", f"{q}_at_5p5_V=$&{q}s"]
        out += [f"let {q}lo = minimum({q})", f"let {q}hi = maximum({q})"]
        fields += [f"{q}_min_V=$&{q}lo", f"{q}_max_V=$&{q}hi"]
    out.append("let bad = " + " | ".join(bad))
    out += [f"let badn = maximum(bad * (v(pad) < {PAD_NORMAL}+{TOL}))",
            f"let bads = maximum(bad * (v(pad) > {PAD_NORMAL}+{TOL}))"]
    tests = [("pad_0_to_3p3", "badn"), ("pad_above_3p3", "bads")]
    if direction == "up":
        out += [f"let at_n = bad[{I_NORMAL}]", f"let at_s = bad[{I_STRETCH}]"]
        tests = [("at_3p3", "at_n"), ("at_5p5", "at_s")] + tests
    for field, vec in tests:
        out += [f"if ( {vec} > 0.5 )", f"  set l_{vec} = outside_model_validity",
                "else", f"  set l_{vec} = within_model_validity", "end"]
        fields.append(f"{field}=$l_{vec}")
    out.append(f'echo "RESULT {rname} {" ".join(fields)}"')
    return out


def main(argv):
    mode, direction, name, inst, top, nodemap, *files = argv
    if mode not in ("deck", "names") or direction not in ("up", "down"):
        sys.exit(__doc__)
    names = []
    for path, model, nodes in devices(read(files), top, inst, nodemap.split(",")):
        rname = f"{name}_{direction}_{path.split('.', 1)[1].replace('.', '_')}"
        names.append(rname)
        if mode == "deck":
            print("\n".join(emit(direction, rname, model, nodes)))
    if mode == "names":
        print(",".join(names))


if __name__ == "__main__":
    main(sys.argv[1:])
