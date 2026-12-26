"""sky130 device-level half of the I/O ring generator.

Layer numbers, rail bands, guard strips, the bond pad, the GPIO core and its
tie to rails and pad, and the device census. Device drawing is in
sky130_devices.py, sub-block cells in sky130_blocks.py. The PDK-independent half
(ring assembly, seam checks, stream writing, netlist reader, router) never
names a layer.

Provenance: every shape here is drawn from the proposed spec/io-ring.json rows,
generic sky130 layer numbers and the committed design/netlists/. No geometry is
taken from or traced against the foundry sky130_fd_io library (decision 0001);
that library is a comparison point only.

Honest scope of the cells: rails, continuous guard strips and a bond-pad stack
on every pad cell; in the GPIO, every device of the GPIO netlists at its
netlist W / L / m, wired, with guard rings round the pad-connected banks (driver, pulls, ESD); in
vddio / vdd, the supply clamp devices (sky130_clamp.py). Nothing here is
ESD-rated; DRC and LVS results are in signoff/.
"""
import klayout.db as db

import ringgeom as g
import sky130_blocks as sb
import sky130_clamp as clamp
import sky130_devices as dev
from sky130_devices import LAYERS  # noqa: F401  (LAYERS is part of this module's API)

PREFIX = "sky130_ioring_"

# Net -> routing layer is read from the spec (CELL.5); only the vertical
# band each rail occupies is a sky130 layout choice. Distance from the die
# edge, um. Bands are 12 um wide against the 10 um spec minimum.
RAIL_BANDS = {"VSS": (10, 22), "VDDIO": (30, 42), "VDD": (50, 62)}
# Continuous guard conductors: the p+ substrate tap strip tied to VSS and
# the n-well / n+ tap strip tied to VDDIO. They run the full width of every
# edge cell and turn the corner, so they close around the ring (CELL.8).
PSTRIP = (12, 18)
NWELL = (24, 48)
NSDM = (32, 40)
NSTRIP = (33, 39)
NWELL_ENDCAP = 0.18
# n-wells the edge and corner cells draw outside the block builder, each with the
# net it is tied to: {cell name: [(net, shape in the cell's frame)]}. With the group
# wells in sky130_blocks.WELLS it gives every n-well on the ring its net.
CELL_WELLS = {}
GUARD_BANDS = (
    ("tap", PSTRIP),
    ("psdm", (PSTRIP[0] - 1, PSTRIP[1] + 1)),
    ("li1", PSTRIP),
    ("nwell", NWELL),
    ("tap", NSTRIP),
    ("nsdm", NSDM),
    ("li1", NSTRIP),
)

# Guard-band layers that devices also draw on, so a cell's strip region holds
# device geometry as well. Seam checks flag only a gap in them, never excess.
GAP_ONLY_LAYERS = ("nwell", "psdm", "nsdm")

PAD_METAL_MARGIN = 3.0      # met5 pad metal beyond the pad opening
PAD_CENTRE_Y = 147.5        # centre of the bond pad, distance from die edge
DEPTH = 195.0              # um, die edge to core side (spec CELL.3: <= 200)
CHAMFER = 4.0               # 45-degree chamfer / mitre leg at the corner

# Via cuts: (cut layer, lower metal, upper metal, size, pitch). The lowest
# step starts at li1 via mcon.
STACK = [
    ("mcon", "li1", "met1", 0.17, 0.4),
    ("via", "met1", "met2", 0.15, 0.4),
    ("via2", "met2", "met3", 0.2, 0.4),
    ("via3", "met3", "met4", 0.2, 0.4),
    ("via4", "met4", "met5", 0.8, 1.6),
]


class Ctx:
    def __init__(self, layout, params):
        self.layout = layout
        self.p = params
        self.li = {n: layout.layer(*ld) for n, ld in LAYERS.items()}
        self.rail_layer = params["rail_layers"]   # net -> "metN"

    def add(self, cell, name, shape):
        cell.shapes(self.li[name]).insert(shape)

    def add_well(self, cell, net, shape):
        """Draw an n-well tied to `net` and record the two together (well_checks)."""
        self.add(cell, "nwell", shape)
        CELL_WELLS.setdefault(cell.name, []).append((net, shape))


def _stack(ctx, cell, cx, cy, bottom, top, patch=4.0):
    """Via stack at (cx, cy) from layer `bottom` up to `top` with landing patches."""
    started = False
    for cut, lo, hi, size, pitch in STACK:
        if lo == bottom:
            started = True
        if not started:
            continue
        n = max(1, int((patch - size) / pitch) + 1)
        n = min(n, 5) if size < 0.5 else 2
        ctx.add(cell, lo, g.cbox(cx, cy, patch))
        for b in g.via_array(cx, cy, size, pitch, n):
            ctx.add(cell, cut, b)
        ctx.add(cell, hi, g.cbox(cx, cy, patch))
        if hi == top:
            return
    raise ValueError("stack top not reached")


def _label(ctx, cell, layer, text, x, y):
    cell.shapes(ctx.li[layer]).insert(db.Text(text, g.U(x), g.U(y)))


def _edge_common(ctx, cell, w):
    """Rails, continuous guard strips and the placement boundary, spanning [0, w]."""
    for net, (b0, b1) in RAIL_BANDS.items():
        ctx.add(cell, ctx.rail_layer[net], g.box(0, b0, w, b1))
        # name every rail band, in every cell: a device body resolves only to a
        # named net, and an unnamed tap conductor leaves bodies "unverified"
        _label(ctx, cell, ctx.rail_layer[net] + ".label", net, w / 2, (b0 + b1) / 2)
    for layer, (b0, b1) in GUARD_BANDS:
        if layer == "nwell":                  # the n+ guard strip's own well, tied to VDDIO
            ctx.add_well(cell, "VDDIO", g.box(0, b0, w, b1))
        else:
            ctx.add(cell, layer, g.box(0, b0, w, b1))
    for cap in _edge_nwell_caps(w):
        ctx.add_well(cell, "VDDIO", cap)
    ctx.add(cell, "prBoundary", g.box(0, 0, w, DEPTH))
    for y0, y1 in (PSTRIP, NSTRIP):
        for b in g.row(0.5, w - 0.5, (y0 + y1) / 2, 0.17, 1.0):
            ctx.add(cell, "licon1", b)


def _tie_stacks(ctx, cell):
    """One local stack per guard strip up to its rail (pad-width cells only)."""
    ps = (PSTRIP[0] + PSTRIP[1]) / 2
    ns = (NSTRIP[0] + NSTRIP[1]) / 2
    _stack(ctx, cell, 10, ps, "li1", "met5")
    _stack(ctx, cell, 20, ns, "li1", "met4")


def _pad(ctx, cell, w):
    cx = w / 2
    half = ctx.p["pad_open"] / 2
    cy = PAD_CENTRE_Y
    ctx.add(cell, "pad", g.cbox(cx, cy, ctx.p["pad_open"]))
    m = half + PAD_METAL_MARGIN
    ctx.add(cell, "met5", g.cbox(cx, cy, 2 * m))
    return cx, cy


def _supply_pad(ctx, cell, w, net):
    cx, cy = _pad(ctx, cell, w)
    b0, _ = RAIL_BANDS[net]
    rl = ctx.rail_layer[net]
    sx0, sx1 = cx - 5, cx + 5
    if net == "VSS":
        ctx.add(cell, "met5", g.box(sx0, b0, sx1, cy))
        return
    # stub on the rail's own layer up to the pad, then a stack to met5
    ctx.add(cell, rl, g.box(sx0, b0, sx1, cy + 5))
    _stack(ctx, cell, cx, cy, rl, "met5", patch=10.0)


# ---- GPIO devices: the core block and its connection to rails and pad ---
CORE_Y0 = 63.0                 # core block bottom, distance from the die edge
CORE_X_LEFT = 12.7             # rows start here; to the left: supply spines + pad landing
SPINES = {"VSS": 10.0, "VDDIO": 6.0, "VDD": 2.0}
PAD_LAND_X = 5.0
PAD_JOIN_Y = 140.0             # where the met5 strap from the landing meets the pad metal
# Placement of the gpio netlist's sub-blocks (instance names without the X): two
# assemblies of two rows each.
ASSEMBLY_A = {"1": ("n", 0), "3": ("n", 1), "L1": ("p", 0), "L2": ("p", 1), "L3": ("p", 2)}
ASSEMBLY_B = {"L4": ("n", 0), "5": ("n", 1), "2": ("p", 0), "4": ("p", 1)}


def _core_block(ctx):
    """Build (once per layout) the GPIO core: every sub-block of the gpio netlist, wired.

    The assemblies export only the nets they share with each other (and the
    supplies / pad); every other net of one assembly (a top-level pin or an
    internal node) is labelled on its track inside it.
    """
    ctx.subckts = sb.load_subckts()
    ctx.blocks = {}
    ctx.block_args = {}
    top = ctx.subckts[PREFIX + "gpio"]
    by_name = {c.name: c for c in top.calls}
    asm_calls = []
    for tag, table in (("a", ASSEMBLY_A), ("b", ASSEMBLY_B)):
        inside = [by_name[n] for n in table]
        rest = [c for c in top.calls if c not in inside]
        shared = {n for c in rest for n in c.nets}
        name = f"{PREFIX}gpio_asm_{tag}"
        sub = sb.assemble(name, inside, shared)
        ctx.subckts[name] = sub
        mine = {n for c in inside for n in c.nets}
        ctx.block_args[name] = {
            "inline": False, "assign": table,
            "label_nets": sorted(n for n in mine if n not in shared)}
        asm_calls.append(sb.nr.Call(tag.upper(), list(sub.pins), name))
    core_name = f"{PREFIX}gpio_core"
    ctx.subckts[core_name] = sb.nr.Subckt(core_name, [], [], asm_calls)
    # nets that only cross between the two assemblies: named on their tracks so the
    # ERC does not read their met3 drops as unlabelled conductor
    crossing = sorted({n for c in asm_calls for n in c.nets if n not in top.pins})
    return sb.build_block(
        ctx, core_name, inline=False, assign={"A": ("n", 0), "B": ("p", 0)}, x_left=CORE_X_LEFT,
        spines=SPINES, land=("PAD", PAD_LAND_X), label_nets=crossing)


def _gpio_devices(ctx, cell, w):
    """Instantiate the core above the rails and tie its supplies and pad net to them."""
    core = _core_block(ctx)
    cell.insert(db.CellInstArray(core.cell.cell_index(), db.Trans(0, False, 0, g.U(CORE_Y0))))
    # supply spines continue as met2 down to a stack on the rail (VSS: the existing tie stack)
    for net, x in SPINES.items():
        ytie = {"VSS": (PSTRIP[0] + PSTRIP[1]) / 2, "VDDIO": (NSTRIP[0] + NSTRIP[1]) / 2,
                "VDD": sum(RAIL_BANDS["VDD"]) / 2}[net]
        ctx.add(cell, "met2", g.box(x - 0.5, ytie, x + 0.5, CORE_Y0))
    _stack(ctx, cell, SPINES["VDDIO"], (NSTRIP[0] + NSTRIP[1]) / 2, "met2", "met4")
    _stack(ctx, cell, SPINES["VDD"], sum(RAIL_BANDS["VDD"]) / 2, "met2", "met3", patch=3.0)
    # pad landing: via stack on the core's pad track, met5 strap up to the pad metal
    lx, ly = core.extra["land"]
    ly += CORE_Y0
    _stack(ctx, cell, lx, ly, "met2", "met5")
    y0, y1 = sorted((ly, PAD_JOIN_Y))
    ctx.add(cell, "met5", g.box(lx - 1.0, y0 - 1.0, lx + 1.0, y1 + 1.0))
    ctx.add(cell, "met5", g.box(lx - 1.0, PAD_JOIN_Y - 1.0, w / 2 - ctx.p["pad_open"] / 2, PAD_JOIN_Y + 1.0))


def _guard_rings():
    """Closed guard annuli per cell kind: one per guarded row of each block the netlist calls."""
    subckts = sb.load_subckts()
    return {"gpio": sb.guard_ring_count(subckts, PREFIX + "gpio")}


GUARD_RINGS = _guard_rings()


def _frame_bbox_without_nwell_caps(layout, cell, caps):
    """Measure a cell's placement frame, excluding only its allowed Nwell end caps."""
    well = layout.layer(*LAYERS["nwell"])
    region = db.Region(cell.begin_shapes_rec(well))
    for cap in caps:
        region -= db.Region(cap)
    bounds = region.bbox()
    for layer in layout.layer_indexes():
        if layer != well:
            bounds += cell.bbox(layer)
    return bounds


def _edge_nwell_caps(w):
    """The two Nwell end caps of an edge cell of width `w`, one past each cell edge.

    difftap.10 (klt `tap.enclosed.nwell.1`) needs NWELL_ENDCAP of n-well
    beyond both ends of the n+ guard tap, which runs the full cell width.
    Each cap lies wholly inside the abutting cell's NWELL band, so the
    assembled ring gains nothing.
    """
    lo, hi = NWELL
    return g.box(-NWELL_ENDCAP, lo, 0, hi), g.box(w, lo, w + NWELL_ENDCAP, hi)


def edge_frame_bbox(layout, cell, w):
    """Measure the placement frame of an edge cell, allowing just its two Nwell end caps."""
    return _frame_bbox_without_nwell_caps(layout, cell, _edge_nwell_caps(w))


def build_edge(ctx, kind, w):
    cell = ctx.layout.create_cell(PREFIX + kind)
    _edge_common(ctx, cell, w)
    if kind.startswith("fill_"):
        return cell
    _tie_stacks(ctx, cell)
    if kind == "gpio":
        cx, cy = _pad(ctx, cell, w)
        _gpio_devices(ctx, cell, w)
        _label(ctx, cell, "met5.label", "PAD", cx, cy)
    else:
        _supply_pad(ctx, cell, w, {"vddio": "VDDIO", "vdd": "VDD", "vss": "VSS"}[kind])
        if kind in ("vddio", "vdd"):
            net = "VDDIO" if kind == "vddio" else "VDD"
            b0, b1 = RAIL_BANDS[net]

            def d(layer, shape):              # the clamp's own n-well is tied to the clamp's supply
                if layer == "nwell":
                    ctx.add_well(cell, net, shape)
                else:
                    ctx.add(cell, layer, shape)
            clamp.build_clamp(d, kind == "vdd", (ctx.rail_layer[net], (b0 + b1) / 2), width=w)
    return cell


def _corner_nwell_caps(depth):
    # difftap.10 needs NWELL_ENDCAP beyond both n+ tap ends. Each cap lands
    # wholly inside the abutting edge cell's NWELL band.
    lo, hi = NWELL
    end = depth + NWELL_ENDCAP
    return g.box(depth, lo, end, hi), g.box(lo, depth, hi, end)


def corner_frame_bbox(layout, cell, depth):
    """Measure the placement frame of the corner cell, allowing just its two Nwell end caps."""
    return _frame_bbox_without_nwell_caps(layout, cell, _corner_nwell_caps(depth))


def build_corner(ctx, depth):
    cell = ctx.layout.create_cell(PREFIX + "corner")
    c = CHAMFER

    def band(layer, b0, b1):
        ctx.add(cell, layer, g.l_band(b0, b1, depth, c, c))

    for net, (b0, b1) in RAIL_BANDS.items():
        band(ctx.rail_layer[net], b0, b1)
    for layer, (b0, b1) in GUARD_BANDS:
        if layer == "nwell":                  # the n+ guard strip's own well, tied to VDDIO
            ctx.add_well(cell, "VDDIO", g.l_band(b0, b1, depth, c, c))
        else:
            band(layer, b0, b1)
    for cap in _corner_nwell_caps(depth):
        ctx.add_well(cell, "VDDIO", cap)
    # contacts along both arms, clear of the mitred corner
    for strip in (PSTRIP, NSTRIP):
        mid = (strip[0] + strip[1]) / 2
        for b in g.row(strip[1] + c + 0.5, depth - 0.5, mid, 0.17, 1.0):
            ctx.add(cell, "licon1", b)
            ctx.add(cell, "licon1", db.Box(b.p1.y, b.p1.x, b.p2.y, b.p2.x))
    return cell


def build_cells(layout, params, kinds):
    """Create the requested cells; return {kind: cell}."""
    ctx = Ctx(layout, params)
    out = {}
    for k in kinds:
        if k == "corner":
            out[k] = build_corner(ctx, params["depth"])
        elif k.startswith("fill_"):
            out[k] = build_edge(ctx, k, int(k.split("_")[1]))
        else:
            out[k] = build_edge(ctx, k, params["pitch"])
    return out


# ---- device census: the generator's own check that drawn devices are the netlist's ----
def _expected_devices(subckts):
    """(kind, thick, W, L) per extracted MOS finger of the gpio netlist, plus diode / resistor lists.

    A diode is (kind, thick, area): thick says its anode sits under hvi, which is the
    flavour the deck extracts, so the marker and the netlisted model are checked together.
    """
    mos, dio, res = [], [], []
    for d in sb.flatten(subckts, subckts[PREFIX + "gpio"]):
        if d.model in sb.dev.MOS_MODELS:
            kind, thick = sb.dev.MOS_MODELS[d.model]
            mos += [(kind, thick, round(d.params["W"], 3), round(d.params["L"], 3))] * int(d.params["m"])
        elif d.model in sb.dev.DIODE_MODELS:
            kind, thick = sb.dev.DIODE_MODELS[d.model]
            dio.append((kind, thick, round(d.params["area"], 3)))
        else:
            res.append(round(d.params["L"], 3))
    return sorted(mos), sorted(dio), sorted(res)


def _drawn_devices(layout, cell):
    """The same three lists read back from the drawn geometry of `cell` (hierarchy flattened)."""
    def region(name):
        return db.Region(cell.begin_shapes_rec(layout.layer(*LAYERS[name]))).merged()

    poly, diff, nwell, hvi = region("poly"), region("diff"), region("nwell"), region("hvi")
    mos = []
    for gate in (poly & diff).each():
        b = gate.bbox()
        one = db.Region(gate)
        kind = "p" if (one & nwell).count() else "n"
        thick = bool((one & hvi).count())
        mos.append((kind, thick, round(b.height() * g.DBU, 3), round(b.width() * g.DBU, 3)))
    dio = []
    nsdm = region("nsdm")
    for m in region("diode.mark").each():
        one = db.Region(m)
        dio.append(("n" if (one & nsdm).count() else "p", bool((one & hvi).count()),
                    round(m.area() * g.DBU * g.DBU, 3)))
    res = [round(m.bbox().width() * g.DBU, 3) for m in region("res.mark").each()]
    return sorted(mos), sorted(dio), sorted(res)


def device_checks(layout, cells, params):
    """Findings (strings) if the drawn gpio devices differ from design/netlists/ -- empty if equal."""
    gp = cells.get("gpio")
    if gp is None:
        return []
    want = _expected_devices(sb.load_subckts())
    got = _drawn_devices(layout, gp)
    bad = []
    for name, w, d in zip(("MOS finger (kind, thick, W, L)", "diode (kind, area)", "resistor L"), want, got):
        if w != d:
            missing = [x for x in w if x not in d or w.count(x) > d.count(x)]
            extra = [x for x in d if x not in w or d.count(x) > w.count(x)]
            bad.append(f"DEV: gpio {name}: netlist has {len(w)}, drawn {len(d)}; "
                       f"undrawn {sorted(set(missing))[:4]}, unexpected {sorted(set(extra))[:4]}")
    return bad


# rule -> (host, cut layers, um): the host must pass the cut by the value on
# one of two adjacent sides at every corner of the cut. The pinned klt deck
# holds li.5 and licon.7 at a zero floor and m1.5 at m1.4's 0.03, so the
# generator checks them.
ADJACENT_ENCLOSURE = {
    "li.5": ("li1", ("licon1",), dev.LI_ENC),
    "m1.5": ("met1", ("mcon",), dev.M1_ENC),
    "licon.7": ("tap", ("licon1", "tap"), dev.TAP_ENC),
}


def under_enclosed_contacts(layout, cell):
    """{rule: cuts} in `cell` (hierarchy flattened) whose host is short on both
    of two adjacent sides of the cut.

    The PDK runset's own formulation of the rule (sky130A_mr.drc, li.5 / m1.5):
    a cut fails where two adjacent edges of it each have less than the rule's
    host enclosure.
    """
    regions = {}

    def region(name):
        if name not in regions:
            regions[name] = db.Region(cell.begin_shapes_rec(layout.layer(*LAYERS[name]))).merged()
        return regions[name]

    out = {}
    for rule, (host, cut, need) in ADJACENT_ENCLOSURE.items():
        cuts = region(cut[0])
        for also in cut[1:]:
            cuts = cuts & region(also)
        under = region(host).edges().enclosing_check(
            cuts.edges(), g.U(need), False, db.Edges.Projection).second_edges()
        corners = under.width_check(1, False, db.Edges.Euclidian, ignore_angle=100.0)
        bad = cuts.interacting(corners.polygons(1))
        if bad.count():
            out[rule] = bad
    return out


def enclosure_checks(layout, cells, params):
    """Findings (strings) where a cut lacks its rule's host enclosure on both of two adjacent sides."""
    bad = []
    for kind, cell in cells.items():
        for rule, cuts in under_enclosed_contacts(layout, cell).items():
            host, _, need = ADJACENT_ENCLOSURE[rule]
            bad.append(f"ENC: {kind} {rule}: {cuts.count()} cuts with less than {need} um of "
                       f"{host} on both of two adjacent sides")
    return bad


# Precision poly resistor rules: published values the pinned klt deck lacks (Magic's
# drc(full) checks them; issue #316, spec/klt-rule-coverage.md). rule -> what must hold:
#   rpm.3  the netlisted model's marker encloses the body   rpm.4  psdm encloses the resistor poly by 0.11
#          by 0.2 um (rpm: res_high_po, urpm: res_xhigh_po; `flavour`: the other one is not on it)
#   rpm.5  npc encloses the resistor poly by 0.095          rpm.7  the marker is 0.2 from unrelated poly
#   rpm.8  poly does not straddle the marker                poly.9 resistor poly is 0.48 from poly, diff, tap
#   terminal  each body end has 2.08 um of terminal in line (Magic's xpc extends 2.16 = licon.1c + li.5,
#            0.08 of it into the body); licon.1b/c the terminal licon is a 0.19 x 2.0 um bar; licon.2c
#            bars sit 0.51 apart; rpm.1h/i at most one bar per 0.69 um of terminal width.
# These are the rules' own numbers, not the drawing's (dev.RES_*): a changed drawing must fail here.
RES_ENCLOSURES = (("rpm.3", "marker", "body", 0.2), ("rpm.4", "psdm", "resistor poly", 0.11),
                  ("rpm.5", "npc", "resistor poly", 0.095))
RES_SEPARATION = {"poly.9": 0.48, "rpm.7": 0.2}
RES_TERMINAL = 2.08
RES_LICON_BAR = (0.19, 2.0)
RES_LICON_GAP = 0.51
RES_WIDTH_PER_BAR = 0.69
# netlist model -> implant marker of its body
RES_MARKERS = {"sky130_fd_pr__res_high_po_1p41": "rpm", "sky130_fd_pr__res_xhigh_po_0p69": "urpm"}


def expected_resistors(kind, subckts):
    """[marker layer] per precision resistor in the netlist of cell `kind` (empty if it has none)."""
    if kind == "gpio":
        devices = sb.flatten(subckts, subckts[PREFIX + kind])
    elif kind in ("vddio", "vdd"):            # the supply cells' resistors are their clamp's
        devices = clamp.clamp_netlist(kind == "vdd").devices
    else:
        devices = []
    return [RES_MARKERS[d.model] for d in devices if d.model in RES_MARKERS]


def resistor_findings(layout, cell, expected):
    """{rule: region or edge pairs} on the precision poly resistors of `cell` (hierarchy flattened).

    `expected` is expected_resistors(): the bodies the cell must hold and their marker.
    Bodies run along x. The body is the poly under 66/13 whether or not a marker covers
    it, the resistor poly that under rpm / urpm, and a terminal the resistor poly off the
    body, grown 0.08 um into the body as Magic's xpc.
    """
    def region(name):
        return db.Region(cell.begin_shapes_rec(layout.layer(*LAYERS[name]))).merged()

    body = (region("res.mark") & region("poly")).merged()
    out = {}
    # one flavour per cell in these netlists
    if len(set(expected)) > 1:
        raise ValueError(f"mixed resistor flavours in one cell: {sorted(set(expected))}")
    if body.count() != len(expected):
        out["body count"] = body if body.count() else db.Region(cell.bbox())
    if body.is_empty() or not expected:
        return out
    want = expected[0]
    wanted = region(want)
    marker = (region("rpm") | region("urpm")).merged()
    rpoly = (region("poly") & marker).merged()

    def bad(rule, found):
        if found is not None and found.count():
            out[rule] = found

    bad("flavour", body & region({"rpm": "urpm", "urpm": "rpm"}[want]))
    around = {"marker": wanted, "body": body, "resistor poly": rpoly}
    for rule, host, what, need in RES_ENCLOSURES:
        host_region = wanted if host == "marker" else region(host)
        bad(rule, around[what].sized(g.U(need)) - host_region)
    bad("rpm.8", rpoly.sized(1) & (region("poly") - rpoly))
    unrelated = region("poly") - rpoly
    near = RES_SEPARATION
    bad("poly.9", rpoly.separation_check(unrelated | region("diff") | region("tap"), g.U(near["poly.9"])))
    bad("rpm.7", marker.separation_check(unrelated, g.U(near["rpm.7"])))
    xpc = ((rpoly - region("res.mark")).sized(g.U(0.08)) & rpoly).merged()
    short = db.Region()
    for q in body.each():
        r = q.bbox()
        for probe in (db.Box(r.right, r.bottom, r.right + g.U(RES_TERMINAL), r.top),
                      db.Box(r.left - g.U(RES_TERMINAL), r.bottom, r.left, r.top)):
            short += db.Region(probe) - rpoly
    bad("terminal", short)
    bars = (region("licon1") & rpoly).merged()
    wrong = db.Region()
    for q in bars.each():
        wh = sorted((q.bbox().width(), q.bbox().height()))
        if not (q.is_box() and wh == sorted(g.U(v) for v in RES_LICON_BAR)):
            wrong += db.Region(q)
    bad("licon.1b/c", wrong)
    bad("licon.2c", bars.space_check(g.U(RES_LICON_GAP), False, db.Region.Euclidian))
    crowded = db.Region()
    for t in xpc.each():
        width = t.bbox().height() * g.DBU
        if (bars & db.Region(t)).merged().count() > max(1, int(width / RES_WIDTH_PER_BAR + 0.5)):
            crowded += db.Region(t)
    bad("rpm.1h/i", crowded)
    return out


def resistor_checks(layout, cells, params):
    """Findings (strings) where a precision poly resistor breaks a rule the pinned klt deck lacks."""
    bad, subckts = [], sb.load_subckts()
    for kind, cell in cells.items():
        for rule, found in sorted(resistor_findings(layout, cell, expected_resistors(kind, subckts)).items()):
            bad.append(f"RES: {kind} {rule}: {found.count()} regions")
    return bad


def ring_wells(layout, top):
    """[(net, polygon)] for every n-well drawn under `top`, in top's frame, as drawn.

    The net comes from the generator's own record, never from the drawing: a
    drawn n-well takes the net of the record it overlaps, a sky130_blocks group
    well's entry in WELLS (the body net it was drawn for) or a CELL_WELLS entry.
    A well overlapping no record has net None.
    """
    out = []
    it = top.begin_shapes_rec(layout.layer(*LAYERS["nwell"]))
    while not it.at_end():
        shape, name = it.shape().polygon, layout.cell(it.cell_index()).name
        record = [(n, db.Region(w)) for n, w in CELL_WELLS.get(name, ())]
        record += [(body, db.Region(g.box(*wb))) for body, wb in sb.WELLS.get(name, ())]
        net = next((n for n, w in record if (w & db.Region(shape)).count()), None)
        out.append((net, shape.transformed(it.trans())))
        it.next()
    return out


def well_checks(layout, top):
    """Findings (strings) on the n-wells of the assembled ring `top`, read from the drawn nwell and hvi.

    hvnwell.8: an n-well under hvi keeps sky130_blocks.GAP_HV_WELL from every other n-well. The rule asks
    that of wells on different nets; Magic and the PDK's KLayout deck read no nets, so the
    check does not either. And every drawn n-well must overlap a record with its net.
    """
    wells = ring_wells(layout, top)
    at = lambda b: (f"({b.left * g.DBU:.3f}, {b.bottom * g.DBU:.3f})-"     # noqa: E731
                    f"({b.right * g.DBU:.3f}, {b.top * g.DBU:.3f}) um")
    bad = []
    lost = [p.bbox() for net, p in wells if net is None]
    if lost:
        bad.append(f"WELL: {len(lost)} n-well shape(s) on the ring with no net on record, e.g. at {at(lost[0])}")
    everything = db.Region()
    everything.insert([p for _, p in wells])
    everything = everything.merged()
    hvi = db.Region(top.begin_shapes_rec(layout.layer(*LAYERS["hvi"]))).merged()
    under = {}
    for net, p in wells:
        if (db.Region(p) & hvi).count():
            under.setdefault(net, db.Region()).insert(p)
    off = {}
    for net, region in under.items():
        # one well at a time: a check against a region holding the well itself reports nothing
        for s in region.merged().each():
            near = db.Region(s).separation_check(everything.not_interacting(db.Region(s)), g.U(sb.GAP_HV_WELL))
            if near.count():
                off.setdefault(net, [0, near.bbox()])[0] += 1
    for net, (count, where) in off.items():
        bad.append(f"WELL: hvnwell.8: {count} n-well(s) under hvi on {net or 'an unrecorded net'} closer than "
                   f"{sb.GAP_HV_WELL} um to another well, e.g. at {at(where)}")
    return bad


def mask_layers(params):
    """(name, layer-name, band) for every continuous conductor of the ring."""
    rails = [(n, params["rail_layers"][n], RAIL_BANDS[n]) for n in RAIL_BANDS]
    return rails + [("PSTRIP", "li1", PSTRIP), ("NSTRIP", "li1", NSTRIP),
                    ("PTAP", "tap", PSTRIP), ("NTAP", "tap", NSTRIP)] + [
        (layer.upper(), layer, band) for layer, band in GUARD_BANDS
        if layer in GAP_ONLY_LAYERS]
