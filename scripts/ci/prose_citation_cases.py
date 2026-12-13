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
    )
    BEGIN = ("<!-- cite:begin source=signoff/evidence/drc/ring.json "
             "requires=rules_skipped,deck_scope -->")
    SPEC_BEGIN = ("<!-- cite:begin source=signoff/evidence/drc/ring.json "
                  "requires=rules_checked,rules_skipped,"
                  "layers_in_stream_without_rules,deck_scope,"
                  "unmodeled_rules,voltage_domain_warnings -->")
    END = "<!-- cite:end -->"
    ESCAPE = " <!-- cite:historical -->"

    # Pinned fixture literals, copied from the real documents: the seed
    # assertion only catches drift in the copied tree because these values
    # are spelled out here, never read back from it.
    DECK_HASH = ("029ef177c1f4e872c13cc81093f94a02a9bbfe1f51939a"
                 "88194a83532d60bf7c")
    INPUT_HASH = ("e694e6e96e8f81e013c34f5008961cac"
                  "2998ac885713542028c697db3cc420e0")
    DECK_PIN = ("`provenance.deck.content_hash` is `sha256:"
                + DECK_HASH + "`")

    # One seeded off-by-one per count citation in each marked region.
    OFF_BY_ONE = (
        ("signoff/README.md",
         "`coverage.rules_skipped` is 36", "`coverage.rules_skipped` is 35"),
        ("signoff/README.md",
         "`deck_scope` is 23", "`deck_scope` is 22"),
        ("spec/klt-rule-coverage.md",
         "`rules_checked` (117)", "`rules_checked` (116)"),
        ("spec/klt-rule-coverage.md",
         "`rules_skipped` (36,", "`rules_skipped` (35,"),
        ("spec/klt-rule-coverage.md",
         "`layers_in_stream_without_rules` (7)",
         "`layers_in_stream_without_rules` (6)"),
        ("spec/klt-rule-coverage.md",
         "`deck_scope` (23)", "`deck_scope` (22)"),
        ("spec/klt-rule-coverage.md",
         "`unmodeled_rules` (54)", "`unmodeled_rules` (53)"),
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
            "sha256:029ef177...0bf7c", "sha256:ba0f9788...942e6")
        self.assertTrue(any("signoff/README.md" in e and "ba0f9788" in e
                            for e in errors), errors)

    def test_unknown_ascii_abbreviation_rejected(self):
        errors = self.check_after_replacement(
            "signoff/README.md",
            "sha256:029ef177...0bf7c", "sha256:deadbeef...12345")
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
            "0bf7c`,", "0bf7c`," + self.ESCAPE)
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
            "signoff/README.md", "`66/13`, `69/5`",
            "`99/13`, `69/5`"), [])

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
            "`status: clean`, `violation_count: 0`.",
            self.BEGIN + " `status: clean`, `violation_count: 0`.")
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

    # --- near-miss pins (#146): a de-pinned role must be loud, not a ---
    # --- silent fall-back to set-membership                        ---

    def test_unbackticked_hash_pin_rejected(self):
        # Variant 1: backticks dropped around the hash. The cited hash is
        # the input hash — present in the source — so bare set-membership
        # passes and only the near-miss catches the de-pinned deck role.
        errors = self.check_after_replacement(
            "spec/klt-rule-coverage.md", self.DECK_PIN,
            "`provenance.deck.content_hash` is sha256:"
            + self.INPUT_HASH)
        self.assertTrue(any("provenance.deck.content_hash" in e
                            and "spec/klt-rule-coverage.md" in e
                            and "role pin" in e for e in errors), errors)

    def test_inserted_word_pin_rejected(self):
        # Variant 2: one inserted word ("is now") un-recognises the pin even
        # though the hash is still the correct deck hash — the pin stopped
        # being *asserted*, which is exactly the rot this guards.
        errors = self.check_after_replacement(
            "spec/klt-rule-coverage.md", self.DECK_PIN,
            "`provenance.deck.content_hash` is now `sha256:"
            + self.DECK_HASH + "`")
        self.assertTrue(any("provenance.deck.content_hash" in e
                            and "role pin" in e for e in errors), errors)

    def test_equals_separator_pin_rejected(self):
        # Variant 3: "=" in place of "is".
        errors = self.check_after_replacement(
            "spec/klt-rule-coverage.md", self.DECK_PIN,
            "`provenance.deck.content_hash` = `sha256:"
            + self.DECK_HASH + "`")
        self.assertTrue(any("provenance.deck.content_hash" in e
                            and "role pin" in e for e in errors), errors)

    def test_error_names_canonical_pin_form(self):
        # The near-miss message must carry the fix: the canonical `path` is
        # `sha256:...` spelling, readable straight off the CI log.
        errors = self.check_after_replacement(
            "spec/klt-rule-coverage.md", self.DECK_PIN,
            "`provenance.deck.content_hash` = `sha256:"
            + self.DECK_HASH + "`")
        self.assertTrue(any("`provenance.deck.content_hash` is `sha256:...`"
                            in e for e in errors), errors)

    def test_resolving_path_on_hash_free_line_passes(self):
        # Condition 3: a path name on a line carrying no hash token is
        # prose about the path, not a citation — it must stay silent.
        self.assertEqual(self.check_after_replacement(
            "spec/klt-rule-coverage.md",
            "Deck `sky130`,",
            "Deck hash `provenance.deck.content_hash`,"), [])

    def test_non_hash_resolving_path_beside_hash_passes(self):
        # Condition 2: a path resolving to a list (`coverage.rules_skipped`)
        # or an int (`deck_scope`) is not a hash value, so the near-miss
        # must not trip when a hash shares the line; the count paths behave
        # exactly as before.
        self.assertEqual(self.check_after_replacement(
            "spec/klt-rule-coverage.md",
            "Deck `sky130`,",
            "Deck `sky130` (`coverage.rules_skipped` enumerates 36 "
            "and `deck_scope` counts 23; ref sha256:"
            + self.INPUT_HASH + "),"), [])

    def test_correct_pin_and_near_miss_on_one_line_rejected(self):
        # The documented two-paths shape: a correct canonical pin for one
        # path and a bare mention of a second path that also resolves to a
        # hash. This is intended to fire, not a defect: suppressing a
        # near-miss on a line that already carries a recognised pin would
        # re-open the hole for a line that pins one path and de-pins the
        # next on the same line. The fix is to pin both canonically.
        errors = self.check_after_replacement(
            "spec/klt-rule-coverage.md",
            "`provenance.input.content_hash` is `sha256:"
            + self.INPUT_HASH + "`,",
            "`provenance.input.content_hash` is `sha256:"
            + self.INPUT_HASH
            + "` and `provenance.deck.content_hash` differs,")
        self.assertTrue(any("provenance.deck.content_hash" in e
                            and "role pin" in e for e in errors), errors)

    def test_historical_escape_does_not_excuse_near_miss(self):
        # Edge case the issue leaves open, decided here: cite:historical
        # excuses hashes *absent from the source*; a near-miss path resolves
        # in the source by definition, so the escape cannot re-canonise an
        # unrecognised pin and the near-miss still errors.
        errors = self.check_after_replacement(
            "spec/klt-rule-coverage.md",
            "`released: true` (newer content than the `ba0f9788…` "
            "pinned",
            "`provenance.deck.content_hash` was `released: true` "
            "(newer content than the `ba0f9788…` pinned")
        self.assertTrue(any("provenance.deck.content_hash" in e
                            and "role pin" in e for e in errors), errors)

    def test_fenced_near_miss_syntax_is_inert(self):
        # Scope: inside a region a fence is inert, so near-miss syntax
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

    # --- split pins (#148): the hash reflowed off the pin line ---------

    def test_split_reflow_wrong_hash_rejected(self):
        # Row 4: the pin reflowed — the name ends its line carrying no
        # hash, and the hash (here the input hash, present in the source,
        # so bare set-membership passes) landed on the next line. The role
        # pin stopped being asserted; the one-line lookahead must be loud.
        errors = self.check_after_replacement(
            "spec/klt-rule-coverage.md", self.DECK_PIN,
            "`provenance.deck.content_hash` is\n`sha256:"
            + self.INPUT_HASH + "`")
        self.assertTrue(any("provenance.deck.content_hash" in e
                            and "split across lines" in e
                            and "spec/klt-rule-coverage.md" in e
                            for e in errors), errors)

    def test_split_reflow_correct_hash_still_rejected(self):
        # Even with the reflowed hash still the correct deck value, the
        # split pin asserts set-membership only — the de-pin is the
        # defect, so the value is never consulted and this stays an error.
        errors = self.check_after_replacement(
            "spec/klt-rule-coverage.md", self.DECK_PIN,
            "`provenance.deck.content_hash` is\n`sha256:"
            + self.DECK_HASH + "`")
        self.assertTrue(any("provenance.deck.content_hash" in e
                            and "split across lines" in e for e in errors),
                        errors)

    def test_split_reflow_without_connector_rejected(self):
        # A reflow that drops the connector entirely leaves the bare name
        # as the line's last token; the lookahead still completes it. (A
        # connector is optional; sentence punctuation is not.)
        errors = self.check_after_replacement(
            "spec/klt-rule-coverage.md", self.DECK_PIN,
            "`provenance.deck.content_hash`\n`sha256:"
            + self.INPUT_HASH + "`")
        self.assertEqual(len(errors), 1, errors)
        self.assertIn("split across lines", errors[0])

    def test_split_reflow_error_names_canonical_single_line_form(self):
        # The split-pin message must carry the fix — the canonical
        # single-line spelling — readable straight off the CI log.
        errors = self.check_after_replacement(
            "spec/klt-rule-coverage.md", self.DECK_PIN,
            "`provenance.deck.content_hash` is\n`sha256:"
            + self.INPUT_HASH + "`")
        self.assertTrue(any("`provenance.deck.content_hash` is `sha256:...`"
                            " on one line" in e for e in errors), errors)

    def test_adversarial_sentence_name_passes(self):
        # The measured false positive the narrowing exists for: a
        # resolving name ending a sentence (punctuation after the closing
        # backtick), with an unrelated hash opening the next line. Prose,
        # not a pin — the naive lookahead fires here, the narrowed rule
        # must stay quiet.
        self.assertEqual(self.check_after_replacement(
            "spec/klt-rule-coverage.md", self.DECK_PIN,
            "The deck is named by `provenance.deck.content_hash`.\n"
            "The input stream is `sha256:"
            + self.INPUT_HASH + "`"), [])

    def test_split_candidate_without_following_hash_passes(self):
        # The lookahead alone asserts nothing: a candidate line whose next
        # non-blank line carries no hash stays prose.
        self.assertEqual(self.check_after_replacement(
            "spec/klt-rule-coverage.md", self.DECK_PIN,
            "`provenance.deck.content_hash` is\n"
            "asserted against the curated deck's provenance."), [])

    def test_split_lookahead_never_crosses_region_end(self):
        # A candidate on the region's last line must not complete against
        # a hash sitting after cite:end — the lookahead is region-bounded.
        self.assertEqual(self.check_after_replacement(
            "spec/klt-rule-coverage.md", self.END,
            "`provenance.deck.content_hash`\n"
            + self.END + "\n`sha256:" + self.INPUT_HASH + "`"), [])

    def test_split_candidate_as_final_line_does_not_crash(self):
        # An unterminated region whose final line is a candidate: only the
        # unterminated error fires — the lookahead never runs past EOF.
        errors = self.check_after_replacement(
            "spec/klt-rule-coverage.md", self.END,
            "`provenance.deck.content_hash` is")
        self.assertEqual(len(errors), 1, errors)
        self.assertIn("unterminated cite region", errors[0])

    def test_historical_escape_on_split_hash_yields_two_errors(self):
        # cite:historical on the reflowed hash line: the escape excuses
        # hashes absent from the source, and this one (the input hash) is
        # present, so escape-but-matches fires on the hash line AND the
        # split-pin error fires on the name line — the escape does not
        # re-canonise the split pin (consistent with #146).
        errors = self.check_after_replacement(
            "spec/klt-rule-coverage.md", self.DECK_PIN,
            "`provenance.deck.content_hash` is\n`sha256:"
            + self.INPUT_HASH + "`" + self.ESCAPE)
        self.assertEqual(len(errors), 2, errors)
        self.assertTrue(any("split across lines" in e for e in errors),
                        errors)
        self.assertTrue(any("matches the source" in e for e in errors),
                        errors)

    def test_split_candidate_blank_line_breaks_lookahead(self):
        # #151 row 1: a blank line between the name line and the hash
        # completed the old non-blank lookahead. A reflow never inserts a
        # paragraph break, so the lookahead is the immediately-next line
        # only — the blank line ends it and this stays quiet. (The bare
        # hash is the input hash, present in the source, so bare
        # set-membership passes; only the split pin can fire.)
        self.assertEqual(self.check_after_replacement(
            "spec/klt-rule-coverage.md", self.DECK_PIN,
            "`provenance.deck.content_hash` is\n\n`sha256:"
            + self.INPUT_HASH + "`"), [])

    def test_split_candidate_list_item_passes(self):
        # #151 row 2: the more plausible shape — a spec doc's two-item
        # list, not a reflow. A candidate line that itself begins a list
        # item or table cell never starts the lookahead.
        self.assertEqual(self.check_after_replacement(
            "spec/klt-rule-coverage.md", self.DECK_PIN,
            "- `provenance.deck.content_hash`\n"
            "- the input stream is `sha256:"
            + self.INPUT_HASH + "`"), [])

    def test_split_immediately_next_line_still_fires(self):
        # #151: the narrowed lookahead keeps its one true positive — a
        # hash on the immediately-next line still completes the candidate,
        # exactly one error, naming the fix.
        errors = self.check_after_replacement(
            "spec/klt-rule-coverage.md", self.DECK_PIN,
            "`provenance.deck.content_hash` is\n`sha256:"
            + self.INPUT_HASH + "`")
        self.assertEqual(len(errors), 1, errors)
        self.assertIn("split across lines", errors[0])

    def test_version_number_lead_is_not_a_list_marker(self):
        # #151: the disqualification's trailing whitespace is
        # load-bearing — the real spec's `0.9.1 on \`layout/gds/…\``
        # version prose (the line above the deck pin) starts with a
        # digit-dot but is not an ordered-list marker, so a candidate led
        # by that shape must still complete the lookahead.
        errors = self.check_after_replacement(
            "spec/klt-rule-coverage.md", self.DECK_PIN,
            "0.9.1 records the deck `provenance.deck.content_hash` "
            "is\n`sha256:" + self.INPUT_HASH + "`")
        self.assertEqual(len(errors), 1, errors)
        self.assertIn("split across lines", errors[0])
