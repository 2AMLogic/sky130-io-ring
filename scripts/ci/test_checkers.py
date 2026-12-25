#!/usr/bin/env python3
"""Self-tests: each checker must reject a seeded defect and accept a good input.

CI runs this before trusting the checkers' verdicts. Stdlib only.
"""
import contextlib
import copy
import hashlib
import io
import json
import os
import re
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

import check_append_only as ao
import check_drc_native_reports as dn
import check_evidence_format as ef
import check_lvs_reports as lr
from prose_citation_cases import ProseCitations

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "sim/lib"))

import simrec as sr

GOOD = {
    "kind": "pdk-smoke",
    "pdk_revision": "f6eeac7dad085ffcc829ccfd721f7b4ce39edcf7",
    "pdk_variant": "sky130A",
    "runs": {"smoke": {"log": "logs/smoke.log"}},
}


def bad(**changes):
    rec = copy.deepcopy(GOOD)
    rec.update(changes)
    return json.dumps(rec)


class EvidenceFormat(unittest.TestCase):
    def test_good_record_passes(self):
        self.assertEqual(ef.check_record(json.dumps(GOOD), "r"), [])

    def test_missing_pdk_revision_rejected(self):
        rec = copy.deepcopy(GOOD)
        del rec["pdk_revision"]
        self.assertTrue(ef.check_record(json.dumps(rec), "r"))

    def test_short_pdk_revision_rejected(self):
        self.assertTrue(ef.check_record(bad(pdk_revision="f6eeac7"), "r"))

    def test_missing_required_field_rejected(self):
        rec = copy.deepcopy(GOOD)
        del rec["runs"]
        self.assertTrue(ef.check_record(json.dumps(rec), "r"))

    def test_absolute_path_rejected(self):
        self.assertTrue(ef.check_record(bad(runs={"s": {"log": "/home/u/smoke.log"}}), "r"))

    def test_parent_path_rejected(self):
        self.assertTrue(ef.check_record(bad(runs={"s": {"log": "../x/smoke.log"}}), "r"))

    def test_invalid_json_rejected(self):
        self.assertTrue(ef.check_record("{not json", "r"))

    def test_tree_empty_sim_passes_and_bad_record_fails(self):
        with tempfile.TemporaryDirectory() as t:
            root = Path(t)
            for d in ef.EVIDENCE_DIRS:
                (root / d).mkdir()
                (root / d / "README.md").write_text("x\n")
            self.assertEqual(ef.check_tree(root), ([], 0))
            rec = root / "sim" / "exp" / "record"
            rec.mkdir(parents=True)
            (rec / "record.json").write_text(bad(pdk_revision="nope"))
            errors, n = ef.check_tree(root)
            self.assertEqual(n, 1)
            self.assertTrue(errors)

            rerun = rec.with_name("record-mpu-w2p5")
            rerun.mkdir()
            (rerun / "record.json").write_text("{not json")
            (rerun / "probe.log").write_text("simulation output")
            errors, n = ef.check_tree(root)
            self.assertEqual(n, 2)
            expected = "sim/exp/record-mpu-w2p5/record.json: not valid JSON"
            self.assertTrue(any(e.startswith(expected) for e in errors), errors)

    def test_tree_missing_readme_rejected(self):
        with tempfile.TemporaryDirectory() as t:
            errors, _ = ef.check_tree(t)
            self.assertEqual(len(errors), len(ef.EVIDENCE_DIRS))

    def test_dangling_log_rejected_with_base(self):
        # With a base, a path-shaped value must resolve; without one, the
        # check stays shape-only (the contrast between the two asserts is
        # what pins the existence behaviour).
        with tempfile.TemporaryDirectory() as t:
            rec = Path(t) / "record"
            rec.mkdir()
            self.assertEqual(ef.check_record(json.dumps(GOOD), "r"), [])
            errors = ef.check_record(json.dumps(GOOD), "r", base=rec)
            self.assertTrue(any("no such file" in e for e in errors))
            # shape errors still take precedence over the existence check
            shape = ef.check_record(bad(runs={"s": {"log": "/abs/x.log"}}), "r", base=rec)
            self.assertTrue(any("absolute path" in e for e in shape))

    def test_resolvable_log_passes_with_base(self):
        with tempfile.TemporaryDirectory() as t:
            rec = Path(t) / "record"
            (rec / "logs").mkdir(parents=True)
            (rec / "logs" / "smoke.log").write_text("x\n")
            self.assertEqual(ef.check_record(json.dumps(GOOD), "r", base=rec), [])

    def test_dir_shaped_value_passes_with_base(self):
        # PATH_KEY_RE matches `dir` and `dirs`; a directory is a valid target.
        with tempfile.TemporaryDirectory() as t:
            rec = Path(t) / "record"
            (rec / "logs").mkdir(parents=True)
            (rec / "logs" / "smoke.log").write_text("x\n")
            rec2 = dict(GOOD, runs={"smoke": {"log": "logs/smoke.log", "dir": "logs"}})
            self.assertEqual(ef.check_record(json.dumps(rec2), "r", base=rec), [])

    def test_resolvable_dirs_passes_with_base(self):
        with tempfile.TemporaryDirectory() as t:
            rec = Path(t) / "record"
            (rec / "logs").mkdir(parents=True)
            rec2 = dict(GOOD, runs={"smoke": {"dirs": "logs"}})
            self.assertEqual(ef.check_record(json.dumps(rec2), "r", base=rec), [])

    def test_dangling_dirs_rejected_with_base(self):
        # `dirs` is in PATH_KEY_RE, so a value naming a path that does not
        # exist fails exactly like a dangling `log`; before the regex matched
        # the key, such a reference passed CI silently.
        with tempfile.TemporaryDirectory() as t:
            rec = Path(t) / "record"
            (rec / "logs").mkdir(parents=True)
            rec2 = dict(GOOD, runs={"smoke": {"dirs": "nonexistent-dir"}})
            errors = ef.check_record(json.dumps(rec2), "r", base=rec)
            self.assertTrue(any("no such file" in e for e in errors))

    def test_dirs_list_value_checked_with_base(self):
        with tempfile.TemporaryDirectory() as t:
            rec = Path(t) / "record"
            (rec / "logs").mkdir(parents=True)
            rec2 = dict(GOOD, runs={"smoke": {"dirs": ["logs", "missing"]}})
            errors = ef.check_record(json.dumps(rec2), "r", base=rec)
            self.assertTrue(any("no such file" in e for e in errors))

    def test_bare_suffix_key_skipped_by_convention(self):
        # A bare-suffix key (`logdir`, `logfile`, `basedir`) is NOT path-shaped:
        # PATH_KEY_RE requires the path word to be the whole key or follow an
        # underscore, and that separator anchor is a documented convention
        # (2AMLogic/sky130-io-ring#134), not an oversight. A record carrying a dangling
        # bare-suffix value is therefore accepted — this asserts the skip as
        # a decision, so a future pass that widens the regex has to confront
        # it deliberately. Widening was measured and rejected: a bare-suffix
        # pattern would newly match ordinary words like `profile`, `analog`
        # and `catalog`. The contrast below asserts the separator-form
        # spelling of the same key is still checked, so the skip is by the
        # convention, not by accident.
        with tempfile.TemporaryDirectory() as t:
            rec = Path(t) / "record"
            rec.mkdir()
            bare = dict(GOOD, runs={"smoke": {"logdir": "nope/"}})
            self.assertEqual(ef.check_record(json.dumps(bare), "r", base=rec), [])
            anchored = dict(GOOD, runs={"smoke": {"log_dir": "nope/"}})
            errors = ef.check_record(json.dumps(anchored), "r", base=rec)
            self.assertTrue(any("no such file" in e for e in errors))

    def test_existence_failure_message_names_missing_file(self):
        # The full reason phrase is composed in bad_path; an existence failure
        # must not borrow the shape-failure prefix ("is not repo-relative").
        with tempfile.TemporaryDirectory() as t:
            errors = ef.check_record(json.dumps(GOOD), "r", base=Path(t))
            self.assertTrue(any("no such file" in e for e in errors))
            self.assertFalse(any("is not repo-relative" in e for e in errors))

    def test_shape_failure_message_keeps_prefix(self):
        with tempfile.TemporaryDirectory() as t:
            shape = ef.check_record(bad(runs={"s": {"log": "/abs/x.log"}}), "r", base=Path(t))
            self.assertTrue(any("absolute path" in e for e in shape))
            self.assertTrue(any("is not repo-relative" in e for e in shape))

    def test_non_string_path_message_reads_sensibly(self):
        # A bare non-string value is not a path-shaped value (walk_paths only
        # descends into str/list); the non-string reason is reachable through
        # a list item, where bad_path composes the phrase.
        errors = ef.check_record(bad(runs={"s": {"netlist": [3]}}), "r")
        self.assertTrue(any("not a usable path" in e for e in errors))
        self.assertFalse(any("is not repo-relative" in e for e in errors))

    def test_no_path_value_passes_with_base(self):
        rec = copy.deepcopy(GOOD)
        del rec["runs"]["smoke"]["log"]
        with tempfile.TemporaryDirectory() as t:
            self.assertEqual(ef.check_record(json.dumps(rec), "r", base=Path(t)), [])

    def test_tree_dangling_log_fails_and_created_log_passes(self):
        # End-to-end, mirroring the real record/record.json + record/logs/
        # layout: the base is the record's own directory, NOT the repo root.
        with tempfile.TemporaryDirectory() as t:
            root = Path(t)
            for d in ef.EVIDENCE_DIRS:
                (root / d).mkdir()
                (root / d / "README.md").write_text("x\n")
            rec = root / "sim" / "probe" / "record"
            rec.mkdir(parents=True)
            (rec / "record.json").write_text(json.dumps(GOOD))
            errors, n = ef.check_tree(root)
            self.assertEqual(n, 1)
            self.assertTrue(any("no such file" in e for e in errors))
            (rec / "logs").mkdir()
            (rec / "logs" / "smoke.log").write_text("x\n")
            errors, n = ef.check_tree(root)
            self.assertEqual(errors, [])
            self.assertEqual(n, 1)

    # --- R1 field-naming rule (issue #120) ---

    def sibling_record(self, **cards):
        rec = copy.deepcopy(GOOD)
        rec["runs"]["m"] = {"results": {"cards_m": cards}}
        return json.dumps(rec)

    def test_equal_sibling_with_unit_suffix_rejected(self):
        # The exact diode-unit-probe shape: two field names asserting
        # different unit domains for one and the same figure.
        errors = ef.check_record(
            self.sibling_record(cj_card_F_per_m2=7.4079e-16, cj_prescaled=7.4079e-16), "r")
        self.assertTrue(any("cj_card_F_per_m2" in e and "cj_prescaled" in e
                            and "unit-domain suffix" in e for e in errors))

    def test_error_names_object_and_both_keys(self):
        # The failure must name the offending object and every key in it.
        errors = ef.check_record(
            self.sibling_record(cjsw_card_F_per_m=9.88e-17, cjsw_prescaled=9.88e-17), "r")
        hit = [e for e in errors if "cjsw_prescaled" in e]
        self.assertEqual(len(hit), 1)
        self.assertIn("runs.m.results.cards_m", hit[0])
        self.assertIn("'cjsw_card_F_per_m'", hit[0])

    def test_leading_token_grouping_not_stem(self):
        # `cj_card_F_per_m2` and `cj_prescaled` share only a leading token, not
        # a suffix-stripped stem (cj_card vs cj) — a stem-based rule would let
        # this exact defect pass, so the test pins the grouping key itself.
        errors = ef.check_record(
            self.sibling_record(cj_card_F_per_m2=7.4079e-16, cj_prescaled=7.4079e-16), "r")
        self.assertTrue(any("leading token 'cj'" in e for e in errors))

    def test_distinct_sibling_values_pass(self):
        # Same key pair, genuinely different domains' numbers: the source
        # figure 7.4079e-4 F/m^2 next to the pre-scaled 7.4079e-16 F/um^2.
        rec = self.sibling_record(cj_card_source_F_per_m2=7.4079e-4,
                                  cj_prescaled_F_per_um2=7.4079e-16)
        self.assertEqual(ef.check_record(rec, "r"), [])

    def test_grandfathered_path_accepted(self):
        defect = self.sibling_record(cj_card_F_per_m2=7.4079e-16, cj_prescaled=7.4079e-16)
        self.assertEqual(
            ef.check_record(defect, "sim/diode-unit-probe/record/record.json"), [])
        # the grandfather is path-scoped, not a global amnesty
        self.assertTrue(ef.check_record(defect, "sim/other/record/record.json"))

    def test_equal_siblings_without_unit_suffix_pass(self):
        # Legitimately equal values under one leading token, no unit-domain
        # suffix anywhere: not the defect shape.
        rec = self.sibling_record(js_a=1.5, js_b=1.5, temp_set=27, temp_measured=27.0)
        self.assertEqual(ef.check_record(rec, "r"), [])

    def test_int_and_float_equal_values_rejected(self):
        # JSON 1 and 1.0 compare equal; the rule fires on numeric equality.
        errors = ef.check_record(
            self.sibling_record(cj_a_per_um2=1, cj_b_per_um2=1.0), "r")
        self.assertTrue(any("unit-domain suffix" in e for e in errors))

    def test_boolean_siblings_not_treated_as_numeric(self):
        rec = self.sibling_record(cj_flag_per_m2=True, cj_flag=True)
        self.assertEqual(ef.check_record(rec, "r"), [])

    def test_unit_suffix_variants_rejected(self):
        for pair in (("cj_x_per_m", "cj_y"), ("cj_x_per_um", "cj_y"),
                     ("cj_x_per_um2", "cj_y")):
            errors = ef.check_record(
                self.sibling_record(**{pair[0]: 2.0, pair[1]: 2.0}), "r")
            self.assertTrue(any("unit-domain suffix" in e for e in errors), pair)


class SimrecExpect(unittest.TestCase):
    def run_write(self, logs, *options):
        script = Path(__file__).resolve().parents[2] / "sim/lib/simrec.py"
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            log_args = []
            for name, text in logs.items():
                filename = f"{name}.log"
                (root / filename).write_text(text)
                log_args.extend(["--log", f"{name}={filename}"])
            proc = subprocess.run(
                [sys.executable, "-I", str(script), "write", "record.json",
                 "--meta", "{}", *log_args, *options],
                cwd=root, capture_output=True, text=True, check=False,
            )
            record = root / "record.json"
            return proc, json.loads(record.read_text()) if record.exists() else None

    def write_record(self, log, *options):
        return self.run_write({"probe": log}, *options)

    def test_missing_log_is_a_cli_error(self):
        proc, record = self.run_write({})
        self.assertEqual(proc.returncode, 2)
        self.assertIn("--log", proc.stderr)
        self.assertIsNone(record)

    def test_single_and_multiple_logs_produce_records(self):
        proc, record = self.run_write({"probe": "RESULT level pad_V=2.9\n"})
        self.assertEqual(proc.returncode, 0, proc.stderr)
        self.assertTrue(record["all_converged"])
        self.assertEqual(set(record["runs"]), {"probe"})
        self.assertTrue(record["runs"]["probe"]["converged"])
        self.assertEqual(record["runs"]["probe"]["results"], {"level": {"pad_V": 2.9}})

        proc, record = self.run_write({
            "cards": "RESULT card r_ohm=10.5\n",
            "probe": "RESULT level pad_V=2.9\n",
        })
        self.assertEqual(proc.returncode, 0, proc.stderr)
        self.assertTrue(record["all_converged"])
        self.assertEqual(set(record["runs"]), {"cards", "probe"})
        self.assertTrue(record["runs"]["cards"]["converged"])
        self.assertTrue(record["runs"]["probe"]["converged"])
        self.assertEqual(record["runs"]["cards"]["results"], {"card": {"r_ohm": 10.5}})
        self.assertEqual(record["runs"]["probe"]["results"], {"level": {"pad_V": 2.9}})

    def test_failed_run_records_errors(self):
        proc, record = self.run_write({
            "probe": "RESULT level pad_V=2.9\nError: singular matrix detected\n",
        })
        self.assertEqual(proc.returncode, 1)
        self.assertFalse(record["all_converged"])
        run = record["runs"]["probe"]
        self.assertFalse(run["converged"])
        self.assertEqual(run["errors"], ["Error: singular matrix detected"])

        proc, record = self.run_write({
            "good": "RESULT level pad_V=2.9\n",
            "bad": "RESULT level pad_V=2.9\ndoAnalyses: timestep too small\n",
        })
        self.assertEqual(proc.returncode, 1)
        self.assertFalse(record["all_converged"])
        self.assertTrue(record["runs"]["good"]["converged"])
        self.assertEqual(record["runs"]["good"]["errors"], [])
        self.assertFalse(record["runs"]["bad"]["converged"])
        self.assertEqual(record["runs"]["bad"]["errors"], ["doAnalyses: timestep too small"])

    def test_finite_measurement_with_text_annotations(self):
        proc, record = self.write_record(
            "RESULT level row=GE.1 pad_V=2.9\n", "--expect", "probe=level",
            "--text-field", "row",
        )
        self.assertEqual(proc.returncode, 0, proc.stderr)
        self.assertTrue(record["all_converged"])
        self.assertEqual(record["runs"]["probe"]["results"]["level"],
                         {"row": "GE.1", "pad_V": 2.9})

    def test_missing_expected_result(self):
        proc, record = self.write_record(
            "RESULT level pad_V=2.9\n", "--expect", "probe=edge", "--expect", "probe=level")
        self.assertEqual(proc.returncode, 1)
        self.assertFalse(record["all_converged"])
        self.assertIn("missing expected RESULT edge", record["runs"]["probe"]["errors"])

    def test_annotation_alone_is_not_a_measurement(self):
        proc, record = self.write_record(
            "RESULT level row=GE.1\n", "--expect", "probe=level", "--text-field", "row")
        self.assertEqual(proc.returncode, 1)
        self.assertIn("no measurement in RESULT level", record["runs"]["probe"]["errors"])

    def test_invalid_measurement(self):
        for value in ("nan", "inf", "-inf", "$&unexpanded", "", "typo"):
            with self.subTest(value=value):
                proc, record = self.write_record(
                    f"RESULT level pad_V={value}\n", "--expect", "probe=level")
                self.assertEqual(proc.returncode, 1)
                self.assertFalse(record["all_converged"])
                run = record["runs"]["probe"]
                self.assertFalse(run["converged"])
                self.assertIn("pad_V=", run["errors"][0])

    def test_unknown_run_is_a_cli_error(self):
        proc, record = self.write_record(
            "RESULT level pad_V=2.9\n", "--expect", "typo=level")
        self.assertEqual(proc.returncode, 2)
        self.assertIn("typo", proc.stderr)
        self.assertIsNone(record)

    def test_empty_expectation_is_a_cli_error(self):
        proc, record = self.write_record(
            "RESULT level pad_V=2.9\n", "--expect", "probe=")
        self.assertEqual(proc.returncode, 2)
        self.assertIn("--expect", proc.stderr)
        self.assertIsNone(record)

    def test_log_without_expectation_keeps_text_fields(self):
        proc, record = self.write_record("RESULT level bias_source=current_source\n")
        self.assertEqual(proc.returncode, 0, proc.stderr)
        self.assertTrue(record["all_converged"])


class DiodeUnitProbeCards(unittest.TestCase):
    """The card fields sim/diode-unit-probe/run.sh emits must satisfy R1 and R2.

    Its committed record is grandfathered; a fresh one from the same runner is
    not, so the emitter's RESULT line goes through the real parser and the real
    checker under a path no grandfather covers. PDK-free: the runner's function
    definitions run against fake model cards; its preamble (PDK, ngspice) is
    never executed.
    """

    RUN_SH = Path(__file__).resolve().parents[2] / "sim/diode-unit-probe/run.sh"
    FRESH = "sim/diode-unit-probe/record-fresh/record.json"
    # model, stem, cj and cjsw as the card writes them, and the same two
    # figures pre-scaled (F/um^2, F/um).
    MODELS = (
        ("pd2nw", "sky130_fd_pr__diode_pd2nw_05v5", "0.00074079", "9.88e-011",
         7.4079e-16, 9.88e-17),
        ("pw2nd", "sky130_fd_pr__diode_pw2nd_05v5", "0.0013459", "3.6001e-011",
         1.3459e-15, 3.6001e-17),
    )
    # The pd2nw card's other parameters, standing in for both models.
    REST = ("+ js = 2.1483e-017\n+ jsw = 8.04e-016\n+ n = 1.3632\n+ rs = 600\n"
            "+ ik = '4.76e-008/1e-12'\n+ pb = 0.6587\n+ mj = 0.34629\n"
            "+ php = 0.7418\n+ mjsw = 0.29781\n+ tref = 30\n+ area = 1.0e+12\n")

    @classmethod
    def runner_functions(cls):
        """Every top-level function definition of run.sh, and nothing else."""
        defs, inside = [], False
        for line in cls.RUN_SH.read_text().splitlines(keepends=True):
            if re.match(r"^[a-z_]+\(\) \{", line):
                inside = True
            if inside:
                defs.append(line)
            if inside and line == "}\n":
                inside = False
        return "".join(defs)

    @classmethod
    def setUpClass(cls):
        with tempfile.TemporaryDirectory() as t:
            mdir = Path(t)
            for _, stem, cj, cjsw, _, _ in cls.MODELS:
                (mdir / f"{stem}.model.spice").write_text(
                    f".model {stem} d\n"
                    f"+ cj = '{cj}*1e-12*sky130_fd_pr__pfet_01v8__ajunction_mult'\n"
                    f"+ cjsw = '{cjsw}*1e-6*sky130_fd_pr__pfet_01v8__pjunction_mult'\n"
                    + cls.REST)
            deck = subprocess.run(
                ["bash", "-c", cls.runner_functions() + '\nmdir="$1"; emit 27\n',
                 "bash", str(mdir)],
                capture_output=True, text=True, check=True).stdout
        lines = [ln[len('echo "'):-1] for ln in deck.splitlines()
                 if ln.startswith('echo "RESULT cards_')]
        cls.results, _ = sr.parse_log("\n".join(lines))
        assert len(cls.results) == len(cls.MODELS), deck

    def test_card_fields_pass_the_evidence_check_ungrandfathered(self):
        rec = copy.deepcopy(GOOD)
        rec["runs"] = {"m": {"results": self.results}}
        self.assertEqual(ef.check_record(json.dumps(rec), self.FRESH), [])

    def test_the_card_under_test_is_named_on_every_pd_instance(self):
        # issue #340: the second argument selects the pd2nw card. Every Dpd instance and
        # the card line must name that card, or a record would measure one and describe another.
        stem = "sky130_fd_pr__diode_pd2nw_11v0"
        with tempfile.TemporaryDirectory() as t:
            mdir = Path(t)
            for _, stem0, cj, cjsw, _, _ in self.MODELS:
                name = stem if "pd2nw" in stem0 else stem0
                (mdir / f"{name}.model.spice").write_text(
                    f".model {name} d\n"
                    f"+ cj = '{cj}*1e-12*sky130_fd_pr__pfet_g5v0d10v5__ajunction_mult'\n"
                    f"+ cjsw = '{cjsw}*1e-6*sky130_fd_pr__pfet_g5v0d10v5__pjunction_mult'\n"
                    + self.REST)
            deck = subprocess.run(
                ["bash", "-c", self.runner_functions()
                 + '\npd_model="$1"; mdir="$2"; emit 27\n', "bash", stem, str(mdir)],
                capture_output=True, text=True, check=True).stdout
        pd = [ln for ln in deck.splitlines() if re.match(r"^Dpd\d+ ", ln)]
        self.assertEqual(len(pd), 8, deck)
        self.assertTrue(all(f" 0 {stem} area=" in ln for ln in pd), pd)
        card, _ = sr.parse_log("\n".join(ln[len('echo "'):-1] for ln in deck.splitlines()
                                         if ln.startswith('echo "RESULT cards_')))
        self.assertEqual(card["cards_pd2nw"]["model"], stem)
        self.assertTrue(all("pd2nw_05v5" not in ln for ln in deck.splitlines()
                            if ln.startswith(("Dpd", "echo \"RESULT cards_pd2nw"))), deck)

    def test_one_card_figure_per_capacitance_parameter_named_for_its_domain(self):
        for m, _, _, _, cj, cjsw in self.MODELS:
            card = self.results[f"cards_{m}"]
            self.assertEqual(sorted(k for k in card if k.startswith("cj")),
                             ["cj_prescaled_F_per_um2", "cjsw_prescaled_F_per_um"], m)
            self.assertEqual(card["cj_prescaled_F_per_um2"], cj, m)
            self.assertEqual(card["cjsw_prescaled_F_per_um"], cjsw, m)

    def test_units_comment_names_pre_conversion_source_units(self):
        for m, card in self.results.items():
            units = card["units_comment"]
            self.assertTrue(units.startswith("pre-conversion_source_units_"),
                            f"{m}: {units}")


class AppendOnly(unittest.TestCase):
    def test_add_passes(self):
        self.assertEqual(ao.violations("A\tsim/exp/record/new.json\nM\tREADME.md\n"), [])

    def test_modify_rejected(self):
        self.assertTrue(ao.violations("M\tsim/pdk-smoke/record/record.json\n"))

    def test_delete_rejected(self):
        self.assertTrue(ao.violations("D\tsim/pdk-smoke/record/record.json\n"))

    def test_outside_sim_ignored(self):
        self.assertEqual(ao.violations("D\tdesign/README.md\nM\tspec/io-ring.md\n"), [])

    def test_non_record_sim_paths_pass(self):
        # The guard protects evidence, not code or index: the harness and
        # index files around the records stay modifiable (issue #109).
        self.assertEqual(ao.violations("M\tsim/README.md\nM\tsim/lib/simrec.py\n"
                                       "M\tsim/clamp-probe/run.sh\nD\tsim/pdk.json\n"
                                       "A\tsim/new-probe/README.md\n"), [])

    def test_non_json_record_evidence_rejected(self):
        # A log inside record/ is evidence even though is_record() (which is
        # .json-only) would not match it; this pins the record-directory rule
        # over the is_record() shape.
        self.assertTrue(ao.violations("M\tsim/clamp-probe/record/logs/probe.log\n"))
        self.assertTrue(ao.violations("D\tsim/pdk-smoke/record/netlists/smoke.sp\n"))

    # --- base handling: an absent or unresolvable base fails closed ---

    def sha_base_repo(self, edit_record):
        """Temp repo; BASE commit holds one record, HEAD edits or adds one.

        Returns (root, base_sha): the SHA a merge_group event would hand the
        gate (github.event.merge_group.base_sha).
        """
        d = tempfile.TemporaryDirectory()
        self.addCleanup(d.cleanup)
        root = Path(d.name)
        run = lambda *a: subprocess.run(["git", *a], cwd=root, check=True,
                                        capture_output=True, text=True)
        run("init", "-q")
        run("config", "user.name", "t")
        run("config", "user.email", "t@example.com")
        rec = root / "sim" / "exp" / "record"
        rec.mkdir(parents=True)
        (rec / "old.json").write_text("{}\n")
        (root / "README.md").write_text("baseline\n")
        run("add", "-A")
        run("commit", "-qm", "baseline")
        base = run("rev-parse", "HEAD").stdout.strip()
        if edit_record:
            (rec / "old.json").write_text("{}\n{}\n")
        else:
            (rec / "new.json").write_text("{}\n")
        run("add", "-A")
        run("commit", "-qm", "head commit")
        return root, base

    def run_in(self, root, argv):
        old = os.getcwd()
        os.chdir(root)
        self.addCleanup(os.chdir, old)
        err = io.StringIO()
        with contextlib.redirect_stderr(err):
            rc = ao.main(argv)
        return rc, err.getvalue()

    def test_merge_group_sha_base_catches_edit(self):
        root, base = self.sha_base_repo(edit_record=True)
        rc, err = self.run_in(root, [base])
        self.assertEqual(rc, 1)
        self.assertIn("old.json", err)

    def test_merge_group_sha_base_passes_add(self):
        root, base = self.sha_base_repo(edit_record=False)
        rc, err = self.run_in(root, [base])
        self.assertEqual(rc, 0)

    def test_empty_base_fails_explicitly(self):
        rc, err = self.run_in(Path.cwd(), [""])
        self.assertEqual(rc, 2)
        self.assertIn("no usable base", err)

    def test_origin_only_base_fails_explicitly(self):
        # the shape an empty github.base_ref leaves in the old template
        rc, err = self.run_in(Path.cwd(), ["origin/"])
        self.assertEqual(rc, 2)
        self.assertIn("no usable base", err)

    def test_unresolvable_base_fails_explicitly(self):
        root, base = self.sha_base_repo(edit_record=False)
        rc, err = self.run_in(root, ["0" * 40])
        self.assertEqual(rc, 2)
        self.assertIn("does not resolve", err)


class LvsReports(unittest.TestCase):
    NAME = "sky130_ioring_gpio.json"

    def good(self, name=None):
        name = name or self.NAME
        exp = lr.EXPECTATIONS[name]
        return json.dumps({
            "status": "match",
            "mismatch_count": 0,
            "counts": {"devices": dict(exp["devices"])},
            "body_verification": {"status": lr.BODY_STATUS[exp["body_inspection"]],
                                  "device_classes": [],
                                  "device_count": exp["body_device_count"],
                                  "inspected_count": exp["body_inspected_count"],
                                  "finding_count": 0},
        })

    def expect(self, name=None):
        return lr.EXPECTATIONS[name or self.NAME]

    def mutated(self, fn, name=None):
        rep = json.loads(self.good(name))
        fn(rep)
        return json.dumps(rep)

    def populate(self, root, skip=None, extra=None):
        d = Path(root) / "signoff" / "evidence" / "lvs"
        d.mkdir(parents=True)
        for name in lr.EXPECTATIONS:
            if name != skip:
                (d / name).write_text(self.good(name))
        if extra:
            (d / extra).write_text(self.good())
        return d

    def test_good_report_passes(self):
        self.assertEqual(lr.check_report(self.good(), "r", self.expect()), [])

    def test_mismatch_status_rejected(self):
        errors = lr.check_report(
            self.mutated(lambda r: r.update(status="mismatch")), "r", self.expect())
        self.assertTrue(any("'mismatch'" in e and "status" in e for e in errors))

    def test_body_verification_unverified_rejected(self):
        # the pre-#110 shape: the compare matched, the bodies did not resolve
        def seed(r):
            r["body_verification"] = {"status": "unverified", "device_classes": ["nfet"],
                                      "device_count": 815, "finding_count": 1}
        errors = lr.check_report(self.mutated(seed), "r", self.expect())
        self.assertTrue(any("body_verification.status" in e for e in errors))
        self.assertTrue(any("body_verification.device_count" in e for e in errors))

    def test_missing_body_verification_rejected(self):
        # a missing key must never read as satisfied
        errors = lr.check_report(
            self.mutated(lambda r: r.pop("body_verification")), "r", self.expect())
        self.assertTrue(any("missing body_verification" in e for e in errors))

    def test_missing_counts_devices_rejected(self):
        errors = lr.check_report(
            self.mutated(lambda r: r.pop("counts")), "r", self.expect())
        self.assertTrue(any("counts.devices" in e for e in errors))

    def test_devices_count_drift_rejected(self):
        def seed(r):
            r["counts"]["devices"]["matched"] = 110
        errors = lr.check_report(self.mutated(seed), "r", self.expect())
        self.assertTrue(any("counts.devices.matched" in e for e in errors))

    def test_device_count_drift_rejected(self):
        def seed(r):
            r["body_verification"]["device_count"] = 2
        errors = lr.check_report(self.mutated(seed), "r", self.expect())
        self.assertTrue(any("body_verification.device_count" in e for e in errors))

    def test_vacuous_stream_reads_unchecked(self):
        name = "sky130_ioring_vss.json"
        self.assertEqual(lr.check_report(self.good(name), "r", self.expect(name)), [])

    def test_verified_with_nothing_inspected_rejected(self):
        # the klt 0.9.1 vddio shape (klt#5749), on every stream
        def seed(r):
            r["body_verification"].update(status="verified", inspected_count=0)
        for name in lr.EXPECTATIONS:
            errors = lr.check_report(self.mutated(seed, name), "r", self.expect(name))
            self.assertTrue(any("inspected nothing" in e for e in errors), name)

    def test_unchecked_on_stream_with_devices_rejected(self):
        def seed(r):
            r["body_verification"].update(status="unchecked", inspected_count=0)
        errors = lr.check_report(self.mutated(seed), "r", self.expect())
        self.assertTrue(any("body_verification.status" in e for e in errors))

    def test_inspected_count_drift_rejected(self):
        def seed(r):
            r["body_verification"]["inspected_count"] -= 1
        errors = lr.check_report(self.mutated(seed), "r", self.expect())
        self.assertTrue(any("body_verification.inspected_count" in e for e in errors))

    def test_missing_inspected_count_rejected(self):
        errors = lr.check_report(
            self.mutated(lambda r: r["body_verification"].pop("inspected_count")),
            "r", self.expect())
        self.assertTrue(any("lacks inspected_count" in e for e in errors))

    def test_unknown_report_rejected(self):
        errors = lr.check_report(self.good(), "r", None)
        self.assertTrue(any("no pinned expectation" in e for e in errors))

    def test_invalid_json_rejected(self):
        self.assertTrue(lr.check_report("{not json", "r", self.expect()))

    def test_non_object_top_level_rejected(self):
        self.assertTrue(lr.check_report("[]", "r", self.expect()))

    def test_vacuous_stream_with_devices_rejected(self):
        # the body_inspection declaration is load-bearing, not prose
        name = "sky130_ioring_corner.json"

        def seed(r):
            r["counts"]["devices"] = {"layout": 3, "reference": 3, "matched": 3}
        errors = lr.check_report(self.mutated(seed, name), "r", self.expect(name))
        self.assertTrue(any("body_inspection" in e for e in errors))

    def test_honest_stream_with_no_devices_rejected(self):
        def seed(r):
            r["counts"]["devices"] = {"layout": 0, "reference": 0, "matched": 0}
        errors = lr.check_report(self.mutated(seed), "r", self.expect())
        self.assertTrue(any("body_inspection" in e for e in errors))

    def test_tree_all_reports_pass(self):
        with tempfile.TemporaryDirectory() as t:
            self.populate(t)
            errors, n = lr.check_tree(t)
            self.assertEqual(errors, [])
            self.assertEqual(n, len(lr.EXPECTATIONS))

    def test_tree_absent_report_rejected(self):
        with tempfile.TemporaryDirectory() as t:
            self.populate(t, skip="sky130_ioring_vdd.json")
            errors, _ = lr.check_tree(t)
            self.assertTrue(any("report file absent" in e and "sky130_ioring_vdd.json" in e
                                for e in errors))

    def test_tree_unexpected_report_rejected(self):
        with tempfile.TemporaryDirectory() as t:
            self.populate(t, extra="sky130_ioring_extra.json")
            errors, n = lr.check_tree(t)
            self.assertEqual(n, len(lr.EXPECTATIONS) + 1)
            self.assertTrue(any("no pinned expectation" in e for e in errors))

    def test_tree_tampered_status_rejected(self):
        with tempfile.TemporaryDirectory() as t:
            d = self.populate(t)
            rep = json.loads((d / "ring.json").read_text())
            rep["status"] = "mismatch"
            (d / "ring.json").write_text(json.dumps(rep))
            errors, _ = lr.check_tree(t)
            self.assertTrue(any("ring.json" in e and "'mismatch'" in e for e in errors))

    def test_tree_invalid_json_rejected(self):
        with tempfile.TemporaryDirectory() as t:
            d = self.populate(t)
            (d / "sky130_ioring_gpio.json").write_text("{broken")
            errors, _ = lr.check_tree(t)
            self.assertTrue(any("not valid JSON" in e for e in errors))

    def test_tree_empty_directory_rejected(self):
        # nothing on disk must not read as ten passing streams
        with tempfile.TemporaryDirectory() as t:
            (Path(t) / "signoff" / "evidence" / "lvs").mkdir(parents=True)
            errors, n = lr.check_tree(t)
            self.assertEqual(n, 0)
            self.assertEqual(len(errors), len(lr.EXPECTATIONS))


class DrcNativeReports(unittest.TestCase):
    REV = "f6eeac7dad085ffcc829ccfd721f7b4ce39edcf7"

    def populate(self, root):
        root = Path(root)
        (root / "sim").mkdir()
        (root / "sim/pdk.json").write_text(json.dumps({"open_pdks_revision": self.REV}))
        (root / dn.GDS_REL).mkdir(parents=True)
        out = root / dn.REPORT_REL
        out.mkdir(parents=True)
        for name, cell in dn.STREAMS.items():
            data = f"stream {cell}".encode()
            (root / dn.GDS_REL / f"{cell}.gds").write_bytes(data)
            (out / name).write_text(json.dumps(self.good(cell, data)))
        return out

    def good(self, cell, data):
        return {
            "engine": "klayout", "top": cell, "status": "coverage_unknown",
            "violation_count": 0, "deck": f"$PDK_ROOT/drc/{dn.DECK_NAME}",
            "provenance": {
                "klt_version": "0.10.10", "klayout_version": "0.30.12",
                "input": {"content_hash": "sha256:" + hashlib.sha256(data).hexdigest()},
                "deck": {"name": dn.DECK_NAME, "content_hash": dn.DECK_HASH,
                         "options": {k: "true" for k in dn.OPTIONS}},
                "pdk": {"version": f"open_pdks {self.REV}"},
            },
        }

    def errors_after(self, mutate):
        with tempfile.TemporaryDirectory() as t:
            out = self.populate(t)
            mutate(Path(t), out)
            return dn.check_tree(t)

    def rewrite(self, fn):
        def mutate(_root, out):
            rep = json.loads((out / "ring.json").read_text())
            fn(rep)
            (out / "ring.json").write_text(json.dumps(rep))
        return mutate

    def test_good_tree_passes(self):
        self.assertEqual(self.errors_after(lambda root, out: None), [])

    def test_missing_report_rejected(self):
        for name in dn.STREAMS:
            errors = self.errors_after(lambda root, out: (out / name).unlink())
            self.assertTrue(any("report file absent" in e and name in e for e in errors))

    def test_one_changed_gds_byte_rejected(self):
        def mutate(root, _out):
            gds = root / dn.GDS_REL / "sky130_ioring_vdd.gds"
            data = bytearray(gds.read_bytes())
            data[0] ^= 1
            gds.write_bytes(bytes(data))
        errors = self.errors_after(mutate)
        self.assertEqual(len(errors), 1, errors)
        self.assertIn("input SHA-256", errors[0])

    def test_other_deck_rejected(self):
        errors = self.errors_after(self.rewrite(
            lambda r: r["provenance"]["deck"].update(name="sky130A.lydrc")))
        self.assertTrue(any("deck name" in e for e in errors), errors)
        errors = self.errors_after(self.rewrite(
            lambda r: r["provenance"]["deck"].update(content_hash="sha256:00")))
        self.assertTrue(any("deck content hash" in e for e in errors), errors)

    def test_disabled_rule_group_rejected(self):
        errors = self.errors_after(self.rewrite(
            lambda r: r["provenance"]["deck"]["options"].update(feol="false")))
        self.assertTrue(any("option feol" in e for e in errors), errors)

    def test_violations_rejected(self):
        errors = self.errors_after(self.rewrite(
            lambda r: r.update(status="violations", violation_count=2)))
        self.assertTrue(any("violation_count" in e for e in errors), errors)

    def test_host_path_rejected(self):
        errors = self.errors_after(self.rewrite(lambda r: r.update(note="/home/u/x")))
        self.assertTrue(any("host path" in e for e in errors), errors)

    def test_unexpected_report_rejected(self):
        errors = self.errors_after(lambda root, out: (out / "extra.json").write_text("{}"))
        self.assertTrue(any("unexpected report" in e for e in errors), errors)


if __name__ == "__main__":
    unittest.main()
