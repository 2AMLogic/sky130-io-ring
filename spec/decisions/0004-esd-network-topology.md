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

## Open item

ESD.7 needed a breakdown figure for each connected device. The 2026-10-22 review
found the PDK publishes **model validity ranges, not breakdown ratings**:
`nfet_g5v0d10v5` VDS 0 to 11.0 V, VGS 0 to 5.5 V, VBS 0 to -5.5 V; `pfet_g5v0d10v5`
mirrored; `esd_nfet_g5v0d10v5` VDS 0 to 11.0 V, VGS 0 to 5.0 V; junction diodes
|V| 0 to 5.0 V with no current or area range
(<https://skywater-pdk.readthedocs.io/en/main/rules/device-details.html>).
Those ranges were confirmed against the page itself on 2026-12-22; the table
under "Gate G1 evidence" adds the two the review had not quoted. ESD.7 uses
the ranges as the pass condition and reports anything beyond them as "outside
model validity". The published High Voltage Methodology page states points of
failure for HV devices (same section). No absolute maximum and no failure
current was found. They stay open (gate G1) and are not invented.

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
and the installed PDK state, per device and per quantity. It closes no gate
and chooses no limit: that choice is the operator's ("Decision needed").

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

### Decision needed

G1 stays open. The unknown quantities are listed above and none is invented.
Whether simulation is bounded by model validity alone, or also by the W5
figures, or waits for a foundry reliability document is the operator's
decision (ROADMAP.md, "Open direction questions", item 2). It was put to the
operator on #296 on 2026-12-22 with these options:

1. **Accept model validity as the only simulation limit.** ESD.7 checks
   the W1 voltage intervals. A pass can still exceed a W5 figure for the
   drain-to-substrate or gate-to-drain voltage, as above. Failure currents
   and the diode current and area validity ranges remain unknown.
2. **Also report the W5 figures as a second limit.** In addition to W1,
   compare gate-oxide, source/drain-to-substrate and gate-to-junction
   voltages against the W5 figures at 25 C. This option depends on the
   operator accepting the reading above for the 5 V family.
3. **Wait for a foundry reliability document.** G1 stays open, G3 (#298)
   stays blocked, and ESD.3, ESD.7 and SUP.3 stay held out of ratification.
   Nothing read says a reliability document will be published, and I1 shows
   the foundry keeps some material under NDA.

Record the operator's choice here and in [review §5](../review-2026-10.md#5-gates-that-remain-and-the-evidence-that-closes-each).
Link to the reply on #296 even if the operator chooses to wait. Close G1 only
when both records cite applicable foundry documentation that establishes the
simulation limit or link to the operator's explicit adoption of a limit
(option 1 or 2).

## PDK-independent part

The topology classes (diode pair, secondary resistor and local clamp, RC
supply clamps, no direct cross-domain clamp), the path table, and the
evidence statement.

## PDK-specific part

Which devices implement each element, trigger time constant, device
breakdown values, and which models are valid at stress current. The model
validity ranges and the HV points of failure ("Gate G1 evidence") are
PDK-specific; the need to choose a simulation limit is not.
