# klt rule coverage for the I/O rule classes (sky130)

Answers the first open question of issue #2: which I/O-specific rules does
klt's sky130 deck check today? A rule class listed "not checked" is a
friction item filed upstream, not a rule to ignore; signoff reports it as
"not checked", never "clean" (SIGN.1).

**Inspected**: klt `0.7.1.dev1765+gb61f753d0369`; sky130 curated deck content
hash `sha256:f3e6a304b5d7e02301b14643fab17e3a455e145b4ba684dc66b645c2016e5865`;
PDK sky130A, open_pdks `f6eeac7d`. Single local, read-only runs; no layout was
checked. The curated deck is `klt drc --deck sky130` (default engine); the
other engine, `klt drc --engine klayout`, runs the PDK's own KLayout deck
(`libs.tech/klayout/drc/sky130A_mr.drc`).

## Re-inspection 2026-10-22

Same open_pdks `f6eeac7d`; klt `0.7.1.dev2419+ga7dfbc5ce95d`; sky130 extraction
deck hash `sha256:ba0f97887e3d231aec8b54f1f52f2941ded0228f0234b6759712bcaca0e942e6`
(the survey below used the earlier hash). The deck is still marked
`released: False`. What changed, from `klt deck info` and `klt deck devices`:

- Diodes: the extraction deck now lists `diode_pw2nd_05v5`, `_lvt`, `_nvt`,
  `_11v0` and `diode_pd2nw_05v5`, `_lvt`, `_hvt`, `_11v0`. The "Protection diodes
  in LVS" row below is historical; #3803 is closed (klayout-tools PR #3863).
  Devices flagged ESD (`areaid.ed`) are excluded from diode recognition by
  design, so an ESD-marked clamp device is a separate question (not examined).
- Marker-layer rules: `klt deck info` now prints a "NOT ENFORCED" list for sky130
  that includes `hvi.1`, `hvi.2a`, `hvntm.1`, `hvntm.2`, `hvtp.1`, `hvtp.2`,
  `hvtr.1`, `hvtr.2`, `pad.2` and `rdl.1/.2`; #3802 is closed by that disclosure
  (PR #3848), not by adding the checks. The curated deck's thick-oxide coverage is
  unchanged: still `nwell.enclosed.hvi.1` plus grid / angle rules.
- Rail continuity: documented as a `klt erc` nets/ties recipe (PR #3846); no new
  verb. Not exercised here (no layout yet).
- Latch-up and ESD: still no rule in either deck. klt's own docs now say the open
  `sky130A_mr.drc` defines none.
- New evidence for the latch-up row: the PDK's *Magic* tech file
  (`libs.tech/magic/sky130A.tech`) transcribes SkyWater tap-distance rules LU.2,
  LU.2.1 and LU.3 at 15 µm (6 µm where the chip-top latch-up marker is absent).
  That is a checker klt does not run; `klt tap-distance` can enforce 15 µm only if
  the caller supplies the figure (see `review-2026-10.md`, gate G4).

## How the numbers were obtained

```
klt deck rules --deck sky130 --format json     # 150 rules, 75 after dropping ongrid / angle rules
klt deck devices --deck sky130                 # device classes recognised for extraction / LVS
klt deck info                                  # same class list, release status
klt pdk corners --pdk sky130A                  # model-library corner names
klt ring-check --help ; klt tap-distance --help; klt erc --help
# native deck rule ids: the output(...) names in sky130A_mr.drc (178 unique ids)
```

## Coverage by rule class

| Class | Curated deck (`--engine curated`) | Native deck (`--engine klayout`) | Other klt command | Verdict | Upstream |
|---|---|---|---|---|---|
| Thick-oxide / high-voltage layers (hvi, hvntm, vhvi, uhvi) | Only `nwell.enclosed.hvi.1` (the HV n-well must sit inside the hvi marker); `hvi`, `hvntm`, `vhvi`, `uhvi` and `pad` carry only grid and angle rules | `hvi.1`, `hvi.2a`, `hvntm.1`, `hvntm.2`, `hvtp.*`, `hvtr.*`, `dnwell.1`, `dnwell.2`, `nwell.9`, `pad.2` | none | **Partly checked.** Width / spacing of the thick-oxide marker layers only via the native engine, which needs a standalone `klayout` binary | [klayout-tools#3802](https://github.com/2AMLogic/klayout-tools/issues/3802) |
| Latch-up distance (tap spacing) | No rule | No rule (no id contains latch / tap distance) | `klt tap-distance` computes a distance for a caller-supplied value | **Not checked by any deck.** The command exists; the foundry value is not in the deck. LU.2 / LU.3 use interim internal values | #3802 |
| Guard ring | No rule | No rule | `klt ring-check` asserts a layer set forms a single closed annulus (geometry only; no net or construction check) | **Checkable for closure only.** Construction (p+ ring on VSS, n+ ring on VDDIO) is not verified | #3802 |
| ESD (implant / marker / device rules) | No rule | No rule (no id contains esd) | none | **Not checked.** SIGN.5 reads "not checked" | #3802 |
| Protection diodes in LVS | (Original survey; superseded, see re-inspection above.) No diode class: classes are nfet, pfet, pnp, two MiM caps and eight resistor kinds | n/a | `klt extract` / `klt lvs` use the curated classes | **Not extracted.** A protection network would be missing from the extracted netlist | [klayout-tools#3803](https://github.com/2AMLogic/klayout-tools/issues/3803) |
| Ring continuity (rail through every abutment, no floating well) | n/a | n/a | `klt erc` is an antenna / connectivity-ratio check; `klt components` reports connected components but takes no expected nets and returns no pass / fail | **Not checked directly.** SIGN.4's interim method composes `klt components` and `klt tap-distance` | [klayout-tools#3804](https://github.com/2AMLogic/klayout-tools/issues/3804) |
| N-well enclosure of a tap (difftap.10) | Not in the 0.9.1 deck the committed reports pin; `tap.enclosed.nwell.1` is in later builds (2AMLogic/klayout-tools#9037) | Not inspected | none | **Not checked by the pinned deck.** All nine standalone cells (the eight edge cells and the corner) are drawn to pass the later rule and were measured on it once (2026-12-06, below); the committed reports stay silent until the klt pin is bumped | #9037 |

The same two gaps exist for the `gf180mcu` deck and are already tracked
upstream (#3792, #3793); the sky130 reports are separate issues because the
decks and rule ids differ.

## What this means for the spec

- DRC "clean" (SIGN.1) means clean against the rules in the pinned deck. For
  the I/O classes above it says nothing about latch-up distance or ESD.
- The two latch-up distances in LU.2 / LU.3 are interim and flagged as such in
  the spec; they are replaced when the foundry figure is pinned.
- Corner names: `klt pdk corners --pdk sky130A` shows `tt ff ss sf fs` present,
  with `ff ss sf fs` marked "complete: no" (MOS-only skew); see decision 0003.

## Not checked in this survey

- The native deck was read, not run: layout now exists (`layout/gds/`, ten
  committed streams — one of them, `sky130_ioring_ring.gds`, was the report
  above's input), but every run here used the curated deck; the native
  engine's rules were never executed.

## Cross-check against Magic and the PDK runset (2026-12-22)

Issue #308. Magic's `drc(full)` reports 14 error kinds on the committed ring
that the pinned klt deck does not. Each is classified below as a **deck
coverage gap** (a rule the foundry has and the deck lacks or mis-thresholds),
a **Magic read artifact** (part of a message comes from how Magic derives
types, not from geometry a foundry rule forbids), a **geometry violation** the
committed reports do not show, or **unresolved**. No message is only a read
artifact; where one applies it is named inside the disposition. Every run was read-only and one-off;
none of the outputs is committed evidence, and the committed reports above are
unchanged. Tools: Magic 8.3 revision 683 ("Using technology sky130A, version
1.0.588-52-gf6eeac7"), open_pdks `f6eeac7d`, the PDK's own KLayout runset
`libs.tech/klayout/drc/sky130A_mr.drc` (release `2024.2.11_01.09`) under
KLayout 0.30.12 with `feol`, `beol` and `offgrid` on, the signoff pin
`klt 0.9.1` (`uvx --with klayout==0.30.13 --from klayout-tools==0.9.1 klt`,
deck `sha256:029ef177…`, 153 rules, 54 NOT ENFORCED) and klt
`0.10.11.dev199+g72e40ba8e020` (348 NOT ENFORCED) for current upstream.

### Inputs

| Item | Value |
|---|---|
| Stream | `layout/gds/sky130_ioring_ring.gds`, SHA-256 `e694e6e96e8f81e013c34f5008961cac2998ac885713542028c697db3cc420e0`, the committed report's `provenance.input.content_hash` |
| Sequence | the PDK's `libs.tech/magic/run_standard_drc.py <path>.gds` with `PDK_ROOT` at open_pdks `f6eeac7d` and `PDK=sky130A`: the installed `sky130A.magicrc`, `drc euclidean on`, `drc style drc(full)`, `gds flatten true`, `gds read`, `load sky130_ioring_ring`, `select top cell`, `expand`, `drc catchup`, `drc listall why` |
| Result | 14 messages, 7371 rectangles, 9 s wall; the same messages and counts as the baseline table in #308, and byte-identical across two runs on this host |

The counts are rectangles per message, not violations: Magic splits one error
region into tiles. After `snap internal` the `%d` in a message prints the rule
distance in internal units of 5 nm, so `< 16` is 0.080 µm and `< 1` is
Magic's 1-unit exact-coincidence companion of a cross-plane
`touching_illegal` rule (`drcMaskSpacing` in `drc/DRCtech.c`), not a spacing.

### Classification

"Deck" is the pinned `klt 0.9.1` curated deck; "runset" is `sky130A_mr.drc`.
All the deck rules named were in the committed report's `rules_checked` and
clean.

| Magic message (rects) | Magic rule in `sky130A.tech` | Pinned deck | Runset | Disposition |
|---|---|---|---|---|
| `li.5`, LI over diffusion contact (4038) | `surround ndc/li,… *li,rli,coreli 80 directional` | `li1.enclosing.licon1.1`: `li1.drawing` 67/20 over `licon1.drawing` 66/44, plain `enclosing` **0.0** — the zero floor, not the 0.08 one-of-two-adjacent-sides rule; not in NOT ENFORCED | `li.5` present | **Violation + gap.** 1536 licons on `diff`, all in GPIO instances |
| `met1.5`, met1 over mcon (2494) | `surround mcon/m1 *met1 60 directional` | `met1.enclosing.mcon.1`: `met1.drawing` 68/20 over `mcon.drawing` 67/44, 0.03 (`m1.4`); `m1.5` in NOT ENFORCED | `m1.5` present | **Violation + gap** (disclosed) |
| `licon.7`, N-tap (72) and P-tap (211) | `surround nsc/a *nsd,… 120 directional`, `surround psc/a *psd,… 120 directional` | `tap.enclosing.licon.1`: `tap.drawing` 65/44 over `licon1.drawing` 66/44, **0.0**; not in NOT ENFORCED | absent | **Violation + gap.** 92 tap licons in the clamp cells |
| `x.2` on diff and tap (68) | `angles allactive 90` | `tap.angle.1`, `diff.angle.1`: `angle_limit_deg` **45**, provenance `x.2c` — the UHVI-only exception applied everywhere, marker-blind | `x.2` selects polygon corners below 90° outside `areaid_en & uhvi` | **Violation on tap + gap.** 16 45° tap edges, the corner chamfers; `diff` has none |
| `x.2` on local interconnect (52) | `angles *locali,rli 90` | `li1.angle.1`: 45°, provenance `x.3a` | `x.3a` selects polygon corners below 45° | **Unresolved.** The same 16 chamfer edges occur on li1. Published text and Magic require axis-aligned edges on periphery li1, while the runset cites the 45° rule `x.3a`. |
| `nwell.8`, HV to LV (85) | `cifspacing mvnwell lvnwell 2000 touching_illegal`; `mvnwell` = nwell ∩ hvi, `lvnwell` = nwell − hvi; net-blind | `nwell.space.1` 1.27 (`nwell.2a`), `nwell.enclosed.hvi.1` (`nwell.9`); no `hvnwell.8`; not in NOT ENFORCED | absent | **Violation + gap**, plus a Magic read artifact on one same-net pair |
| `nwell.8`, HV to HV (18) | `cifspacing mvnwell mvnwell 2000 touching_ok` | as above | absent | **Violation** (a VDD well under the receiver's `hvi` box, 1.9 µm from a VDDIO well); label is by marker |
| `capm.8 - via2.4`, `< 20` (78) and `< 1` (56) | `spacing via2 *mimcap 100 touching_illegal`; `mimcap` = met3 ∩ capm 89/44, `mimcc` = via3 ∩ capm grown 0.06 | `capm.width.1`, `capm.space.1`, `met3.enclosing.capm.1`, `capm.enclosing.via3.1`, `capm.separation.via3.1` (0.14); no `capm.8`; not in NOT ENFORCED | absent | **Unresolved, gap regardless.** 16 via2s under the MiM top plates; published value N/A |
| `licon.1b + 2 * li.5` (56), `licon.1c` (40), `rpm.7 + rpm.3` (101), `poly.9` (2) | `width xpc/li 350`, `area xpc/li`, `spacing xhrpoly,uhrpoly,xpc *poly,allfets,mrp1,rmp 400`, `… allfets 480`; `uhrpoly` = urpm 79/20 ∩ polyres 66/13 ∩ poly, `xpc` = (rpm ∪ urpm) ∩ poly − polyres, grown 0.08 | `rpm.width.1`, `urpm.width.1` (1.27) and their ongrid / angle rules; no rule reads 66/13 (it is in `layers_in_stream_without_rules`); none of the five rule ids; not in NOT ENFORCED | absent | **Violation + gap.** The clamp's `res_xhigh_po_0p69` bars carry generic heads |

At klt 0.10.11 every rule id in the "not in NOT ENFORCED" cells is listed
as NOT ENFORCED (`li.5`, `licon.7`, `licon.1b/c`, `licon.1c`, `poly.9`,
`rpm.3`, `rpm.7`, `capm.8`, `hvnwell.8`): the gaps are now disclosed
upstream, none is enforced. The 45° diff / tap threshold is not something the
NOT ENFORCED list can express.

### Evidence

**Two-adjacent-edges enclosures (`li.5`, `met1.5`, `licon.7`).** The rule is
the same in all three: the host must extend the cut by the threshold on at
least one of two adjacent sides at every corner. Reproduced in KLayout with the
runset's own formulation (`host.enclosing(cut, thr, projection).second_edges`,
corner `width` of 1 dbu, `cut.interacting`) and again by measuring each
flagged cut's enclosure directly. Magic's `li.5` diffusion-contact message
includes tap contacts. Of the 100 788 licons it covers (86 140 on `diff` and
14 648 on `tap`), 1536 fail, all on `diff` in GPIO instances. For `met1.5`,
1056 of 6876 mcons fail, all in GPIO. For `licon.7`, 92 of the 14 648 tap
licons fail, in `vdd` (48) and `vddio` (44). In `layout/sky130_devices.py`,
0.20 µm li1 stripes (`LI_W`) over 0.17 µm licons give 0.015 µm of side enclosure, and
`contacts()` leaves 0.06 µm at each contact-column end, so the licons at the
column ends have 0.015 µm and 0.06 µm at a corner (704 + 704 of the 1536; the
other 128 have 0.015 µm on both axes); the 0.26 µm met1 strips give 0.045 µm
over an mcon on both axes; the 0.34 µm tap strips give 0.085 µm over a licon
on the sides and 0.115 µm at the strip end. Representative: licon at (604.315,
684.955)–(604.485, 685.125) under a 0.200 µm li1 stripe; mcon at (587.065,
654.715)–(587.235, 654.885) under a 0.26 µm met1 strip with 0.045 µm below
it; tap licon at (736.595, 442.115)–(736.765, 442.285) with 0.085 µm of tap
each side. The runset agrees on its two rules: on the same stream it reports
`li.5` 150 and `m1.5` 384 items and nothing else. `licon.7` rests on the
published rule text ("Enclosure of licon by one of two adjacent edges of
isolated tap, 0.120 µm") and Magic; the runset has no rule for it.

**Angles (`x.2`).** The stream has 16 45° edges, 5.657 µm long (4 µm legs),
on `tap` 65/44 and the same 16 on `li` 67/20, at the four corners of
`sky130_ioring_corner` — the chamfered guard-ring corners, two per corner —
and none on `diff`. The published rule permits n × 90° on tap except inside
`areaid.en` (81/57) and on periphery li1, and 45° on diff and tap only inside
UHVI (`x.2c`); the stream has neither marker. Magic's `angles` rule checks
each edge's orientation. The runset's `X.with_angle(0..90)` selects polygon
corners with interior angles below 90°. In KLayout 0.30.12 it selects the
two 45° corners of a 45-45-90 triangle, zero on an octagon with 135°
corners, and zero on a square rotated 45° (90° corners). A 45° chamfer
meets an axis-aligned edge at 135°. The ring has 16 diagonal tap edges and
zero tap corners in the runset's range. The deck passes the corners because its
`tap.angle.1` and `diff.angle.1` carry the `x.2c` threshold; CELL.7 mandates
the chamfer and cites "the 45-degree angle rule in the deck", which is that
threshold. The tap corners are therefore a foundry `x.2` violation by the
published text and by Magic, with a spec decision behind the fix; the li1
corners are unresolved between two foundry sources.

**`nwell.8` (`hvnwell.8`).** The published rule is 2.0 µm between an HV
n-well and any n-well **on a different net**; Magic splits `nwell` by the
`hvi` marker (75/20) and checks spacing geometrically, net-blind. In each GPIO
instance, six pairs under 2.0 µm cross the marker boundary (nwell ∩ hvi
against nwell − hvi). The generator's `WELLS` registry identifies four at
1.9 µm (three level shifters and one receiver pair) and one at 1.6 µm
(logic to pull) as VDD (1.8 V) to VDDIO (5 V), all violations. The sixth,
at 1.3 µm, is between the ESD and driver wells. Both are on VDDIO, so the published rule
allows that spacing. Magic classifies the ESD well as LV because it lacks
`hvi`. A separate latch-up rule, `hvnwell.11`, calls for that marker on an
HV net and was outside the checks run here.
The seventh pair is within nwell ∩ hvi. The receiver's `hvi` covers a VDD
well 1.9 µm from a VDDIO well. Magic labels this pair "HV to HV", and the
different nets make it a violation. Controlled copy: with
`hvi` deleted from a scratch copy both `nwell.8` messages go to 0 (85 → 0,
18 → 0) and every other message is unchanged.

**`capm.8`.** The clamp's `mim_cap` draws a met3 bottom plate 0.2 µm larger
than the `capm` plate and lands it with `_via2_stack`; one via2 per plate (16
in the ring) therefore sits under the plate. No via2 is within 0.1 µm of a
plate edge. Controlled copies: deleting those 16 via2s takes both messages to
0 (`< 1` 56 → 0, `< 20` 78 → 0) with every other message unchanged; deleting
the via3s under the plates (480 shapes in each clamp cell) takes `< 20` from
78 to 60 and leaves `< 1`, so 18 of the `< 20` tiles are via2 against
Magic's `mimcc`. The published
rule reads "Min space, no overlap, between via and capm" with value N/A, and
the runset has no `capm.8`, so whether a via2 under the plate is a foundry
violation is unresolved; the deck gap does not depend on it.

**Precision-resistor rules.** The clamp draws its two `res_xhigh_po_0p69`
bars per cell with `polyres` 66/13 over the body and `urpm` 79/20 around it,
so Magic reads `uhrpoly` and `xpc` and applies the precision-resistor rules
(published: `licon.1b` 0.19 µm licon width, `licon.1c` 2.0 µm licon length,
`rpm.3` 0.2 µm enclosure, `rpm.7` 0.2 µm to poly, `poly.9` 0.48 µm). The
heads are generic (`_head` in `layout/sky130_clamp.py`): two 0.17 µm licons on
a 0.20 µm li1, and the head poly outside the `urpm` marker. Controlled
copies: deleting `urpm` takes `licon.1b` 56 → 0, `licon.1c` 40 → 12,
`poly.9` 2 → 0 and `rpm.7 + rpm.3` 101 → 42; deleting `polyres` takes
`licon.1c` 40 → 0 and `licon.1b` 56 → 24. The model in the netlist
(`res_xhigh_po_0p69`) matches the `urpm` marker, so this is a construction
violation on a correctly marked device, not a marker error.

### What this means for SIGN.1

- The committed `status: clean` stands against the 117 rules the pinned deck
  checks, and SIGN.1's "not checked" list grows by the classes above: contact
  enclosure on two adjacent edges (`li.5`, `licon.7`, `m1.5`), the 90° angle
  rule on diff and tap outside their marker context, `hvnwell.8`, `capm.8`,
  and the precision-resistor construction rules.
- Confirmed geometry violations are filed together as #311 with the
  locations above; `capm.8` and the li1 corners are recorded there as
  unresolved, not as violations. None of them is a latch-up rule (#299,
  #303) and none changes the committed evidence.
- The deck side is 2AMLogic/klayout-tools#10366: the two-adjacent-edges rules
  (the `enclosing_adjacent` primitive from klayout-tools#3316 covers
  `via.5a` / `m2.5` / `via2.5` / `via3.5` but not these three), the
  marker-blind 45° threshold on `diff.angle.1` / `tap.angle.1`, and the
  disclosed-but-unenforced rules (klayout-tools#10032, #5233, #5242).
- For `x.2`, zero findings from `--engine klayout` establish that the ring
  passes the runset's corner-angle check. Verifying the 90° edge-orientation
  rule on tap requires inspecting edge directions, as Magic does.
- The native engine was run here for the first time, which answers "Not
  checked in this survey" for one stream only: the runset's own result on the
  ring is `li.5` 150 and `m1.5` 384 items, nothing else.

## Reconciliation with the committed DRC report (regenerated 2026-11-14)

<!-- cite:begin source=signoff/evidence/drc/ring.json requires=rules_checked,rules_skipped,layers_in_stream_without_rules,deck_scope,unmodeled_rules,voltage_domain_warnings -->
Source: `signoff/evidence/drc/ring.json`, `klt drc --deck sky130` by `klt`
0.9.1 on `layout/gds/sky130_ioring_ring.gds` (input stream hash
`provenance.input.content_hash` is `sha256:e694e6e96e8f81e013c34f5008961cac2998ac885713542028c697db3cc420e0`,
the item-2 layout hash). Deck `sky130`,
`provenance.deck.content_hash` is `sha256:029ef177c1f4e872c13cc81093f94a02a9bbfe1f51939a88194a83532d60bf7c`,
`released: true` (newer content than the `ba0f9788…` pinned above, which the <!-- cite:historical -->
2026-10-27 predecessor of this report used).
`status: clean`, `violation_count: 0`. The drawing includes the GPIO's
transistors, diodes and resistor and the supply clamps in `vddio` / `vdd`
(`layout/README.md`), so the checked rules exercise real device geometry; the
pre-clamp predecessor (2026-10-27, `klt` 0.8.0) had skipped 57 rules on
placeholder drawing.

Quoted from the report's `coverage` block:

- `rules_checked` (117) include `nwell.enclosed.hvi.1` — the one thick-oxide
  rule the curated deck models — and, with the whole report `status: clean`,
  it passed. `poly.*`, `npc.*`, `capm*` and `rpm.*` are checked too: the
  clamp's shapes exercise them.
- `rules_skipped` (36, all `no_applicable_geometry`): 36 rule ids — the
  `hvntm` / `hvtp` / `hvtr` / `vhvi` / `uhvi` `.angle.1` and `.ongrid.1`
  rules, `capm2.*`, `met4.enclosing.capm2.1`, `areaid_re.ongrid.1`, and
  `.angle.1` / `.ongrid.1` pairs for marker layers absent from the stream
  (`dnwell`, `lvtn`, `mf`, `ncm`, `nsm`, `pwbm`, `pwde`, `pwell_rs`, `tunm`,
  `vpp`).
- `layers_in_stream_without_rules` (7): `66/13`, `69/5`, `70/5`, `71/5`,
  `72/5`, `81/23`, `235/4` (the resistor marker, the diode marker, the label
  purposes and the placement boundary each edge cell draws, `prBoundary`).
- `deck_scope` (23): `cap2m capm ct difftap li licon m1 m2 m3 m4 m5 npc nsdm nwell poly psdm rpm urpm via via2 via3 via4 x`.
- `unmodeled_rules` (54) include `hvi.1`, `hvi.2a`, `hvntm.1/2`, `hvtp.1/2`, `hvtr.1/2`, `pad.2`, `rdl.1/2`.
- `voltage_domain_warnings` (1): the deck reads the `hvi` marker only for MOS
  device recognition / model binding and for `nwell.enclosed.hvi.1`; no other
  rule reads `hvi`, so every rule applies its general-case threshold to
  geometry drawn inside `hvi` — the 5 V devices are held only to the
  general-case (1.8 V) thresholds (see the thick-oxide row below).
<!-- cite:end -->

Against the classes above:

| Class | Effect of the clean report |
|---|---|
| Thick-oxide / high-voltage layers | **Partly checked.** `nwell.enclosed.hvi.1` ran clean; `hvi.1`, `hvi.2a`, `hvntm.*`, `hvtp.*`, `hvtr.*` are unmodeled, and the marker width / spacing rules exist only in the native engine, never run here. The report's `voltage_domain_warnings` says no rule but `nwell.enclosed.hvi.1` reads `hvi`, so the dimensional rules that ran over the 5 V devices applied the general-case (1.8 V) thresholds — `diff.width.1` checks `difftap.1`'s 0.15 µm where the DRM's medium-voltage column, `difftap.14` (0.29 µm), is not transcribed in this deck. The deck's one `diff.width.1` row therefore does **not** match the 5 V device rule. |
| Latch-up distance | **Still not checked.** No rule in the deck. |
| Guard ring | **Not checked for construction.** Only the metal / diffusion rules in `deck_scope` apply. |
| ESD | **Still not checked.** |
| Metal width / spacing on met3-met5 | Checked (`m3`, `m4`, `m5` in `deck_scope`). |

The per-cell reports are standalone checks of each stream, except
`sky130_ioring_fill_1`, which is checked with `klt drc --tile 3x1` (abutment
context, klayout-tools#4253). Checked alone it reported one `met5.width.1`
(the 12 µm-wide rail is 1 µm long); judged among identical neighbours, as it is
placed, it is clean. Placed in the ring it was already clean. No waiver and no
spec change; the tiled report comes from a klt build on `main` after 0.8.0, see
`signoff/README.md`.

`tap.enclosed.nwell.1` (sky130 `difftap.10`: 0.18 µm of n-well around an n+
tap) is absent from the pinned 0.9.1 deck, so no committed report reads it. On
a later curated deck that lists it (2AMLogic/klayout-tools#9037), every
standalone cell stream — the eight edge cells and the corner — had two
findings, at the exposed abutment ends of its n+ guard strip, while the ring,
whose strip is a closed annulus, had none. Each edge cell and the corner now
extend their n-well 0.18 µm past both abutment edges (`layout/README.md`).
Measured out-of-band on builds that carry #9037 (2026-12-06): klt
`0.10.1.dev578+g1b04133c6d22` (deck `released: false`) reported zero
`tap.enclosed.nwell.1` findings on the eight untiled edge streams and on the
ring, and klayout-tools commit `ae519b7923a1` reported zero findings across
the full curated sky130 deck (with `tap.enclosed.nwell.1` in
`coverage.rules_checked`) on the standalone corner and zero findings on the
ring. Those are one-off measurements outside the committed evidence; the
regenerated reports replace them when the klt pin is bumped.

