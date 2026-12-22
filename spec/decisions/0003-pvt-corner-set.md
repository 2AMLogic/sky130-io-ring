# 0003 — PVT corner set

- **Status**: proposed; ratification pending (human). Ratified by: _unrecorded_.
- **Date**: 2026-10-17
- **Rows**: PVT.1 to PVT.5.

## Confirmation against the model library

`sky130.lib.spice` in the inspected PDK (open_pdks `f6eeac7d`) defines
sections `tt sf ff ss fs` (MOS skew, typical R and C), `ll hh hl lh` (R and C
skew only), the combined `<mos>_<rc>` forms such as `ss_ll`, and `_mm` mismatch
forms for Monte Carlo. `klt pdk corners --pdk sky130A` lists the same names and
marks `ff ss sf fs` as "complete: no" because they skew MOS only. The issue's
five process names exist unchanged. Both 5 V MOS devices appear in every
corner file, and each of `ff ss sf fs` selects a distinct model card for each
("Gate G2 evidence").

## Decision

Process `tt ff ss sf fs`, temperature -40 / 25 / 125 °C, supply codes
`nn hh ll hl lh` (the last two cross the supplies to stress the level shifter),
giving 75 named corners `<process>_<temp>_<supply>`, listed in
`io-ring.json`. Process skew is MOS-only; RC skew sections and Monte Carlo
sections are stretch (PVT.1).

## Consequences

Recorded analog results name a corner from this set. Multi-corner runs go
through `klt sim` and the batch fleet, never hand-run grids.

## Gate G2 evidence, 2026-12-22

Question ([review section 5](../review-2026-10.md#5-gates-that-remain-and-the-evidence-that-closes-each),
row G2): is the 5 V NMOS skewed within `ff ss sf fs`, and does the library
apply it? Answered **yes** by the single-corner probe of #94, recorded in
[`sim/corner-skew-probe/README.md`](../../sim/corner-skew-probe/README.md#g2-finding-a-probe-result-for-the-reviewers-nothing-is-changed),
section "G2 finding". Until this section the record said the 5 V skew was
"not inspected".

- **Card survey** (read-only; no simulation). For each of `tt ff ss sf fs` the
  `.lib` section's include chain resolves to a distinct
  `sky130_fd_pr__<device>__<corner>.pm3.spice` card and a distinct
  `*.corner.spice` wrapper for both `nfet_g5v0d10v5` and `pfet_g5v0d10v5`.
  None falls back to the `tt` card. The reference-bin `toxe` moves ±4.20 % at
  `ff` / `ss` and ±6.00 % at `sf` / `fs` for the 5 V pair, against ±3.65 % and
  ±5.20 % for the 1.8 V pair, and the n/p sense of `sf` and `fs` is the same in
  both families. Resistors and capacitors are the typical includes at all five
  sections, so `complete: no` describes the passives, not the MOS.
- **Measured anchor** (one ngspice run). `tt` at 27 °C only: the DC operating
  point of the two 5 V devices and the two 1.8 V devices at the `sim/pdk-smoke`
  bias, matching the committed smoke record. No other corner is simulated.
- **Classification.** `kind: probe`. It is not item-5 evidence and not a corner
  result: it makes no device, supply, bias or geometry choice, and it changes
  no row value in `io-ring.json`.

**Limits.** The probe gives no corner-to-corner current, delay or leakage
figure, no temperature sweep, no Monte Carlo or mismatch, nothing on the
`ll hh hl lh` passive corners and nothing on absolute maxima, oxide stress or
ESD (gates G1, G5, G6). The per-corner figures are read from the model cards,
not measured. The adoption below removes none of this.

## Operator disposition, 2026-12-22

On #297 the operator chose "Adopt the proposed 75-corner set at record 0003
ratification" (attended `/fleet:decide` round `20261222-r47`, `r47-o11`),
answering "should decision 0003 adopt the proposed 75-corner PVT set at
ratification?" with *adopt*. The Decision above is unchanged: process
`tt ff ss sf fs`, -40 / 25 / 125 °C, supply codes `nn hh ll hl lh`, 75 named
corners, with the fallbacks and stretch cases that PVT.1 to PVT.5 carry.

- **Ratification scope of this record: PVT.1 to PVT.5**, the five rows it
  governs. The 2026-10-22 review tied them to G2 alone; the probe answers G2
  and this ruling settles the set.
- **Ratification is pending.** Under the operator's 2026-12-06 ruling on #2
  (option `b`), this record comes back for ratification on its own, at a head
  that carries current EE-key approval and market-key approval where the
  procedure requires it ([`ratification/`](../../ratification/)). The adoption
  of the set is input to that review. The authorized human records the
  ratification in this record's Status line; the author cannot. #2 stays open
  as the ratification tracker.
- **What the adoption does not do.** It ratifies no row, and it makes no
  corner-to-corner figure exist. Electrical behaviour across the matrix is
  later verification: the corner set runs through `klt sim` on the batch fleet
  after decision 0004 ratifies
  ([review section 7](../review-2026-10.md#7-bounded-validation-and-resource-plan),
  item 3), and the first milestone is still one GPIO cell, one supply pair and
  one corner.

## PDK-independent part

Naming scheme and the supply-code convention; the 5 x 3 x 5 structure.

## PDK-specific part

Section names, voltages, and the choice to hold RC at typical.
