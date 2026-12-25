#!/usr/bin/env python3
"""PDK-free self-tests for sim/lib/pex_bind.py. Stdlib only."""

import json
import sys
import tempfile
import unittest
from copy import deepcopy
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import pex_bind as pb

CANONICAL_PINS = ("A", "OE", "IE", "PU", "PD", "Y", "PAD", "VDDIO", "VDD", "VSS")
EXTRACTED_ORDER = ("A", "IE", "OE", "PAD", "PD", "PU", "VDD", "VDDIO", "VSS", "Y")

SAMPLE_EXTRACTED_SPICE = """\
* extracted by klt extract --deck test
.GLOBAL vsubs

.SUBCKT test_gpio A IE OE PAD PD PU
+ VDD VDDIO VSS Y
X$1 A__t0 OE__t0 VSS__t0 VSS__t1 test_nfet L=0.15 W=0.65
X$2 PAD__t0 PG__t0 VDDIO__t0 VDDIO__t1 test_pfet L=0.5 W=5
D$108 VSS__t2 PAD__t1 diode_pw2nd_05v5 A=200P P=60U
D$109 PAD__t2 VDDIO__t2 diode_pd2nw_05v5 A=200P P=60U
RA_t0 A__t0 A 100.0
RPAD_t0 PAD__t0 PAD 50.0
CA A vsubs 7.5e-15
CPAD PAD vsubs 92.5e-15
Ccc_A_PAD A PAD 1.2e-16
Rvsubs_dctie vsubs 0 1e+12
.ENDS test_gpio
"""

SAMPLE_EXTRACT_REPORT = {
    "top": "test_gpio",
    "device_count": 4,
    "net_count": 2,
    "pin_count": 10,
    "devices": [
        {
            "name": "$1",
            "class": "nfet",
            "nets": {"s": "VSS", "g": "OE", "d": "A", "b": "VSS"},
            "params": {"l_um": 0.15, "w_um": 0.65},
            "instance_path": [{"cell": "blk_logic", "array_index": None}],
        },
        {
            "name": "$2",
            "class": "pfet",
            "nets": {"s": "VDDIO", "g": "PG", "d": "PAD", "b": "VDDIO"},
            "params": {"l_um": 0.5, "w_um": 5.0},
            "instance_path": [{"cell": "blk_drv", "array_index": None}],
        },
        {
            "name": "$108",
            "class": "diode_pw2nd_05v5",
            "nets": {"a": "VSS", "c": "PAD"},
            "params": {"area_um2": 200.0, "perimeter_um": 60.0},
            "instance_path": [{"cell": "blk_esd", "array_index": None}],
        },
        {
            "name": "$109",
            "class": "diode_pd2nw_05v5",
            "nets": {"a": "PAD", "c": "VDDIO"},
            "params": {"area_um2": 200.0, "perimeter_um": 60.0},
            "instance_path": [{"cell": "blk_esd", "array_index": None}],
        },
    ],
    "parasitics": {
        "r_count": 2,
        "c_count": 2,
        "cc_count": 1,
        "l_count": 0,
        "total_resistance_ohm": 150.0,
        "total_capacitance_ff": 100.0,
        "total_coupling_capacitance_ff": 0.12,
        "substrate_dc_tie": {
            "resistance_ohm": 1e12,
            "mode": "shunt",
            "nets": [{"net": "vsubs", "device": "Rvsubs_dctie"}],
            "node_scope": "global",
        },
        "integrity": {"nets_checked": 2, "nets_with_findings": 0},
        "nets": [
            {
                "net": "A",
                "resistance_ohm": 100.0,
                "capacitance_ff": 7.5,
                "terminals": [{}],
            },
            {
                "net": "PAD",
                "resistance_ohm": 50.0,
                "capacitance_ff": 92.5,
                "terminals": [{}],
            },
        ],
    },
}


class ParseAndBindTests(unittest.TestCase):
    def test_parse_subckt_pins_handles_continuation(self):
        pins = pb.parse_subckt_pins(SAMPLE_EXTRACTED_SPICE, "test_gpio")
        self.assertEqual(pins, list(EXTRACTED_ORDER))

    def test_parse_subckt_missing_cell_raises(self):
        with self.assertRaises(ValueError):
            pb.parse_subckt_pins(SAMPLE_EXTRACTED_SPICE, "missing_cell")

    def test_build_adapter_binds_emitted_order(self):
        adapter, emitted = pb.build_adapter(
            SAMPLE_EXTRACTED_SPICE, "test_gpio", "gpio_dut", CANONICAL_PINS
        )
        self.assertEqual(emitted, list(EXTRACTED_ORDER))
        self.assertIn(".subckt gpio_dut A OE IE PU PD Y PAD VDDIO VDD VSS", adapter)
        self.assertIn("X1 A IE OE PAD PD PU VDD VDDIO VSS Y test_gpio", adapter)

    def test_rejects_swapped_oe_ie_before_simulation(self):
        swapped = ["A", "OE", "IE", "PAD", "PD", "PU", "VDD", "VDDIO", "VSS", "Y"]
        with self.assertRaises(pb.PinMapMismatchError) as ctx:
            pb.build_adapter(
                SAMPLE_EXTRACTED_SPICE,
                "test_gpio",
                "gpio_dut",
                CANONICAL_PINS,
                call_args=swapped,
            )
        msg = str(ctx.exception)
        self.assertIn("IE", msg)
        self.assertIn("OE", msg)
        self.assertIn("pin[1]", msg)
        self.assertIn("pin[2]", msg)

    def test_rejects_schematic_order_blindly_applied_to_extracted(self):
        with self.assertRaises(pb.PinMapMismatchError):
            pb.build_adapter(
                SAMPLE_EXTRACTED_SPICE,
                "test_gpio",
                "gpio_dut",
                CANONICAL_PINS,
                call_args=list(CANONICAL_PINS),
            )

    def test_rejects_missing_or_extra_header_pin(self):
        bad_sp = ".SUBCKT test_gpio A IE OE PAD PD PU VDD VDDIO VSS\n.ENDS\n"
        with self.assertRaises(pb.PinMapMismatchError):
            pb.build_adapter(bad_sp, "test_gpio", "gpio_dut", CANONICAL_PINS)


class ParasiticsAndBodyTieTests(unittest.TestCase):
    def test_verify_parasitics_accepts_populated_deck(self):
        summary = pb.verify_parasitics(
            SAMPLE_EXTRACT_REPORT, SAMPLE_EXTRACTED_SPICE, required_nets=("A", "PAD")
        )
        self.assertEqual(summary["r_count"], 2)
        self.assertEqual(summary["c_count"], 2)
        self.assertEqual(summary["cc_count"], 1)
        self.assertEqual(summary["spice_card_counts"], {"r": 2, "c": 2, "cc": 1})
        self.assertEqual(summary["substrate_dc_tie"]["resistance_ohm"], 1e12)

    def test_verify_parasitics_rejects_zero_parasitics(self):
        empty = json.loads(json.dumps(SAMPLE_EXTRACT_REPORT))
        empty["parasitics"]["r_count"] = 0
        empty["parasitics"]["total_resistance_ohm"] = 0.0
        with self.assertRaises(ValueError):
            pb.verify_parasitics(empty, SAMPLE_EXTRACTED_SPICE)

    def test_verify_parasitics_rejects_spice_count_drift(self):
        no_cc = "\n".join(
            l for l in SAMPLE_EXTRACTED_SPICE.splitlines() if not l.startswith("Ccc_")
        )
        with self.assertRaises(ValueError):
            pb.verify_parasitics(SAMPLE_EXTRACT_REPORT, no_cc)

    def test_verify_parasitics_requires_integrity_count(self):
        report = deepcopy(SAMPLE_EXTRACT_REPORT)
        parasitics = report["parasitics"]
        del parasitics["integrity"]
        with self.assertRaisesRegex(ValueError, "must report an integer"):
            pb.verify_parasitics(report, SAMPLE_EXTRACTED_SPICE)
        for integrity in ({}, {"nets_with_findings": False}):
            with self.subTest(integrity=integrity):
                parasitics["integrity"] = integrity
                with self.assertRaisesRegex(ValueError, "must report an integer"):
                    pb.verify_parasitics(report, SAMPLE_EXTRACTED_SPICE)

    def test_verify_parasitics_rejects_integrity_findings(self):
        report = deepcopy(SAMPLE_EXTRACT_REPORT)
        report["parasitics"]["integrity"]["nets_with_findings"] = 1
        with self.assertRaisesRegex(ValueError, "parasitics integrity findings"):
            pb.verify_parasitics(report, SAMPLE_EXTRACTED_SPICE)

    def test_audit_body_ties_passes_for_named_rails(self):
        audit = pb.audit_body_ties(SAMPLE_EXTRACT_REPORT)
        self.assertEqual(audit["total_devices"], 4)
        self.assertEqual(audit["checked_body_devices"], 2)
        self.assertEqual(audit["unbiased_device_count"], 0)
        self.assertEqual(len(audit["diodes"]), 2)

    def test_audit_body_ties_rejects_vsubs_or_anonymous_body(self):
        bad = json.loads(json.dumps(SAMPLE_EXTRACT_REPORT))
        bad["devices"][0]["nets"]["b"] = "vsubs"
        with self.assertRaises(ValueError):
            pb.audit_body_ties(bad)

        bad2 = json.loads(json.dumps(SAMPLE_EXTRACT_REPORT))
        bad2["devices"][1]["nets"]["b"] = "\\$42"
        with self.assertRaises(ValueError):
            pb.audit_body_ties(bad2)

    EXPECTED_TIES = (
        {"cell": "blk_logic", "class": "nfet", "l_um": 0.15, "ties": {"VSS": 1}},
        {"cell": "blk_drv", "class": "pfet", "l_um": 0.5, "ties": {"VDDIO": 1}},
    )

    def test_audit_body_ties_expected_map_accepts_match(self):
        audit = pb.audit_body_ties(
            SAMPLE_EXTRACT_REPORT, expected_ties=self.EXPECTED_TIES
        )
        self.assertEqual(audit["checked_body_devices"], 2)

    def test_audit_body_ties_expected_map_rejects_wrong_rail(self):
        for idx, wrong in ((0, "VDDIO"), (1, "VSS")):
            bad = deepcopy(SAMPLE_EXTRACT_REPORT)
            bad["devices"][idx]["nets"]["b"] = wrong
            with self.assertRaisesRegex(ValueError, "body-tie mismatch"):
                pb.audit_body_ties(bad, expected_ties=self.EXPECTED_TIES)

    def test_receiver_pmos_well_swap_preserves_counts_but_fails_audit(self):
        cell = "sky130_ioring_gpio_rcv"
        rules_path = HERE.parent / "gpio-extract-probe" / "expected_body_ties.json"
        rules = [
            rule
            for rule in json.loads(rules_path.read_text())
            if (rule["cell"], rule["class"], rule["l_um"]) == (cell, "pfet", 0.5)
        ]
        devices = [
            {
                "name": name,
                "class": "pfet",
                "instance_path": [{"cell": cell}],
                "params": {"l_um": 0.5, "w_um": width},
                "nets": {"b": body},
            }
            for name, width, body in (
                ("XMP1", 2.0, "VDDIO"),
                ("XMP2", 2.0, "VDDIO"),
                ("XMP3", 0.5, "VDDIO"),
                ("XMP4", 1.0, "VDD"),
            )
        ]
        report = {"devices": devices}
        pb.audit_body_ties(report, expected_ties=rules)
        for i, schmitt in enumerate(devices[:3]):
            with self.subTest(schmitt=schmitt["name"]):
                swapped = deepcopy(report)
                swapped["devices"][i]["nets"]["b"] = "VDD"
                swapped["devices"][3]["nets"]["b"] = "VDDIO"
                with self.assertRaisesRegex(ValueError, "body-tie mismatch"):
                    pb.audit_body_ties(swapped, expected_ties=rules)

    def test_audit_body_ties_expected_map_rejects_unexpected_device(self):
        bad = deepcopy(SAMPLE_EXTRACT_REPORT)
        bad["devices"].append(deepcopy(bad["devices"][0]))
        with self.assertRaisesRegex(ValueError, "body-tie mismatch"):
            pb.audit_body_ties(bad, expected_ties=self.EXPECTED_TIES)

    def test_audit_body_ties_rejects_missing_body_terminal(self):
        for idx in (0, 1):
            bad = deepcopy(SAMPLE_EXTRACT_REPORT)
            del bad["devices"][idx]["nets"]["b"]
            with self.assertRaisesRegex(ValueError, "without a body terminal"):
                pb.audit_body_ties(bad)
            with self.assertRaisesRegex(ValueError, "without a body terminal"):
                pb.audit_body_ties(bad, expected_ties=self.EXPECTED_TIES)

    def test_audit_body_ties_rejects_resistor_missing_well(self):
        bad = deepcopy(SAMPLE_EXTRACT_REPORT)
        bad["devices"].append(
            {
                "name": "$111",
                "class": "res_high_po",
                "nets": {"1": "PAD", "2": "RXG"},
                "params": {"l_um": 1.0},
                "instance_path": [{"cell": "blk_esd", "array_index": None}],
            }
        )
        with self.assertRaisesRegex(ValueError, "without a body terminal"):
            pb.audit_body_ties(bad)


class DiodeBindAndDeckSliceTests(unittest.TestCase):
    def test_bind_diode_cards_rewrites_and_verifies_geometry(self):
        bound, recs = pb.bind_diode_cards(
            SAMPLE_EXTRACTED_SPICE, SAMPLE_EXTRACT_REPORT, model_prefix="sky130_fd_pr__"
        )
        self.assertEqual(len(recs), 2)
        self.assertIn(
            "X$108 VSS__t2 PAD__t1 sky130_fd_pr__diode_pw2nd_05v5 area=200 perim=60",
            bound,
        )
        self.assertIn(
            "X$109 PAD__t2 VDDIO__t2 sky130_fd_pr__diode_pd2nw_05v5 area=200 perim=60",
            bound,
        )
        self.assertNotIn("\nD$108 ", bound)

    def test_bind_diode_cards_rejects_geometry_mismatch(self):
        bad_report = json.loads(json.dumps(SAMPLE_EXTRACT_REPORT))
        bad_report["devices"][2]["params"]["area_um2"] = 999.0
        with self.assertRaises(ValueError):
            pb.bind_diode_cards(
                SAMPLE_EXTRACTED_SPICE, bad_report, model_prefix="sky130_fd_pr__"
            )

    def test_slice_output_path_deck_matches_repo_gpio_measurements(self):
        deck_path = HERE / "gpio_measurements.sp"
        sliced = pb.slice_output_path_deck(deck_path.read_text())
        self.assertIn(".subckt gpio_tb_out y pad vddio vdd", sliced)
        self.assertIn("Xo y_o p_o vddio vdd gpio_tb_out", sliced)
        self.assertIn("tran 20p 60n 0 20p", sliced)
        self.assertIn(
            "meas tran dout_r trig v(xo.a) val=$&hcore rise=1 targ v(p_o) val=$&hio rise=1",
            sliced,
        )
        self.assertIn(
            "meas tran dout_f trig v(xo.a) val=$&hcore fall=1 targ v(p_o) val=$&hio fall=1",
            sliced,
        )
        self.assertIn("RESULT delay_output_path_10pF", sliced)
        self.assertIn("RESULT edge_rate_10pF", sliced)
        self.assertNotIn("gpio_tb_xf", sliced)
        self.assertNotIn("Xs_drv_hi", sliced)

    def test_compute_paired_delta(self):
        sch = {
            "delay_output_path_10pF": {
                "a_rise_to_pad_rise_s": 2.0e-9,
                "a_fall_to_pad_fall_s": 4.0e-9,
            }
        }
        ext = {
            "delay_output_path_10pF": {
                "a_rise_to_pad_rise_s": 2.5e-9,
                "a_fall_to_pad_fall_s": 5.0e-9,
            }
        }
        rows = pb.compute_paired_delta(
            sch,
            ext,
            [
                ("delay_output_path_10pF", "a_rise_to_pad_rise_s", "s"),
                ("delay_output_path_10pF", "a_fall_to_pad_fall_s", "s"),
            ],
        )
        self.assertEqual(len(rows), 2)
        self.assertEqual(rows[0]["delta"], 0.5e-9)
        self.assertAlmostEqual(rows[0]["delta_pct"], 25.0)
        self.assertEqual(rows[1]["delta"], 1.0e-9)
        self.assertAlmostEqual(rows[1]["delta_pct"], 25.0)
        custom = pb.compute_paired_delta(
            sch,
            ext,
            [("delay_output_path_10pF", "a_rise_to_pad_rise_s", "s")],
            baseline_label="extracted",
            candidate_label="extracted_vsubs_shunt",
        )
        self.assertIn("extracted", custom[0])
        self.assertIn("extracted_vsubs_shunt", custom[0])

    def test_cli_check_mismatch_exits_nonzero_for_swapped_pins(self):
        with tempfile.TemporaryDirectory() as td:
            sp = Path(td) / "dut.spice"
            sp.write_text(SAMPLE_EXTRACTED_SPICE)
            rc = pb.main(
                [
                    "bind",
                    "--spice",
                    str(sp),
                    "--subckt",
                    "test_gpio",
                    "--adapter",
                    "gpio_dut",
                    "--canonical-pins",
                    ",".join(CANONICAL_PINS),
                    "--call-args",
                    "A,OE,IE,PAD,PD,PU,VDD,VDDIO,VSS,Y",
                ]
            )
            self.assertNotEqual(rc, 0)

    def test_verify_lvs_cross_check_rejects_hash_drift(self):
        lvs = {
            "status": "match",
            "body_verification": {"status": "verified"},
            "environment": {
                "layout_sha256": "a" * 64,
                "reference_sha256": "b" * 64,
            },
        }
        pb.verify_lvs_hashes(lvs, "a" * 64, "b" * 64)
        with self.assertRaises(ValueError):
            pb.verify_lvs_hashes(lvs, "c" * 64, "b" * 64)
        bad_lvs = dict(lvs, status="mismatch")
        with self.assertRaises(ValueError):
            pb.verify_lvs_hashes(bad_lvs, "a" * 64, "b" * 64)


if __name__ == "__main__":
    unittest.main()
