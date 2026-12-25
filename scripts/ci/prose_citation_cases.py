"""Prose-citation checker self-tests, split out of test_checkers.py.

One place for the citation grammar's pinned hashes, Markdown fixtures and
seeded defects. The filename is deliberately outside unittest's default
``test*.py`` discovery pattern: test_checkers.py imports ProseCitations from
here, so every collection route (the runner script, ``unittest discover -s
scripts/ci``, or ``test_checkers.py ProseCitations``) loads each test once.
Stdlib only.
"""
import tempfile
import unittest
from pathlib import Path

import check_prose_citations as pc


class ProseCitations(unittest.TestCase):
    # Marked documents and their evidence, copied into a temp root so each
    # test can seed a defect in isolation.
    REPO = Path(__file__).resolve().parents[2]
    GPIO_README = "sim/gpio-extract-probe/README.md"
    FILES = (
        "signoff/README.md",
        "spec/klt-rule-coverage.md",
        "signoff/evidence/drc/ring.json",
        GPIO_README,
        "sim/gpio-extract-probe/record/record.json",
        "sim/gpio-extract-probe/record-pd2nw-11v0/record.json",
    )
    BEGIN = ("<!-- cite:begin source=signoff/evidence/drc/ring.json "
             "requires=rules_checked,rules_skipped,deck_scope -->")
    SPEC_BEGIN = ("<!-- cite:begin source=signoff/evidence/drc/ring.json "
                  "requires=rules_checked,rules_skipped,"
                  "layers_in_stream_without_rules,deck_scope,"
                  "unmodeled_rules,voltage_domain_warnings -->")
    END = "<!-- cite:end -->"
    ESCAPE = " <!-- cite:historical -->"

    # Pinned fixture literals, copied from the real documents: the seed
    # assertion only catches drift in the copied tree because these values
    # are spelled out here, never read back from it.
    DECK_HASH = ("293a797ec83ffe99843aefb706a2af00"
                 "6bb4a99ebb918687cc7f4ada0c7fa257")
    INPUT_HASH = ("4b9fc9bc73ad6d9c21ca8c6d"
                  "14aecba07d1dad5adc3e0ad9b079a94cd675bfca")
    DECK_PIN = ("`provenance.deck.content_hash` is `sha256:"
                + DECK_HASH + "`")

    # One seeded off-by-one per count citation in each marked region.
    OFF_BY_ONE = (
        ("signoff/README.md",
         "`coverage.rules_skipped` is 36", "`coverage.rules_skipped` is 35"),
        ("signoff/README.md",
         "`deck_scope` is 23", "`deck_scope` is 22"),
        ("spec/klt-rule-coverage.md",
         "`rules_checked` (118)", "`rules_checked` (117)"),
        ("spec/klt-rule-coverage.md",
         "`rules_skipped` (36,", "`rules_skipped` (35,"),
        ("spec/klt-rule-coverage.md",
         "`layers_in_stream_without_rules` (6)",
         "`layers_in_stream_without_rules` (5)"),
        ("spec/klt-rule-coverage.md",
         "`deck_scope` (23)", "`deck_scope` (22)"),
        ("spec/klt-rule-coverage.md",
         "`unmodeled_rules` (348)", "`unmodeled_rules` (347)"),
        ("spec/klt-rule-coverage.md",
         "`voltage_domain_warnings` (1)", "`voltage_domain_warnings` (0)"),
        (GPIO_README,
         "`parasitics.r_count` is 435", "`parasitics.r_count` is 436"),
    )

    def tree(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        root = Path(tmp.name)
        for rel in self.FILES:
            dst = root / rel
            dst.parent.mkdir(parents=True, exist_ok=True)
            dst.write_text((self.REPO / rel).read_text())
        return root

    def check_after_replacement(self, rel, old, new):
        root = self.tree()
        path = root / rel
        text = path.read_text()
        self.assertIn(old, text, f"seed defect does not hit {rel}")
        path.write_text(text.replace(old, new, 1))
        return pc.check_root(root)

    def test_unmodified_tree_passes(self):
        self.assertEqual(pc.check_root(self.tree()), [])

    def test_real_tree_passes_with_historical_pins_untouched(self):
        # AC4: the four historical pins (spec/klt-rule-coverage.md, the
        # io-ring survey) sit outside every marked region and must never be
        # scanned; the only excused hash is the one real back-reference.
        self.assertEqual(pc.check_root(self.REPO), [])

    def test_stale_ascii_hash_rejected_and_file_named(self):
        # AC3: the #130/#136 defect — the README deck hash reverted to the
        # 2026-10-22 deck — must fail and name signoff/README.md.
        errors = self.check_after_replacement(
            "signoff/README.md",
            "sha256:293a797e...fa257", "sha256:ba0f9788...942e6")
        self.assertTrue(any("signoff/README.md" in e and "ba0f9788" in e
                            for e in errors), errors)

    def test_unknown_ascii_abbreviation_rejected(self):
        errors = self.check_after_replacement(
            "signoff/README.md",
            "sha256:293a797e...fa257", "sha256:deadbeef...12345")
        self.assertTrue(any("deadbeef...12345" in e for e in errors), errors)

    def test_stale_unicode_hash_rejected_without_escape(self):
        # AC6 (head-only, U+2026): with the escape stripped, the deliberate
        # back-reference becomes an unexcused stale hash.
        errors = self.check_after_replacement(
            "spec/klt-rule-coverage.md", self.ESCAPE, "")
        self.assertTrue(any("ba0f9788…" in e and "does not match any hash" in e
                            for e in errors), errors)

    def test_stale_full_hash_rejected(self):
        # A full 64-hex token matching nothing in the source fails, prefix
        # form or not — the input-stream hash site is a real assertion.
        bogus = "sha256:" + "f" * 64
        errors = self.check_after_replacement(
            "spec/klt-rule-coverage.md",
            "sha256:" + self.INPUT_HASH, bogus)
        self.assertTrue(any("does not match any hash" in e for e in errors),
                        errors)

    def test_probe_hash_present_at_wrong_path_rejected(self):
        gpio_hash = ("36a952b934d163b4e08ed66e2ea88c8c5b"
                     "ca43ffea6beaf006716cfa5b6e3dea")
        errors = self.check_after_replacement(
            self.GPIO_README,
            "sha256:" + gpio_hash, "sha256:" + self.INPUT_HASH)
        self.assertTrue(any("provenance.standalone_gds_sha256" in e
                            and "is cited as" in e for e in errors), errors)

    def test_escape_on_current_hash_rejected(self):
        # AC5: a blanket suppression is itself a CI error — escaping a line
        # whose hash the source contains must fail, so cite:historical cannot
        # silently grow to cover current citations.
        errors = self.check_after_replacement(
            "spec/klt-rule-coverage.md",
            "fa257`,", "fa257`," + self.ESCAPE)
        self.assertTrue(any("matches the source" in e for e in errors), errors)

    def test_escape_hash_forms(self):
        # The real tree's single escape covers the U+2026 abbreviation; the
        # ASCII head...tail spelling of the same stale deck hash is excused
        # the same way when written deliberately.
        self.assertEqual(self.check_after_replacement(
            "spec/klt-rule-coverage.md",
            "`ba0f9788…` pinned above, which the" + self.ESCAPE,
            "`ba0f9788...942e6` pinned above, which the" + self.ESCAPE), [])

    def test_count_off_by_one_rejected(self):
        for rel, old, new in self.OFF_BY_ONE:
            with self.subTest(citation=old):
                errors = self.check_after_replacement(rel, old, new)
                field = old.split("`")[1].split("coverage.", 1)[-1]
                self.assertTrue(any(field in e and "is cited as" in e
                                    for e in errors), errors)

    def test_unknown_count_field_rejected(self):
        errors = self.check_after_replacement(
            "spec/klt-rule-coverage.md",
            "`deck_scope` (23)", "`deck_scope_typo` (23)")
        self.assertTrue(any("absent from" in e for e in errors), errors)

    def test_contents_list_is_not_a_count_citation(self):
        # `field` is `66/13`, ... cites contents, not this source's count —
        # documented out of the asserted grammar, so it must not fire.
        self.assertEqual(self.check_after_replacement(
            "signoff/README.md", "`69/5`, `70/5`",
            "`99/13`, `70/5`"), [])

    def test_marker_mention_inside_inline_code_is_not_a_region(self):
        # Prose that documents the marker syntax inside backticks does not
        # itself open or close a region — the real "What CI checks" bullet
        # tripped the attestation before this rule existed.
        self.assertEqual(self.check_after_replacement(
            "signoff/README.md",
            "Unmarked prose is never scanned",
            "Wrapped prose uses `<!-- cite:begin source=x.json -->` / "
            "`<!-- cite:end -->`. Unmarked prose is never scanned"), [])

    def test_missing_source_file_hard_error(self):
        # AC8: a check that cannot run must not look like one that passed.
        errors = self.check_after_replacement(
            "signoff/README.md", self.BEGIN,
            "<!-- cite:begin source=signoff/evidence/missing.json -->")
        self.assertTrue(any("missing.json" in e and "no such file" in e
                            for e in errors), errors)

    def test_unreadable_source_hard_error(self):
        root = self.tree()
        (root / "signoff/evidence/drc/ring.json").write_text("{not json")
        errors = pc.check_root(root)
        self.assertTrue(any("unreadable evidence JSON" in e for e in errors))

    def test_source_without_coverage_hard_error(self):
        root = self.tree()
        (root / "signoff/evidence/drc/ring.json").write_text('{"kind": "x"}')
        errors = pc.check_root(root)
        self.assertTrue(any("no coverage object" in e for e in errors), errors)

    def test_unterminated_region_hard_error(self):
        errors = self.check_after_replacement(
            "signoff/README.md", self.END, "")
        self.assertTrue(any("unterminated cite region" in e
                            and "signoff/README.md" in e for e in errors))

    def test_end_without_begin_hard_error(self):
        errors = self.check_after_replacement(
            "signoff/README.md", self.BEGIN + "\n", "")
        self.assertTrue(any("cite:end without cite:begin" in e
                            for e in errors), errors)

    def test_nested_begin_hard_error(self):
        errors = self.check_after_replacement(
            "spec/klt-rule-coverage.md",
            "`status: clean_partial`, `violation_count: 0`:",
            self.BEGIN + " `status: clean_partial`, `violation_count: 0`:")
        self.assertTrue(any("nested cite:begin" in e for e in errors), errors)

    def test_omitted_required_count_citation_rejected(self):
        # The omitted-citation half of #130 (issue #144 gap 1): deleting a
        # whole count citation from a region that declares requires= must
        # fail — set-membership asserts what is present, never what is not.
        root = self.tree()
        path = root / "spec/klt-rule-coverage.md"
        text = path.read_text()
        old = ("- `voltage_domain_warnings` (1): the deck reads the `hvi` "
               "marker only for MOS")
        self.assertIn(old, text)
        i, j = text.index(old), text.index(self.END)
        path.write_text(text[:i] + text[j:])
        errors = pc.check_root(root)
        self.assertTrue(any("voltage_domain_warnings" in e
                            and "asserts none" in e for e in errors), errors)

    def test_omitted_citation_without_requires_still_passes(self):
        # requires= is opt-in per region: strip the declaration and the
        # omission is invisible again — a region without the declaration
        # behaves exactly as before.
        root = self.tree()
        path = root / "spec/klt-rule-coverage.md"
        text = path.read_text()
        self.assertIn(self.SPEC_BEGIN, text)
        text = text.replace(
            self.SPEC_BEGIN,
            "<!-- cite:begin source=signoff/evidence/drc/ring.json -->", 1)
        old = ("- `voltage_domain_warnings` (1): the deck reads the `hvi` "
               "marker only for MOS")
        i, j = text.index(old), text.index(self.END)
        path.write_text(text[:i] + text[j:])
        self.assertEqual(pc.check_root(root), [])

    def test_requires_absent_field_rejected(self):
        # A requires= naming a field the source's coverage does not have is
        # a hard error, so the declaration cannot rot into a no-op.
        errors = self.check_after_replacement(
            "spec/klt-rule-coverage.md",
            "requires=rules_checked,", "requires=nonexistent_field,")
        self.assertTrue(any("nonexistent_field" in e and "absent from" in e
                            for e in errors), errors)

    def test_role_pinned_hash_swap_rejected(self):
        # Issue #144 gap 2: the input-stream hash cited where the deck hash
        # is pinned. Both live in the same source, so set-membership alone
        # passes; the path pin must fail the mis-attribution.
        errors = self.check_after_replacement(
            "spec/klt-rule-coverage.md", self.DECK_PIN,
            "`provenance.deck.content_hash` is `sha256:"
            + self.INPUT_HASH + "`")
        self.assertTrue(any("provenance.deck.content_hash" in e
                            and "is cited as" in e for e in errors), errors)

    def test_role_pin_absent_path_rejected(self):
        # A pin naming a path the source does not have fails loudly, so the
        # pin cannot silently rot when the report schema moves.
        errors = self.check_after_replacement(
            "spec/klt-rule-coverage.md",
            "`provenance.deck.content_hash` is",
            "`provenance.no.such.path` is")
        self.assertTrue(any("names a path absent from" in e for e in errors),
                        errors)

    # --- mandatory role pins (#351): an unpinned hash is an error -------

    def assert_unpinned(self, replacement):
        """Replace the spec's deck pin; exactly one unpinned-hash error."""
        errors = self.check_after_replacement(
            "spec/klt-rule-coverage.md", self.DECK_PIN, replacement)
        self.assertEqual(len(errors), 1, errors)
        self.assertIn("spec/klt-rule-coverage.md", errors[0])
        self.assertIn("not pinned to its role", errors[0])
        self.assertIn("`dotted.path` is `sha256:...`", errors[0])

    def test_bare_current_hash_rejected(self):
        for token in ("sha256:" + self.DECK_HASH, "sha256:293a797e...fa257",
                      "293a797e…"):
            with self.subTest(token=token):
                self.assert_unpinned(f"the deck is `{token}`")

    def test_unrecognised_pin_phrasings_rejected(self):
        # The input hash is in the source, so membership alone would pass
        # each of these with the wrong hash in the deck's role.
        path = "`provenance.deck.content_hash`"
        token = "sha256:" + self.INPUT_HASH
        for text in (
                f"{path} is {token}",           # hash backticks dropped
                f"{path} is now `{token}`",     # inserted word
                f"{path} = `{token}`",
                f"provenance.deck.content_hash is `{token}`",
                f"{path} is\n`{token}`",        # reflowed
                f"{path}\n`{token}`",
                f"{path} is\n\n`{token}`",
                f"- {path}\n- the input stream is `{token}`",
                f"Named by {path}.\nThe input stream is `{token}`"):
            with self.subTest(text=text):
                self.assert_unpinned(text)

    def test_pin_does_not_cover_a_second_hash_on_its_line(self):
        self.assert_unpinned(
            self.DECK_PIN + ", input `sha256:" + self.INPUT_HASH + "`")

    def test_hash_after_region_end_is_not_scanned(self):
        self.assertEqual(self.check_after_replacement(
            "spec/klt-rule-coverage.md", self.END,
            self.END + "\n`sha256:" + self.INPUT_HASH + "`"), [])

    def test_path_mention_without_hash_passes(self):
        self.assertEqual(self.check_after_replacement(
            "spec/klt-rule-coverage.md", "Deck `sky130`,",
            "Deck hash `provenance.deck.content_hash`,"), [])

    def test_historical_escape_on_current_unpinned_hash_rejected(self):
        errors = self.check_after_replacement(
            "spec/klt-rule-coverage.md", self.DECK_PIN,
            "`sha256:" + self.INPUT_HASH + "`" + self.ESCAPE)
        self.assertEqual(len(errors), 1, errors)
        self.assertIn("matches the source", errors[0])

    def test_fenced_unpinned_syntax_is_inert(self):
        # Scope: inside a region a fence is inert, so unpinned-hash syntax
        # written as example documentation inside it asserts nothing.
        self.assertEqual(self.check_after_replacement(
            "spec/klt-rule-coverage.md",
            "Quoted from the report's `coverage` block:",
            "Quoted from the report's `coverage` block:\n\n"
            "```\n`provenance.deck.content_hash` = sha256:"
            + "f" * 64 + "\n```\n"), [])

    def test_fenced_marker_example_is_inert(self):
        # Issue #144 gap 3: a fenced example of the convention opens no
        # region and asserts nothing. It used to fail closed with a loud
        # "no such file" / "unterminated region" from the example markers.
        root = self.tree()
        (root / "doc.md").write_text(
            "# documenting the convention\n\n"
            "```markdown\n"
            "<!-- cite:begin source=signoff/evidence/drc/ring.json -->\n"
            "prose with a `deck_scope` (99) count and a bogus hash\n"
            "<!-- cite:end -->\n"
            "```\n")
        self.assertEqual(pc.check_root(root), [])

    def test_fenced_block_inside_region_is_not_asserted(self):
        # Inside a real region a fence is inert too: illustrative hashes in
        # it are example syntax, not citations of this source. (A stale hash
        # hidden in a fence is a deliberate dodge, visible to review — the
        # same act as deleting the citation, which requires= guards.)
        self.assertEqual(self.check_after_replacement(
            "spec/klt-rule-coverage.md",
            "Quoted from the report's `coverage` block:",
            "Quoted from the report's `coverage` block:\n\n"
            "```\nsha256:" + "f" * 64 + "\n```\n"), [])
