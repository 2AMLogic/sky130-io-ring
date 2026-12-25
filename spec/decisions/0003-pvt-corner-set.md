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

PVT.3 targets a 3.30 V I/O rail (±10%). The +125 °C endpoint in PVT.2
is a characterization target until pad results support operation there.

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

## EE-key review findings, 2026-12-22

The EE-key review of this record at `2a30dc4` (PR #314) requested changes on
two points. Both are answered here as limits on what a result from the set may
claim. Neither changes a row value, a corner name or the Decision above. The
operator's adoption on #297 came before the review and considered neither
point, so these limits are a proposal for the key reviewers and the operator,
not part of what was adopted.

### Core VDD high point against the 1.8 V model range (PVT.4, PVT.5)

The published device pages state where the 1.8 V SPICE models are valid:
`nfet_01v8` at VDS 0 to 1.95 V, VGS 0 to 1.95 V, VBS +0.3 to -1.95 V, and
`pfet_01v8` at VDS 0 to -1.95 V, VGS 0 to -1.95 V, VBS -0.1 to +1.95 V
(google/skywater-pdk `7198cf6`,
`docs/rules/device-details/nfet_01v8/index.rst` and
`pfet_01v8/index.rst`, read directly 2026-12-22). These are fitted-model
validity ranges, not ratings. With core VDD at 1.98 V, a 1.8 V device
biased across the full rail can exceed the 1.95 V limit by 30 mV.

- **High core supply.** The 30 `hh` and `lh` corners (five processes × three
  temperatures × two supply codes) are extrapolation corners for the 1.8 V
  devices. Label results from circuits containing those devices accordingly.
  A pass claim at 1.98 V requires a passing result and bias evidence for
  every 1.8 V device in that circuit, as well as the other devices on which
  the claim depends. No such record exists.
- **Nominal or low core supply.** The 45 `nn`, `ll` and `hl` corners have an
  in-range core rail of 1.80 V or 1.62 V. Device biases still depend on the
  circuit and its state.
- **Bias evidence at any corner.** For a model-backed pass, the result's
  operating-point or transient data must show that each device the claim
  depends on stays within its own published model limits in every state
  and transition used for the claim. For MOS devices, compare signed VGS,
  VDS and VBS with the ranges for that device.

A receiver claim includes XMP4. At nominal supplies with the pad low, XMP1
and XMP2 pull SCHN toward VDDIO. XMP4 has its gate at SCHN and source at
VDD, so its expected VGS approaches 3.30 − 1.80 = +1.50 V. The published
`pfet_g5v0d10v5` VGS range is −5.5 to 0 V. This estimate from the netlist
identifies a bias the receiver record must check.
[Receiver netlist](../../design/netlists/sky130_ioring_gpio_rcv.spice) ·
[SkyWater PMOS model limits](https://github.com/google/skywater-pdk/blob/7198cf6/docs/rules/device-details/pfet_g5v0d10v5/index.rst#L10-L14)

The high-core limit also applies to the crossed level-shifter case `lh`.
Lowering the high rail to 1.95 V or below would address the core supply
limit alone. Changing PVT.4 and the adopted set is the operator's choice
at ratification.

SUP.2 (record 0002) carries the same 1.98 V figure and is outside this
record's scope.

### Passive skew (PVT.1)

All five process sections take the typical resistor and capacitor includes
("Gate G2 evidence"), and the RC-skew library sections are stretch in PVT.1.

- **The base matrix holds at typical R and C only.** A result from the 75
  corners says nothing about passive spread. No claim across resistor or
  capacitor tolerance is made from it.
- **Where it matters.** The ESD.4 and ESD.5 trigger time constant is a
  product R x C, and the ESD.3 series resistor is a passive. A base-matrix
  result for these is a typical-RC result and is recorded as one.
- **What a spread claim needs.** The same result at the RC-skew library
  sections (`ll hh hl lh`, or the combined `<mos>_<rc>` forms), run through
  `klt sim` on the batch fleet. Until that run exists the claim is not made.
  PVT.1 is unchanged: those sections stay stretch.
- **Sibling difference, not reconciled.** gf180-io-ring's DR-0002 (at
  `0a91bf8`) adds resistor, diode and capacitor skews "for results that
  depend on those devices". This record limits the conclusion instead of
  requiring the corners. Requiring them for passive-dependent results would
  match the sibling. It changes PVT.1 and the adopted set, so it is also
  left to the operator.

## PDK-independent part

Naming scheme and the supply-code convention; the 5 x 3 x 5 structure.

## PDK-specific part

Section names, voltages, and the choice to hold RC at typical.
