# sky130-io-ring specification

**Status: proposed, pending human ratification.** An agent drafted this
document. Ratification is a human decision and is recorded in the decision
records under `decisions/`; until a record says "ratified", every row is a
proposal. Agents do not relax a ratified row to make a result pass.

All figures are design targets. The rows live in [`io-ring.json`](io-ring.json),
which is the source; the tables below are rendered from it and
`python3 -I spec/check_spec.py` fails if they disagree (`--write` re-renders).

Each row has `id | parameter | target | fallback | stretch | rationale |
pdk_independent`. A row marked `pdk_independent = yes` states a structure,
function or method that carries over to another PDK unchanged; `no` means the
value depends on sky130 (device names, voltages, dimensions). Rows in the
JSON also carry `statistical` (a Monte Carlo candidate for T1 item grading).
Where a row is `yes` but quotes a number, the number is still sky130's and the
`gf180-io-ring` port re-derives it; the structure is what it inherits.

**PDK inspected**: sky130A, open_pdks `f6eeac7d` (the install klt resolves),
klt `0.7.1.dev1765+gb61f753d0369`, sky130 deck content hash
`sha256:f3e6a304b5d7e02301b14643fab17e3a455e145b4ba684dc66b645c2016e5865`.
The `sky130_fd_io` survey read a second install (open_pdks `c6d73a35`).
Re-inspected 2026-10-22 against the same open_pdks `f6eeac7d` with klt
`0.7.1.dev2419+ga7dfbc5ce95d`, deck hash
`sha256:ba0f97887e3d231aec8b54f1f52f2941ded0228f0234b6759712bcaca0e942e6`
(the hash moved because klt gained diode classes; see `klt-rule-coverage.md`).
Pinning the PDK is issue #4, not this spec.

The 2026-10-22 evidence review is [`review-2026-10.md`](review-2026-10.md): it
classifies each row as sourced, provisional or open and names the gates that
remain. Nothing here is ratified by that review.

## Decision records

| Record | Decides |
|---|---|
| [0001 draw vs adopt](decisions/0001-draw-vs-adopt.md) | Draw every cell; use `sky130_fd_io` as reference and comparison |
| [0002 supplies and device flavors](decisions/0002-supplies-and-device-flavors.md) | VDDIO / VDD / ground and which devices each uses |
| [0003 PVT corner set](decisions/0003-pvt-corner-set.md) | The 75 named corners |
| [0004 ESD network topology](decisions/0004-esd-network-topology.md) | Per-pad and supply protection, evidence limits |
| [0005 sim record integrity](decisions/0005-sim-record-integrity.md) | Records append-only, harness scripts hash-pinned by item 9 |

Rule coverage of klt's sky130 deck: [`klt-rule-coverage.md`](klt-rule-coverage.md).

## 1. Supplies and device flavors

<!-- rows:begin SUP -->
| id | parameter | target | fallback | stretch | rationale | pdk_independent |
|---|---|---|---|---|---|---|
| SUP.1 | I/O supply VDDIO | 3.3 V ±10% (2.97 / 3.30 / 3.63 V) | — | Input tolerates a pad voltage up to 5.5 V with VDDIO = 3.3 V | 3.3 V is the common GPIO level. The foundry user guide states a 1.71-5.5 V VDDIO operating range and a 1.65-5.5 V simulation range, so 3.3 V +/-10% sits inside it. The foundry gpiov2 is NOT over-voltage tolerant (user guide Table 101: 'No'; only gpio_ovtv2 and sio_macro are 'Yes'), so 5 V tolerance has no foundry gpiov2 precedent and is the hardest I/O-rule item: stretch, not target. Provisional until decision 0002 is ratified; see review-2026-10.md gate G3. | no |
| SUP.2 | Core interface VDD | 1.8 V ±10% (1.62 / 1.80 / 1.98 V), level-shifted inside the pad | — | — | Matches the thin-oxide core devices; the pad cell owns the level shift so the core never sees VDDIO. | no |
| SUP.3 | I/O-domain device flavor | sky130_fd_pr 5 V gate-oxide devices (nfet_g5v0d10v5 / pfet_g5v0d10v5) operated at <= 3.63 V | — | Same flavor; input stage reworked for 5.5 V pad swing | Thick-oxide devices are the point of this block (CLAUDE.md). The PDK documents model validity for nfet_g5v0d10v5 as VDS 0 to 11.0 V, VGS 0 to 5.5 V, VBS 0 to -5.5 V (pfet mirrored); 3.63 V VDDIO is inside it with margin in magnitude. The ranges are signed: decision 0002, 'Already outside at a normal pad', records the off devices of the drawn receiver that sit past the zero end, and proposes keeping it. Absolute-maximum ratings are unknown from the sources reviewed for gate G1. | no |
| SUP.4 | Core-domain device flavor | 1.8 V thin-oxide devices (nfet_01v8 / pfet_01v8) for core-side logic and the core half of the level shifter | — | — | Core-side devices never see VDDIO. | no |
| SUP.5 | Ground topology | One ground net VSS shared by I/O and core (common p-substrate); one ground pad type | Separate VSSIO / VSSD pads joined only through the substrate | — | The substrate is shared on this process, so separate ground nets add pad types without isolating anything. Keeps the pad-type pair count at 4 types. | yes |
| SUP.6 | Supply sequencing | Either supply may rise first; with VDD absent and VDDIO present the pad is high-Z and draws <= 1 µA from VDDIO at 25 C | VDDIO may rise only after VDD | — | A pad ring in a real board sees either order. Value is a design target to be confirmed by simulation, not a measured figure. | yes |
<!-- rows:end SUP -->

## 2. GPIO function

<!-- rows:begin GF -->
| id | parameter | target | fallback | stretch | rationale | pdk_independent |
|---|---|---|---|---|---|---|
| GF.1 | Output enable | Core-side OE input; pad is high-Z when OE is inactive | Output-only and input-only pad variants | — | Bidirectional is the README target; the fallback keeps two single-direction cells. | yes |
| GF.2 | Input enable | Core-side IE input; with IE inactive the core-side input is held at a defined level | Receiver always enabled | — | A floating pad must not toggle the core when the receiver is not wanted. | yes |
| GF.3 | Pull-up / pull-down | One weak pull, selectable pull-up or pull-down, active only while OE is inactive; pull-up and pull-down mutually exclusive | No pulls (output + input only) | — | Pulls give a defined level for unconnected pads. Mutual exclusion avoids a rail-to-rail path through the pad. | yes |
| GF.4 | Drive strength | One fixed strength | Same | Selectable second strength (core-side control) | Selectable drive is a documented stretch in the README draft. | yes |
| GF.5 | Slew control | Fixed edge rate set by GE.3 / GE.4 | Same | Selectable slow mode (core-side control) | As GF.4. | yes |
| GF.6 | Input threshold | Single CMOS-compatible threshold, referenced to VDDIO | Same | Selectable second threshold | Selectable threshold exists in the foundry cell; kept out of the target to hold the first cell small. | yes |
| GF.7 | Input hysteresis | Schmitt input, >= 200 mV hysteresis at VDDIO = 3.30 V, tt / 25 C | Plain inverter input, no hysteresis | — | Pads see noise from bond wires and the board. Value is a design target. | no |
| GF.8 | Level shifting | Core 1.8 V to I/O 3.3 V on the output path and I/O 3.3 V to core 1.8 V on the input path, inside the pad cell | Same | — | The core interface is 1.8 V only (SUP.2). | yes |
<!-- rows:end GF -->

## 3. GPIO electrical targets

Corners are stated per row. Corner names are defined in section 7.

<!-- rows:begin GE -->
| id | parameter | target | fallback | stretch | rationale | pdk_independent |
|---|---|---|---|---|---|---|
| GE.1 | Output high level | VOH >= VDDIO - 0.4 V at IOH = -4 mA; corner ss, 125 C, VDDIO 2.97 V, VDD 1.62 V | IOH = -2 mA | IOH = -8 mA in the selectable strong mode | Slow-process / hot / low-supply is the worst case for drive. 4 mA is a common GPIO class. | no |
| GE.2 | Output low level | VOL <= 0.4 V at IOL = 4 mA; same corner as GE.1 | IOL = 2 mA | IOL = 8 mA in the strong mode | As GE.1. | no |
| GE.3 | Edge rate, maximum | tr and tf (20-80 % of VDDIO) <= 3 ns into 10 pF; corner ss, 125 C, VDDIO 2.97 V | <= 5 ns | — | Sets the usable toggle rate (GE.9). | no |
| GE.4 | Edge rate, minimum | tr and tf (20-80 %) >= 0.8 ns into 10 pF; corner ff, -40 C, VDDIO 3.63 V | — | Selectable slow mode with a larger minimum | Limits supply bounce and overshoot at the fast corner. Value is a design target. | no |
| GE.5 | Input thresholds | VIL <= 0.3 x VDDIO and VIH >= 0.7 x VDDIO over all corners | — | — | CMOS-compatible levels at every corner. | yes |
| GE.6 | Pad leakage (high-Z, pulls off) | \|I\| <= 100 nA at 0 <= VPAD <= VDDIO, 25 C; <= 1 µA at 125 C; corner ff VDDIO 3.63 V | <= 1 µA at 25 C | — | Leakage is statistical, so it is a Monte Carlo candidate. Pad diodes dominate. | no |
| GE.7 | Output-path delay (core OUT to PAD, 50 %-50 %) | <= 5 ns into 10 pF; corner ss, 125 C, VDDIO 2.97 V, VDD 1.62 V | <= 8 ns | — | Includes the level shifter. | no |
| GE.8 | Input-path delay (PAD to core IN, 50 %-50 %) | <= 3 ns; corner ss, 125 C, VDDIO 2.97 V, VDD 1.62 V | <= 5 ns | — | Includes the level shifter. | no |
| GE.9 | Maximum toggle rate | 50 MHz into 10 pF, output and input paths; corner ss, 125 C, low supplies | 25 MHz | — | Follows from GE.3 (20 ns period for 3 ns edges). | no |
| GE.10 | Pull resistance | 20 kΩ to 60 kΩ at VPAD = VDDIO / 2 (pull-up) or VPAD = VDDIO / 2 (pull-down), all corners | 10 kΩ to 100 kΩ | — | Weak enough for a driver to override, strong enough to hold a level. Resistance spread is a Monte Carlo candidate. | no |
<!-- rows:end GE -->

## 4. Cell set and geometry

<!-- rows:begin CELL -->
| id | parameter | target | fallback | stretch | rationale | pdk_independent |
|---|---|---|---|---|---|---|
| CELL.1 | Cell set | GPIO, VDDIO pad, VDD pad, VSS pad, corner, filler set | GPIO + one supply pair (VDDIO + VSS) + corner | Analog pass-through pad | From the README draft; the fallback is the close-first set in CLAUDE.md. | yes |
| CELL.2 | Pad pitch | 80 µm for every pad cell (uniform width) | 100 µm | 60 µm | A uniform pitch makes ring assembly a placement problem. Foundry GPIO is 80 µm and its power pads 75 µm; cited for comparison in decision 0001, not copied. | no |
| CELL.3 | Cell depth (die edge to core side) | <= 200 µm | <= 250 µm | <= 150 µm | Foundry depth is 197.965 µm (comparison only). Depth is driven by the driver, level shifter and clamp area. | no |
| CELL.4 | Bond-pad opening | Square opening >= 55 µm x 55 µm | Larger opening as the shuttle requires | — | OPEN: the final value comes from the chosen shuttle's pad rule; no shuttle is selected yet. Foundry bare pad outline is 65.4 x 75.4 µm (comparison only). | no |
| CELL.5 | Ring rails | VSS on met5, VDDIO on met4, VDD on met3; each >= 10 µm wide; same layer and y-extent in every cell | Single shared rail layer pair | — | Fixed layer and extent per rail is what makes abutment close the ring (CELL.8). Width is sized against the ESD peak current in decision 0004. | no |
| CELL.6 | Filler widths | 1, 5, 10 and 20 µm | 5 and 20 µm | — | Any ring length that is a multiple of 1 µm can be filled. The foundry library offers the same set; the match is recorded in decision 0001. | no |
| CELL.7 | Corner construction | Square corner cell, edge = cell depth; rails turn 90 degrees with 45-degree chamfered corners; guard rings continuous; no pad | Corner cell with mitred rails and no clamp | — | Chamfers respect the 45-degree angle rule in the deck. A corner carries no pad, so it carries no ESD path. | no |
| CELL.8 | Abutment seam | Rails, guard rings and well ties extend to the cell boundary on the same layers and the same y-extent so abutment forms a continuous conductor; no overlap or gap | — | — | The seam is where the tools are weakest (CLAUDE.md); making the rule explicit lets signoff check it. | yes |
| CELL.9 | Grid | Cell edges and pad centres on the 0.005 µm manufacturing grid; pad pitch is an integer number of µm | — | — | The deck checks 0.005 µm ongrid on every drawn layer. | no |
<!-- rows:end CELL -->

## 5. ESD network

<!-- rows:begin ESD -->
| id | parameter | target | fallback | stretch | rationale | pdk_independent |
|---|---|---|---|---|---|---|
| ESD.1 | HBM design target | 2 kV HBM, design target only; not a rating | 1 kV | — | README target. A silicon property: pre-silicon evidence does not establish it. | yes |
| ESD.2 | HBM stress model for simulation | 100 pF through 1.5 kΩ; 2 kV gives about 1.33 A peak (2000 V / 1500 Ω) | 1 kV: about 0.67 A | — | Standard HBM network. The peak figure ignores the device voltage drop, so it is slightly high. | yes |
| ESD.3 | GPIO pad protection | Primary: diode from pad to VDDIO and diode from VSS to pad. Secondary: series resistor into the driver / receiver plus a local clamp at the receiver gate. Supply clamp (ESD.4) closes the loop: pad-positive stress to VSS runs pad, VDDIO diode, VDDIO rail, VDDIO-VSS clamp, VSS (no pad-to-VSS clamp device). | Diode pair + supply clamp, no secondary stage | For a separate input / open-drain pad that accepts 5.5 V (SUP.1 stretch): four P+/n-well diodes in series from pad to VDDIO, and an NMOS drain junction from VSS to pad in place of the diode; no PMOS on the pad; the receiver gate sits behind an NMOS gated by VDDIO. Unsized, and no ESD path simulated (decision 0002, 'Gate G3') | Diode paths are forward conduction, the regime the PDK models cover best, but the diode models are stated valid only for \|V\| 0 to 5.0 V and carry no current validity range (review-2026-10.md G1). The foundry GPIO documents rail-based ESD with a ~150 ohm series resistor at the core access (comparison only). The series resistance and the local clamp are unsized; see decision 0004. | no |
| ESD.4 | VDDIO-VSS supply clamp | RC-triggered large thick-oxide NMOS clamp, trigger time constant about 1 µs | Grounded-gate NMOS clamp | — | The RC clamp turns on in simulation. A grounded-gate clamp relies on snapback, which the models do not represent, so it is fallback and gets less pre-silicon evidence. The ~1 us time constant is an unjustified starting value: the foundry HV clamp documents a 2 us time constant (comparison only). The constant must be justified in simulation against power-up-ramp false triggering and the ESD.2 pulse duration (gate G6); no HBM waveform timing was read from a standard in this review. Clamp device choice (standard nfet_g5v0d10v5, binned from L = 0.5 um, vs esd_nfet_g5v0d10v5, a fixed-geometry model of 11 W-L bins, W 5.4 to 51 um, at L = 0.55, 0.60 and 1.00 um) is open. | no |
| ESD.5 | VDD-VSS core supply clamp | RC-triggered thin-oxide NMOS clamp, trigger time constant about 1 µs | Grounded-gate NMOS clamp | — | As ESD.4. | no |
| ESD.6 | Cross-domain path VDDIO to VDD | No direct clamp; the path runs through VSS via the two supply clamps | Back-to-back diode pair between VDDIO and VDD | — | One fewer element on the discharge path; the cost is a longer path, which the path simulation (ESD.8) covers. | yes |
| ESD.7 | Stress limit during the HBM pulse | Throughout every simulated ESD.2 pulse, each device must stay within its PDK model voltage ranges. For each standard or ESD 5 V MOS, check signed VDS, VGS and VBS against both endpoints of each interval for that model in the [validity table in decision 0004](decisions/0004-esd-network-topology.md#validity-ranges-confirmed-against-the-page). For each junction diode require \|V_d0 - V_d1\| <= 5.0 V in either polarity. Any excursion fails ESD.7 and is reported as 'outside model validity'. | — | — | On 2026-12-22 the operator adopted the PDK model validity ranges as the only limit on a simulated ESD result for the 5 V devices and the junction diodes (gate G1; ruling linked in decision 0004, 'Adopted limit'). The ranges are confirmed against the page itself (2026-12-22; sources in decision 0004 and review-2026-10.md) and are not absolute-maximum ratings: no read source states an absolute maximum or an HBM failure current. The published High Voltage Methodology page states points of failure, not operating voltages, for HV devices: 7.3 V (NMOS) and 8.1 V (PMOS) across the gate oxide and 11.0 V on the source/drain-to-substrate junction, each at 25 C. That page names no model, and its figures are not a limit here: a pass can still exceed one for the drain-to-substrate or gate-to-drain voltage. The earlier '80% of breakdown' target stays withdrawn: the published figure is a point of failure for HV devices, not a breakdown rating for these models. The diode models use bv and ibv to fit reverse breakdown. The fitted bv is 11.7 V for diode_pw2nd_05v5 and 12.69 V for diode_pd2nw_05v5 (L1 in decision 0004). Failure current and the diode current and area validity ranges are unknown and must not be filled with an invented number. | yes |
| ESD.8 | Discharge-path simulation | Every path in the ESD section of io-ring.md simulated with the PDK models for the ESD.2 pulse; turn-on and current split reported | Paths P1, P2, P3, P4, P5, P6 only (pad positive/negative to VSS and VDDIO, VDDIO-VSS, VDD-VSS) | — | What pre-silicon evidence can show. Snapback, second breakdown and failure current are not shown. | yes |
| ESD.9 | Current sharing | Parallel clamp legs share the stress current within +/-25 % in simulation including rail resistance | +/-40 % | — | Uneven sharing is the usual early failure in a wide clamp. Value is a design target. | yes |
| ESD.10 | Wording | No cell, report or document describes any cell as ESD-rated, qualified or compliant; HBM figures are labelled design targets until measured | — | — | CLAUDE.md scope rule. | yes |
<!-- rows:end ESD -->

### 5.1 What pre-silicon evidence can and cannot show

ESD robustness is a silicon property. No cell here is ESD-rated, and none is
called qualified or compliant; the 2 kV figure is a design target until
measured.

Pre-silicon, this repository can show:

- the clamp network turns on in simulation at the stress voltage, using the
  PDK's ngspice models;
- the stress current takes the intended path and splits across parallel legs
  as ESD.9 requires;
- whether each device stays within the ESD.7 voltage intervals throughout the ESD.2 pulse;
- the layout is clean against the rules the deck checks, and the rules it does
  not check are listed as not checked.

It cannot show:

- the failure current or second-breakdown point of any device (the models do
  not reproduce snapback or thermal runaway);
- HBM, CDM or MM pass levels, or latch-up immunity under the JESD78 test;
- behaviour of the real bond-wire, package and board impedance (out of scope);
- that the PDK diode and clamp models are valid at the stress current. The
  device-details page gives a junction diode voltage magnitude up to 5.0 V
  in either polarity. Its 5 V MOS limits are signed VDS, VGS and VBS intervals
  specific to each model (decision 0004, “Validity ranges, confirmed against
  the page”). The reviewed sources give no diode current or area range.
  The models are fitted for normal operation, so the forward-diode paths are the
  best-covered part and any path that relies on avalanche or snapback is the
  least. A result outside those ranges is 'outside model validity', not a pass.

### 5.2 Discharge paths

Pad types are G (GPIO), IO (VDDIO), DD (VDD), SS (VSS). One row per
unordered pair that can carry stress current, with the evidence kind per
path. "Simulated" means an ngspice transient with the PDK models at the ESD.2
pulse; "unverifiable" means pre-silicon evidence cannot establish it.

| Path | Stress (positive node to grounded node) | Route | Simulated evidence | Unverifiable pre-silicon |
|---|---|---|---|---|
| P1 | G pad positive, VSS grounded | pad, pad-to-VDDIO diode (forward), VDDIO rail, VDDIO-VSS clamp (ESD.4), VSS. There is no pad-to-VSS clamp device in the ESD.3 topology | diode forward drop, clamp turn-on, rail IR drop, current split | clamp failure current; diode failure current |
| P2 | G pad negative, VSS positive (pad forced below VSS) | VSS-to-pad diode, forward | forward conduction, drop at ESD.2 current | diode failure current |
| P3 | G pad positive, VDDIO grounded | pad-to-VDDIO diode, forward | forward conduction | diode failure current |
| P4 | VDDIO positive, G pad grounded | VDDIO-VSS clamp (ESD.4) to VSS, then VSS-to-pad diode, forward | clamp turn-on, current split | clamp failure current, snapback |
| P5 | VDDIO positive, VSS grounded | VDDIO-VSS clamp (ESD.4) | RC trigger and turn-on; peak node voltage | clamp failure current |
| P5r | VSS positive, VDDIO grounded | body diode of the ESD.4 clamp NMOS, forward (drain-to-substrate junction) | body-diode forward conduction, if the model includes it | body-diode failure current; model validity at stress current |
| P6 | VDD positive, VSS grounded | VDD-VSS clamp (ESD.5) | RC trigger and turn-on; peak node voltage | clamp failure current |
| P6r | VSS positive, VDD grounded | body diode of the ESD.5 clamp NMOS, forward | as P5r | as P5r |
| P7 | VDDIO positive, VDD grounded | ESD.4 clamp to VSS, then ESD.5 clamp body diode (P6r) to VDD | combined path drop at ESD.2 current | combined path robustness |
| P7r | VDD positive, VDDIO grounded | ESD.5 clamp to VSS, then ESD.4 clamp body diode (P5r) to VDDIO | combined path drop | combined path robustness |
| P8 | G pad positive, VDD grounded | P3 into VDDIO, then P7 to VDD | path drop | same as P4, P6r |
| P9 | G pad A positive, G pad B grounded | pad A to VDDIO diode, rail, pad B diode from VSS via clamp (P1 then P4) | rail IR drop, both diodes | rail current density at the pulse |

Review note (2026-10-22): the earlier table described P1 as "clamp NMOS / diode
string to SS" at the pad, which the ESD.3 topology does not contain; P1 is
now written to match it. The reverse-polarity supply paths (P5r, P6r, P7r)
were absent and run through clamp-NMOS body diodes, a regime the PDK models
may not cover at stress current (gate G1). Whether P1 through the VDDIO diode
and clamp is adequate against a direct pad-to-VSS device is an open topology
question (gate G5), not decided here.

## 6. Latch-up and guard rings

<!-- rows:begin LU -->
| id | parameter | target | fallback | stretch | rationale | pdk_independent |
|---|---|---|---|---|---|---|
| LU.1 | Guard rings, drivers | Closed p+ tap ring tied to VSS around every NMOS driver / clamp, closed n+ tap ring tied to VDDIO around every PMOS driver; each ring a single closed annulus | Ring around the NMOS devices only | Second (double) ring around output drivers | Project design choice, not a transcribed SkyWater rule: SkyWater's published latch-up rule classes describe ESD devices as sitting 'within a double tap guardrings' but publish no construction rule (ring width, contact pitch, clearance to the guarded device). Continuity is checkable (klt ring-check, SIGN.3); construction is checked by no deck (klt-rule-coverage.md). Whether the stretch value's double ring is required for ESD devices is a DRM question (review-2026-10.md, section 10). | yes |
| LU.2 | Tap distance, I/O region | Every point of non-tap diffusion within 6 µm of a qualifying tap in the same well region (substrate, each n-well, p-well inside a deep n-well); a qualifying tap is contacted tap diffusion wired to its well or substrate net. 6 µm is the SkyWater tap-to-diffusion limit wherever the areaid.low waiver (81/14) is absent, which is the whole I/O ring. No internal margin is added. | None. 15 µm is the relaxed limit: it is what the installed Magic tech file checks, and it holds only under areaid.low, which SkyWater restricts to low-risk interior regions and this block does not draw. The earlier 10 µm target and 15 µm fallback are withdrawn. | An internal margin below 6 µm, sized once the DRM text confirms the 6 µm metric | Sources: SkyWater's published layer table (docs/rules/layers/table-c4b-layer-description.csv, areaid.ld 81:14) names a '6um tap to diff rule' that areaid.low switches off. The installed Magic tech file (open_pdks f6eeac7d) implements LU.2 / LU.2.1 / LU.3 by growing a reach region from the tap contact, confines the reach to the well region, requires taps to be contacted (licon.16), and generates LOWTAPDENSITY (81/14) over the chip interior only ('200um for pads + 50um for required high tap density in critical area'), so the pad ring stays un-waived. The foundry's own gpiov2 measures 5.9 µm (review-2026-10.md, section 10). The project screens 6 µm using Euclidean distance to drawn tap diffusion. A human DRM review must confirm the limit, reference geometry and distance metric. The foundry rule ids LU.2 / LU.3 collide with this spec's row ids; they are different things. No klt deck checks it; SIGN.3 gives the procedure. | no |
| LU.4 | Pad-connected diffusion | Every n+ diffusion connected to a pad lies inside a p-type guard ring tied to VSS and within LU.2 of a tap. Mark signal-pad-connected source/drain diffusion and taps with areaid.sf (81/6). Mark an n-well or p-well with areaid.sl (81/7) when its tap connects to the signal pad. Both include paths through a poly resistor. For a direct metal connection to the pad, also place areaid.sr (81/8) on the same diffusion, tap or well as 81/6 or 81/7. A path through a resistor does not receive 81/8. | — | — | The guard ring is a project choice for pad-current injection. The marker placement comes from SkyWater's layer table (W9 in review-2026-10.md, section 10). A pad diffusion in a supply-tied well receives its own diffusion markers. The well's tap connects to the supply, so the well needs no pad marker. The committed ring draws none of the three identifiers. | no |
| LU.5 | Latch-up test | JESD78 class I, +/-100 mA on each I/O at 25 C; a silicon test | — | Class II (125 C) | Design target. Not simulated and not verifiable pre-silicon. | yes |
<!-- rows:end LU -->

LU.2's 6 µm is the SkyWater tap-to-diffusion limit for the un-waived pad-ring
region. The 15 µm that the installed Magic tech file checks is the relaxed
limit: it holds only under the `areaid.low` waiver (81/14), which SkyWater
restricts to low-risk interior regions and this block does not draw. On
2026-12-22 the earlier 10 µm target, the 15 µm fallback and the unsourced
I/O-to-core row LU.3 were withdrawn, and the pad-connected identifiers were
added to LU.4 ([`review-2026-10.md`](review-2026-10.md), section 10). The DRM
text has not been read by a person yet, so 6 µm stays provisional. klt's
sky130 deck has no latch-up distance rule; SIGN.3's `klt tap-distance` and
`klt ring-check` procedure is in [`klt-rule-coverage.md`](klt-rule-coverage.md).

## 7. PVT corners

<!-- rows:begin PVT -->
| id | parameter | target | fallback | stretch | rationale | pdk_independent |
|---|---|---|---|---|---|---|
| PVT.1 | Process corners | tt, ff, ss, sf, fs: the model-library sections of the same names in sky130.lib.spice (MOS skew, resistors and capacitors typical) | tt, ss, ff only | Add the RC-skew sections (ll, hh, hl, lh) and the _mm Monte Carlo sections | Section names confirmed against the installed library; see decision 0003. klt marks ff, ss, sf and fs 'complete: no' because they skew MOS only. | no |
| PVT.2 | Temperature | -40 C, 25 C, 125 C | 25 C and 125 C | — | The README target. | yes |
| PVT.3 | VDDIO supply points | 2.97 V, 3.30 V, 3.63 V | 3.30 V and one extreme | — | 3.3 V ±10%. | no |
| PVT.4 | VDD supply points | 1.62 V, 1.80 V, 1.98 V | 1.80 V and one extreme | — | 1.8 V ±10%. | no |
| PVT.5 | Corner set | 75 named corners: 5 process x 3 temperature x 5 supply codes (nn, hh, ll, hl, lh; first letter VDDIO, second VDD). Names are listed in io-ring.json under 'corners'. | 27 corners: tt, ss, ff x 3 temperatures x {nn, hh, ll} | — | Cross-supply codes (hl, lh) are the level-shifter stress points. A named, fixed set makes recorded results comparable. | yes |
<!-- rows:end PVT -->

Corner names are `<process>_<temperature>_<supply>`:

- process: `tt ff ss sf fs`;
- temperature: `m40C` (-40 C), `25C`, `125C`;
- supply: `nn` (VDDIO 3.30 V, VDD 1.80 V), `hh` (3.63 V, 1.98 V),
  `ll` (2.97 V, 1.62 V), `hl` (3.63 V, 1.62 V), `lh` (2.97 V, 1.98 V).

The full list of 75 is in `io-ring.json` under `corners`. Example:
`ss_125C_ll` is slow-slow, 125 C, both supplies at -10 %.

## 8. Signoff

<!-- rows:begin SIGN -->
| id | parameter | target | fallback | stretch | rationale | pdk_independent |
|---|---|---|---|---|---|---|
| SIGN.1 | DRC | Zero violations from the pinned sky130 deck (klt drc). Rule classes the deck does not check are reported 'not checked', never 'clean'. | Same | Foundry I/O rules added once klt covers them | Clean means clean against what the deck checks. See klt-rule-coverage.md. | yes |
| SIGN.2 | LVS | Zero mismatches (klt extract + klt lvs) against the schematic netlist for every device klt can extract. Devices outside the deck's classes (protection diodes) are listed as 'not extracted'. | Same | — | Updated 2026-10-22: the current klt sky130 extraction deck recognises eight junction-diode classes (diode_pw2nd_05v5/_lvt/_nvt/_11v0, diode_pd2nw_05v5/_lvt/_hvt/_11v0), closing the earlier gap. Whether the drawn protection diodes extract and match must still be shown on a drawn layout; ESD-flagged devices (areaid.ed) are excluded from diode recognition by design. | yes |
| SIGN.3 | Latch-up / guard ring | Meet the LU.2 limit in each well region using contacted taps on the intended rail (VSS for the substrate, VDD or VDDIO as assigned for each n-well). Check that each guard ring closes on the intersection of tap diffusion and its implant and that a tap-only cut breaks that ring. Report tap eligibility as unchecked until missing-contact and wrong-rail controls are detected. | Ring check only | — | klt tap-distance screens the drawn tap geometry at 6 µm. Contact-to-rail qualification per well is still missing. klt ring-check verifies geometric closure for each polarity on a derived layer. See the procedures and scratch controls in klt-rule-coverage.md. Magic drc(full) checks its separate 15 µm reach rule. | yes |
| SIGN.4 | Ring ERC | Each rail net is one connected component through every cell abutment; every well has at least one tie; no floating well | Rail continuity only | — | Updated 2026-10-22: klt documents a rail-continuity and well-tie recipe with the existing klt erc nets/ties spec (cut rail, shorted rails and missing tie are distinct findings). Not yet exercised on a drawn ring; it cannot see everything (see klayout-tools docs/cli/erc.md blind spots). | yes |
| SIGN.5 | ESD rule check | Foundry ESD layout rules checked by a named procedure | Documented manual review | — | The sky130 deck carries no ESD rules; until klt does, this row reads 'not checked'. | yes |
| SIGN.6 | Evidence record | Every signoff result records the PDK build, the klt version and the deck content hash; results are append-only | — | — | So a result can be reproduced against the same deck. | yes |
<!-- rows:end SIGN -->

## 9. Open questions, answered

**Which I/O-specific rules does klt's sky130 deck check today?** Almost none;
see [`klt-rule-coverage.md`](klt-rule-coverage.md). Three tool gaps were filed
at `2AMLogic/klayout-tools`: #3802, #3803, #3804. All three are now closed
(PRs #3848, #3863, #3846): marker-layer rules are disclosed as unmodeled,
junction diodes extract, and a rail-continuity recipe exists. Latch-up and ESD
rules are still not checked by any klt deck; that remaining gap is tracked as
[klayout-tools #10385](https://github.com/2AMLogic/klayout-tools/issues/10385)
(filed 2026-12-22 after a duplicate check, with #3802 kept closed as disclosure
only), so SIGN.1 and SIGN.5 keep reading those classes "not checked"
([`review-2026-10.md`](review-2026-10.md), section 11). Outside the decks,
SIGN.3 uses `klt tap-distance` to screen distances to drawn taps and
`klt ring-check` to check tap-ring closure. The contact and intended rail of
each tap used in the distance measurement remain unchecked. Magic supplies a
separate 15 µm cross-check.

**Can ngspice with the PDK's models represent clamp behaviour well enough to
size the ESD network?** Partly. Turn-on and forward-conduction paths, yes;
snapback, second breakdown and failure currents, no. Section 5.1 states what
is claimed; decision 0004 chooses the topology so the sizing rests on the
parts the models cover.

**What does the port need from this repo as structured data?** `io-ring.json`
(rows with `pdk_independent`, `statistical`, and the corner list). The
PDK-independent rows are the ones to carry over; the others are re-derived.
