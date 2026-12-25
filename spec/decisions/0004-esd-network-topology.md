# 0004 — ESD network topology and evidence limits

- **Status**: proposed; ratification pending (human). Ratified by: _unrecorded_.
- **Date**: 2026-10-17
- **Rows**: ESD.1 to ESD.10, section 5 of `io-ring.md`.

## Decision

- Per GPIO pad: a primary diode pair (pad to VDDIO, VSS to pad), a series
  resistor into the driver and receiver, and a local clamp at the receiver gate.
- Supply clamps: RC-triggered large NMOS, thick-oxide between VDDIO and VSS,
  thin-oxide between VDD and VSS. No direct VDDIO-VDD clamp.
- Grounded-gate (snapback) clamps are the fallback only.

## Why this topology

The PDK models (diodes and MOS) describe forward conduction and the normal
operating range; they do not reproduce snapback or second breakdown (the
installed PDK also ships `sky130_fd_pr__esd_nfet_g5v0d10v5` and `esd_pfet_g5v0d10v5`,
but as fixed-geometry models: the NMOS has 11 fixed W-L bins, W 5.4 to 51 µm,
at L = 0.55, 0.60 and 1.00 µm, and the PMOS 8 bins at L = 0.55 µm, per the
installed model files read 2026-12-22; an earlier draft of this record named
only `esd_nfet_01v8` and said ten bins at one length). A topology whose
discharge paths are forward diodes plus RC-triggered MOS clamps is the one
whose turn-on and current sharing a simulation can say something about. A
topology that relies on snapback would produce a rule-clean layout and no
pre-silicon evidence.

## What the evidence can and cannot show

See section 5.1 of `io-ring.md`. In short: turn-on, path choice, current
split and node voltage at the ESD.2 pulse can be simulated; failure current,
HBM/CDM pass level and latch-up immunity cannot. No cell is described as
ESD-rated; the 2 kV figure is a design target.

## ESD.7 stress limit

ESD.7 needed a breakdown figure for each connected device. The 2026-10-22 review
found the PDK publishes **model validity ranges, not breakdown ratings**:
`nfet_g5v0d10v5` VDS 0 to 11.0 V, VGS 0 to 5.5 V, VBS 0 to -5.5 V; `pfet_g5v0d10v5`
mirrored; `esd_nfet_g5v0d10v5` VDS 0 to 11.0 V, VGS 0 to 5.0 V; junction diodes
|V| 0 to 5.0 V with no current or area range
(<https://skywater-pdk.readthedocs.io/en/main/rules/device-details.html>).
Those ranges were confirmed against the page itself on 2026-12-22; the table
under "Gate G1 evidence" adds the two the review had not quoted. ESD.7 uses
the ranges as the pass condition and reports anything beyond them as "outside
model validity". On 2026-12-22 the operator adopted them as the only limit on
a simulated ESD result for the 5 V devices and the junction diodes
([ruling on #296](https://github.com/2AMLogic/sky130-io-ring/issues/296#issuecomment-7983351401);
"Adopted limit" in the same section). The published High Voltage Methodology
page states points of failure for HV devices (same section); they are not a
limit here. No absolute maximum and no failure current was found. Both stay
unknown and are not invented.

## Review addendum, 2026-10-22

Unchanged: the topology classes and that every claim is bounded by model
validity. Corrected: the path table (P1 route now matches the topology; reverse
supply-pair paths added), and the clamp-device choice (standard 5 V NMOS vs the
fixed-geometry ESD NMOS) and the trigger time constant are recorded as open
(gates G5, G6). The reverse supply paths run through clamp-NMOS body diodes,
which are the least-covered part of the models. Status: still proposed.

## Gate G1 evidence, 2026-12-22

Question: what bounds a simulated ESD result for the 5 V devices and the
junction diodes? This section records what the public SkyWater documentation
and the installed PDK state, per device and per quantity, and the limit the
operator adopted on that evidence ("Adopted limit", at the end).

### Sources

| Tag | Source | Read | States | Does not state |
|---|---|---|---|---|
| W1 | SkyWater PDK docs, device details: <https://skywater-pdk.readthedocs.io/en/main/rules/device-details.html> | Directly, 2026-12-22 (the October review read a page summary) | Model validity per device; the diode e-test breakdown table; how the ESD FET layout differs from the standard FET | Any current range, failure current or rating. Its cell and model names are unreliable: the 5.0V/10.5V NMOS and ESD NMOS sections both print the cell name `sky130_fd_pr__nfet_01v8`, and the ESD NMOS section lists `esd_nfet_g5v0d10v5_nvt`, which the installed PDK does not have (it ships `esd_nfet_05v0_nvt`). Open upstream as google/skywater-pdk#264 since 2020-11-27 |
| W5 | SkyWater PDK docs, High Voltage Methodology: <https://skywater-pdk.readthedocs.io/en/main/rules/hv.html> (source `docs/rules/hv.rst` in google/skywater-pdk `main`) | Directly, 2026-12-22 | Points of failure for HV devices (table below) | Which models are HV devices; any current; any temperature but 25 C; whether the figures hold for a pulse. It cites "Section 2.2.2 of EDR" and "the ETD"; the sources reviewed did not include either document (W1 prints e-test columns labelled EDR) |
| W3 | SkyWater PDK docs, periphery rules: <https://skywater-pdk.readthedocs.io/en/main/rules/periphery.html> | Directly, 2026-12-22 | Under `(hv.-.-)`: "High voltage rule apply for an operating voltage range of 5.5 - 12V; Nodes switching between 0 to 5.5V do not need to follow these rules". Row (x.5), "Electrical DR cover layout guidelines for electromigration", is flagged NC | A voltage or current limit |
| W7 | SkyWater PDK docs, criteria and assumptions: <https://skywater-pdk.readthedocs.io/en/main/rules/assumptions.html> | Directly, 2026-12-22 | Table 3e (Latch-up/ESD criteria) and table 8 (Criteria for High Voltage FET): spacings, widths, and an HV MOSFET channel length of 0.5 µm | A voltage or current |
| W2 | `sky130_fd_io` user guide: <https://skywater-pdk.readthedocs.io/en/main/contents/libraries/sky130_fd_io/docs/user_guide.html> | Directly, 2026-12-22, for the two lines cited | VDDIO operating range 1.71 to 5.5 V; "The HV and LV RC ESD clamps are robust up to 3.3KV HBM" | A device rating. The HBM sentence is the foundry's claim about its own cells |
| W8 | [Search index of the published docs](https://skywater-pdk.readthedocs.io/en/main/searchindex.js) (839 pages) | Whole index, 2026-12-22 | "Degradation" occurs on W5 only. "Breakdown" has three entries across two sources (W1's device-details page, its separately indexed `diodes/diodes-table0`, and W5) | The words "absolute", "rating", "lifetime", "TDDB", "snapback", "avalanche" and "CDM", which occur nowhere in the index |
| R1 | google/skywater-pdk `main` (last push 2026-12-01) and its `sky130_fd_pr` and `sky130_fd_io` library repositories | File trees, 2026-12-22 | Where the documentation source lives | A PDF, a reliability manual or electrical design rules. The README refers requests beyond the standard node to SkyWater |
| I1 | Known issues: <https://skywater-pdk.readthedocs.io/en/main/known_issues.html> | Directly, 2026-12-22 | That Calibre decks for "latchup and soft design rules" and other files are available from SkyWater "directly under NDA" | Their content |
| L1 | Installed model files, `libs.ref/sky130_fd_pr/spice/` (open_pdks `f6eeac7d`), and the whole installed `sky130A` tree | Directly, 2026-12-22 | Geometry bins only (`lmin`, `lmax`, `wmin`, `wmax`). No model file contains the word "valid", and a search of the tree's text files found no voltage range, absolute maximum or rating statement | Voltage validity. In `sky130_fd_pr__nfet_g5v0d10v5__tt.pm3.spice`, the BSIM4 "Stress Parameters" block fits layout-dependent effects (`saref`, `sbref`, `wlod`, `kvth0`, `ku0`). It gives no overstress limit. Diode `bv` and `ibv` are fit parameters |
| L4 | Installed tech LEF, `libs.ref/sky130_fd_sc_hd/techlef/sky130_fd_sc_hd__max.tlef` | Directly, 2026-12-22 | Interconnect current density, for example met1 `DCCURRENTDENSITY AVERAGE 2.8` (mA/µm, average, Tj = 90 C) | A device or pulse limit. It is a steady-state wire limit, an input to CELL.5 and gate G5, not to G1 |

### Validity ranges, confirmed against the page

| Device | Model validity on W1 | Installed model files (L1) |
|---|---|---|
| `nfet_g5v0d10v5` | VDS 0 to 11.0 V, VGS 0 to 5.5 V, VBS 0 to -5.5 V | No voltage range. 88 bins per corner, L from 0.5 µm and W from 0.42 µm, both to 100 µm |
| `pfet_g5v0d10v5`, `esd_pfet_g5v0d10v5` | VDS 0 to -11.0 V, VGS 0 to -5.5 V, VBS 0 to +5.5 V (W1 lists both in its 5.0V/10.5V PMOS section) | No voltage range. The standard PMOS has the same 88 bins; `esd_pfet_g5v0d10v5` has 8 fixed bins, W 14.5 to 26.5 µm, all at L = 0.55 µm |
| `esd_nfet_g5v0d10v5` | VDS 0 to 11.0 V, VGS 0 to 5.0 V, VBS 0 to -5.5 V (W1 labels these `nfet_g5v0d10v5*` inside its ESD NMOS section) | No voltage range. 11 fixed bins, W 5.4 to 51 µm: eight at L = 0.55 µm, two at L = 1.00 µm, one at L = 0.60 µm |
| Junction diodes (`diode_pw2nd_05v5`, `diode_pd2nw_05v5`, the 11 V variants) | \|V_d0 - V_d1\| 0 to 5.0 V | No voltage range and no area or current range |

The four voltage ranges this record quoted on 2026-10-22 match the page. Three
things were missing or wrong and are corrected here: the ESD NMOS also carries
a VBS range; `esd_pfet_g5v0d10v5` carries the PMOS ranges; and the ESD NMOS
has 11 bins at three lengths, not ten at one.

### Per device and quantity

"Point of failure" is W5's term. Of each such figure it says: "These voltages
are not operating voltages, but points of failure. They should not be exceeded
in any circuit at any time."

| Device | Quantity | Figure | Source |
|---|---|---|---|
| `nfet_g5v0d10v5` | Gate oxide (gate to channel) | 7.3 V at 25 C, point of failure, "Any HV NMOS device" | W5 |
| | Source/drain-to-substrate junction | 11.0 V at 25 C, point of failure | W5 |
| | Failure current | **unknown** | none found |
| `pfet_g5v0d10v5`, `esd_pfet_g5v0d10v5` | Gate oxide | 8.1 V at 25 C, point of failure, "Any HV PMOS device" | W5 |
| | Source/drain-to-substrate junction | 11.0 V at 25 C, point of failure | W5 |
| | Failure current | **unknown** | none found |
| `esd_nfet_g5v0d10v5` | Gate oxide and junction | W5 names no ESD device. The 5 V family figures apply only through the reading below | W5 read with W1 |
| | Failure current | **unknown**. Its own e-test rows (W1) are drain current, leakage and threshold parameters, with no failure-current row | none found |
| `diode_pw2nd_05v5` (N+ to P-well) | Reverse breakdown | e-test spec: BVN 11.7 V nominal, 10.7 to 14.0 V; N+ peripheral BVNE 11 V, 9.5 to 14.5 V | W1 |
| `diode_pd2nw_05v5` (P+ to N-well) | Reverse breakdown | e-test spec: BVP 12.2 V nominal, 10.2 to 14.5 V; P+ peripheral BVPE 10.5 V, 9 to 14.5 V | W1 |
| Both diodes | Forward or reverse failure current | **unknown** | none found |
| | Current or area range of model validity | **unknown**; W1 gives a voltage only | none found |
| All | Absolute maximum ratings | **unknown from the sources reviewed** | W1, W5, W8, R1, L1 |
| | Points of failure away from 25 C, or for a pulse rather than DC | **unknown**; W5 states 25 C only | none found |
| | Snapback, second breakdown | The installed models do not reproduce these mechanisms. Their limits are unknown from the sources reviewed | L1, W8 |

The diode breakdown rows are the foundry's e-test limits for where a junction
avalanches. They are paired with the two diodes by junction type only; the
page maps no row to a model. They state no current criterion and are not a
damage limit.

### Do the W5 figures apply to these devices?

W5 names no model. It defines a high voltage device as "Any device that is
subjected to a voltage outside the range of GND to Vcc", and its Very High
Voltage section calls the reference oxide that of "standard 5.0V Vcc devices".
Five published or installed facts tie the 5 V family to that page:

1. W1 titles the device "5.0V/10.5V NMOS FET" with VDS valid to 11.0 V, the
   same figure as the W5 junction point of failure and outside 0 to 5 V.
2. W5 gives the HV channel length as 0.500 µm final; the installed
   `nfet_g5v0d10v5` model starts at L = 0.5 µm.
3. The e-test parameters W1 lists for these devices carry an H or HV suffix
   (`VTXNS50H`, `IDSNESDHVS55`).
4. W3 gives 5.5 to 12 V as the operating range for the HV layout rules.
   Part of the W1 drain-to-source range for the 5 V NMOS falls in that interval.
5. W5 says HV devices use the same 110 Å gate oxide as the 0 to Vcc devices;
   the installed models give the 5 V devices 116 to 117.5 Å and the 1.8 V
   devices 41.5 to 42.3 Å.

That is a reading of five facts, not a foundry statement that the limits apply
to these models or to the ESD NMOS layout.

### What the figures mean for the rows

- **Junction voltage.** W1 measures VDS relative to the source. W5 gives
  11.0 V at 25 C for the source or drain relative to the substrate. For a
  5 V NMOS with VDS = 10.5 V, VGS = 5 V and VBS = −1 V, all three voltages
  satisfy W1, yet VDB = VDS − VBS = 11.5 V. The distinction matters where
  the source and body are separate nodes, as on XMN1 in the
  [GPIO netlist](../../design/netlists/sky130_ioring_gpio.spice).
- **Gate-to-junction voltage.** W5 also applies its criteria to
  gate-to-junction differentials. At VDS = 11 V, VGS = 0 V and VBS = 0 V,
  the 5 V NMOS satisfies W1 while the gate-to-drain magnitude is 11 V,
  above the 7.3 V NMOS oxide figure at 25 C. Whether the ring reaches either
  example bias is a sizing question (G5, #300).
- **Diode voltage.** Check the forward drop and the reverse voltage across
  each junction diode throughout the pulse. W1 allows a magnitude up to
  5.0 V in either polarity. The W1 e-test reverse breakdown ranges above
  lie outside that interval. Diode failure current remains unknown, as do the
  current and area ranges over which the model fits.

### Adopted limit, 2026-12-22

**The ranges in "Validity ranges, confirmed against the page" are the only
limit on a simulated ESD result for the 5 V devices and the junction diodes.**
On #296 the operator chose option `accept-model-ranges`: "Bound the 5 V device
and diode ESD simulation by the model's own validity ranges"
([ruling](https://github.com/2AMLogic/sky130-io-ring/issues/296#issuecomment-7983351401),
attended `/fleet:decide` round `20261222-r47`, `r47-n04`). That is the explicit
adoption gate G1 asked for, and it closes the gate. The ESD.7 target already
applies these ranges and does not change.

What the ruling does not do:

- **It fills no gap.** Absolute maxima, failure currents, and the diode current
  and area validity ranges stay unknown from the sources reviewed.
- **It does not clear the W5 figures.** A result that passes ESD.7 can still
  exceed a published point of failure for the drain-to-substrate or
  gate-to-drain voltage, as above. Those figures stay on record as evidence,
  not as a limit.
- **It does not cover the 1.8 V thin-oxide devices.** The operator adopted no
  limit for them. Decision 0003 records their published model ranges, and
  item 9 of the gate G6 "Evidence gaps and model limits" compares the core
  clamp with those ranges.
- **It ratifies nothing.** This record and its rows stay proposed.

Options put to the operator and not chosen:

- *Also report the W5 figures as a second limit*, comparing gate-oxide,
  source/drain-to-substrate and gate-to-junction voltages with them at 25 C.
  It depended on accepting the reading above for the 5 V family.
- *Wait for a foundry reliability document.* G1 would have stayed open and G3
  (#298) blocked. Nothing read says such a document will be published, and I1
  shows the foundry keeps some material under NDA.

## Gate G6 evidence and proposal, 2026-12-22

**Status: the envelope is adopted as a provisional requirement for the
demonstration ring, the four closing probes are on record and graded, the
convergence study of item 16 is on record, and gate G6 is closed as
provisional: the operator accepted the five "not established" rows in
writing on 2026-12-24, and they keep reading "not established".**
Question: what supply rise time must each rail tolerate
without false-triggering its clamp, and what must the clamp do after the
ESD.2 pulse? The operator first authorized a provisional envelope (#301,
2026-12-22, option b,
<https://github.com/2AMLogic/sky130-io-ring/issues/301#issuecomment-7942939586>);
PR #318 proposed it. The operator then adopted it as proposed and asked for
four closing probes (#301, 2026-12-23, round `20261223-r49`, question
`r49-q57`, option a,
<https://github.com/2AMLogic/sky130-io-ring/issues/301#issuecomment-8016461873>),
and then accepted the five "not established" rows in writing and closed the
gate as provisional (#301, 2026-12-24, round `decide-20261224T1025Z`,
question `q8`, option a,
<https://github.com/2AMLogic/sky130-io-ring/issues/301#issuecomment-8035292441>).
This section states the envelope as adopted, grades the drawn clamps against
it with the two earlier records, the four closing records and the
convergence record, and records the closure: what it leaves open and where
each open row is tracked. It changes no netlist, trigger constant, limit,
verdict or row.

### What is on record

| Record | Conditions | States | Does not state |
|---|---|---|---|
| `sim/clamp-probe/` (#72) | tt, 27 C, ideal source, `kind: probe` | Ramps of 1, 10, 100 and 1000 µs to 5.0 V (io) and 1.8 V (core): both clamps fully on at 1 µs (1.25 A, 2.11 A), off at 10 µs. HBM pulse (2 kV, 100 pF, 1.5 kΩ) into an unpowered rail, 10 µs window: both clamps conduct it (1.31 A, 1.35 A); GATE above 0.5 V for longer than the window (io, 0.51 V at 9.9 µs) and for 1.4 µs (core) | Where between 1 and 10 µs the trigger stops; any recovery time for the io clamp; anything with the supply on |
| `sim/clamp-trigger-probe/` (#178) | Same | The false trigger is off above **(7.25, 7.5] µs** of rise for the io clamp and **(5.75, 6] µs** for the core clamp (peak GATE below 0.5 V and 1.0 V, peak clamp current below 1 mA: round probe values). Settled leakage io +6.49 nA, core +14.9 nA. After a 1 µs ramp with the rail then held at nominal, the supply current is within 1 µA of its DC value between 1 and 4 µs after the ramp end. The first probe's negative post-ramp current was a timestep artifact | Any ramp at a SUP.1 voltage (2.97 to 3.63 V) or a SUP.2 limit (1.62, 1.98 V); the pulse |
| `sim/clamp-io-sup-ramp-probe/` (closing) | Same | Rise-time sweeps to 2.97, 3.30 and 3.63 V (38 rise times each, to 50 µs): the false trigger is off at 4.5, 5.0 and 5.5 µs, each 0.660 V/µs, and on at 4.25, 4.75 and 5.25 µs (0.699, 0.695, 0.691 V/µs). Off at the limit slope (14.85, 16.5 and 18.15 µs) and at every longer rise. Every io transistor within 11.0 V / 5.5 V | The pulse; a rail above 3.63 V |
| `sim/clamp-core-sup-ramp-probe/` (closing) | Same | Sweeps to 1.62, 1.80 and 1.98 V: off at 5.5, 6.0 and 6.5 µs (0.295, 0.300, 0.305 V/µs), on at 5.25, 5.75 and 6.25 µs (0.309, 0.313, 0.317 V/µs). Off at the limit slope (8.1, 9 and 9.9 µs) and at every longer rise. At 1.62 and 1.80 V every transistor within 1.95 V; at 1.98 V every row above it | The pulse; a model-backed result at 1.98 V |
| `sim/clamp-powered-pulse-probe/` (closing) | Same, pulse into a rail at nominal behind 33 Ω (io) or 18 Ω (core), default and tightened tolerances | Both clamps conduct the pulse (1.25 to 1.29 A of a 1.333 A peak). Source current 10 µs after the clamp's peak: +76 nA and −0.5 nA from its pre-pulse value (io), +299 nA and −0.4 nA (core), against the 1 µA limit. The io rail peaks at 9.84 V, the core rail at 6.66 V | A pulse within model validity: five io trigger devices and all seven core transistors leave their ranges |
| `sim/clamp-pulse-window-probe/` (closing) | Same, the first probe's deck with 10 µs (0.2 ns step), 100 µs (2 ns) and 1 ms (20 ns) windows | The 10 µs run reproduces the first probe's rows. Core: GATE above 0.5 V for 1.397 to 1.406 µs in all four runs, below 0.5 V from then to 1 ms. io: above 0.5 V for more than 9.9 µs at 0.2 ns, 3.14 µs at 2 ns, 4.09 µs at 2 ns with tightened tolerances, 0.93 µs at 20 ns, where the pulse peak is not resolved | A converged io recovery time |
| `sim/clamp-pulse-convergence-probe/` (item 16, 2026-12-24) | Same, the first probe's deck for the io clamp alone, at the tightened tolerances, 100 µs window, maximum step halved from 2 ns to 0.0625 ns | io: GATE above 0.5 V for 4.086 µs at 2 ns and 4.054 µs at 0.0625 ns, every consecutive pair within 1 % and the 32-fold refinement within 0.79 %; one downward crossing in every run. Precondition met (1.3115 A, 98 % of the peak). Peak VP 8.510 to 8.511 V from 0.5 ns on. `XMP1`, `XMN2` and `XMP3` outside 5.5 V in every run (VGS 8.50, 6.86 and 6.85 V at the finest step) | A reading within model validity; the default tolerances at fine steps; the core clamp |

Every io transistor stays within 11.0 V / 5.5 V in every ramp case. In the
pulse `XMP1`, `XMN2` and `XMP3` of the io trigger chain are outside model
validity (VGS 8.6, 6.9 and 6.8 V).

Both logs label the core-clamp voltages `no_validity_range_on_record`, which
was the case when the probes ran. The ranges are now in
[decision 0003](0003-pvt-corner-set.md#core-vdd-high-point-against-the-18-v-model-range-pvt4-pvt5):
VDS and VGS up to 1.95 V in magnitude for `nfet_01v8` and `pfet_01v8`, the
only two transistor types in the core clamp. In the ramps the core peaks are
at most 1.81 V. The logs hold magnitudes without signs, so that shows peaks
below 1.95 V and not an ESD.7 pass. In the pulse all seven core-clamp
transistors are outside model validity (item 9 of "Evidence gaps and model
limits").

**The drawn constant.** Both clamps draw the same trigger network: two
`res_xhigh_po_0p69` at L = 43 µm in series (about 125 kΩ each, the follow-up
probe's README) and two `cap_mim_m3_1` at W = 30 µm, L = 33 µm in parallel.
From the installed tt model parameters (`camimc` 2.00e-15 F/µm², `cpmimc`
0.19e-15 F/µm, `m3_dw` -0.025 µm) each capacitor is about 2.0 pF, 4.0 pF in
all, so the constant is **about 1.0 µs**, the value ESD.4 and ESD.5 state.
The installed `cap_mim_m3_1` model does not use its `mf` parameter in its
nominal capacitance, so the netlist's `MF = 2` does not double C; whether the
drawn value is the intended one is a netlist question for gate G5 (#300).
The RC networks being identical, the two brackets differ through the
inverter chains and device families. No other constant, the foundry's 2 µs
included (W2), has been simulated.

### Provisional envelope (adopted 2026-12-23)

Adopted as proposed, with nothing changed, by the operator ruling on #301 of
2026-12-23 (option a). The demo supply assumptions A1 to A4 stay unsourced.

#### Demo supply assumptions

| Item | VDDIO | Core VDD |
|---|---|---|
| Final voltage | SUP.1: 3.3 V ±10 % (2.97 / 3.30 / 3.63 V); rise times are quoted at the upper limit, 3.63 V | SUP.2: 1.8 V ±10 % (1.62 / 1.80 / 1.98 V); quoted at 1.98 V |
| A1 Source | An external bench supply or on-board regulator through the ring's supply pads; no on-chip regulator (assumption, no source) | same |
| A2 Decoupling | At least 1 µF per rail at the supply pads (assumption, no source) | same |
| A3 Current | The source limits the current into the rail to 100 mA during power-up, by current limit or soft-start (assumption, no source) | same |
| A4 Load | The rail's power-up load is capacitance; the ring's static load is leakage (assumption, no source: the core is empty and the trigger networks draw no DC current) | same |
| Expected ramp | A current-limited source charging A2 at A3 gives a slope of at most I/C = 100 mA / 1 µF = 0.1 V/µs: 3.63 V in at least 36.3 µs. A2 and A3 set no upper bound on the duration | The same 0.1 V/µs: 1.98 V in at least 19.8 µs |
| Stretch | The SUP.1 stretch (a pad at 5.5 V with VDDIO at 3.3 V) keeps the rail at 3.3 V; it is a pad topology question ([decision 0002](0002-supplies-and-device-flavors.md), "Gate G3") and is not addressed here | none |

#### R1: fastest supported supply rise

Adopted, per rail: the ring powers up with no clamp conduction when the
rail rises linearly from 0 to its final voltage, anywhere in the rail's
SUP.1 or SUP.2 range, with a slope of **0.2 V/µs or less**, measured at the
ring's supply pads. The slope is the controlling limit. The rise times
follow from it and are not separate limits: at the upper supply limits they
are 3.63 V / 0.2 V/µs = **18.15 µs (VDDIO)** and 1.98 V / 0.2 V/µs =
**9.90 µs (core)** or longer. A shorter rise to the same voltage is steeper
than the limit and outside the envelope: 18.00 µs to 3.63 V is 0.2017 V/µs.
"No clamp conduction" is read with the follow-up probe's three criteria.

1. The limit is a slope because that is what the demo supply sets: a
   current-limited source charging the rail's decoupling gives dV/dt = I/C
   whatever the final voltage. On the clamp side, a trigger node that lags
   a linear ramp by about the constant times the slope suggests that the
   false trigger depends on the slope and only weakly on the final voltage.
   That is an expectation, not a record: each clamp was ramped to one final
   voltage only (gaps 1 and 2).
2. 0.2 V/µs is twice the 0.1 V/µs bound of A2 and A3. The assumptions as
   stated do not give it: it corresponds to a board with half the assumed
   decoupling (0.5 µF) or twice the assumed current (200 mA), which is
   outside A2 and A3. The factor of 2 is an allowance, a judgement and not a
   derivation. It was chosen knowing the recorded brackets (next section),
   as a round slope below the slopes at which both clamps are recorded off
   (0.667 V/µs at 5.0 V, 0.300 V/µs at 1.8 V). A2 and A3 bound the ramp from
   one side only, at least 36.3 µs and 19.8 µs, so they give no range within
   which the envelope must lie. The operator adopted 0.2 V/µs on 2026-12-23
   (option a) over the 0.1 V/µs of A2 and A3 (option b). The comparison
   gives the recorded slopes on either side of each clamp's transition, at
   every recorded voltage.

#### R2: post-pulse recovery

Two criteria, one per supply state. "Pulse peak" is the instant of the clamp
NMOS's peak drain current. A criterion is scored only in a run that meets
the conduction precondition in the table. A run that does not meet it reads
"not exercised", which counts as not established and never as a pass.

| Item | R2-P: rail powered | R2-U: rail unpowered |
|---|---|---|
| Supply state | The stressed rail at nominal (3.3 V or 1.8 V) before the pulse, fed from an ideal source through a series resistance R_S = nominal / 100 mA (33 Ω for VDDIO, 18 Ω for core). No ideal source and no added capacitance directly across the stressed rail, so the pulse can move it. VSS grounded, the other rail at nominal | No supply on the stressed rail, VSS grounded: the HBM condition of the records |
| Quantity | Current the source delivers through R_S, less its value before the pulse | Clamp GATE voltage |
| Limit | Within ±1 µA | Not above 0.5 V |
| Observation time | 10 µs after the pulse peak | GATE above 0.5 V for at most 10 µs in total |
| Conduction precondition, same run | The clamp NMOS's peak drain current is at least half the pulse's peak current (0.67 A of 1.33 A). The run also reports the peak rail voltage and the peak current in R_S, so the split of the pulse between the clamp and the source is on record | The same half-of-peak test. Met in the first record: 1.31 A (io) and 1.35 A (core) of a 1.33 A peak |
| Why the limit | 1 µA is the follow-up probe's settling criterion and 67 times (core, at 1.8 V) and 154 times (io, at 5.0 V; none is recorded at 3.3 V) the settled leakage recorded for that clamp, so it flags clamp conduction well above leakage. A clamp held on behind R_S draws up to the 100 mA of A3, five decades above the limit | 0.5 V is the probes' round value. It is below the `vth0` parameter of the io clamp NMOS (about 0.9 V) but at that of the core clamp NMOS (about 0.50 to 0.53 V; installed tt model files at L = 0.5 µm and 0.15 µm, W = 5 µm; `vth0` is a fit parameter, not an extracted threshold). The ramp record puts the core clamp current between about 50 µA (GATE 0.432 V) and 0.9 mA (0.556 V) there, so for the core clamp it is a loose off-condition |
| Why 10 µs | The pulse decays with a 150 ns time constant (R × C) and is over within about 1 µs. The trigger network returns with its own constant of about 1 µs, and the only powered-recovery record, the settling study, is within 1 µA of DC between 1 and 4 µs after the ramp end; 10 µs is a round time 2.5 times that interval. Any interval at which a test applies a supply or a second pulse is far longer (assumption; the HBM pulse spacing standard text is not on record, gate G9) | same |

Why R2-P is stated this way. An ideal source directly across the stressed
rail fixes the rail voltage. It takes the injected current itself, and the
clamp, which connects only to the rail and VSS, sees no change. The source
current returns to its pre-pulse value once the pulse has decayed. A
recovery reading taken that way passes with the clamp off throughout, so it
is not evidence of recovery. The stimulus therefore lets the rail move, and
the precondition requires the same powered clamp to be shown conducting the
pulse before its recovery is scored.

R_S is the A3 current limit written as a resistance: a shorted rail draws
100 mA. A2's decoupling is left out on purpose. If 1 µF across the rail
took the whole pulse, its 200 nC (100 pF × 2 kV) would raise the rail by
about 0.2 V (arithmetic, not a record); whether the clamp then conducts is
not known, and a run in which it does not conduct does not exercise R2-P.
R2-P is therefore a test of the clamp behind a current-limited source, not
of the demo board. Half of the pulse peak is a round value between a
conducting clamp (98 % and 101 % of the peak in the unpowered record) and
an off one (nanoamps of leakage). No run of this stimulus is on record.

R2-P is the functional criterion: a clamp held on across a powered rail
keeps loading the supply after the pulse. R2-U is what the existing record
can speak to, and it is a simulation check that no pin could measure.

### Comparison of the drawn clamps with the envelope

| Rail | Requirement | Record used | Recorded | Verdict |
|---|---|---|---|---|
| VDDIO | R1 at 5.0 V | follow-up probe, ramps | off at 7.5 µs (0.667 V/µs) and at every longer recorded rise time; on at 7.25 µs (0.690 V/µs) | **Pass** at the recorded point: 3.3 times the envelope slope, at 5.0 V, a voltage SUP.1 does not give the rail (tt, 27 C) |
| VDDIO | R1 at 3.3 V ±10 % | io supply ramp probe | off at 0.660 V/µs at 2.97, 3.30 and 3.63 V; off at the limit slope, 0.200 V/µs (14.85, 16.5 and 18.15 µs), and at every longer rise to 50 µs, with peak GATE 0.252, 0.252 and 0.251 V and peak clamp current 74.7, 74.4 and 72.5 nA there. Every io transistor within 11.0 V / 5.5 V | **Pass** across SUP.1 (tt, 27 C) |
| Core VDD | R1 at 1.8 V | follow-up probe and core supply ramp probe, ramps | off at 6 µs (0.300 V/µs) and at every longer recorded rise time; on at 5.75 µs (0.313 V/µs) | **Pass** at the SUP.2 nominal: the off slope is 1.5 times the envelope slope (tt, 27 C) |
| Core VDD | R1 at 1.62 and 1.98 V | core supply ramp probe | off at 0.295 and 0.305 V/µs; off at the limit slope (8.1 and 9.9 µs) and at every longer rise to 50 µs, with peak GATE 0.203 V and peak clamp current 164 and 165 nA there. At 1.62 V every transistor within 1.95 V; at 1.98 V every transistor row above it | **Pass** at 1.62 V. **Not established** at 1.98 V: the reading is within the limit, but the rail is 30 mV above the 1.95 V model range, and [decision 0003](0003-pvt-corner-set.md#core-vdd-high-point-against-the-18-v-model-range-pvt4-pvt5) requires bias evidence for every 1.8 V device before a pass at 1.98 V (tt, 27 C) |
| VDDIO | R2-P | powered pulse probe | precondition met: 1.262 A, 94.7 % of the 1.333 A pulse peak. Source current 10 µs after the peak, less its pre-pulse value: +76.1 nA (default tolerances) and −0.54 nA (tightened); GATE below 1 µV and the rail at 3.3 V then | **Not established**: the reading is within ±1 µA, so in simulation the clamp releases, but five trigger-chain devices leave the 5.5 V range in the pulse (item 8), so the state it recovers from is not within model validity (tt, 27 C) |
| Core VDD | R2-P | powered pulse probe | precondition met: 1.25 to 1.29 A, 94 to 97 % of the peak. Change in source current 10 µs after the peak: +299 nA (default) and −0.39 nA (tightened); GATE below 3 µV and the rail at 1.8 V then | **Not established**: the reading is within ±1 µA, but all seven clamp transistors leave the 1.95 V range in the pulse (item 9) (tt, 27 C) |
| VDDIO | R2-U | first probe, pulse; pulse window probe; convergence probe | At the tightened tolerances GATE above 0.5 V for 4.086 µs at a 2 ns maximum step, 4.076, 4.066, 4.061 and 4.056 µs at 1 to 0.125 ns and 4.054 µs at 0.0625 ns: every consecutive pair within 1 %, the 32-fold refinement within 0.79 %. Precondition met (1.3115 A, 98 % of the peak). With the default tolerances the same deck read more than 9.9 µs at 0.2 ns and 3.14 µs at 2 ns | **Not established**: the reading is 2.5 times inside the 10 µs limit and, at the tightened tolerances, does not move with the step beyond 0.79 % (item 16), but three trigger-chain devices are outside model validity in the pulse (item 8), so it is not a model-backed result (tt, 27 C) |
| Core VDD | R2-U | first probe, pulse; pulse window probe | GATE above 0.5 V for 1.397 to 1.406 µs in four runs that differ in window, step and tolerances, and below 0.5 V from then to 1 ms; precondition met (1.34 to 1.35 A) | **Not established**: the reading is 7.1 times inside the limit and the same in every run (tt, 27 C), but all seven clamp transistors are outside model validity in the pulse (item 9) |

Three comparisons pass and a fourth passes at one of its two voltages; none
fails. Four comparisons are not established, and so is the fourth at 1.98 V.
Of those, four are blocked by model validity in the pulse (items 8 and 9) or
at the 1.98 V rail (decision 0003), which no probe of the drawn clamps lifts.
The fifth, VDDIO R2-U, was blocked by the solver as well (item 16); since the
convergence probe it has a reading that does not move with the step beyond
0.79 %, and model validity (item 8) alone holds it.

Where the recorded transitions lie. The io clamp is on at 0.699, 0.695, 0.691
and 0.690 V/µs and off at 0.660, 0.660, 0.660 and 0.667 V/µs at 2.97, 3.30,
3.63 and 5.0 V. The core clamp is on at 0.309, 0.313 and 0.317 V/µs and off
at 0.295, 0.300 and 0.305 V/µs at 1.62, 1.80 and 1.98 V. The brackets are
brackets in slope: the trigger responds to how fast the rail rises and only
weakly to where it stops, which is what reason 1 of R1 expected and is now a
record at seven voltages, tt, 27 C. The 0.25 µs step puts the last on and
first off rows 0.25 µs apart at every voltage. The off slopes are 3.3 times
(io) and 1.5 times (core) the envelope slope at every recorded voltage. At
the limit slope the clamp currents are 72 to 75 nA (io) and 164 to 165 nA
(core), about four decades under the 1 mA threshold, so the pass at the limit
points does not rest on the bracket's resolution.

The ratios depend on the 0.5 V GATE threshold, a round probe value. With the
other two limits unchanged, the follow-up probe's 5.0 V log read at 0.4 V
gives a first passing io ramp of 8.0 µs in place of 7.5 µs and a first
passing core ramp of 6.25 µs in place of 6 µs, 0.625 and 0.288 V/µs. The
supply ramp probes were not re-read at another threshold; at their limit
points GATE peaks at 0.203 to 0.252 V, 0.15 V or more below either value.

The conduction precondition is met in every pulse record: both clamps
conduct the unpowered pulse (1.31 and 1.35 A of a 1.33 A peak, first probe;
the same in the pulse window and source-check runs, and 1.31 A of 1.33 A in
the convergence probe) and the powered pulse
(1.25 to 1.29 A of 1.333 A). In the powered pulse the source through R_S
takes 0.198 A (io) and 0.270 A (core) at the clamp's peak and the rail peaks
at 9.84 V and 6.66 V, above the 8.59 V and 4.78 V of the unpowered pulse. For
the io clamp the clamp NMOS itself stays within 11.0 V / 5.5 V in every pulse
record, but its trigger chain does not: three devices in the unpowered pulse,
five in the powered one. For the core clamp all seven transistors are outside
1.95 V in every pulse record, the clamp NMOS included (item 9). The records
show the clamps conducting the pulse and releasing in simulation. They do not
establish the pulse behaviour of the io trigger or of the core clamp within
model validity.

### What the ramps establish for VDDIO

- **Establish:** the io clamp's bracket at 2.97, 3.30, 3.63 and 5.0 V, all
  within the foundry VDDIO range of 1.71 to 5.5 V (W2), every ramp case
  within 11.0 V / 5.5 V. The bracket is the same in slope at the four
  voltages, and the clamp is off at the adopted limit slope across SUP.1.
- **Do not establish:** anything at a 5.5 V rail, which no row proposes;
  anything about the stretch, which keeps the rail at 3.3 V; any rise shape
  other than a linear rise from 0.
- **What was an expectation is now a record:** that the 5.0 V result carries
  to the SUP.1 rail because the false trigger is set by the slope (reason 1
  of R1). The supply ramp probe shows it at the three SUP.1 voltages, tt,
  27 C.

### Evidence gaps and model limits

1. Closed 2026-12-24. The VDDIO ramps used 5.0 V only; the io supply ramp
   probe sweeps 2.97, 3.30 and 3.63 V and passes R1 at each.
2. Closed at 1.62 V, 2026-12-24; open at 1.98 V. The core supply ramp probe
   passes R1 at 1.62 V and reads the same at 1.98 V, where the rail is above
   the 1.95 V model range of every transistor in the clamp. Closing evidence
   at 1.98 V: bias evidence for every 1.8 V device ([decision 0003](0003-pvt-corner-set.md#core-vdd-high-point-against-the-18-v-model-range-pvt4-pvt5)),
   which a rail at 1.98 V cannot give, or a lower SUP.2 upper limit at
   ratification.
3. One corner and temperature (tt, 27 C). Blocks every verdict over the PVT
   set. Decision 0003 holds RC at typical, so even a corner set would leave
   the trigger resistor and capacitor at their nominal values. Closing
   evidence: a corner set through `klt sim` after ratification of 0004
   (review section 7 item 3).
4. The thresholds are probe values, not device parameters, and the brackets
   move with them. At 0.4 V in place of 0.5 V the io bracket moves two
   refinement steps and the core bracket one (comparison section). Blocks
   the precision of every R1 ratio; only those two values were read.
5. Ideal source, no rail or package impedance, no load. The records impose
   a linear ramp at the clamp's own terminals and speak for that waveform
   only. The rail and pad between a supply pad and the clamp are not in the
   deck, and nothing says what waveform a real source would put there. The
   currents in the fail region (1.25 A, 2.11 A) are upper-bound-style
   figures that a current-limited source would not deliver. Blocks any
   statement about what a real board produces at the pads, and about the
   consequence of an out-of-envelope ramp on it.
6. Closed for the reading, 2026-12-24. The powered pulse probe puts the
   pulse into each rail at nominal behind the R2-P series resistance, reports
   the clamp's peak current, the peak rail voltage, the peak current in R_S
   and the ESD.7 comparison of every device, and meets the conduction
   precondition in the same run: the change in source current 10 µs after
   the peak is within ±1 µA at both tolerance settings. What it leaves open
   is item 8 and item 9: the pulse it recovers from is outside model
   validity.
7. Closed as to the window, 2026-12-24. The pulse window probe runs the
   same deck for 10 µs, 100 µs and 1 ms. At the first probe's step GATE is
   still above 0.5 V at the end of the 10 µs window (0.514 V); at 2 ns it
   falls below at 3.1 to 4.1 µs. The convergence probe (item 16) now reads
   the io recovery time within the window, at the tightened tolerances; it
   stays open on model validity (item 8).
8. Three io trigger-chain devices leave model validity in the pulse: their
   recorded VGS magnitudes (8.6, 6.9 and 6.8 V) are above the 5.5 V range.
   Blocks the io trigger's pulse behaviour under ESD.7, including the state
   from which it recovers. The gate G1 ruling does not clear them, because
   the limit it adopted is that range. Closing evidence: gate G5 (#300)
   sizing, not another G6 probe.
9. All seven core-clamp transistors leave model validity in the pulse.
   [Decision 0003](0003-pvt-corner-set.md#core-vdd-high-point-against-the-18-v-model-range-pvt4-pvt5)
   records the published ranges for `nfet_01v8` and `pfet_01v8`: VDS and VGS
   up to 1.95 V in magnitude. The first probe's log has these peaks above
   it: VGS on `XMP1` (4.78 V) and `XMN3` (3.16 V); VDS on `XMN1` (3.66 V),
   `XMP2` (3.30 V) and the clamp NMOS `XMCL` (4.78 V); and VDS and VGS on
   `XMN2` (3.16 and 3.66 V) and `XMP3` (3.69 and 3.30 V). The log holds
   unsigned peaks, which is enough here: a magnitude above 1.95 V is outside
   the range with either sign. Blocks the core clamp's pulse behaviour under
   ESD.7, its unpowered recovery (R2-U) included. Closing evidence: gate G5
   (#300) sizing, as in item 8.
10. Only the drawn constant was simulated. Blocks any conclusion about
    another value, the foundry's 2 µs included; the "1 µs against 2 µs" part
    of gate G6 stays unanswered. Closing evidence: a probe of a netlist with
    the other constant (#300).
11. Each clamp is probed alone. The other rail's state is not varied: either
    supply rising first (SUP.6), or a pulse with the other rail powered.
12. In the unpowered deck nothing recharges the rail after the pulse (it sits
    at 0.15 mV io and 95 mV core at 9.9 µs, first probe log), so the recorded
    recovery is the network relaxing without a supply. The record does not
    state how GATE discharges there, and that stays open. The powered ramp
    case is different, and its pull-down is driven: `XMN3 GATE G2 VSS VSS`
    in both netlists, with G2 recorded at the rail (5 V io, 1.8 V core) and
    GATE below 0.2 µV at 2, 5 and 51 µs, which is 1, 4 and 50 µs after the
    end of a 1 µs ramp (follow-up probe log, tightened-tolerance settling
    rows). The follow-up probe's README attributes that decay to the output
    inverter's subthreshold leakage. Its own rows show the driven pull-down,
    and the attribution is not carried here. The pulse window probe samples
    the io clamp's nodes after the unpowered pulse: in its 10 µs run T falls
    from 0.850 V at 1 µs to 0.4 mV at 9.9 µs while GATE falls from 0.835 V to
    0.514 V and G2 from 0.511 V to 0.172 V, and in its other runs the same
    nodes end elsewhere (item 16). The six runs of the convergence probe, all
    at the tightened tolerances, end the same way: T at 8 to 9 mV and GATE at
    0.432 to 0.433 V at 9.9 µs, T at 0.2 mV and GATE at 0.328 to 0.330 V at
    99.9 µs. Which path sets the tail is still not on record. The 1.4 µs
    figure is a 27 C one, and it is the same at every window, step and
    tolerance the probe ran.
13. Default-tolerance transients carry µA-level timestep artifacts
    (follow-up probe, finding 2). An R2-P reading must be taken at the
    tightened tolerances or against a DC operating point. In the unpowered
    pulse the default tolerances move the io clamp's recovery reading the
    same way (item 16); the convergence probe reads R2-U at the tightened
    tolerances.
14. Every ramp on record is linear from 0, and R1 is stated for that shape
    only. Whether a slope limit carries to another waveform (an exponential
    or stepped rise, a rise from a partly charged rail) is not established.
    Blocks R1 for any other shape. Closing evidence: a probe with that
    waveform, if the operator requires one.
15. The demo board, source and shuttle are not chosen (gate G7). A1 to A4
    have no source. The operator adopted the envelope that rests on them on
    2026-12-23 as a provisional requirement for the demonstration ring; a
    board with less decoupling or more inrush current than A2 and A3 is
    outside it.
16. Closed as to the step, 2026-12-24. The pulse convergence probe runs
    the same deck for the io clamp alone at the tightened tolerances
    (reltol 1e-6, abstol 1e-15, vntol 1e-9) over 100 µs, halving the maximum
    step from 2 ns to 0.0625 ns. The time GATE spends above 0.5 V reads
    4.086, 4.076, 4.066, 4.061, 4.056 and 4.054 µs: every consecutive pair
    is within the 1 % agreement fixed before the runs (the largest change is
    0.24 %) and the 32-fold refinement within 0.79 %, so the reading stops
    moving at 2 ns by that rule. It does not become constant: each halving
    lowers it, by 9.85, 9.63, 5.96, 4.04 and 2.51 ns, a shrinking decrement.
    The 2 ns run reproduces the pulse window probe's tightened row (4.08594
    against 4.08587 µs). The readings at the default tolerances (more than
    9.9 µs at 0.2 ns, 3.14 µs at 2 ns, 0.93 µs at 20 ns) are reproduced by
    no run at the tightened tolerances: at 2 ns the tolerances alone move the
    reading by 30 %, at 0.2 ns by more than a factor of 2.4, so the step
    dependence was the default tolerances'. What stays open: the reading is
    outside model validity (item 8); the record does not say why the default
    tolerances move it; GATE at 100 µs still moves by 2 mV across the steps;
    and only one tolerance setting, integration method and order were run.

### Operator ruling, 2026-12-23, and what holds G6 open

On #301 the operator ruled (round `20261223-r49`, question `r49-q57`, option
a, <https://github.com/2AMLogic/sky130-io-ring/issues/301#issuecomment-8016461873>):
adopt the envelope as proposed, 0.2 V/µs with the R2-P and R2-U criteria, and
run the four closing probes, with G6 open until they were graded. They are
graded above. The envelope stands as adopted: a slope limit of 0.2 V/µs
(18.15 µs to 3.63 V, 9.90 µs to 1.98 V), twice the 0.1 V/µs bound of A2 and
A3, an allowance chosen with the recorded brackets known; R2-P with the
series resistance, the omitted decoupling and the conduction precondition;
R2-U with the 0.5 V limit. No limit, threshold or trigger constant was
changed to make a row pass.

The review is linked here and in
[review section 5](../review-2026-10.md#5-gates-that-remain-and-the-evidence-that-closes-each).
The closing condition was that the comparison has no "not established" in the
rows the operator requires, or that the operator accepts those gaps in
writing. Five rows carry "not established", one of them a pass as well, and
none fails:

- **Core VDD, R1 at 1.98 V.** The SUP.2 upper limit is above the 1.8 V model
  range (decision 0003). This is a property of the supply row, not of the
  clamp.
- **Core VDD, R2-P and R2-U, and VDDIO, R2-P and R2-U.** Every reading is
  within the limits. VDDIO R2-U reads 4.05 µs at the tightened tolerances,
  the same within 0.79 % from a 2 ns to a 0.0625 ns step (item 16). The
  pulse is outside model validity (items 8 and 9), and that alone holds
  these four rows.

G6 stayed open until the operator accepted these gaps in writing or they
closed: the model-validity rows, VDDIO R2-U included, through gate G5 (#300)
sizing, and the 1.98 V row at ratification of PVT.4 or SUP.2. The
convergence study item 16 named is on record since 2026-12-24 and holds no
row open by itself.

### Operator ruling, 2026-12-24: gate G6 closed as provisional

On #301 the operator ruled (round `decide-20261224T1025Z`, question `q8`,
option a,
<https://github.com/2AMLogic/sky130-io-ring/issues/301#issuecomment-8035292441>):
the five "not established" rows are accepted as known gaps, and gate G6
closes as provisional. That is the closing condition above, met on its
second branch. The ruling is linked here and in
[review section 5](../review-2026-10.md#5-gates-that-remain-and-the-evidence-that-closes-each)
and [review section 12](../review-2026-10.md#12-g6-addendum-clamp-trigger-requirements-2026-12-22).

The ruling changes no verdict, limit, threshold or trigger constant. The
envelope stands as adopted on 2026-12-23, and the comparison table is as
graded: three comparisons pass, a fourth passes at 1.62 V and reads "not
established" at 1.98 V, none fails, and five rows keep reading "not
established". None of them becomes a pass by being accepted. The closure
is the operator's acceptance of the gaps, not a result: it is no evidence
of post-pulse recovery within model validity on either rail, and no
model-backed rise limit at 1.98 V.

The gate stops tracking the five rows, so each is named here with the place
that tracks it now:

| Rows G6 no longer tracks | Why the row reads "not established" | Tracked at |
|---|---|---|
| VDDIO R2-P, VDDIO R2-U, core VDD R2-P, core VDD R2-U: the four pulse rows | The pulse leaves the io trigger chain and all seven core-clamp transistors outside model validity (items 8 and 9). VDDIO R2-U has a reading that does not move with the step (item 16); model validity alone holds it | Gate G5 (#300) sizing, which owns the four pulse rows |
| Core VDD R1 at 1.98 V | The rail is 30 mV above the 1.95 V model range of the 1.8 V devices ([decision 0003](0003-pvt-corner-set.md#core-vdd-high-point-against-the-18-v-model-range-pvt4-pvt5), PVT.4; SUP.2 carries the same 1.98 V figure) | The ratification of PVT.4 or SUP.2 under #2, where the row closes |

What else stays as it was: corner and temperature coverage follows
ratification of this record (item 3, review section 7 item 3), and the
other gaps stay as listed above, the "1 µs against the foundry's 2 µs"
question (item 10) with gate G5 (#300). The envelope stays a provisional
requirement for the demonstration ring, and this record stays proposed
until ratified.

## ESD diode flavour, 2026-12-25

Issue #340, the second layout increment under #311. **Status: proposed. The
direction is the review note of 2026-12-25 on #340, auto-selected under
`--yolo` at 60 % confidence; it is not an operator ruling, and re-adding
`loom:operator` to #340 reverses it.** Ratified by: _unrecorded_.

**Decision.** XDP and XDLP are `sky130_fd_pr__diode_pd2nw_11v0`, and the ESD
block's VDDIO well is enclosed by `hvi`, as the foundry high-voltage pad is
built (`sky130_ef_io__esd_pdiode_11v0_*`; comparison only, decision 0001). XDN
and XDLN stay `diode_pw2nd_05v5`. Connectivity, `area` and `perim` are
unchanged, and so is the topology under "Decision".

**Why.** `nwell.11` asks that an n-well on an HV net be enclosed by `hvi`. In
the pinned extraction deck the flavour is where the anode sits: under its
anode `diode_pd2nw_05v5` excludes `hvi.drawing (75/20)` and `diode_pd2nw_11v0`
requires it. So a marked well cannot hold the 5.5 V device (pinned `klt lvs`:
"layout: diode_pd2nw_11v0, reference: DIODE_PD2NW_05V5"), and a frame left
clear around the diodes fails Magic `diff/tap.21` and `diff/tap.18,20`
([`spec/klt-rule-coverage.md`](../klt-rule-coverage.md), "After the fix
(#340, 2026-12-24)" and "The ESD marker"). The 2026-12-24 increment left the
well unmarked for that reason; the note chose the other construction.

**What the two cards share, and what they do not** (installed tt cards,
open_pdks `f6eeac7d`). The same: `js` 2.1483e-17, `n` 1.3632, `rs` 600, `ik`,
`pb` 0.6587, `bv` 12.69, `ibv`, `eg` 1.05, `tref` 30. Different: `cj`
0.00074079 against 0.00077547, and the corner-multiplier family it refers to
(`pfet_01v8` against `pfet_g5v0d10v5`); `cjsw` 9.88e-11 against 9.8717e-11;
`mj`, `mjsw`; `php` 0.7418 against 1; the four junction temperature
coefficients; `jsw` 8.04e-16 against 4.02e-18; `xti` 5.2 against 10.0. The
sidewall saturation current is 200 times smaller. At the design placeholder
XDP (`area=200 perim=60`) `isat` is 4.54e-15 A against 5.25e-14 A.

**Limits.** No row of `io-ring.md` changes and none is relaxed. ESD.7's
junction range, |V_d0 − V_d1| up to 5.0 V, is stated for the 11 V variants in
"Validity ranges, confirmed against the page" and was adopted for them by the
ruling under "Adopted limit, 2026-12-22";
`sim/pad-tolerance-probe/emit_checks.py` judges them with it. The fitted `bv`
that the ESD.7 rationale quotes for `diode_pd2nw_05v5`, 12.69 V, is the 11 V
card's too. **Not on record for the 11 V variant:** the e-test reverse-breakdown
rows of the per-device table above. They are paired with the 5.5 V diodes by
junction type only, and no source read maps them to a model.

**Evidence.** Each probe README says what moved and how it was isolated. All
records are `kind: probe` at tt, 27 C, and none is item-5 evidence.

| Record | States |
|---|---|
| `sim/diode-unit-probe/record-pd2nw-11v0/` | The instance unit is um² / um for the 11 V card as measured for the 5.5 V card: at `tref` 30 C `js_eff` and `jsw_eff` equal the card's raw figures (× 1.0000 each), and at 27 C `cj_eff` / `cjsw_eff` equal its pre-scaled figures times the tt junction multipliers of the `pfet_g5v0d10v5` family (× 1.0050, × 1.0090). The forced-current anchors fit the per-instance-unit formula to 4e-4 % at 30 C |
| `sim/diode-probe/record-pd2nw-05v5/`, `record-pd2nw-11v0/` | At the placeholder areas and the ESD.2 peak, pad-positive, XDP's forward drop is **5.081 V with the 5.5 V card and 5.166 V with the 11 V card: outside the 5.0 V range on both**, and the pad rises to 8.47 V, so XDN stands at 8.47 V reverse, also outside. Under the HBM pulse the conducting drop at the current peak is 5.055 against 5.139 V |
| `sim/pad-tolerance-probe/record-pd2nw-11v0/` | PAD to 5.5 V: no verdict token differs from `record/`. The receiver gate rests at 4.483 V against 4.372 V, so `XDLN` sees 4.483 V reverse against 4.372 V (range 5.0 V) and `XMN1`, `XMN2` VGS 4.483 V against 4.372 V (range 5.5 V). The pad drives 1.027 A into VDDIO against 1.055 A |
| `sim/gpio-probe/record-pd2nw-11v0/`, `sim/gpio-extract-probe/record-pd2nw-11v0/`, `sim/receiver-offstate-probe/record-pd2nw-11v0/` | Function rows, levels and both pull resistances are bit-identical to the earlier records; delays and edge rates move by at most 0.32 % (schematic) and 0.07 % (post-layout); the `XMP3` offset stays solver residue |

**What this does not do.** It sizes nothing: the areas are the placeholders
they were, and gate G1 stays open. The excursion in the diode-probe row is
the drop of `rs` over 200 um², 3 Ω, at 1.33 A: a property of that area, the
same on either card, reported here and not tuned away. Nothing here is an ESD
rating (ESD.10) or closes a gate.

## PDK-independent part

The topology classes (diode pair, secondary resistor and local clamp, RC
supply clamps, no direct cross-domain clamp), the path table, and the
evidence statement. The shape of the gate G6 requirements: a maximum supply
ramp slope per rail, and a post-pulse recovery criterion stated as quantity,
limit, observation time and supply state. For a powered rail the stimulus
leaves the rail free to move, and recovery is scored only when the same run
shows the clamp conducting the pulse.

## PDK-specific part

Which devices implement each element, trigger time constant, device
breakdown values, and which models are valid at stress current. The model
validity ranges and the HV points of failure ("Gate G1 evidence") are
PDK-specific; the need to choose a simulation limit is not. The G6 envelope
values, the drawn constant, the probe brackets and the `vth0` figures are
PDK-specific, and the demo assumptions are the demonstration ring's.
