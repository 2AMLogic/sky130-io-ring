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
| N-well enclosure of a tap (difftap.10) | Not in the 0.9.1 deck the committed reports pin; `tap.enclosed.nwell.1` is in later builds (2AMLogic/klayout-tools#9037) | Not inspected | none | **Not checked by the pinned deck.** All nine standalone cells (the eight edge cells and the corner) are drawn to pass the later rule and were measured on it once (2026-12-06, below); the committed reports stay silent until the klt pin is bumped | #9037 |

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
  engine's rules were never executed.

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
| Latch-up distance | **Still not checked by the deck.** No rule in the deck. SIGN.3 screens distance to drawn taps. Their electrical eligibility remains unchecked. |
| Guard ring | **Not checked for construction.** Only the metal / diffusion rules in `deck_scope` apply. SIGN.3 checks closure on tap intersected with the corresponding implant. |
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


## Latch-up verification method (G4, 2026-12-22)

The proposed SIGN.3 procedure. Measured with klt `0.9.1` (the signoff pin, run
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
