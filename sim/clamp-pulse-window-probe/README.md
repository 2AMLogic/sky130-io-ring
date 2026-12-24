# clamp-pulse-window-probe

Gate G6 **closing single-corner probe** of the two RC supply clamps, `sky130_ioring_clamp_io` (ESD.4, VDDIO-VSS) and `sky130_ioring_clamp_core` (ESD.5, VDD-VSS): the first probe's unpowered ESD.2 HBM pulse (2 kV, 100 pF, 1.5 kohm, `sim/clamp-probe/`) with a **longer window**, run for the io clamp's recovery. The limit is R2-U of [decision 0004](../../spec/decisions/0004-esd-network-topology.md), adopted by the operator on 2AMLogic/sky130-io-ring#301 (2026-12-23, option a): with the rail unpowered, GATE above 0.5 V for at most 10 us in total, scored only if the clamp NMOS's peak drain current is at least half the pulse's peak current. `tt`, 27 C, one ngspice process, the netlists in `design/netlists/` included unchanged. The record is `kind: probe`: it is **not** item-5 evidence, covers no other corner, says nothing about ESD rating (ESD.10), and changes no netlist, trigger constant or row.

```sh
bash sim/clamp-pulse-window-probe/run.sh /tmp/x       # about 20 min on a shared host; default OUTDIR sim/clamp-pulse-window-probe/record
diff -r sim/clamp-pulse-window-probe/record /tmp/x     # should differ only in tool versions
```

`run.sh` refuses to overwrite an existing output directory. The four transients run one after another in a single ngspice process (the sky130 library is loaded once); there is no corner or Monte Carlo set here (`spec/review-2026-10.md` section 7 item 3 holds those).

## What is simulated

The circuit is the first probe's, unchanged: a 100 pF capacitor charged to 2 kV discharges through 1.5 kohm into VP of each clamp, VSS grounded, no supply on either rail, started with `uic`. Two 0/1 indicators per clamp mark GATE above 0.5 V and above 1.0 V (round probe values, not extracted thresholds); each is integrated over the window for the time above. The runs differ only in the window, the maximum timestep and the solver tolerances:

| Run | Window | Maximum timestep | Tolerances | Why |
|---|---|---|---|---|
| `w10u_s0p2n_default` | 10 us | 0.2 ns | default | the first probe's own settings, to compare with its rows |
| `w100u_s2n_default` | 100 us | 2 ns | default | the 100 us window the ruling asks for |
| `w100u_s2n_tight` | 100 us | 2 ns | `reltol=1e-6`, `abstol=1e-15`, `vntol=1e-9` | the same window at the tightened tolerances (decision 0004, gap 13) |
| `w1m_s20n_default` | 1 ms | 20 ns | default | the 1 ms window decision 0004 names as the alternative |

Reported per run and clamp: peak VP, peak clamp NMOS current `Id(XMCL)`, peak pulse current (the voltage across the 1.5 kohm over 1.5 kohm), peak GATE, the time GATE is above 1.0 V and above 0.5 V, the first instant GATE falls below 0.5 V (-1: it does not, within the window), VP at the end of the window, and the GATE, G1, G2, T, T1 and VP voltages at fixed sample times. The ESD.7 rows compare each transistor's peak |VDS| and |VGS| with the model range (io 11.0 V / 5.5 V; core 1.95 V, unsigned, VBS not checked).

## Results (tt, 27 C)

| Clamp | Run | peak VP | peak Id(XMCL) | pulse peak | peak GATE | GATE above 1.0 V | **GATE above 0.5 V** | first below 0.5 V | VP at end |
|---|---|---|---|---|---|---|---|---|---|
| io | 10 us, 0.2 ns, default | 8.593 V | 1.311 A | 1.332 A | 5.190 V | 0.662 us | **10.0 us: the whole window** | not within 10 us | 0.12 mV |
| io | 100 us, 2 ns, default | 8.497 V | 1.314 A | 1.328 A | 5.198 V | 0.661 us | **3.14 us** | 3.139 us | 0.177 V |
| io | 100 us, 2 ns, tight | 8.489 V | 1.312 A | 1.328 A | 5.189 V | 0.658 us | **4.09 us** | 4.086 us | 0.22 mV |
| io | 1 ms, 20 ns, default | 6.755 V | 1.312 A | 1.327 A | 5.192 V | 0.617 us | **0.925 us** | 0.928 us | 3.566 V |
| core | 10 us, 0.2 ns, default | 4.778 V | 1.349 A | 1.333 A | 1.449 V | 0.195 us | **1.398 us** | 1.398 us | 0.095 V |
| core | 100 us, 2 ns, default | 4.637 V | 1.347 A | 1.331 A | 1.449 V | 0.196 us | **1.399 us** | 1.398 us | 0.063 V |
| core | 100 us, 2 ns, tight | 4.626 V | 1.351 A | 1.331 A | 1.449 V | 0.195 us | **1.397 us** | 1.398 us | 0.063 V |
| core | 1 ms, 20 ns, default | 2.200 V | 1.345 A | 1.330 A | 1.448 V | 0.200 us | **1.406 us** | 1.396 us | 0.040 V |

The full figures and the sample rows are in the [probe log](record/logs/probe.log) and `record/record.json`.

**The 10 us run is the first probe's record.** Its rows match `sim/clamp-probe/` to the printed digits: io peak VP 8.59329 V, peak `Id(XMCL)` 1.31144 A, pulse peak 1.33161 A, peak GATE 5.19049 V; core 4.7784 V, 1.34893 A, 1.33268 A, 1.44864 V. The time above 1.0 V reads 0.662 and 0.195 us here against 0.662 and 0.195 us there.

**The conduction precondition is met in every run.** Half the pulse peak is 0.664 to 0.666 A; each clamp NMOS peaks at 1.31 A (io) and 1.34 to 1.35 A (core).

Where the clamps sit after the pulse (sample rows of the io clamp; `VP` is the stressed node):

| Run | t | GATE | G1 | G2 | T | T1 | VP |
|---|---|---|---|---|---|---|---|
| 10 us, 0.2 ns, default | 1 us | 0.835 V | -0.001 V | 0.511 V | 0.850 V | 0.704 V | 0.557 V |
| 10 us, 0.2 ns, default | 2 us | 0.641 V | -0.038 V | 0.221 V | 0.411 V | 0.222 V | 0.033 V |
| 10 us, 0.2 ns, default | 5 us | 0.549 V | -0.068 V | 0.181 V | 0.023 V | 0.012 V | 1.1 mV |
| 10 us, 0.2 ns, default | 9.9 us | 0.514 V | -0.071 V | 0.172 V | 0.4 mV | 0.2 mV | 0.1 mV |
| 100 us, 2 ns, default | 1 us | 0.823 V | -0.00005 V | 0.042 V | 0.894 V | 0.848 V | 0.802 V |
| 100 us, 2 ns, default | 2 us | 0.587 V | -0.004 V | -0.077 V | 0.638 V | 0.514 V | 0.389 V |
| 100 us, 2 ns, default | 5 us | 0.444 V | -0.027 V | -0.156 V | 0.326 V | 0.311 V | 0.296 V |
| 100 us, 2 ns, default | 9.9 us | 0.384 V | -0.035 V | -0.181 V | 0.270 V | 0.267 V | 0.265 V |
| 100 us, 2 ns, default | 99.9 us | 0.271 V | -0.015 V | -0.153 V | 0.177 V | 0.177 V | 0.177 V |
| 100 us, 2 ns, tight | 1 us | 0.839 V | -0.002 V | 0.348 V | 0.849 V | 0.672 V | 0.494 V |
| 100 us, 2 ns, tight | 2 us | 0.611 V | -0.034 V | 0.109 V | 0.425 V | 0.256 V | 0.086 V |
| 100 us, 2 ns, tight | 5 us | 0.481 V | -0.085 V | 0.041 V | 0.047 V | 0.033 V | 0.019 V |
| 100 us, 2 ns, tight | 9.9 us | 0.433 V | -0.095 V | 0.022 V | 0.008 V | 0.007 V | 0.0065 V |
| 100 us, 2 ns, tight | 99.9 us | 0.330 V | -0.087 V | -0.006 V | 0.2 mV | 0.2 mV | 0.2 mV |
| 1 ms, 20 ns, default | 1 us | 0.076 V | 1.444 V | 1.726 V | 1.416 V | 2.251 V | 3.069 V |
| 1 ms, 20 ns, default | 5 us | about 0 V | -0.0002 V | 3.607 V | 3.570 V | 3.589 V | 3.608 V |
| 1 ms, 20 ns, default | 999 us | about 0 V | 0.000001 V | 3.567 V | 3.566 V | 3.566 V | 3.567 V |

The core clamp in the 100 us, 2 ns, default run: GATE 0.597 V at 1 us, 0.440 V at 2 us, 0.335 V at 5 us, 0.277 V at 9.9 us and 0.154 V at 99.9 us; VP 0.591, 0.260, 0.121, 0.095 and 0.063 V at the same samples. The other three core runs read within 2 mV of these at every common sample, and GATE reads 0.069 V at 999 us in the 1 ms run.

## Finding (a probe result for the reviewers; nothing is changed)

1. **The io clamp's recovery time with the rail unpowered is not established: it does not converge with the solver's settings.** The time GATE spends above 0.5 V reads more than 9.9 us at the first probe's 0.2 ns step, 3.14 us at a 2 ns step, 4.09 us at 2 ns with tightened tolerances, and 0.93 us at 20 ns. A quantity that moves by more than a factor of three between a 0.2 ns and a 2 ns maximum timestep, and by 30 % between default and tightened tolerances at the same step, has no reading to score against the 10 us limit. The states after the pulse differ with it: at 9.9 us T reads 0.4 mV, 0.270 V and 0.008 V in the first three runs, and at the end of the window VP reads 0.12 mV, 0.177 V and 0.22 mV. The 1 ms run does not resolve the pulse itself (peak VP 6.755 V against 8.593 V at 0.2 ns) and ends in another state, with VP and T near 3.57 V; its 0.93 us is not a reading of the same event. Nothing in the record says which setting, if any, is right, or which discharge path sets the tail; decision 0004's item 12 (how GATE discharges with no supply) stays open.
2. **What the window did settle for the io clamp:** the longer window is not what was missing. At the first probe's settings GATE is still above 0.5 V at the end of a 10 us window (0.514 V), so that reading, if it were right, would exceed the limit; the 100 us runs put the first fall below 0.5 V at 3.1 to 4.1 us, inside the limit. The record supports neither a pass nor a fail.
3. **The core clamp's reading is stable: GATE above 0.5 V for 1.40 us, then below 0.5 V for the rest of every window, to 1 ms.** 1.398, 1.399, 1.397 and 1.406 us in the four runs, and in each the time above 0.5 V equals the first fall through 0.5 V to within 11 ns, so GATE does not cross back. That is 7.1 times inside the 10 us limit. It is not a model-backed result: all seven core-clamp transistors leave the 1.95 V model range in the pulse, in every run, as in the first probe (decision 0004, item 9).
4. **ESD.7 (unchanged from the first probe):** in the io clamp `XMP1` (VGS 8.49 to 8.59 V), `XMN2` (6.82 to 6.87 V) and `XMP3` (6.84 to 6.86 V) of the trigger chain are outside the 5.5 V range; the clamp NMOS `XMCL` itself stays within 11.0 V / 5.5 V (VDS 8.49 to 8.59 V, VGS 5.19 V). In the core clamp all seven transistors are outside the 1.95 V range.

These are for the spec review on 2AMLogic/sky130-io-ring#24 and #301 (gate G6); the trigger constant, the clamp sizing and the spec rows are not changed by this probe.

## What this does not show

Not a corner or temperature result; not a converged io recovery time (finding 1); not the pulse into a powered rail (`sim/clamp-powered-pulse-probe/` holds that); not the io trigger's pulse behaviour within model validity, nor the core clamp's; not snapback, failure current or second breakdown (the models do not represent them); not the ESD.8 discharge paths; not an ESD rating. The HBM figure is a simulation figure of a model. Nothing recharges the rail after the pulse, so every state after it is the network relaxing without a supply. The thresholds are round probe values; the 0.5 V one is at the `vth0` of the core clamp NMOS (decision 0004, R2), so the core reading is a loose off-condition.
