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

## G8 disposition (2026-12-22)

Checked again before filing, at klayout-tools `8e72719`: the deck still
carries no latch-up, guard-ring or ESD rule, and no open upstream issue covered
those rules. The remaining gap is tracked in
[klayout-tools #10385](https://github.com/2AMLogic/klayout-tools/issues/10385);
#3802 stays closed as delivered disclosure (PR #3848). Nothing in the classes
below changes: they still read "not checked" (SIGN.1, SIGN.5). The record,
with the check and the decision's provenance, is in `review-2026-10.md`,
section 11.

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
| Latch-up distance (tap spacing) | No rule | No rule | `klt tap-distance` screens the distance to drawn taps of the required polarity in each well region | The ring fails the proposed 6 µm geometric screen. Qualification of each tap by contact and intended rail is unchecked. Magic supplies a separate 15 µm cross-check. See “Latch-up verification method”. | #3802 (closed as disclosure); #10385 |
| Guard ring | No rule | No rule | `klt ring-check` tests for a closed annulus on the intersection of tap and implant for each polarity | Tap-only cuts on scratch copies verify the closure check. Ring construction and contact-to-rail connectivity need separate checks. | #3802 (closed as disclosure); #10385 |
| ESD (implant / marker / device rules) | No rule | No rule | none | **Not checked.** Both decks omit the published `hvntm.7` enclosure check (review section 11.4). SIGN.5 reads "not checked". | #3802 (closed as disclosure); #10385 |
| Protection diodes in LVS | (Original survey; superseded, see re-inspection above.) No diode class: classes are nfet, pfet, pnp, two MiM caps and eight resistor kinds | n/a | `klt extract` / `klt lvs` use the curated classes | **Not extracted.** A protection network would be missing from the extracted netlist | [klayout-tools#3803](https://github.com/2AMLogic/klayout-tools/issues/3803) |
| Ring continuity (rail through every abutment, no floating well) | n/a | n/a | `klt erc` is an antenna / connectivity-ratio check; `klt components` reports connected components but takes no expected nets and returns no pass / fail | **Not checked directly.** SIGN.4's interim method composes `klt components` and `klt tap-distance` | [klayout-tools#3804](https://github.com/2AMLogic/klayout-tools/issues/3804) |
| N-well enclosure of a tap (difftap.10) | `tap.enclosed.nwell.1` (in the pinned 0.10.10 deck) | Not inspected | none | **Checked.** All ten committed curated-deck reports list it and report no violation; removing one cell's n-well end cap makes it fire (`signoff/README.md`) | #9037 (closed) |

The same two gaps exist for the `gf180mcu` deck and are already tracked
upstream (#3792, #3793); the sky130 reports are separate issues because the
decks and rule ids differ.

## What this means for the spec

- DRC "clean" (SIGN.1) means clean against the rules in the pinned deck. For
  the I/O classes above it says nothing about latch-up distance or ESD.
- SIGN.3 screens the distance to drawn tap geometry and checks closure of
  the guard-ring tap diffusion outside the decks. The committed ring exceeds
  the proposed LU.2 distance of 6 µm in the un-waived region. See “Latch-up
  verification method” for the electrical coverage gap and
  `review-2026-10.md` section 10 for the LU.2 and LU.3 dispositions.
- Corner names: `klt pdk corners --pdk sky130A` shows `tt ff ss sf fs` present,
  with `ff ss sf fs` marked "complete: no" (MOS-only skew); see decision 0003.

## Not checked in this survey

- The native deck was read, not run: layout now exists (`layout/gds/`, ten
  committed streams — one of them, `sky130_ioring_ring.gds`, was the report
  above's input), but every run here used the curated deck; the native
  engine's rules were never executed. (As of this survey. The deck has since
  been run: see the 2026-12-22 cross-check below, and the committed reports in
  `signoff/evidence/drc-native/`.)

## Cross-check against Magic and the PDK runset (2026-12-22)

Issue #308. Magic's `drc(full)` reported 14 error kinds on the committed ring
of 2026-12-22 that the pinned klt deck does not. The table and the evidence
below are that day's record; #339 (2026-12-23) corrected the three contact
enclosures, and "After the fix" at the end of this section is the result on
the current stream. Each kind is classified below as a **deck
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
| Stream | `layout/gds/sky130_ioring_ring.gds`, SHA-256 `e694e6e96e8f81e013c34f5008961cac2998ac885713542028c697db3cc420e0`, at the time the committed report's `provenance.input.content_hash` |
| Sequence | the PDK's `libs.tech/magic/run_standard_drc.py <path>.gds` with `PDK_ROOT` at open_pdks `f6eeac7d` and `PDK=sky130A`: the installed `sky130A.magicrc`, `drc euclidean on`, `drc style drc(full)`, `gds flatten true`, `gds read`, `load sky130_ioring_ring`, `select top cell`, `expand`, `drc catchup`, `drc listall why` |
| Result | 14 messages, 7371 rectangles, 9 s wall; the same messages and counts as the baseline table in #308, and byte-identical across two runs on this host |

The counts are rectangles per message, not violations: Magic splits one error
region into tiles. They are not a count per placed instance either. This
hierarchical listing has no rectangle inside two of the eight GPIO instances
or one of the four `vddio` cells, and only part of three more instances,
though each repeats the same cell. With the top cell flattened first
(`flatten`, `load`, `drc check`, `drc catchup`) the same 14 messages give
13 000 rectangles and all 16 GPIO and clamp-cell instances report (1304–1736
per GPIO, 91–109 per clamp cell). Per-site figures below name the listing they
come from. After `snap internal` the `%d` in a message prints the rule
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
| `x.2` on diff and tap (68) | `angles allactive 90` | `tap.angle.1`, `diff.angle.1`: a minimum interior-corner-angle bound (`with_angle(0, limit)`), `angle_limit_deg` **45**, provenance `x.2c` — the UHVI-only exception applied everywhere, marker-blind | `x.2` selects polygon corners below 90° outside `areaid_en & uhvi` | **Violation on tap + two gaps.** 16 45° tap edges, the corner chamfers; `diff` has none. The 45° limit misses acute corners of at least 45°. The 45° and 90° corner tests both return zero on this tap geometry |
| `x.2` on local interconnect (52) | `angles *locali,rli 90` | `li1.angle.1`: the same corner-angle bound, 45°, provenance `x.3a` | `x.3a` selects polygon corners below 45° | **Unresolved; primitive gap regardless.** The same 16 chamfer edges occur on li1. Published text and Magic require axis-aligned edges on periphery li1, while the runset cites the 45° rule `x.3a`. Under either reading the deck's corner test does not inspect edge orientation |
| `nwell.8`, HV to LV (85) | `cifspacing mvnwell lvnwell 2000 touching_illegal`; `mvnwell` = every n-well holding MV diffusion (`bloat-all alldiffmv nwell`, then `grow-min 840`, `bridge 700 600`), `lvnwell` = nwell − `mvnwell`; on this GPIO these equal nwell ∩ hvi and nwell − hvi; net-blind | `nwell.space.1` 1.27 (`nwell.2a`), `nwell.enclosed.hvi.1` (`nwell.9`); no `hvnwell.8`; not in NOT ENFORCED | absent | **Violation + gap**, plus a Magic read artifact on one same-net pair |
| `nwell.8`, HV to HV (18) | `cifspacing mvnwell mvnwell 2000 touching_ok` | as above | absent | **Violation** (a VDD well under the receiver's `hvi` box, 1.9 µm from a VDDIO well); Magic's label follows the diffusion it types under `hvi`, not the net |
| `capm.8 - via2.4`, `< 20` (78) and `< 1` (56) | `spacing via2 *mimcap 100 touching_illegal`; `mimcap` = met3 ∩ capm 89/44, `mimcc` = via3 ∩ capm grown 0.06 | `capm.width.1`, `capm.space.1`, `met3.enclosing.capm.1`, `capm.enclosing.via3.1`, `capm.separation.via3.1` (0.14); no `capm.8`; not in NOT ENFORCED | absent | **Unresolved, gap regardless.** 16 via2s under the MiM top plates; published value N/A |
| `licon.1b + 2 * li.5` (56), `licon.1c` (40), `rpm.7 + rpm.3` (101), `poly.9` (2) | `width xpc/li 350`, `area xpc/li`, `spacing xhrpoly,uhrpoly,xpc *poly,allfets,mrp1,rmp 400`, `… allfets 480`; `xpc` = (rpm 86/20 ∪ urpm 79/20) ∩ poly − polyres 66/13, grown 0.08; the body types `uhrpoly` / `xhrpoly` also require npc 95/20 and are not produced on this stream | `rpm.width.1`, `urpm.width.1` (1.27) and their ongrid / angle rules; no rule reads 66/13 (it is in `layers_in_stream_without_rules`); none of the five rule ids; not in NOT ENFORCED | absent | **Violation + gap, two sites.** The clamp's `res_xhigh_po_0p69` bars and the GPIO's `res_high_po_1p41` both end in generic heads on a marked stub. Magic recognises neither body, so the messages are terminal rules and its body rules did not run |

At klt 0.10.11 every rule id in the "not in NOT ENFORCED" cells is listed
as NOT ENFORCED (`li.5`, `licon.7`, `licon.1b/c`, `licon.1c`, `poly.9`,
`rpm.3`, `rpm.7`, `capm.8`, `hvnwell.8`): the gaps are now disclosed
upstream, none is enforced. Neither angle gap is something the NOT ENFORCED
list can express: the 45° diff / tap limit, or a corner test standing in for
an edge-orientation rule.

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
zero tap corners in the runset's range. The pinned deck uses the same
primitive: `_run_angle_check` in klt 0.9.1 is
`region.merged().with_angle(0, angle_limit_deg)`, which its own docstring
calls "a minimum-angle bound, not an off-axis-edge detector". Run on the
committed `tap` region (KLayout 0.30.13) with only `angle_limit_deg` changed,
it returns 0 at 45° and 0 at 90°; a 45-45-90 control triangle returns 0 and 2.
`li1`, with its 16 diagonal edges, gives 0 at both limits as well. On a square
with one 45° chamfer, the same check returns 0 at 45° and 90°. Raising the
limit to 136° flags all five corners, including the two at 135°. It also flags
all four corners of an axis-aligned square. A corner-angle threshold alone
cannot distinguish edge orientation.

CELL.7 requires 45° chamfers on the rails that CELL.5 assigns to met3, met4
and met5. For the guard rings, CELL.7 requires continuity.
`build_corner` in `layout/sky130_cells.py` applies the same 4 µm chamfer to
both sets of bands in separate loops. On a scratch copy, squaring only the
guard bands kept both guard rings continuous on tap and li1. The symmetric
difference on each metal rail was 0 µm². Magic's two `x.2` listings fell
from 68 rectangles on diff/tap and 52 on li1 to zero each. The diagonal tap
edges on the committed ring violate the published `x.2` rule and can be
corrected within CELL.7. The li1 rule remains unresolved.

**`nwell.8` (`hvnwell.8`).** The published rule is 2.0 µm between an HV
n-well and any n-well **on a different net**; Magic checks spacing
geometrically, net-blind, between two derived layers. `mvnwell` is every
n-well that holds MV diffusion, taken whole (`bloat-all alldiffmv nwell`), then
`grow-min 840` and `bridge 700 600`; `lvnwell` is `nwell` minus that
(`sky130A.tech` 1670–1675, 1694–1695). Diffusion and tap are MV where they
lie under `hvi` (75/20), so the marker acts through them, not on the well. The
pairs below were measured on a GDS-side reconstruction, nwell ∩ hvi against
nwell − hvi. That is not Magic's definition, but it coincides with it on this
GPIO: Magic's own two layers, exported with `cif ostyle drc` and `cif paint`,
are 8 polygons each (628.805 µm² and 2777.041 µm²) and differ from the
reconstruction by 0 µm² in both cases. The two would part where an `hvi` box
cuts through a well or covers a well with no diffusion under it. In each GPIO
instance, six pairs under 2.0 µm cross from one layer to the other. The
generator's `WELLS` registry identifies four at
1.9 µm (three level shifters and one receiver pair) and one at 1.6 µm
(logic to pull) as VDD (1.8 V) to VDDIO (5 V), all violations. The sixth,
at 1.3 µm, is between the ESD and driver wells. Both are on VDDIO, so the published rule
allows that spacing. Magic classifies the ESD well as LV because no diffusion
in it lies under `hvi`. A separate latch-up rule, `hvnwell.11`, calls for that
marker on an HV net and was outside the checks run here.
The seventh pair is within `mvnwell`. The receiver's `hvi` covers a VDD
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

**Precision-resistor rules.** Two sites draw a marked poly resistor, and both
belong to the layout finding. The clamp has two `res_xhigh_po_0p69` bars per
cell (`resistor_chain` in `layout/sky130_clamp.py`, marker `urpm` 79/20). The
GPIO has its series resistor XRS, `res_high_po_1p41` (`res_high_po` in
`layout/sky130_devices.py`, marker `rpm` 86/20;
`design/netlists/sky130_ioring_gpio_esd.spice` line 7). Both draw `polyres`
66/13 over the body with the marker and `psdm` around it, and put `npc` 95/20
only on generic heads: 0.17 µm licons on poly that runs out of the marker, and
no licon on the marked poly.

Magic imports no resistor body at either site, because its body types require
`npc`: `uhrpoly` is urpm ∩ polyres ∩ poly ∩ npc, less rpm and `xpolyterm`;
`xhrpoly` swaps the two markers and adds psdm (`sky130A.tech` 3116–3131). On
the ring, urpm ∩ polyres ∩ poly is 16 regions of 0.69 × 43.0 µm (474.72 µm²) and
rpm ∩ polyres ∩ poly is 8 regions of 1.0 × 1.41 µm (11.28 µm²); `npc` covers
0 µm² of either. After the documented import, the `sky130_ioring_vdd`,
`sky130_ioring_vddio` and `sky130_ioring_gpio_esd` cells saved with
`writeall force` hold `xpolycontact` and neither `xpolyres` (the saved name of
`uhrpoly`) nor `ppolyres` (`xhrpoly`), and no poly-plane type covers a body. What Magic does import is
`xpc`: the marked poly outside `polyres`, grown 0.08 µm toward the body
(`xpolyterm`, lines 3074–3081). Those stubs are 0.28 × 0.69 µm at each clamp
bar end, with a 0.20 × 0.355 µm limb where the T1 strap leaves the marker, and
0.38 × 1.41 µm at each end of the GPIO resistor.

All four messages are rules on `xpc`. `licon.1b` is `width xpc 350`: the clamp
stubs are 0.28 and 0.20 µm wide, and the GPIO's 0.38 µm passes. `licon.1c` is
an `xpc` area under 0.7 µm² (2.0 × 0.35 µm): the stubs are at most 0.26 µm² at
the clamps and 0.54 µm² at the GPIO, so both sites fail. `rpm.7 + rpm.3` and
`poly.9` are `xpc` to ordinary poly at 0.4 and 0.48 µm, `touching_illegal`:
every stub abuts poly outside the marker, a head or the T1 strap.
`rpm.7 + rpm.3` appears at both sites and `poly.9` at the clamps only. The published values are `licon.1b`
0.19 µm licon width, `licon.1c` 2.0 µm licon length, `rpm.3` 0.2 µm
enclosure, `rpm.7` 0.2 µm to poly and `poly.9` 0.48 µm. The messages therefore
report a terminal construction: a marked stub too small for the precision
contact, with poly crossing the marker edge. They do not come from a resistor
Magic recognised. The netlist models name the intended devices; they do not
show that this import recognises a body.

Sites. Run alone, `sky130_ioring_gpio.gds` gives 8 `rpm.7 + rpm.3` and 2
`licon.1c` rectangles, the latter at (65.650, 121.280)–(66.030, 122.690) and
(66.870, 121.280)–(67.250, 122.690) µm. In the hierarchical ring listing, 28
of the 101 and 8 of the 40 lie in GPIO instances, in four of the eight;
flattened, 56 of 170 and 16 of 64, in all eight. `licon.1b` and `poly.9` are
in the clamp cells only, in both listings.

Controlled copies. Deleting `rpm` removes exactly the GPIO share (`licon.1c`
40 → 32, `rpm.7 + rpm.3` 101 → 73, every other message unchanged). Deleting
`urpm` takes `licon.1b` 56 → 0, `licon.1c` 40 → 12, `poly.9` 2 → 0 and
`rpm.7 + rpm.3` 101 → 42; what remains is all in GPIO instances, and that
listing covers more of them, so its other counts rise too. Deleting `polyres`
takes `licon.1c` 40 → 0 and `licon.1b` 56 → 24. Adding `npc` over the marked
poly of each resistor, grown 0.1 µm, makes Magic paint `xpolyres` in both
clamp cells and `ppolyres` in the GPIO's ESD cell, and three further messages
appear: `rpm.1`, `licon.1c + li.5` (contact extension) and `rpm.3 + rpm.7`
(unrelated poly). The 14 messages therefore understate what Magic checks on a
recognised resistor, and a layout fix has to be re-run with both bodies
recognised. Unresolved: whether a foundry rule requires `npc` over the body.
Magic's tech file requires it on input and writes it on output (line 1139);
the runset's `prec_resistor` (line 748) does not use it; the published text
was not read here.

### What this means for SIGN.1

- The report committed at that date (klt 0.9.1, `status: clean`) stood against
  the 117 rules that deck checked (the current report is `clean_partial`; see
  "Reconciliation"), and SIGN.1's "not checked" list grows by the classes above: contact
  enclosure on two adjacent edges (`li.5`, `licon.7`, `m1.5`), the 90°
  edge-orientation rule on diff and tap (the deck tests corner angles only,
  and at the 45° limit), `hvnwell.8`, `capm.8`, and the precision-resistor
  construction rules.
- Confirmed geometry violations are filed together as #311 with the
  locations above; `capm.8` and the li1 corners are recorded there as
  unresolved, not as violations. #311 names only the clamp bars for the
  precision-resistor finding; the GPIO's `res_high_po_1p41` is the second
  site, filed as #316, so a clamp-only fix does not close the finding. None
  of them is a latch-up rule (#299, #303) and none changes the committed
  evidence. The contact enclosures (`li.5`, `m1.5`, `licon.7`) are since
  corrected on the stream (#339, 2026-12-23; "After the fix" below), and so is
  the HV n-well spacing (#340, 2026-12-24; the second "After the fix" section)
   and the ESD diodes' well marker (#340, 2026-12-25; "The ESD marker" below),
   and so are both precision-resistor sites (#316, 2026-12-26; "The precision
   resistors" below); every other class stands.
- The deck side is 2AMLogic/klayout-tools#10366: the two-adjacent-edges rules
  (the `enclosing_adjacent` primitive from klayout-tools#3316 covers
  `via.5a` / `m2.5` / `via2.5` / `via3.5` but not these three) and the
  marker-blind 45° threshold on `diff.angle.1` / `tap.angle.1`. The
  disclosed-but-unenforced rules (disclosure: klayout-tools#10032, #5233,
  #5242) were split out upstream as klayout-tools#10367. Edge-orientation
  checking was ruled out of #10366's scope and is filed as
  klayout-tools#10389.
- For `x.2`, zero findings establish only that the ring has no polygon corner
  under the limit. That holds for both engines: `--engine klayout` runs the
  runset's `with_angle`, and the pinned curated deck runs the same corner test
  as `tap.angle.1` / `diff.angle.1`. The curated deck has two gaps here. Its
  marker-blind 45° limit can miss acute corners of 45° or more outside UHVI.
  Raising that limit to 90° still gives zero findings on tap. Magic detects
  the 16 diagonal edges by checking their directions.
- The native engine was run here for the first time, which answers "Not
  checked in this survey" for one stream only: on the 2026-12-22 ring the
  runset's own result was `li.5` 150 and `m1.5` 384 items, nothing else; on
  the after-fix stream it is no item.

### After the fix (#339, 2026-12-23)

The three contact-enclosure classes were corrected in the generator and the
streams regenerated. Same tools on the same host as above (Magic 8.3 revision
683, open_pdks `f6eeac7d`, `sky130A_mr.drc` `2024.2.11_01.09` under KLayout
0.30.12, signoff pin `klt 0.9.1` with `klayout==0.30.13`). The per-cut count
is the generator's own check of the rule (`enclosure_checks` in
`layout/sky130_cells.py`: the runset's formulation, under the generator's
`klayout==0.30.10`), which reproduces the 2026-12-22 counts on the old stream
exactly.

| Stream | Magic `drc(full)`, top cell flattened | Magic, `run_standard_drc.py` | Cuts under-enclosed `li.5` / `m1.5` / `licon.7` | Runset items |
|---|---|---|---|---|
| before, `e694e6e9…cc420e0` | 14 messages, 13 000 rectangles | 14 messages, 7371 rectangles | 1536 / 1056 / 92 | `li.5` 150, `m1.5` 384 |
| after, `d83f4c72…c42cf2b` | 10 messages, 718 rectangles | 10 messages, 556 rectangles | 0 / 0 / 0 | none |

The three messages are gone and nothing new replaces them. Flattened: `li.5`
7268 → 0, `met1.5` 4640 → 0, `licon.7` 374 → 0 (P-tap 278, N-tap 96), while
each of the other ten keeps its count (`rpm.7 + rpm.3` 170, `nwell.8` 156 and
24, `capm.8 - via2.4` 100 and 76, `licon.1b + 2 * li.5` 82, `licon.1c` 64,
`x.2` 21 and 21, `poly.9` 4). Hierarchical: 4038, 2494, 211 and 72 → 0, the
same ten messages keeping their 556 rectangles. Standalone: `gpio` 742 `li.5`
and 530 `met1.5` rectangles → 0; `vddio` 32 P-tap and 12 N-tap → 0; `vdd` 36
and 12 → 0; no other message moved. `licon.1b + 2 * li.5` in that list is
not the diffusion-contact rule: it is the `xpc` terminal-width message of the
precision-resistor finding above, unchanged and still open (#311, #316). The
diffusion-contact message, "Local interconnect overlap of diffusion contact
< 16 in one direction (li.5)", is gone.

Measured cut by cut, 1536 licons under li1, 1056 mcons under met1 and 92 tap
licons became 0, 0 and 0 on a stream with the same 100 788 licons (86 140 on
`diff`, 14 648 on `tap`) and 6876 mcons: no contact was added, moved between
nets or removed. Per cell, `gpio` 192 and 132 → 0, `vddio` 11 → 0, `vdd` 12 →
0. The runset on the after-fix stream reports no item at all (`feol`, `beol`
and `offgrid` on): `li.5` 150 → 0 and `m1.5` 384 → 0, nothing new. The
klt 0.9.1 deck pinned at that date stayed clean, ERC stayed clean and the ten LVS reports still compared
`match` with unchanged device counts (`signoff/README.md`).

The drawing changed in four places. The li1 over a source or drain column
ends 0.08 µm past its end licons (`LI_ENC`, was 0.06;
`layout/sky130_devices.py`). The diode's li1 plate ends 0.08 µm past the
grid's outer licons (was 0.015). The met1 drop over a port's mcon is 0.29 µm
wide and ends 0.145 µm past it (was 0.26 and 0.13; `layout/sky130_blocks.py`).
The clamp's tap-strip licons sit at least 0.12 µm inside the strip ends (were
0.115; `layout/sky130_clamp.py`). `corner`, `fill_*` and `vss` are
byte-identical and no cell outline moved. The rule asks for the enclosure on
one of two adjacent sides, so each value sits exactly at it, as the clamp's
source and drain li1 already did.

The generator now checks all three on every build, so CI holds them without a
PDK (`layout/tests/test_ring.py` seeds each defect). These Magic and runset
runs are one-off readings as above, not committed evidence; the classes stay
on SIGN.1's "not checked" list until the pinned deck checks them.

### After the fix (#340, 2026-12-24)

The HV n-well spacing was corrected in the generator and the streams
regenerated. Same tools on the same host as above. The rule text is SkyWater's
`docs/rules/periphery/periphery.csv` at `9039be3779b9` (the file W11 cites),
"High Voltage Nwell": nwell.8, "Min space between HV_nwell and any nwell on
different nets", 2.000 µm; nwell.9, "(Nwell overlapping hvi) must be enclosed by
hvi"; nwell.11, "Nwell connected to the nets mentioned in the `Power_Net_Hv`
field of the latcup GUI must be enclosed by hvi", a rule the document says is
"checked in the latchup run".

**Drawing.** An n-well under `hvi` now keeps 2.0 µm from every other n-well
(`GAP_HV_WELL`, `_well_gap` in `layout/sky130_blocks.py`): between two groups
of a block's p row and between two child cells of an assembly, wherever the
wells' reach from the row's outer edge meets. The rule asks that of wells on
different nets; Magic and the PDK's own KLayout deck
(`sky130A.lydrc`: `hvi.and(nwell).separation(nwell, 2.0)`) read no nets, so the
generator does not either. The driver's and the ESD diodes' VDDIO wells are the
same-net pair that reading matters for. Group wells on the assembled ring, eight
GPIO instances, measured as `well_checks` measures them:

| Pair | Nets | Before | After | Pairs |
|---|---|---|---|---|
| driver p well to ESD diode well | VDDIO, VDDIO | 1.300 µm | 2.000 µm | 8 |
| logic p well to pull p well | VDD, VDDIO | 1.600 µm | 2.000 µm | 8 |
| level shifter HV p well to its inverter p well | VDDIO, VDD | 1.900 µm | 2.000 µm | 32 |
| receiver HV p well to XMP4's p well | VDDIO, VDD | 1.900 µm | 2.000 µm | 8 |
| XMP4's p well to the receiver's logic p well | VDD, VDD | 2.400 µm | 2.400 µm | 8 |

Before, 56 pairs under 2.0 µm had a side under `hvi`; after, none. The ring
draws 260 n-wells, 68 of them under `hvi` (60 on VDDIO, 8 on VDD), and the
nearest any of them comes to another is 2.000 µm. The guard band's n-well and
the end caps are on VDDIO by record and lie 27.67 µm from the nearest well
under `hvi`. Only `gpio` and `ring` changed; `vddio`, `vdd`, `vss`, `corner` and
`fill_*` are byte-identical. The core ends at x = 79.85 µm of the 80 µm cell
(was 79.45) and y = 174.8 µm of 195.

The wider rows re-routed the assemblies, and Magic then reported `met1.2`
(0.14 µm) at one site in each GPIO: a low and a high port of one net in
`gpio_rcv` whose columns moved from 0.25 µm apart to 0.35 µm, so both landed a
via and the two 0.34 µm landings sat 0.010 µm apart. The channel router had
checked same-net columns inside each row only; it now checks them across the
channel too (`same_net_column_conflicts`, `layout/chanroute.py`) and takes
0.48 µm (0.34 landing + 0.14) as clear. `layout/tests/test_ring.py` holds
`met1.2` on every cell.

**Magic.** Top cell flattened, and the PDK's `run_standard_drc.py` sequence
(hierarchical):

| Stream | Flattened | Hierarchical |
|---|---|---|
| before, `d83f4c72…c42cf2b` | 10 messages, 822 rectangles; `nwell.8` 156 and 24 | 10 messages, 556 rectangles; `nwell.8` 85 and 18 |
| after, `78104c3b…e3d129` | 8 messages, 640 rectangles; `nwell.8` 0 and 0 | 8 messages, 453 rectangles; `nwell.8` 0 and 0 |

No new message. The flattened stream was written by KLayout before the read:
Magic's own `flatten` left the nine children in place in batch mode on this
host. Under that procedure the two `x.2` messages count 53 and 93 on both
streams (the record above has 21 and 21 with its own) and `licon.1b + 2 * li.5`
went 82 to 80; `licon.1c` 64, `rpm.7 + rpm.3` 170, `capm.8 - via2.4` 76 and
100 and `poly.9` 4 kept their counts. In the hierarchical listing every other
message kept its recorded count: 56, 68, 56, 101, 2, 78, 40 and 52. The klt 0.9.1
deck pinned at that date stayed clean (117 rules, `nwell.enclosed.hvi.1` among
them), the ten LVS reports `match` with unchanged device counts and the ERC clean
(`signoff/README.md`).

**The ESD marker was not added at this stage (2026-12-24).** The ESD block's VDDIO
well carried no `hvi` then, because its two diodes were `sky130_fd_pr__diode_pd2nw_05v5` and the
flavour is where the anode sits: in the pinned deck `diode_pd2nw_05v5` lists
`hvi.drawing (75/20)` under the anode's `excludes`, and `diode_pd2nw_11v0`
under its `requires`. Controlled copies of the regenerated ring:

- `hvi` = well ± 0.3 µm, the generator's own thick-oxide marker: Magic gives
  the same 8 messages as the fix and no `nwell.8`, but the pinned `klt lvs` is
  `mismatch`, 109 of 111 devices matched, "layout: diode_pd2nw_11v0,
  reference: DIODE_PD2NW_05V5" on `4_P` and `4_LP`.
- `hvi` over the well except 0.25 µm around each diode's diffusion (a frame):
  the diodes stay `diode_pd2nw_05v5`, and Magic adds two messages, "All HV
  nwell can contain only HV diffusion (diff/tap.21)" and "Spacing of N-Diffusion
  or P-tap to MV nwell < 0.43um (diff/tap.18,20)", 16 rectangles each.

So nwell.11 on this well and the netlisted device are not both satisfiable in
layout: under `hvi` the diodes are the 11 V device. The foundry library holds
both constructions (`sky130_ef_io__esd_pdiode_11v0_*`, diode and well under
`hvi`; the `sky130_fd_io__*lvc*` 5 V cells, neither), read as a comparison
only (decision 0001). Which one this design wants was a design ruling, taken
on 2026-12-25 (next section): re-netlist the
two diodes as `diode_pd2nw_11v0` and mark the well. By the rule's text the
VDDIO guard band's n-well is an n-well on an HV net without `hvi` as well; it
is unchanged here, and no run checks it. Not examined: nwell.10's `lv_net` tag,
which the same section asks for on a net that has both LV wells and a well
overlapping `hvi`, as VDD has through the receiver's XMP4.

**The receiver's marker is kept.** XMP4's own well
(`sky130_fd_pr__pfet_g5v0d10v5`, body VDD) is the only VDD well under `hvi` in
every GPIO and stays enclosed; no other VDD well overlaps `hvi`. In the pinned
extraction `missing_flavour_markers` and `unbiased_pmos_body_nets` are empty and
XMP4 (L = 0.5 µm, W = 1.0 µm) extracts with body `VDD`; LVS compares `match`
with `compare_mos_flavour` on.

**The generator now checks it.** `well_checks` in `layout/sky130_cells.py` runs
on every build: every n-well on the assembled ring must overlap a record with
its net (`sky130_blocks.WELLS` for group wells, `CELL_WELLS` for the guard band,
its end caps and the clamp wells), and a well under `hvi` closer than 2.0 µm to
another is a finding (`layout/tests/test_ring.py` seeds each defect). These
Magic runs are one-off readings as above, not committed evidence; the class
stays on SIGN.1's "not checked" list until the pinned deck checks it.

### The ESD marker (#340, 2026-12-25)

**Decision.** XDP and XDLP are netlisted as `sky130_fd_pr__diode_pd2nw_11v0`,
and the ESD block's VDDIO well is enclosed by `hvi`, as the foundry
high-voltage pad is built (`sky130_ef_io__esd_pdiode_11v0_*`, diode and well
under `hvi`; comparison only, decision 0001). The direction is the review note
of 2026-12-25 on #340, auto-selected under `--yolo` at 60 % confidence and not
an operator ruling; it is recorded in decision 0004, "ESD diode flavour".
Connectivity, `area` and `perim` are unchanged (`area=200 perim=60` and
`area=10 perim=14`); XDN and XDLN stay `diode_pw2nd_05v5`. No spec row moved:
ESD.7's junction range is 5.0 V for the 11 V variants too.

**Drawing.** `DIODE_MODELS` in `layout/sky130_devices.py` maps a diode model to
(kind, anode under `hvi`) as `MOS_MODELS` maps a MOS model to (kind, thick),
with `diode_pd2nw_11v0: ("p", True)`. A diode unit carries that flag into the
group key, so the existing gate in `_draw_group` (`layout/sky130_blocks.py`)
encloses the well: `hvi` = well ± 0.3 µm, the generator's own thick-oxide
marker, over the whole ringed ESD group. Nothing else was drawn or moved. The
only geometric change on the assembled ring is one `hvi` box (75/20) in
`sky130_ioring_gpio_esd`, (−0.2, 18.65)–(32.6, 36.7) µm in the cell's frame
around its well at (0.1, 18.95)–(32.3, 36.4); `vddio`, `vdd`, `vss`, `corner`
and `fill_*` are byte-identical, and the core still ends at x = 79.85 µm of the
80 µm cell and y = 174.8 µm of 195. Both p+ diodes lie under the marker and in
the well, both n+ diodes outside both. The ring draws 260 n-wells, 76 under
`hvi` (68 before): the nearest other well is 2.000 µm away for 72 of them and
12.15 µm for 4, and each ESD well is 2.000 µm from the driver's, the pair both
marked and both on VDDIO. `well_checks` reads the marker from the drawing, so
the ESD well is in the HV spacing check with no change to the check. The device
census reads a diode's flavour from the marker as it reads a MOS's, so an 11 V
diode drawn without `hvi` is a finding (`layout/tests/test_ring.py`,
`test_esd_diode_without_hvi`).

**Magic.** Same tools on the same host as above, top cell flattened by KLayout
before the read, and the PDK's `run_standard_drc.py` sequence (hierarchical):

| Stream | Flattened | Hierarchical |
|---|---|---|
| before, `78104c3b…e3d129` | 8 messages, 640 rectangles; `nwell.8` 0 and 0 | 8 messages, 453 rectangles |
| after, `4b9fc9bc…675bfca` | 8 messages, 640 rectangles; `nwell.8` 0 and 0 | 8 messages, 453 rectangles |

No new message, and every message keeps its count: flattened `rpm.7 + rpm.3`
170, `capm.8 - via2.4` 76 and 100, `x.2` 53 and 93, `licon.1c` 64,
`licon.1b + 2 * li.5` 80, `poly.9` 4; hierarchical 101, 56, 78, 68, 52, 40, 56
and 2. These Magic runs are one-off readings, as the two sections above are.

**Pinned klt.** `klt lvs` (0.10.10, `compare_mos_flavour` on) is `match` on all
ten streams with unchanged device counts (`gpio` 111, `ring` 6040) and bodies
verified (106 and 5968). `klt extract` on the `gpio` stream writes
`$109 PAD VDDIO diode_pd2nw_11v0 A=200P P=60U` and
`$110 RXG VDDIO diode_pd2nw_11v0 A=10P P=14U`; the two `pw2nd` diodes are as
before. DRC is `clean_partial` with no violation and ERC is clean
(`signoff/README.md`).

**What this does not close.** No run here checks `nwell.11`: the marker is on
this well as the rule's text asks, and the class stays on SIGN.1's "not
checked" list until a deck checks it. The VDDIO guard band's n-well and
nwell.10's `lv_net` tag are as above.

**Simulation.** The diode card changes with the flavour (`cj`, `cjsw`, `mjsw`,
`php`, the temperature coefficients, `jsw`, `xti`), so the probes that simulate
these diodes were re-run as new records (`sim/*/record-pd2nw-11v0`; each probe
README says what moved). The instance unit is um² / um for the 11 V card as
measured for the 5.5 V one (`sim/diode-unit-probe/`). At the placeholder areas
the ESD.2 peak puts XDP outside its 5.0 V validity range on either card
(5.17 V with the 11 V card, 5.08 V with the 5.5 V; `sim/diode-probe/`): that
excursion belongs to the unsized area (gate G1), and is reported, not tuned.

### The precision resistors (#316, 2026-12-26)

**Rule basis.** The published periphery table for the resistor implant marker
(SkyWater `docs/rules/periphery/p029-rpm_dotdash.csv` at `7198cf64711`) and its
derived layers (`docs/rules/layers/table-c3-device-lvs-other.csv`, lines 37–38)
settle the question the #308 record left open: a foundry rule does require
`npc` over the body. `prec_resistor` is `rpm AND (poly overlapping poly.rs) AND
psdm` and `prec_resistor_terminal` is `prec_resistor AND li`; `rpm.5` asks
0.095 µm of `npc` enclosure of `prec_resistor`, `rpm.3` 0.200 µm of `rpm`
enclosure, `rpm.4` 0.110 µm of `psdm` enclosure, `rpm.7` 0.200 µm from `rpm` to
poly, `rpm.8` that poly does not straddle `rpm`, `rpm.1a` a 1.270 µm minimum
`rpm` width, and `rpm.1h` / `rpm.1i` one licon in a `xhrpoly_0p69` terminal and
two in a `xhrpoly_1p41` one. The rows select `rpm`, not `urpm`; the PDK's own
runset extends them to the clamp bars, since its `prec_resistor` is
`(rpm | urpm) & psdm & (poly.interacting(poly_rs))` (`sky130A_mr.drc` line 748).
The same runset and the PDK's full deck (`sky130A.lydrc`) draw the terminal
contact: `licon.1b/c` a licon on the resistor is 0.19 µm wide or 2.0 µm long,
`licon.2b/c` the 0.19 µm edges 0.35 µm and the 2.0 µm edges 0.51 µm apart,
`licon.15` 0.1 µm of `npc` around a poly licon, `licon.18` every `npc` shape on
a poly licon, and `poly.9` resistor poly 0.48 µm from poly, diffusion and tap.
Magic's tech file asks the same construction in its own terms: a body is
recognised only under `npc` (`xhrpoly`, `uhrpoly`, `sky130A.tech` 3116–3131),
the terminal is the marker's poly outside 66/13 grown 0.08 µm (`xpc`,
3074–3081) and must be 0.35 µm wide, 0.7 µm² in area and 2.16 µm long from the
body (`width xpc/li 350`, `area xpc/li 700000`, `extend xpc/a xhrpoly,uhrpoly
2160`, 4350 and 4450–4451). On a probe resistor the last rule passes at a
2.08 µm head and fails at 2.07 µm, as 2AMLogic/klayout-tools#5704 measured on
its generator.

**Drawing.** `res_high_po` (`layout/sky130_devices.py`) and `resistor_chain`
/ `_head` (`layout/sky130_clamp.py`) now draw that construction; the shared
values are `RES_HEAD`, `RES_BAR`, `RES_BAR_PITCH`, `RES_MARK_ENC` and
`RES_NPC_ENC` in `sky130_devices.py`.

- GPIO (`sky130_ioring_gpio_esd`, cell frame): poly (24.0, 3.7)–(29.4, 5.11)
  µm, 5.40 × 1.41 (was 3.0 × 1.41), in `rpm` grown 0.2 µm and `psdm` grown
  0.125 µm; 66/13 on the body at (26.2, 3.6)–(27.2, 5.21), L = 1.0 µm as before;
  one `npc` shape over heads and body, poly grown 0.095 µm (was two 0.5 µm
  squares on the heads); in each 2.2 µm head two 0.19 × 2.0 µm licon bars at
  y = 3.96–4.15 and 4.66–4.85 µm under one 2.16 × 1.05 µm li1 plate and a
  0.35 µm li1 strip to the port (was one 0.17 µm licon per head under a 0.4 µm
  strip). The n row and the `gpio_esd` cell grew 2.4 µm (35.625 → 38.025 µm) and
  `gpio_asm_b` with them (63.875 → 66.275 µm); `gpio_asm_a` at 66.35 µm is still
  the wider assembly, so the core still ends at x = 79.85 µm of the 80 µm cell
  and y = 174.8 µm of 195.
- Clamp (`vddio` frame; `vdd` is the same 1.70 µm higher): chain poly
  (7.0, 148.05)–(54.4, 151.94) µm, heads 7.0–9.2 and the T1 joint 52.2–54.4
  (were 1.4 µm each), bodies (9.2, 148.05)–(52.2, 148.74) and (9.2,
  151.25)–(52.2, 151.94), 43.0 × 0.69 µm as before; `urpm` and `psdm` from 6.8
  to 54.6 µm, 0.355 µm beyond each bar across its width (1.40 µm wide, as
  before; they covered the bodies only); one `npc` shape over both bars and the
  joint (was a box over each head); one 0.19 × 2.0 µm bar per head at x =
  7.1–9.1 µm (was two 0.17 µm licons), its mcon and met1 pad at x = 8.1 µm (was
  7.7). The joint stays an unrouted poly head: T1 is still internal to the pair.

Flavours, body W and L, the three GPIO terminals and the clamp's nets are as
the netlists have them; `vss`, `corner` and `fill_*` are byte-identical.

**Magic.** Same tools as above (Magic 8.3 revision 683, open_pdks `f6eeac7d`,
`drc style drc(full)`), two listings per stream. Standalone: the PDK's
`run_standard_drc.py` sequence (`snap internal`, `gds flatten true`). Ring: the
top cell flattened at every level by KLayout 0.30.14 first, then `gds read`,
`load`, `select top cell`, `expand`, `drc catchup`, `drc listall why` without
`gds flatten true`; that is the listing that reaches every instance, and it
reproduces the baseline row of #316 (640 rectangles). Rectangles per message:

| Stream | `licon.1b + 2 * li.5` | `licon.1c` | `rpm.7 + rpm.3` | `poly.9` | `rpm.1` | `capm.8 - via2.4` (< 1 / < 20) |
|---|---:|---:|---:|---:|---:|---:|
| GPIO, before `091011fc…a32e0` | 0 | 2 | 8 | 0 | 0 | 0 / 0 |
| GPIO, after `dc6acd8c…c5b72` | 0 | 0 | 0 | 0 | 0 | 0 / 0 |
| VDD, before `0a55649c…415a` | 12 | 6 | 14 | 0 | 0 | 10 / 10 |
| VDD, after `1965e3a1…bf874` | 0 | 0 | 0 | 0 | 3 | 10 / 10 |
| VDDIO, before `00ddb4ff…b989` | 12 | 6 | 14 | 0 | 0 | 10 / 10 |
| VDDIO, after `5b411c10…c12f9` | 0 | 0 | 0 | 0 | 3 | 10 / 10 |
| Ring, top flattened, before `4b9fc9bc…675bfca` (640) | 80 | 64 | 170 | 4 | 0 | 76 / 100 |
| Ring, top flattened, after `d474af5d…e37cd5` (346) | 0 | 0 | 0 | 0 | 24 | 76 / 100 |

Before the fix every rectangle of the three classes on a standalone stream lies
in a resistor: in `gpio` (cell frame) `licon.1c` at (66.35, 121.28)–(66.73,
122.69) and (67.57, 121.28)–(67.95, 122.69) µm, the two stubs of the resistor
at x = 65.65–68.65 µm, and `rpm.7 + rpm.3` in the same two stubs and the heads
they touch; in `vddio` all three within x = 8.20–52.00 and y = 148.05–151.94
µm, the stubs at both ends of each bar and the T1 limb. The four terminal
classes are gone at both sites, and `licon.1c + li.5`, the terminal-extension
message the #308 control produced, appears in none of the eight runs. The two `x.2` messages keep 53 and 93 and the two `capm.8`
messages their counts. Bodies read back with `writeall force`: the flattened
ring held 64 `xpolycontact` stubs, no `ppolyres` and no `xpolyres` before; it
now holds 8 `ppolyres` (one per GPIO) and 16 `xpolyres` (both bars of every
clamp) under 56 `xpolycontact` rectangles. Standalone, `gpio_esd` holds one
`ppolyres` of 0.84 × 1.41 µm under two 2.28 µm `xpolycontact` heads, and each
supply cell two `xpolyres` of 42.84 × 0.69 µm.

**`rpm.1` is a Magic read artifact on the 0.69 µm bars, not a geometry
violation.** The message is `cifwidth rpm_generate 1270` (published `rpm.1a`,
1.270 µm), and Magic measures it on a marker it derives itself from the
recognised resistor, not on the drawn one: `rpm_generate` is the body and its
terminals bloated, grown 0.62 µm and shrunk 0.42 µm (`sky130A.tech` 1745–1750),
so a 0.69 µm bar gives a 1.09 µm marker and the band 0.18 µm wide beyond it is
flagged. Its rectangles are that band: in `vddio` x = 6.80–52.00 and
52.00–53.27 µm at y = 152.14–152.32 µm (bar 2) and x = 6.80–52.00 µm at
y = 148.94–149.12 µm (bar 1); in `vdd` the same at y = 153.84–154.02 and
150.64–150.82 µm; 3 per cell, 24 on the ring, 8 cells. Controls: a standalone
probe of the chain with the drawn `urpm` at 0.35 or 0.70 µm beyond the bar
gives the same three rectangles, and a 1.41 µm-wide resistor probe gives
none. The drawn `urpm` is 1.40 µm wide, meets the published value on the mask
as drawn, and passes `urpm.width.1` (1.27 µm) in the pinned deck. No 0.69 µm
bar can satisfy the rule as Magic evaluates it, and the 1.41 µm GPIO resistor
never triggers it (1.81 µm derived, 0 before and after);
2AMLogic/klayout-tools#5659 and #5704 record the same rule on their generator's
resistors. It stays reported here as a Magic tech artifact, not a violation:
the mask as drawn passes the published rule, and no drawing can satisfy a rule
evaluated on a derived marker.

**Pinned klt.** `klt drc` (0.10.10, curated `sky130` deck) reports no violation
on all ten streams, with the statuses above (`clean_partial` for `ring`,
`gpio`, `vddio` and `vdd`). Its `li1.enclosing.licon1.1` caught the first
redraw, whose li1 covered the middle 0.35 µm of each GPIO bar but not its ends
(8 per GPIO, 64 on the ring), before any report was written; the li1 plate is
2.16 × 1.05 µm. The PDK runset (`klt drc --engine klayout`, `sky130A_mr.drc`)
reports 0 items on the four streams, `coverage_unknown` as before. `klt lvs`
compares `match` on all ten streams with unchanged device counts (`gpio` 111,
`ring` 6040) and bodies verified (106 and 5968), and ERC on the ring is `clean`
with the split-ring control still cutting all three supplies
(`signoff/README.md`). The netlists did not change.

**The generator now checks the construction.** `resistor_checks` in
`layout/sky130_cells.py` runs on every build: each cell holds the bodies its
netlist names (found from poly under 66/13, marker or not), the model's own
marker (`rpm` or `urpm`, not the other) encloses each by 0.2 µm, `psdm` and `npc` enclose the resistor poly by 0.11 and 0.095 µm, poly
does not straddle the marker, resistor poly keeps 0.48 µm from other poly,
diffusion and tap and the marker 0.2 µm from other poly, each body end has
2.08 µm of terminal in line, every licon on a resistor is a 0.19 × 2.0 µm bar
with 0.51 µm between bars, and no terminal holds more bars than its width
allows. On the streams before this fix it reports `rpm.5`, `rpm.7`, `poly.9`,
`rpm.8` and the terminal length in `gpio`, and those and `rpm.4` in `vdd` and
`vddio`. Its limits are the rules' numbers, not the drawing's parameters.
`layout/tests/test_ring.py` seeds a body without `npc`, a marker off the
terminals, a missing or wrong marker, a missing body, a square terminal licon,
and bars drawn too close or too short. The deck does not check
`rpm.4`, `rpm.5`, `rpm.8` or `rpm.1h/i`, nor `rpm.3` / `rpm.7` on `urpm`
(2AMLogic/klayout-tools#11358), and at the pinned klt 0.10.10 `licon.1b/c`,
`rpm.3`, `rpm.7` and `poly.9` are still NOT ENFORCED
(2AMLogic/klayout-tools#10367), so these Magic runs are one-off readings and
the classes stay on SIGN.1's "not checked" list.

**What this does not close.** The terminal contact changed from 0.17 µm squares
to 0.19 × 2.0 µm bars at both sites; the bodies, and so the resistors' W and L,
did not, and no probe simulates the terminal resistance. Nothing here is an ESD
or matching claim. `capm.8`, the `x.2` classes and `nwell.11` are as above.

## Reconciliation with the committed DRC report (regenerated 2026-12-26)

<!-- cite:begin source=signoff/evidence/drc/ring.json requires=rules_checked,rules_skipped,layers_in_stream_without_rules,deck_scope,unmodeled_rules,voltage_domain_warnings -->
Source: `signoff/evidence/drc/ring.json`, `klt drc --deck sky130` by `klt`
0.10.10 on `layout/gds/sky130_ioring_ring.gds` (input stream hash
`provenance.input.content_hash` is `sha256:d474af5d330b35c540485a4686e80a4b03718dcedc6f758c9ec12187a7e37cd5`,
the item-2 layout hash). Deck `sky130`,
`provenance.deck.content_hash` is `sha256:293a797ec83ffe99843aefb706a2af006bb4a99ebb918687cc7f4ada0c7fa257`,
`released: true` (newer content than the `ba0f9788…` pinned above, which the <!-- cite:historical -->
2026-10-27 predecessor of this report used).
`status: clean_partial`, `violation_count: 0`: every rule that ran passed, and
`coverage.skipped` records two unmodeled families the stream's markers call for,
`capm` (10 rules) and `hvi` (30 rules). It is not a `clean` verdict, and T1 item
3 reads `unmet` / `partial_coverage`. The drawing includes the GPIO's
transistors, diodes and resistor and the supply clamps in `vddio` / `vdd`
(`layout/README.md`), so the checked rules exercise real device geometry.

Quoted from the report's `coverage` block:

- `rules_checked` (118) include `nwell.enclosed.hvi.1` — the one thick-oxide
  rule the curated deck models — and `tap.enclosed.nwell.1`; with
  `violation_count: 0`, both passed. `poly.*`, `npc.*`, `capm*` and `rpm.*` are checked too: the
  clamp's shapes exercise them.
- `rules_skipped` (36, all `no_applicable_geometry`): 36 rule ids — the
  `hvntm` / `hvtp` / `hvtr` / `vhvi` / `uhvi` `.angle.1` and `.ongrid.1`
  rules, `capm2.*`, `met4.enclosing.capm2.1`, `areaid_re.ongrid.1`, and
  `.angle.1` / `.ongrid.1` pairs for marker layers absent from the stream
  (`dnwell`, `lvtn`, `mf`, `ncm`, `nsm`, `pwbm`, `pwde`, `pwell_rs`, `tunm`,
  `vpp`).
- `layers_in_stream_without_rules` (6): `69/5`, `70/5`, `71/5`,
  `72/5`, `81/23`, `235/4` (the diode marker, the label
  purposes and the placement boundary each edge cell draws, `prBoundary`).
- `deck_scope` (23): `cap2m capm ct difftap li licon m1 m2 m3 m4 m5 npc nsdm nwell poly psdm rpm urpm via via2 via3 via4 x`.
- `unmodeled_rules` (348) include `hvi.1`, `hvi.2a`, `hvntm.1/2`, `hvtp.1/2`, `hvtr.1/2`, `pad.2`, `rdl.1/2`.
- `voltage_domain_warnings` (1): the deck reads the `hvi` marker only for MOS
  device recognition / model binding and for `nwell.enclosed.hvi.1`; no other
  rule reads `hvi`, so every rule applies its general-case threshold to
  geometry drawn inside `hvi` — the 5 V devices are held only to the
  general-case (1.8 V) thresholds (see the thick-oxide row below).
<!-- cite:end -->

Against the classes above:

| Class | Effect of the report |
|---|---|
| Thick-oxide / high-voltage layers | **Partly checked.** `nwell.enclosed.hvi.1` ran with no violation; `hvi.1`, `hvi.2a`, `hvntm.*`, `hvtp.*`, `hvtr.*` are unmodeled, and the marker width / spacing rules exist only in the native engine; its separate reports (`signoff/evidence/drc-native/`, no items, `coverage_unknown`, not `clean`) are not part of this curated-deck result. The report's `voltage_domain_warnings` says no rule but `nwell.enclosed.hvi.1` reads `hvi`, so the dimensional rules that ran over the 5 V devices applied the general-case (1.8 V) thresholds — `diff.width.1` checks `difftap.1`'s 0.15 µm where the DRM's medium-voltage column, `difftap.14` (0.29 µm), is not transcribed in this deck. The deck's one `diff.width.1` row therefore does **not** match the 5 V device rule. |
| Latch-up distance | **Still not checked by the deck.** No rule in the deck. SIGN.3 screens distance to drawn taps. Their electrical eligibility remains unchecked. |
| Guard ring | **Not checked for construction.** Only the metal / diffusion rules in `deck_scope` apply. SIGN.3 checks closure on tap intersected with the corresponding implant. |
| ESD | **Still not checked.** |
| Metal width / spacing on met3-met5 | Checked (`m3`, `m4`, `m5` in `deck_scope`). |

The per-cell reports are standalone checks of each stream, except
`sky130_ioring_fill_1`, which is checked with `klt drc --tile 3x1` (abutment
context, klayout-tools#4253). Checked alone it reported one `met5.width.1`
(the 12 µm-wide rail is 1 µm long); judged among identical neighbours, as it is
placed, it is clean. Placed in the ring it was already clean. No waiver and no
spec change (`signoff/README.md`). `vss`, `corner` and the four fillers read
`clean`; `gpio`, `vddio` and `vdd` read `clean_partial`, like the ring.

`tap.enclosed.nwell.1` (sky130 `difftap.10`: 0.18 µm of n-well around an n+
tap) is in the pinned deck and in `coverage.rules_checked` of all ten reports,
with no violation. Each edge cell and the corner extend their n-well 0.18 µm
past both abutment edges for it (`layout/README.md`): without the caps each
standalone cell stream had two findings, at the exposed ends of its n+ guard
strip (measured 2026-12-06 on a pre-release build carrying
2AMLogic/klayout-tools#9037). The committed negative control is in
`signoff/README.md`.


## Latch-up verification method (G4, 2026-12-22)

The proposed SIGN.3 procedure. Measured with klt `0.9.1` (the signoff pin of that date, run
as `uvx --from klayout-tools==0.9.1 klt`), klayout `0.30.13` for the scratch
copies and Magic 8.3 revision 683. Every run was read-only and one-off; none
of the outputs is committed evidence. The sources behind the 6 µm limit are in
`review-2026-10.md` section 10.

### Layers

Diffusion and tap share one GDS layer per purpose for both polarities; the
implant separates them, as it does in the Magic tech file.

| Meaning | Expression |
|---|---|
| N-diffusion (Magic LU.2 / LU.2.1) | `65/20 & 93/44` |
| P-diffusion (Magic LU.3) | `65/20 & 94/20` |
| p+ tap (substrate tie) | `65/44 & 94/20` |
| n+ tap (well tie) | `65/44 & 93/44` |
| n-well | `64/20` |
| deep n-well | `64/18` |
| placement boundary | `235/4` |
| li contact | `66/44` |

### Distance to drawn taps

Use the ring stream from `layout/gds/sky130_ioring_ring.gds` as `ring.gds`
in the commands below. These runs include every drawn tap of the selected
polarity within the island. Check the reported bounds on the worst distance.
On the ring, even the lower bounds exceed 6 µm for both polarities. A pass
on drawn taps would still leave their electrical eligibility open.

```sh
# N-diffusion to p+ taps in the substrate (Magic LU.2)
klt tap-distance ring.gds --subject '65/20 & 93/44' --taps '65/44 & 94/20' \
    --island '235/4 - 64/20 - 64/18' --max-distance-um 6 --format json
# P-diffusion to n+ taps in each n-well (Magic LU.3)
klt tap-distance ring.gds --subject '65/20 & 94/20' --taps '65/44 & 93/44' \
    --island '64/20' --max-distance-um 6 --format json
# For a cell with a p-well inside a deep n-well (Magic LU.2.1, unexercised)
klt tap-distance cell.gds --subject '65/20 & 93/44' --taps '65/44 & 94/20' \
    --island '64/18 - 64/20' --max-distance-um 6 --format json
```

- **Limit.** `--max-distance-um` is LU.2's value; nothing in any deck supplies
  it. The verdict is on `status`: `pass`, `fail` (exit 3) or `unsupported`
  (exit 4), which is never a pass.
- **Well handling.** `--island 64/20` partitions LU.3 by n-well and counts
  only the taps touching each well; without it the check is looser (20
  findings on the ring at 6 µm instead of 80). The substrate has no drawn
  layer, so `235/4 - 64/20 - 64/18` stands in for it; this works because
  every cell draws a full-extent `prBoundary`. Do not give `64/20` as the
  island for LU.2: the subject lies outside every island and klt answers
  `unsupported` (`subject_outside_islands`). On this ring the substrate and
  un-islanded runs give the same maximum distance and finding count.
- **Marker handling.** klt reads no latch-up marker. The stream must carry
  no `areaid.ld` (81/14): with it, the foundry DRC would waive the region to
  15 µm and klt would not know. Check absence once with `klt layers`; the
  committed ring's only 81/x layer is 81/23. The pad-connected identifiers
  of LU.4 (81:6, 81:7, 81:8) are a layout requirement that no klt command
  interprets.
- **Metric.** klt measures Euclidean distance to the tap diffusion in these
  commands. Intersecting the tap with `66/44` changes the reference to the
  contact edge. The two measurements on the standalone GPIO were 8.92 µm
  and 9.10 µm respectively. The Magic control below shows why changing the
  reference alone does not reproduce Magic's reach.

### Electrical eligibility is unchecked

For SIGN.3 a counted tap must reach LI through a physical licon (66/44)
and continue to the intended rail. The substrate uses VSS. In the assembled
ring, `signoff/erc-supply-spec.json` assigns 60 n-well boxes to VDD
(`ntap_vdd.well_requires_boxes`) and excludes those boxes from the VDDIO
tie. A connectivity model must also exclude via3 under the MIM capacitor
body (89/44) as specified in `devices[]`. Counting that via array as a
metal connection shorts the capacitor plates in the model.

Two scratch controls rule out the earlier `--tap-net` recipe, which used
the ERC stackup and vias alone with `tap_connect_to` set to `li1`.

| Control on the assembled ring | klt 0.9.1 result |
|---|---|
| Remove all 14,648 licon shapes touching tap, leave LI in place, repeat the un-islanded N-diffusion run with `--tap-net VSS` | Both runs count 253 taps, give 20 findings and measure 8.923 µm. Direct tap/LI overlap survives the contact cut. |
| Run the per-n-well P-diffusion check with `--tap-net VDDIO`, then VDD, then VSS, on the unmodified stream | Identical results on every island for all three names, totalling 217 taps, 80 findings and 8.879 µm. The stripped model cannot distinguish the rails. |

A replacement must exclude a disconnected tap when its contacts are cut and
reject a tap connected to the wrong rail for its well, including a VDD/VDDIO
swap. Until both controls discriminate, report the electrically qualified
distance and the guard-ring rail ties as **unchecked**. The existing ERC tie
report checks its own model and cannot qualify individual taps for this run.

### Continuity of the tap diffusion

Intersect `65/44` with psdm (94/20) for the p+ ring and with nsdm (93/44)
for the n+ ring. klt 0.9.1 unions the entries in `ring-check --layers`.
The following `tap_rings.py` writes the two intersections to a separate
GDS using KLayout 0.30.13.

```python
import sys
import klayout.db as db

source = db.Layout()
source.read(sys.argv[1])
cell = source.top_cell()

def region(layer, datatype):
    return db.Region(cell.begin_shapes_rec(source.layer(layer, datatype)))

result = db.Layout()
result.dbu = source.dbu
rings = result.create_cell(cell.name)
tap = region(65, 44)
for implant, output_layer in [((94, 20), 1), ((93, 44), 2)]:
    rings.shapes(result.layer(output_layer, 0)).insert(tap & region(*implant))
result.write(sys.argv[2])
```

```sh
python3 tap_rings.py ring.gds ring-taps.gds
klt ring-check ring-taps.gds --layers '[[1,0]]' --ignore-enclosed
klt ring-check ring-taps.gds --layers '[[2,0]]' --ignore-enclosed
```

On two separate flattened scratch copies, cut **only** layer 65/44 in
the bottom strip at x = 400–407 µm. The p+ cut spans y = 12–18 µm and
the n+ cut y = 33–39 µm. Each removes 42 µm² of tap and leaves the implant
intact. Derive the two layers again from each cut input and repeat both checks.

| Assembled ring | p+ tap ∩ psdm | n+ tap ∩ nsdm |
|---|---|---|
| Uncut | continuous | continuous |
| Only p+ tap cut | **broken** | continuous |
| Only n+ tap cut | continuous | **broken** |

The implant alone reads `continuous` across either tap-only cut. Reading
65/44 alone with `--ignore-enclosed` hides the inner n+ strip inside the
outer p+ ring. Use that option on each derived layer to ignore device
geometry inside the selected ring.

For the standalone GPIO, derive the same two scratch layers and add
`--region '[left,bottom,right,top]'` to the matching command. The six
windows below are in µm in the committed GPIO frame. Each read
`continuous` and then `broken` after a tap-only cut across its bottom bar
on its own scratch copy.

| p+ window (1/0) | n+ window (2/0) |
|---|---|
| `[69,65.1,78.55,73.17]` | `[69,76.27,78.55,85.84]` |
| `[14.1,118.28,29.15,130.35]` | `[14.1,133.45,39.15,145.52]` |
| `[41.65,118.28,76.25,134.53]` | `[41.65,137.13,72.65,153.38]` |

Repeat the controls when the layout changes. Use the expected ring
locations from the generator (`GUARDED` in `layout/sky130_blocks.py`) to
identify the windows. A missing expected ring must fail the check.

### Cross-check: Magic

The PDK's own batch sequence (`libs.tech/magic/run_standard_drc.py`), run
with the installed `sky130A.magicrc`:

```
crashbackups stop
drc euclidean on
drc style drc(full)
drc on
snap internal
gds flatten true
gds read ring.gds
load sky130_ioring_ring
select top cell
expand
drc catchup
set allerrors [drc listall why]
```

Use the sequence verbatim: a bare `drc check` after `gds read` checked
nothing (0 errors in 5 s on a copy with a strip cut). On the committed ring
and GPIO it reports no `LU.*` finding, and on a scratch GPIO with its core
p+ taps removed it reports 87 `LU.2` findings, so the check is live. It is a
cross-check only: it enforces 15 µm, not 6 µm, and on the ring it also
reports 14 error kinds that the pinned klt deck does not (a SIGN.1
question, `review-2026-10.md` section 10.5).

The metric control used three contacted p+ taps in the substrate, 100 µm
apart, with one 0.5 µm square N-diffusion per tap. Diffusion centres were
offset from their 0.17 µm contact centres by (5, 0), (18, 0) and (12, 12)
µm. With the sequence above, Magic flagged only (18, 0) for LU.2. klt
`tap-distance` with `--taps '65/44 & 94/20 & 66/44'` and a 14.915 µm
limit flagged both (18, 0) and (12, 12). Both accepted (5, 0). The
diagonal result distinguishes Magic's staged growth from the Euclidean
contact-edge check. The DRM reviewer must establish the foundry metric.

### Geometric measurements (2026-12-22)

| Stream | N-diff to p+ tap | P-diff to n+ tap per n-well | At 6 µm |
|---|---|---|---|
| ring | 8.92 µm | 8.88 µm | 20 (N-diff) and 80 (P-diff) findings |
| standalone GPIO | 8.92 µm | not run | 11 findings |
| foundry `gpiov2_pad` | 5.92 µm | 5.79 µm | passes |

Even with all drawn taps available, the ring exceeds the proposed 6 µm
limit on both polarities.

### Still missing

- **Foundry metric.** The DRM review must establish how the 6 µm rule measures
  distance. Magic implements its 15 µm reach only.
- **Pad-connected identifiers.** The three markers in LU.4 are absent from
  the ring. Their placement and connectivity have no demonstrated check.
- **Guard-ring construction and tap eligibility.** The closure check measures
  tap geometry. Ring width, contact pitch, device clearance and any double-ring
  requirement remain outside deck coverage. The distance screen also lacks
  per-tap physical-contact and net qualification, as the controls above show.
- **Isolated cell versus assembled ring.** In one edge cell the two guard
  strips are bars, not annuli, so strip continuity is checkable on the
  assembled ring only. A tap in the neighbouring cell can serve diffusion
  near an abutment edge once cells abut, so an isolated-cell distance run is
  the stricter form at the edges: run the cell alone and the ring as placed.
  The assembled ring has no core beside it; the first 55 µm of a core fall in
  the un-waived 250 µm band and are the integrator's check, not this block's.
- **Deep n-well.** No committed stream draws `64/18`; LU.2.1 is unexercised.
