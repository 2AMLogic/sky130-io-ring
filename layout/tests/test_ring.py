#!/usr/bin/env python3
"""Seam, rail-continuity and spec-value tests for the ring generator.

Each defect test seeds one fault into a good build and requires self_check to
name it; the good build must report nothing. Needs `klayout` (pip), no PDK.

  python3 layout/tests/test_ring.py
"""
import sys
import tempfile
import types
import unittest
from contextlib import contextmanager
from pathlib import Path
from unittest import mock

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
import gen_ring as G  # noqa: E402
import ringgeom as g  # noqa: E402
import chanroute as cr  # noqa: E402
import netlist_read as nr  # noqa: E402
import sky130_blocks as sb  # noqa: E402
import sky130_cells as T  # noqa: E402
import klayout.db as db  # noqa: E402


def build():
    p = G.spec_params()
    p["depth"] = T.DEPTH
    layout, cells, top, size, placed = G.build_layout(T, p)
    return p, layout, cells, top, size, placed


def check(p, layout, cells, top, size, placed):
    return G.self_check(T, p, layout, cells, top, size, placed)


class Spec(unittest.TestCase):
    def test_values_come_from_spec(self):
        p = G.spec_params()
        self.assertEqual(p["pitch"], 80)
        self.assertEqual(p["rail_layers"], {"VSS": "met5", "VDDIO": "met4", "VDD": "met3"})
        self.assertEqual(p["fillers"], [1, 5, 10, 20])
        self.assertEqual(p["grid"], 0.005)
        self.assertLessEqual(T.DEPTH, p["depth_max"])

    def test_fill_composition(self):
        for n in (0, 1, 4, 37, 99, 437 - 400):
            self.assertEqual(sum(G.compose_fill(n, [1, 5, 10, 20])), n)
        with self.assertRaises(ValueError):
            G.compose_fill(3, [5, 20])


class Good(unittest.TestCase):
    def test_pad_connected_banks_are_ringed(self):
        """LU.4: driver, pull pair and ESD diodes each sit in an n and a p annulus; the count is the tech's."""
        for sub in ("gpio_drv", "gpio_pulls", "gpio_esd"):
            self.assertEqual(sb.GUARDED["sky130_ioring_" + sub], {"n": "VSS", "p": "VDDIO"}, sub)
        self.assertEqual(T.GUARD_RINGS["gpio"], 6)
        p, layout, cells, *_ = build()
        tap = db.Region(cells["gpio"].begin_shapes_rec(layout.layer(*T.LAYERS["tap"]))).merged()
        self.assertEqual(len([r for r in tap.each() if r.holes() == 1]), T.GUARD_RINGS["gpio"])

    def test_unringed_groups_have_a_tap_within_span(self):
        """LU.2: consecutive taps of an unringed group are at most TAP_SPAN of unit width apart."""
        units = [sb.dev.mos("n", False, 1.5, 0.15, 1, ("a", "b", "c", "VSS")) for _ in range(14)]
        (grp,) = sb._make_groups("n", units, None)
        span, taps = 0.0, 0
        for u in grp.units:
            if u.kind.startswith("tap"):
                taps, span = taps + 1, 0.0
            else:
                span += u.w + sb.GAP_UNIT
                self.assertLessEqual(span - sb.GAP_UNIT, sb.TAP_SPAN)
        self.assertGreaterEqual(taps, 3)

    def test_clean_build_has_no_findings(self):
        self.assertEqual(check(*build()), [])

    def test_corner_nwell_encloses_guard_tap(self):
        _, layout, cells, *_ = build()
        corner = cells["corner"]

        def region(layer):
            return db.Region(corner.begin_shapes_rec(layout.layer(*T.LAYERS[layer])))

        ntap = region("tap") & region("nsdm")
        self.assertEqual(ntap.count(), 1)
        self.assertTrue((ntap.sized(g.U(0.18)) - region("nwell")).is_empty())

    def test_close_first_set_present(self):
        seq = G.side_sequence(build()[0])
        for k in ("gpio", "vddio", "vss"):
            self.assertIn(k, seq)

    def test_clamp_devices_at_netlist_wlm(self):
        """vddio / vdd draw every clamp device at netlist W / L / m (finger for finger)."""
        p, layout, cells, *_ = build()
        for kind, core in (("vddio", False), ("vdd", True)):
            self.assertEqual(clamp_drawn(layout, cells[kind]), clamp_expected(core), kind)

    def test_every_cell_labels_each_rail_band(self):
        """Every edge cell names each rail band on the rail's label layer.

        A device body resolves only to a named net: with the gpio cell's rails
        unlabelled klt reported 106 bodies unverified (klayout-tools#4361), and
        the supply cells still drew only their own pad net, leaving the vdd
        clamp's 815 bodies unverified.
        """
        p, layout, cells, *_ = build()
        for kind, cell in cells.items():
            if kind == "corner":
                continue
            for net, (b0, b1) in T.RAIL_BANDS.items():
                layer = layout.layer(*T.LAYERS[p["rail_layers"][net] + ".label"])
                hits = [s.text for s in cell.shapes(layer).each()
                        if s.is_text() and s.text.string == net
                        and g.U(b0) <= s.text.y <= g.U(b1)]
                self.assertTrue(hits, f"{kind}: no {net} label inside its rail band")

    def test_erc_spec_lists_the_vdd_clamp_wells(self):
        """signoff/erc-supply-spec.json names the four VDD-tied clamp n-wells as boxes (among others)."""
        import json
        spec = json.loads((HERE.parents[1] / "signoff" / "erc-supply-spec.json").read_text())
        tie = {t["name"]: t for t in spec["ties"]}["ntap_vdd"]
        p, layout, cells, top, *_ = build()
        nwell = layout.layer(*T.LAYERS["nwell"])
        got = set()
        for inst in top.each_inst():
            if inst.cell_index != cells["vdd"].cell_index():
                continue
            for q in db.Region(inst.cell.begin_shapes_rec(nwell)).merged().each():
                b = q.bbox().transformed(inst.trans)
                if max(b.width(), b.height()) < g.U(20):     # the clamp well, not the 80 x 24 guard well
                    got.add(tuple(round(v * layout.dbu, 3) for v in (b.left, b.bottom, b.right, b.top)))
        self.assertEqual(len(got), 4)
        self.assertLessEqual(got, {tuple(round(v, 3) for v in b) for b in tie["well_requires_boxes"]})

    def test_erc_spec_matches_the_generator_record(self):
        """The spec's VDD-well boxes are what signoff/gen_erc_spec.py derives now."""
        import json
        sys.path.insert(0, str(HERE.parents[1] / "signoff"))
        import gen_erc_spec
        path = HERE.parents[1] / "signoff" / "erc-supply-spec.json"
        spec = json.loads(path.read_text())
        wells, cores = gen_erc_spec.ring_boxes()
        self.assertEqual(len(wells), 7 * len(cores))
        self.assertEqual(gen_erc_spec.refreshed(spec, wells, cores), spec)

    def test_wells_of_thick_oxide_groups_are_under_hvi(self):
        """Every VDDIO group well is enclosed by hvi: the thick-oxide groups', and the ESD diodes'
        since XDP and XDLP are diode_pd2nw_11v0, whose anode sits under the marker (nwell.11)."""
        p, layout, cells, *_ = build()
        hvi = db.Region(cells["gpio"].begin_shapes_rec(layout.layer(*T.LAYERS["hvi"]))).merged()
        marked, bare = {}, {}
        for name, body, b in wells_in(layout, cells["gpio"]):
            if body != "VDDIO":
                continue
            (marked if (db.Region(b) & hvi).count() else bare)[name] = b
        self.assertEqual(bare, {})
        self.assertEqual(sorted(marked), ["sky130_ioring_gpio_drv", "sky130_ioring_gpio_esd",
                                          "sky130_ioring_gpio_ls", "sky130_ioring_gpio_pulls",
                                          "sky130_ioring_gpio_rcv"])
        for b in marked.values():
            self.assertTrue((db.Region(b) - hvi).is_empty(), "a marked well is not enclosed by hvi")

    def test_esd_well_is_marked_and_keeps_the_hv_gap(self):
        """The ESD diodes' well is under hvi and sits GAP_HV_WELL from the driver's, as hvnwell.8 asks
        of a marked well; both are on VDDIO, and Magic reads no nets, so neither does the check."""
        p, layout, cells, *_ = build()
        hvi = db.Region(cells["gpio"].begin_shapes_rec(layout.layer(*T.LAYERS["hvi"]))).merged()
        w = {name: b for name, body, b in wells_in(layout, cells["gpio"])
             if name in ("sky130_ioring_gpio_esd", "sky130_ioring_gpio_drv") and body == "VDDIO"}
        esd, drv = w["sky130_ioring_gpio_esd"], w["sky130_ioring_gpio_drv"]
        for b in (esd, drv):
            self.assertTrue((db.Region(b) - hvi).is_empty(), "a marked well is not enclosed by hvi")
        gap = min(abs(esd.left - drv.right), abs(drv.left - esd.right))
        self.assertEqual(round(gap * g.DBU, 3), sb.GAP_HV_WELL)

    def test_hvi_over_vdd_wells_is_the_receiver_pfet_only(self):
        """Of the VDD wells only the receiver's thick-oxide XMP4 well (pfet_g5v0d10v5, body VDD)
        lies under hvi, and it is enclosed. The ESD diodes' VDDIO well lies under it too, by its
        own flavour (diode_pd2nw_11v0), so hvi no longer separates the VDDIO wells from the VDD ones."""
        p, layout, cells, *_ = build()
        hvi = db.Region(cells["gpio"].begin_shapes_rec(layout.layer(*T.LAYERS["hvi"]))).merged()
        under = [(name, b) for name, body, b in wells_in(layout, cells["gpio"])
                 if body == "VDD" and (db.Region(b) & hvi).count()]
        self.assertEqual([name for name, _ in under], ["sky130_ioring_gpio_rcv"])
        self.assertTrue((db.Region(under[0][1]) - hvi).is_empty(), "XMP4's well is not enclosed by hvi")
        esd = [b for name, body, b in wells_in(layout, cells["gpio"]) if name == "sky130_ioring_gpio_esd"]
        self.assertEqual(len(esd), 1)
        self.assertTrue((db.Region(esd[0]) - hvi).is_empty(), "the ESD diodes' well is not enclosed by hvi")

    def test_met1_keeps_its_spacing(self):
        """m1.2 (0.14 um): no two met1 figures in a cell are closer than the rule once
        connected metal is merged. The channel router lands a via for a drop 0.26 um or
        more from the last via of its net, so two drops of one net that are neither
        merged nor 0.48 um apart (0.34 um landings) break the rule; a low and a high
        port of one net count, not only two ports of a row."""
        p, layout, cells, *_ = build()
        for kind, cell in cells.items():
            with self.subTest(cell=kind):
                met1 = db.Region(cell.begin_shapes_rec(layout.layer(*T.LAYERS["met1"]))).merged()
                self.assertEqual(met1.space_check(g.U(0.14)).count(), 0)

    def test_reproducible_bytes(self):
        with tempfile.TemporaryDirectory() as a, tempfile.TemporaryDirectory() as b:
            ra, _, _ = G.generate(a, T)
            rb, _, _ = G.generate(b, T)
            self.assertEqual(G.sha256_file(ra), G.sha256_file(rb))

    def test_edge_nwell_encloses_guard_tap(self):
        """difftap.10: every edge cell's n+ guard tap has NWELL_ENDCAP of n-well past both ends."""
        p, layout, cells, *_ = build()
        for kind, cell in cells.items():
            if kind == "corner":
                continue
            with self.subTest(cell=kind):
                def region(layer):
                    return db.Region(cell.begin_shapes_rec(layout.layer(*T.LAYERS[layer])))
                w = G.kind_width(kind, p)
                band = db.Region(g.box(-1, T.NSTRIP[0] - 1, w + 1, T.NSTRIP[1] + 1))
                tap = region("tap") & region("nsdm") & band
                self.assertEqual(tap.count(), 1)
                self.assertTrue((tap.sized(g.U(T.NWELL_ENDCAP)) - region("nwell")).is_empty())

    def test_edge_cells_declare_their_placement_frame(self):
        """Each edge cell draws a prBoundary equal to its nominal frame, so a tiler pitches it
        at that width and not at the wider bbox the Nwell end caps give it."""
        p, layout, cells, *_ = build()
        for kind, cell in cells.items():
            if kind == "corner":
                continue
            with self.subTest(cell=kind):
                frame = db.Region(g.box(0, 0, G.kind_width(kind, p), T.DEPTH))
                drawn = db.Region(cell.shapes(layout.layer(*T.LAYERS["prBoundary"])))
                self.assertTrue((drawn ^ frame).is_empty())

    def test_caps_add_nothing_to_the_ring(self):
        """Each Nwell end cap lies inside its neighbour's band: on every layer the assembled
        ring is the same layout as one built without the caps."""
        def flattened(builder):
            _, layout, _, top, *_ = builder()
            top.flatten(True)
            return {(layout.get_info(li).layer, layout.get_info(li).datatype):
                    db.Region(top.shapes(li)).merged() for li in layout.layer_indexes()}
        with mock.patch.object(T, "_edge_nwell_caps", lambda w: ()):
            bare = flattened(build)
        capped = flattened(build)
        self.assertEqual(sorted(capped), sorted(bare))
        for name, region in capped.items():
            with self.subTest(layer=name):
                self.assertTrue((region ^ bare[name]).is_empty())


class Router(unittest.TestCase):
    def test_same_net_columns_across_the_channel(self):
        """A low and a high port of one net land vias on the same track: 0.34 um apart
        their landings neither merge nor clear met1.2, so the router must treat the pair
        like two ports of one row."""
        low = [cr.Port("A", 10.0, 1.0, "li"), cr.Port("B", 12.0, 1.0, "li")]
        same = (sb.DROP_W, sb.VIA_PAD + sb.M1_SPACE)
        for x, conflict in ((10.25, False), (10.35, True), (10.47, True), (10.48, False)):
            with self.subTest(high_x=x):
                high = [cr.Port("A", x, 9.0, "li")]
                self.assertEqual(bool(cr.same_net_column_conflicts(low, high, same)), conflict)
        self.assertEqual(cr.same_net_column_conflicts(low, [cr.Port("C", 10.35, 9.0, "li")], same), [])


class RowWells(unittest.TestCase):
    """hvnwell.8 between two neighbours of a row is asked of the wells' reach from the row's outer edge."""

    def test_band_runs_inward_from_the_rows_outer_edge(self):
        """A mirrored (p) row draws a group's frame, and places a child instance mirrored at the
        row's outer edge, with the item's own y running inward: _row_wells reads each in its own
        frame, where that y already is the band."""
        layout = db.Layout()
        layout.dbu = g.DBU
        cell = layout.create_cell("probe")
        y_outer = 50.0

        def band(wells):
            """(y0, y1) um of the first well _row_wells reports for an item."""
            return [round(v, 3) for v in wells[0][2][1::2]]

        unit = sb.dev.mos("p", True, 1.5, 0.15, 1, ("a", "b", "c", "VDDIO"))
        (grp,) = sb._make_groups("p", [unit], None)
        with mock.patch.dict(sb.WELLS):
            (_, _, drawn), = sb._draw_group(layout, cell, grp, 0.0, y_outer, True)
        self.assertEqual(band(sb._row_wells(grp)),
                         [round(y_outer - v * g.DBU, 3) for v in (drawn.top, drawn.bottom)])
        child = sb.Built(None, 12.0, 30.0, {}, {}, [("VDDIO", True, g.box(0, 1.0, 12.0, 9.0))])
        inst = sb._Inst(child, nr.Call("X1", [], "sub"), [])
        placed = child.wells[0][2].transformed(db.Trans(0, True, g.U(3.0), g.U(y_outer)))
        self.assertEqual(band(sb._row_wells(inst)),
                         [round(y_outer - v * g.DBU, 3) for v in (placed.top, placed.bottom)])

    def test_gap_follows_the_placed_wells_of_a_flipped_row(self):
        """A child instance in a mirrored (p) row whose well is not flush with the row's outer edge
        gets the gap its placed geometry asks for: GAP_HV_WELL where the two wells' y-extents in
        the row meet, the plain item gap where they are clear of each other."""
        for well, gap in (((3.0, 12.0), sb.GAP_HV_WELL), ((26.0, 34.0), sb.GAP_ITEM)):
            with self.subTest(second_well=well):
                parent = p_row_block(("A", 12.0, 30.0, (1.0, 9.0)), ("B", 12.0, 60.0, well))
                (_, _, a), (_, _, b) = parent.wells
                self.assertEqual(round((b.left - a.right) * g.DBU, 3), gap)


class Defects(unittest.TestCase):
    def assert_flags(self, mutate, needle):
        state = build()
        mutate(*state)
        found = check(*state)
        self.assertTrue(any(needle in f for f in found), f"{needle!r} not in {found}")

    def test_rail_gap_in_a_cell(self):
        def cut(p, layout, cells, *_):
            li = layout.layer(*T.LAYERS["met4"])
            c = cells["vss"]
            replace(c, li, db.Region(c.shapes(li)) - db.Region(g.box(30, 25, 35, 45)))
        self.assert_flags(cut, "VDDIO")

    def test_rail_on_wrong_y_extent(self):
        def shift(p, layout, cells, *_):
            li = layout.layer(*T.LAYERS["met3"])
            c = cells["gpio"]
            c.shapes(li).clear()
            c.shapes(li).insert(g.box(0, 52, 80, 64))
        self.assert_flags(shift, "VDD")

    def test_instances_overlap(self):
        def overlap(p, layout, cells, top, size, placed):
            placed.append(("gpio", db.Box(g.U(100), 0, g.U(180), g.U(10))))
        self.assert_flags(overlap, "overlap")

    def test_off_grid_vertex(self):
        def off(p, layout, cells, *_):
            cells["fill_5"].shapes(layout.layer(*T.LAYERS["met1"])).insert(db.Box(0, 0, 1001, 1000))
        self.assert_flags(off, "off the manufacturing grid")

    def test_non_45_degree_edge(self):
        def bevel(p, layout, cells, *_):
            pts = [db.Point(0, 0), db.Point(g.U(10), 0), db.Point(g.U(10), g.U(3))]
            cells["fill_5"].shapes(layout.layer(*T.LAYERS["met1"])).insert(db.Polygon(pts))
        self.assert_flags(bevel, "45/90")

    def test_edge_frame_rejects_excess_at_the_seam(self):
        """CELL.2/8: only the two Nwell end caps may cross an edge cell's frame."""
        for layer, x0, x1, y in (("met4", 80, 80.18, 36), ("met5", -0.18, 0, 15),
                                 ("nwell", 80.18, 80.36, 24), ("nwell", 80, 80.18, 60)):
            with self.subTest(layer=layer, box=(x0, y, x1, y + 1)):
                def spill(p, layout, cells, *_):
                    shapes = cells["vddio"].shapes(layout.layer(*T.LAYERS[layer]))
                    shapes.insert(g.box(x0, y, x1, y + 1))
                self.assert_flags(spill, "CELL.2/8")

    def test_open_guard_ring(self):
        """LU.1: a ring cut open in any pad-connected bank, not only the driver, is named."""
        for sname in sb.GUARDED:
            with self.subTest(block=sname):
                self.assert_flags(lambda p, layout, *_, s=sname: cut_ring(layout, s), "LU.1")

    def test_implant_band_gap_at_the_corner_seam(self):
        """CELL.8 catches a full-width implant gap where a corner meets an edge cell."""
        bands = dict(T.GUARD_BANDS)
        for layer in ("psdm", "nsdm"):
            with self.subTest(layer=layer):
                state = build()
                _, layout, cells, *_ = state
                corner = cells["corner"]
                li = layout.layer(*T.LAYERS[layer])
                b0, b1 = bands[layer]
                cut = db.Region(g.box(T.DEPTH - 2, b0, T.DEPTH, b1))
                replace(corner, li, db.Region(corner.shapes(li)) - cut)
                self.assertIn(f"CELL.8: {layer.upper()} ({layer}) is not continuous around the ring",
                              check(*state))

    def test_cell_too_deep(self):
        def deep(p, layout, cells, *_):
            cells["vss"].shapes(layout.layer(*T.LAYERS["met5"])).insert(g.box(0, 190, 10, 201))
        self.assert_flags(deep, "CELL.3")

    def test_corner_frame_rejects_excess_at_the_seam(self):
        for layer, y in (("met4", 36), ("nwell", 60)):
            with self.subTest(layer=layer):
                def spill(p, layout, cells, *_):
                    cells["corner"].shapes(layout.layer(*T.LAYERS[layer])).insert(
                        g.box(T.DEPTH, y, T.DEPTH + 0.18, y + 1))
                self.assert_flags(spill, "CELL.7")

    def test_contact_without_enclosure_on_two_adjacent_sides(self):
        """li.5 / m1.5 / licon.7: a host pulled back on both sides of a cut's corner is named."""
        def short_li1(p, layout, *_):
            return edit_boxes(layout, "sky130_ioring_gpio_drv", "li1",
                              lambda b: b.width() == g.U(sb.dev.LI_W) and b.height() > b.width(),
                              lambda b: db.Box(b.left, b.bottom, b.right, b.top - g.U(0.03)))

        def short_met1(p, layout, *_):
            return edit_boxes(layout, "sky130_ioring_gpio_logic", "met1",
                              lambda b: b.width() == g.U(sb.DROP_W) and b.height() > b.width(),
                              lambda b: db.Box(b.left + g.U(0.015), b.bottom + g.U(0.015),
                                               b.right - g.U(0.015), b.top))

        def short_tap(p, layout, *_):
            h = g.U(T.clamp.TAP_Y[1] - T.clamp.TAP_Y[0])
            return edit_boxes(layout, "sky130_ioring_vddio", "tap",
                              lambda b: b.height() == h and b.width() > h,
                              lambda b: db.Box(b.left + g.U(0.01), b.bottom, b.right - g.U(0.01), b.top))

        for rule, mutate in (("li.5", short_li1), ("m1.5", short_met1), ("licon.7", short_tap)):
            with self.subTest(rule=rule):
                state = build()
                self.assertTrue(mutate(*state), "the seeded defect changed nothing")
                found = check(*state)
                self.assertTrue(any("ENC:" in f and rule in f for f in found), f"{rule!r} not in {found}")

    def test_hv_well_too_close_to_another_well(self):
        """hvnwell.8: an n-well under hvi closer than 2.0 um to another well is named, on
        another net (the level shifter's VDD well against its VDDIO well) or the same net
        (the ESD diodes' well against the driver's, both marked and both on VDDIO: the pair
        Magic reports without nets)."""
        def near_vddio(p, layout, *_):
            return edit_boxes(layout, "sky130_ioring_gpio_ls", "nwell",
                              lambda b: b.width() == g.U(4.5),
                              lambda b: db.Box(b.left - g.U(0.2), b.bottom, b.right, b.top))

        def near_driver(p, layout, *_):
            return edit_boxes(layout, "sky130_ioring_gpio_esd", "nwell",
                              lambda b: b.width() > g.U(30),
                              lambda b: db.Box(b.left - g.U(0.4), b.bottom, b.right, b.top))

        for mutate in (near_vddio, near_driver):
            with self.subTest(case=mutate.__name__):
                state = build()
                self.assertTrue(mutate(*state), "the seeded defect changed nothing")
                found = check(*state)
                self.assertTrue(any("WELL:" in f and "hvnwell.8" in f and "VDDIO" in f for f in found),
                                f"hvnwell.8 not in {found}")

    def test_nwell_without_a_net_on_record(self):
        """A drawn n-well that no generator record names is itself a finding: the spacing
        check reads each well's net from the record, never from the drawing."""
        def stray(p, layout, cells, *_):
            cells["vss"].shapes(layout.layer(*T.LAYERS["nwell"])).insert(g.box(70, 150, 74, 154))
        self.assert_flags(stray, "WELL:")

    def test_hv_well_hidden_inside_a_corner_wells_frame(self):
        """A marked well in the empty interior of the corner's L-band well, within 2.0 um of the
        drawn L, is named: the corner well is measured as its L, not as the square around it."""
        for b in ((49.0, 119.5, 53.0, 123.5), (119.5, 49.0, 123.5, 53.0)):
            with self.subTest(well=b):
                state = build()
                _, layout, cells, *_ = state
                with seeded_well(layout, cells["corner"], b):
                    found = check(*state)
                self.assertTrue(any("WELL: hvnwell.8" in f for f in found), f"hvnwell.8 not in {found}")

    def test_marked_well_near_a_corner_wells_frame_but_not_its_band(self):
        """A marked well at the chamfered outer corner, within 2.0 um of the corner well's frame
        but 3.5 um from the drawn L, is no finding."""
        state = build()
        _, layout, cells, *_ = state
        with seeded_well(layout, cells["corner"], (20.0, 20.0, 23.5, 23.5)):
            self.assertEqual(check(*state), [])


def replace(cell, li, region):
    """Swap one cell's own shapes on layer index `li` for `region`."""
    cell.shapes(li).clear()
    cell.shapes(li).insert(region)


@contextmanager
def seeded_well(layout, cell, b, net="VDDIO"):
    """A marked (under hvi) n-well box `b` (um) among `cell`'s own shapes, its net on record for the block."""
    added = [cell.shapes(layout.layer(*T.LAYERS[layer])).insert(g.box(*b)) for layer in ("nwell", "hvi")]
    saved = T.CELL_WELLS.get(cell.name)
    T.CELL_WELLS[cell.name] = list(saved or ()) + [(net, g.box(*b))]
    try:
        yield
    finally:
        for s in added:
            cell.shapes(s.layer).erase(s)
        if saved is None:
            del T.CELL_WELLS[cell.name]
        else:
            T.CELL_WELLS[cell.name] = saved


def p_row_block(*children):
    """A block whose mirrored (p) row holds one child cell per (name, w, h, (y0, y1)), each drawn
    with one thick-oxide VDDIO well spanning its width at that y; returns the block's Built."""
    layout = db.Layout()
    layout.dbu = g.DBU
    ctx = types.SimpleNamespace(layout=layout, subckts={}, blocks={}, block_args={})
    calls = []
    for name, w, h, (y0, y1) in children:
        cell = layout.create_cell(name)
        ctx.blocks[name] = sb.Built(cell, w, h, {"b": w / 2}, {}, [("VDDIO", True, g.box(0, y0, w, y1))])
        ctx.subckts[name] = nr.Subckt(name, ["b"], [], [])
        calls.append(nr.Call(name, ["VDDIO"], name))
    ctx.subckts["parent"] = nr.Subckt("parent", [], [], calls)
    return sb.build_block(ctx, "parent", inline=False, assign={c.name: ("p", i) for i, c in enumerate(calls)})


def cut_ring(layout, cellname):
    """Cut a 0.6 um slab through the left arm of the first closed tap annulus of a cell."""
    cell = layout.cell(cellname)
    li = layout.layer(*T.LAYERS["tap"])
    ring = [r for r in db.Region(cell.shapes(li)).merged().each() if r.holes() == 1][0]
    b = ring.bbox()
    cut = g.box(b.left * g.DBU - 1, (b.bottom + b.top) / 2 * g.DBU - 0.3,
                b.left * g.DBU + 1, (b.bottom + b.top) / 2 * g.DBU + 0.3)
    replace(cell, li, db.Region(cell.shapes(li)) - db.Region(cut))


def wells_in(layout, cell):
    """[(cell name, body net, box)] of every group well drawn in or below `cell`, in `cell`'s frame.

    WELLS keeps what earlier builds appended, so a well is listed once.
    """
    out = {}

    def walk(c, t):
        for body, (x0, y0, x1, y1) in sb.WELLS.get(c.name, ()):
            b = g.box(x0, y0, x1, y1).transformed(t)
            out[(c.name, body, b.left, b.bottom, b.right, b.top)] = (c.name, body, b)
        for inst in c.each_inst():
            walk(layout.cell(inst.cell_index), t * inst.trans)
    walk(cell, db.Trans())
    return [out[k] for k in sorted(out)]


def gates(layout, cellname):
    """Every poly-over-diff gate rectangle drawn in (or below) the named cell."""
    cell = layout.cell(cellname)
    poly = db.Region(cell.begin_shapes_rec(layout.layer(*T.LAYERS["poly"]))).merged()
    diff = db.Region(cell.begin_shapes_rec(layout.layer(*T.LAYERS["diff"]))).merged()
    return list((poly & diff).each())


def erase(layout, cellname, layer, keep_if):
    """Drop, from one cell's own shapes on `layer`, the boxes for which keep_if(box) is false."""
    cell = layout.cell(cellname)
    li = layout.layer(*T.LAYERS[layer])
    kept = [s.box for s in cell.shapes(li).each() if s.is_box() and keep_if(s.box)]
    n = cell.shapes(li).size()
    cell.shapes(li).clear()
    for b in kept:
        cell.shapes(li).insert(b)
    return n - len(kept)


def edit_boxes(layout, cellname, layer, pick, new_box):
    """Replace, among one cell's own boxes on `layer`, each box `pick` accepts by `new_box(box)`.

    Returns how many boxes changed.
    """
    cell = layout.cell(cellname)
    li = layout.layer(*T.LAYERS[layer])
    old = [s.box for s in cell.shapes(li).each()]
    new = [new_box(b) if pick(b) else b for b in old]
    cell.shapes(li).clear()
    for b in new:
        cell.shapes(li).insert(b)
    return sum(1 for a, b in zip(old, new) if a != b)


class Devices(unittest.TestCase):
    """The drawn gpio devices must be the netlists' devices, finger for finger."""

    def assert_flags(self, mutate, needle="DEV:"):
        state = build()
        self.assertTrue(mutate(*state), "the seeded defect changed nothing")
        found = check(*state)
        self.assertTrue(any(needle in f for f in found), f"{needle!r} not in {found}")

    def test_census_counts_every_finger(self):
        p, layout, cells, *_ = build()
        want, _, _ = T._expected_devices(T.sb.load_subckts())
        got, _, _ = T._drawn_devices(layout, cells["gpio"])
        self.assertEqual(want, got)
        # 20 + 10 driver fingers of W=5 L=0.5 are part of it (gpio_drv: m=20 and m=10)
        self.assertEqual(got.count(("p", True, 5.0, 0.5)), 20)
        self.assertEqual(got.count(("n", True, 5.0, 0.5)), 10)

    def test_missing_gate_finger(self):
        def cut(p, layout, *_):
            one = gates(layout, "sky130_ioring_gpio_drv")[0].bbox()
            return erase(layout, "sky130_ioring_gpio_drv", "poly",
                         lambda b: not (b.left == one.left and b.bottom <= one.bottom and b.top >= one.top))
        self.assert_flags(cut)

    def test_wrong_gate_width(self):
        def thin(p, layout, *_):
            cell = layout.cell("sky130_ioring_gpio_pulls")
            li = layout.layer(*T.LAYERS["diff"])
            before = db.Region(cell.shapes(li)).area()
            reg = db.Region(cell.shapes(li)) - db.Region(db.Box(-10**7, g.U(2.0), 10**7, 10**7))
            replace(cell, li, reg)
            return before - reg.area()
        self.assert_flags(thin)

    def test_pmos_without_nwell(self):
        def drop(p, layout, *_):
            return erase(layout, "sky130_ioring_gpio_ls", "nwell", lambda b: False)
        self.assert_flags(drop)

    def test_thick_device_without_hvi(self):
        def drop(p, layout, *_):
            return erase(layout, "sky130_ioring_gpio_rcv", "hvi", lambda b: False)
        self.assert_flags(drop)

    def test_esd_diode_without_hvi(self):
        """The 11 V pd2nw diode's anode sits under hvi or the deck extracts the 5.5 V device against
        an 11 V reference: the diode census reads the flavour from the marker, as the MOS one does."""
        def drop(p, layout, *_):
            return erase(layout, "sky130_ioring_gpio_esd", "hvi", lambda b: False)
        self.assert_flags(drop)

    def test_missing_diode_marker(self):
        def drop(p, layout, *_):
            cell = layout.cell("sky130_ioring_gpio_esd")
            li = layout.layer(*T.LAYERS["diode.mark"])
            first = next(cell.shapes(li).each())
            cell.shapes(li).erase(first)
            return 1
        self.assert_flags(drop)

    def test_missing_resistor_marker(self):
        def drop(p, layout, *_):
            return erase(layout, "sky130_ioring_gpio_esd", "res.mark", lambda b: False)
        self.assert_flags(drop)


class Resistors(unittest.TestCase):
    """Precision poly resistors: the published rpm / poly.9 / terminal rules Magic checks and the deck lacks."""

    def assert_res(self, mutate, *needles):
        state = build()
        self.assertTrue(mutate(*state), "the seeded defect changed nothing")
        found = [f for f in check(*state) if f.startswith("RES:")]
        for needle in needles:
            self.assertTrue(any(needle in f for f in found), f"{needle!r} not in {found}")

    def test_every_resistor_keeps_its_rules(self):
        _, layout, cells, *_ = build()
        subckts = T.sb.load_subckts()
        # one 1.41 um body in the gpio esd block, two 0.69 um bars in each clamp
        for kind, want in (("gpio", ["rpm"]), ("vddio", ["urpm"] * 2), ("vdd", ["urpm"] * 2)):
            with self.subTest(cell=kind):
                self.assertEqual(T.expected_resistors(kind, subckts), want)
        for kind, cell in cells.items():
            with self.subTest(cell=kind):
                self.assertEqual(T.resistor_findings(layout, cell, T.expected_resistors(kind, subckts)), {})

    def test_bars_drawn_too_close(self):
        """licon.2c: the 0.51 um limit does not follow the drawing's pitch."""
        with mock.patch.object(T.dev, "RES_BAR_PITCH", 0.60):
            found = check(*build())
        self.assertIn("RES: gpio licon.2c: 2 regions", found)

    def test_bars_drawn_too_short(self):
        """licon.1c: nor does the bar's size follow the drawing's."""
        with mock.patch.object(T.dev, "RES_BAR", (0.19, 1.8)):
            found = check(*build())
        for kind in ("gpio", "vddio", "vdd"):
            self.assertTrue(any(f.startswith(f"RES: {kind} licon.1b/c") for f in found), found)

    def test_missing_marker(self):
        """rpm.3: a body whose marker is gone is still a body."""
        def drop(p, layout, *_):
            return erase(layout, "sky130_ioring_vddio", "urpm", lambda b: False)
        self.assert_res(drop, "vddio rpm.3")

    def test_wrong_marker(self):
        """res_xhigh_po takes urpm: the same shapes on rpm are a res_high_po."""
        def swap(p, layout, *_):
            cell = layout.cell("sky130_ioring_vddio")
            old, new = (layout.layer(*T.LAYERS[n]) for n in ("urpm", "rpm"))
            n = cell.shapes(old).size()
            cell.shapes(new).insert(cell.shapes(old))
            cell.shapes(old).clear()
            return n
        self.assert_res(swap, "vddio flavour", "vddio rpm.3")

    def test_missing_body(self):
        def drop(p, layout, *_):
            return erase(layout, "sky130_ioring_vddio", "res.mark", lambda b: False)
        self.assert_res(drop, "vddio body count")

    def test_body_without_npc(self):
        """rpm.5: npc leaves the body when it covers a head only."""
        def heads_only(p, layout, *_):
            return edit_boxes(layout, "sky130_ioring_gpio_esd", "npc", lambda b: True,
                              lambda b: db.Box(b.left, b.bottom, b.left + g.U(T.dev.RES_HEAD), b.top))
        self.assert_res(heads_only, "rpm.5")

    def test_marker_off_the_terminals(self):
        """The clamp's marker on the bodies alone: the heads are no terminals (too short, and unrelated poly)."""
        def body_only(p, layout, *_):
            cell = layout.cell("sky130_ioring_vddio")
            li = layout.layer(*T.LAYERS["urpm"])
            marks = [s.box for s in cell.shapes(layout.layer(*T.LAYERS["res.mark"])).each()]
            reg = db.Region()
            for b in marks:
                reg.insert(db.Box(b.left - g.U(0.2), b.bottom - g.U(T.clamp.RES_MARK_W),
                                  b.right + g.U(0.2), b.top + g.U(T.clamp.RES_MARK_W)))
            n = cell.shapes(li).size()
            replace(cell, li, reg)
            return n - reg.count()
        self.assert_res(body_only, "terminal", "poly.9", "rpm.7")

    def test_terminal_licon_not_a_bar(self):
        """licon.1b / licon.1c: a terminal licon that is not the 0.19 x 2.0 um bar."""
        def square(p, layout, *_):
            def to_square(b):
                c = b.center()
                return db.Box(c.x - g.U(0.085), c.y - g.U(0.085), c.x + g.U(0.085), c.y + g.U(0.085))
            return edit_boxes(layout, "sky130_ioring_gpio_esd", "licon1",
                              lambda b: b.width() == g.U(2.0) and b.height() == g.U(0.19), to_square)
        self.assert_res(square, "licon.1b/c")


class Contacts(unittest.TestCase):
    """li.5, m1.5, licon.7: a host must pass a cut on one of two adjacent sides of the cut."""

    def under(self, rule, **layers):
        """Cuts of `rule` flagged in a fresh cell drawn with {layer: [(x0, y0, x1, y1) um, ...]}."""
        layout = db.Layout()
        layout.dbu = g.DBU
        cell = layout.create_cell("probe")
        for name, boxes in layers.items():
            shapes = cell.shapes(layout.layer(*T.LAYERS[name]))
            for b in boxes:
                shapes.insert(g.box(*b))
        return T.under_enclosed_contacts(layout, cell).get(rule, db.Region()).count()

    def test_licon_under_li1(self):
        """li.5: 0.08 of li1 on one of two adjacent sides of a licon."""
        cut = (0, 0, 0.17, 0.17)
        for side, end, want in ((0.015, 0.06, 1), (0.015, 0.075, 1), (0.015, 0.08, 0),
                                (0.0, 0.08, 0), (0.08, 0.0, 0), (0.075, 0.0, 1), (0.015, 0.015, 1)):
            with self.subTest(side=side, end=end):
                self.assertEqual(self.under("li.5", licon1=[cut],
                                            li1=[(-side, -end, 0.17 + side, 0.17 + end)]), want)

    def test_licon_grid_under_li1(self):
        """li.5: a li1 box 0.015 outside a licon grid fails at the grid's corners only; 0.08 clears it."""
        grid = [(0.68 * i, 0.68 * j, 0.68 * i + 0.17, 0.68 * j + 0.17) for i in range(3) for j in range(3)]
        for over, want in ((0.015, 4), (0.08, 0)):
            with self.subTest(over=over):
                self.assertEqual(self.under("li.5", licon1=grid,
                                            li1=[(-over, -over, 1.53 + over, 1.53 + over)]), want)

    def test_mcon_under_met1(self):
        """m1.5: 0.06 of met1 on one of two adjacent sides of an mcon."""
        cut = (0, 0, 0.17, 0.17)
        for side, end, want in ((0.045, 0.045, 1), (0.06, 0.045, 0), (0.045, 0.055, 1), (0.045, 0.06, 0)):
            with self.subTest(side=side, end=end):
                self.assertEqual(self.under("m1.5", mcon=[cut],
                                            met1=[(-side, -end, 0.17 + side, 0.34)]), want)

    def test_licon_under_tap(self):
        """licon.7: 0.12 of tap on one of two adjacent sides of a tap licon; off the tap it is no tap contact."""
        for end, want in ((0.115, 1), (0.11, 1), (0.12, 0)):
            with self.subTest(end=end):
                self.assertEqual(self.under("licon.7", licon1=[(0, 0, 0.17, 0.17)],
                                            tap=[(-end, -0.085, 1.0, 0.255)]), want)
        self.assertEqual(self.under("licon.7", licon1=[(0, 0, 0.17, 0.17)],
                                    tap=[(0.3, -0.085, 1.0, 0.255)]), 0)

    def test_every_contact_keeps_two_adjacent_sides(self):
        """No cut in any cell lacks its host's enclosure on both of two adjacent sides."""
        _, layout, cells, *_ = build()
        for kind, cell in cells.items():
            with self.subTest(cell=kind):
                self.assertEqual(T.under_enclosed_contacts(layout, cell), {})


def clamp_drawn(layout, cell):
    """The clamp devices read back from `cell`'s geometry.

    (MOS fingers, res.mark lengths, MIM plates): a MOS finger is (kind, thick, W, L)
    in um, a resistor its res.mark width, a plate (W, L).
    """
    mos, _, res = T._drawn_devices(layout, cell)
    capm = layout.layer(*T.LAYERS["capm"])
    plates = [(round(q.bbox().width() * g.DBU, 3), round(q.bbox().height() * g.DBU, 3))
              for q in db.Region(cell.begin_shapes_rec(capm)).merged().each()]
    return mos, res, sorted(plates)


def clamp_expected(core):
    """The same three lists from the clamp netlist (`core` picks core over io)."""
    mos, res, plates = [], [], []
    for d in T.clamp.clamp_netlist(core).devices:
        if d.model in sb.dev.MOS_MODELS:
            kind, thick = sb.dev.MOS_MODELS[d.model]
            finger = (kind, thick, round(d.params["W"], 3), round(d.params["L"], 3))
            mos += [finger] * int(d.params["m"])
        elif d.name in ("R1", "R2"):
            res.append(round(d.params["L"], 3))
        elif d.name == "C1":
            plates = [(round(d.params["W"], 3), round(d.params["L"], 3))] * int(d.params["m"])
    return sorted(mos), sorted(res), sorted(plates)


class Clamp(unittest.TestCase):
    """The clamp is drawn from its netlist, never from a table: a resized netlist resizes it."""

    MN1 = "XMN1 G1 T VSS VSS sky130_fd_pr__nfet_g5v0d10v5 L=0.5 W=1"

    def write_io(self, folder, *edits):
        """The io clamp netlist with `edits` (old, new, count) applied, written into `folder`."""
        text = (sb.NETLIST_DIR / "sky130_ioring_clamp_io.spice").read_text()
        for old, new, n in edits:
            text = text.replace(old, new, n)
        Path(folder, "sky130_ioring_clamp_io.spice").write_text(text)

    def draw(self, core=False):
        """Draw the clamp into a bare cell; returns (layout, cell)."""
        layout = db.Layout()
        cell = layout.create_cell("clamp")
        T.clamp.build_clamp(lambda n, s: cell.shapes(layout.layer(*T.LAYERS[n])).insert(s),
                            core, ("met3", 56.0))
        return layout, cell

    def test_resized_netlist_resizes_the_clamp(self):
        """MCL m, MN1 W, R1 / R2 L and C1 W / L edited in the netlist change the
        spec and the drawing."""
        with tempfile.TemporaryDirectory() as d:
            self.write_io(d, ("mult=400 m=400", "mult=401 m=401", 1),
                          (self.MN1, self.MN1.replace("W=1", "W=1.5"), 1),
                          ("L=43 mult=1 m=1", "L=44 mult=1 m=1", 2),
                          ("W=30 L=33 MF=2 m=2", "W=31 L=34 MF=2 m=2", 1))
            with mock.patch.object(T.clamp, "NETLIST_DIR", Path(d)):
                sp = T.clamp.clamp_spec(False)
                want = clamp_expected(False)
                layout, cell = self.draw()
        self.assertEqual((sp["mcl"], sp["mn1"], sp["res_l"], sp["cap"]),
                         ((5, 401), (1.5, 1), 44.0, (31.0, 34.0, 2)))
        self.assertEqual(clamp_drawn(layout, cell), want)

    def test_a_netlist_the_drawing_cannot_hold_is_refused(self):
        """Mixed gate lengths or oxides, R1 != R2 or a plate count other than two stop the build."""
        cases = {"MN1 gate length": (self.MN1, self.MN1.replace("L=0.5", "L=0.6"), 1),
                 "MN1 oxide": (self.MN1, self.MN1.replace("g5v0d10v5", "01v8"), 1),
                 "R1 alone": ("L=43 mult=1 m=1", "L=44 mult=1 m=1", 1),
                 "C1 plates": ("W=30 L=33 MF=2 m=2", "W=30 L=33 MF=2 m=3", 1)}
        for what, edits in cases.items():
            with self.subTest(what=what), tempfile.TemporaryDirectory() as d:
                self.write_io(d, edits)
                with mock.patch.object(T.clamp, "NETLIST_DIR", Path(d)), \
                        self.assertRaises(ValueError):
                    self.draw()


class Router(unittest.TestCase):
    def test_same_column_needs_vertical_order(self):
        low = [cr.Port("a", 1.0, 0, "li")]
        high = [cr.Port("b", 1.2, 9, "li"), cr.Port("c", 5.0, 9, "li")]
        below = cr.vertical_constraints(low, high, 0.6)
        self.assertEqual(below, {("a", "b")})
        self.assertEqual(cr.order_nets(["b", "a", "c"], below), ["a", "b", "c"])

    def test_cyclic_constraints_are_refused(self):
        self.assertIsNone(cr.order_nets(["a", "b"], {("a", "b"), ("b", "a")}))

    def test_close_ports_on_different_nets_collide(self):
        a = cr.Port("a", 1.0, 0, "li")
        self.assertTrue(cr.column_conflicts([a, cr.Port("b", 1.4, 0, "li")], 0.6))
        self.assertFalse(cr.column_conflicts([a, cr.Port("b", 1.6, 0, "li")], 0.6))

    def test_same_net_gap_must_merge_or_clear(self):
        a = cr.Port("a", 1.0, 0, "m3")
        near = cr.Port("a", 1.5, 9, "m3")
        self.assertTrue(cr.column_conflicts([a, near], 0.85, (0.4, 0.7)))
        self.assertFalse(cr.column_conflicts([a, cr.Port("a", 1.2, 9, "m3")], 0.85, (0.4, 0.7)))
        self.assertFalse(cr.column_conflicts([a, cr.Port("a", 1.8, 9, "m3")], 0.85, (0.4, 0.7)))

    def test_tracks_keep_required_distance(self):
        ys = cr.track_layout(["a", "b", "c"], {"a", "b", "c"}, 10.0, 0.5, {("a", "c"): 1.2})
        self.assertEqual(ys, {"a": 10.0, "b": 10.5, "c": 11.2})

    def test_free_columns_respect_taken(self):
        cols = cr.free_columns([2.0], 0.0, 5.0, 3, 0.85)
        self.assertEqual(len(cols), 3)
        self.assertTrue(all(abs(c - 2.0) >= 0.85 - 1e-6 for c in cols))
        with self.assertRaises(ValueError):
            cr.free_columns([2.0], 0.0, 1.0, 3, 0.85)


class NetlistReader(unittest.TestCase):
    def test_reads_devices_and_calls(self):
        subs = sb.load_subckts()
        drv = subs["sky130_ioring_gpio_drv"]
        self.assertEqual(drv.pins, ["PG", "NG", "PAD", "VDDIO", "VSS"])
        self.assertEqual({d.name: int(d.params["m"]) for d in drv.devices}, {"MP": 20, "MN": 10})
        self.assertEqual([c.subckt for c in subs["sky130_ioring_gpio_ls"].calls], ["sky130_ioring_inv"])
        flat = sb.flatten(subs, subs["sky130_ioring_gpio_ls"])
        self.assertEqual(len(flat), 6)

    def test_unknown_card_is_refused(self):
        with tempfile.TemporaryDirectory() as d:
            f = Path(d) / "x.spice"
            f.write_text(".subckt t a b\nR1 a b 1k\n.ends\n")
            with self.assertRaises(ValueError):
                nr.parse(f, set())


if __name__ == "__main__":
    unittest.main()
