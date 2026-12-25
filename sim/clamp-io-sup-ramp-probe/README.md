# clamp-io-sup-ramp-probe

Gate G6 **closing single-corner probe** of the VDDIO clamp `sky130_ioring_clamp_io` (ESD.4, VDDIO-VSS): a rise-time sweep at the SUP.1 voltages **2.97, 3.30 and 3.63 V**, read against the supply rise limit the operator adopted on 2AMLogic/sky130-io-ring#301 (2026-12-23, option a). The limit is R1 of [decision 0004](../../spec/decisions/0004-esd-network-topology.md): the ring powers up with no clamp conduction for a linear rise at 0.2 V/us or less, where "no clamp conduction" is read with the follow-up probe's criteria (peak GATE below 0.5 V and peak `Id(XMCL)` below 1 mA: round probe values). `tt`, 27 C, one ngspice process, the netlist in `design/netlists/` included unchanged. The record is `kind: probe`: it is **not** item-5 evidence, covers no other corner, says nothing about ESD rating (ESD.10), and changes no netlist, trigger constant or row.

```sh
bash sim/clamp-io-sup-ramp-probe/run.sh /tmp/x      # about 12 min on a shared host; default OUTDIR sim/clamp-io-sup-ramp-probe/record
diff -r sim/clamp-io-sup-ramp-probe/record /tmp/x    # should differ only in tool versions
```

`run.sh` refuses to overwrite an existing output directory. The 114 ramp transients run one after another in a single ngspice process (the sky130 library is loaded once); there is no corner or Monte Carlo set here (`spec/review-2026-10.md` section 7 item 3 holds those).

## What is simulated

- **Rise-time sweep at each SUP.1 voltage.** VP from 0 to 2.97, 3.30 or 3.63 V with a linear rise, then 50 us held: the earlier probes' 1, 2 and 3 us; 0.25 us steps from 3.25 us to 9.75 us; 10, 12, 15, 20 and 50 us; and three points on the adopted limit L = V / 0.2 V/us, which is 14.85 us at 2.97 V, 16.5 us at 3.30 V and 18.15 us at 3.63 V: L - 0.25 us (steeper than the limit), L and L + 0.5 us. 38 rise times per voltage. The ramp circuit, the hold and the tran-step scheme are those of the two earlier probes (`emit_ramp_case` in `sim/lib/clamp_common.sh`), so rows compare with theirs. Reported per rise time: peak GATE voltage, peak clamp NMOS current `Id(XMCL)` (the total, `mult` included), peak supply current, the signed supply current at the end of the run, and `state`, which is `off` when peak GATE is below 0.5 V and peak `Id(XMCL)` below 1 mA.
- **ESD.7 comparison**: for every rise time, the peak |VDS| and |VGS| of each clamp transistor (`esd7_*` rows) against VDS <= 11.0 V and VGS <= 5.5 V (`nfet/pfet_g5v0d10v5`). The peaks are unsigned and VBS is not checked.

## Results (tt, 27 C)

`Id(XMCL)` is the peak clamp NMOS drain current; `Isup` the peak supply current; `Ileak(end)` the signed supply current 50 us after the ramp ended (positive: supply delivers). Slope is the final voltage over the rise time.

| Final voltage | Rise | Slope | peak GATE | peak Id(XMCL) | peak Isup | Ileak(end) | State |
|---|---|---|---|---|---|---|---|
| 2.97 V | 1 us | 2.970 V/us | 2.972 V | 583 mA | 583 mA | +34.5 uA (artifact) | on |
| 2.97 V | 3 us | 0.990 V/us | 1.480 V | 122 mA | 122 mA | 3.1 nA | on |
| 2.97 V | 3.75 us | 0.792 V/us | 0.870 V | 4.56 mA | 4.56 mA | 3.46 nA | on |
| 2.97 V | 4 us | 0.743 V/us | 0.651 V | 120 uA | 125 uA | 3.41 nA | on |
| 2.97 V | 4.25 us | 0.699 V/us | 0.520 V | 11.3 uA | 15.6 uA | 3.62 nA | on |
| 2.97 V | **4.5 us** | 0.660 V/us | 0.440 V | 2.72 uA | 15.0 uA | 3.61 nA | **off** |
| 2.97 V | 5 us | 0.594 V/us | 0.369 V | 749 nA | 13.9 uA | 3.59 nA | off |
| 2.97 V | 6 us | 0.495 V/us | 0.323 V | 313 nA | 11.7 uA | 3.58 nA | off |
| 2.97 V | 10 us | 0.297 V/us | 0.277 V | 126 nA | 4.57 uA | 3.53 nA | off |
| 2.97 V | 14.6 us | 0.2034 V/us | 0.253 V | 75.6 nA | 5.55 uA | 3.54 nA | off |
| 2.97 V | **14.85 us (limit)** | 0.200 V/us | 0.252 V | 74.7 nA | 4.29 uA | 3.46 nA | off |
| 2.97 V | 15.35 us | 0.194 V/us | 0.250 V | 72.0 nA | 5.07 uA | 3.52 nA | off |
| 2.97 V | 50 us | 0.059 V/us | 0.205 V | 28.3 nA | 749 nA | 3.52 nA | off |
| 3.30 V | 1 us | 3.300 V/us | 3.300 V | 690 mA | 690 mA | +39.2 uA (artifact) | on |
| 3.30 V | 3 us | 1.100 V/us | 1.591 V | 153 mA | 153 mA | 2.36 nA | on |
| 3.30 V | 4.25 us | 0.776 V/us | 0.788 V | 1.31 mA | 1.31 mA | 3.76 nA | on |
| 3.30 V | 4.5 us | 0.733 V/us | 0.622 V | 70.8 uA | 75.3 uA | 3.75 nA | on |
| 3.30 V | 4.75 us | 0.695 V/us | 0.516 V | 10.6 uA | 15.9 uA | 3.96 nA | on |
| 3.30 V | **5 us** | 0.660 V/us | 0.448 V | 3.15 uA | 14.4 uA | 3.77 nA | **off** |
| 3.30 V | 5.5 us | 0.600 V/us | 0.378 V | 886 nA | 13.3 uA | 3.70 nA | off |
| 3.30 V | 6 us | 0.550 V/us | 0.348 V | 504 nA | 12.7 uA | 3.66 nA | off |
| 3.30 V | 10 us | 0.330 V/us | 0.285 V | 147 nA | 5.42 uA | 3.94 nA | off |
| 3.30 V | 16.25 us | 0.2031 V/us | 0.252 V | 74.8 nA | 3.61 uA | 3.89 nA | off |
| 3.30 V | **16.5 us (limit)** | 0.200 V/us | 0.252 V | 74.4 nA | 5.39 uA | 3.86 nA | off |
| 3.30 V | 17 us | 0.194 V/us | 0.250 V | 71.9 nA | 5.19 uA | 3.94 nA | off |
| 3.30 V | 50 us | 0.066 V/us | 0.207 V | 29.9 nA | 892 nA | 3.91 nA | off |
| 3.63 V | 1 us | 3.630 V/us | 3.630 V | 798 mA | 798 mA | -44.0 uA (artifact) | on |
| 3.63 V | 3 us | 1.210 V/us | 1.741 V | 196 mA | 196 mA | 1.48 nA | on |
| 3.63 V | 4.75 us | 0.764 V/us | 0.733 V | 511 uA | 515 uA | 4.42 nA | on |
| 3.63 V | 5 us | 0.726 V/us | 0.602 V | 49.6 uA | 53.7 uA | 3.89 nA | on |
| 3.63 V | 5.25 us | 0.691 V/us | 0.513 V | 10.2 uA | 19.1 uA | 4.46 nA | on |
| 3.63 V | **5.5 us** | 0.660 V/us | 0.453 V | 3.46 uA | 16.9 uA | 3.88 nA | **off** |
| 3.63 V | 6 us | 0.605 V/us | 0.375 V | 831 nA | 13.2 uA | 4.53 nA | off |
| 3.63 V | 10 us | 0.363 V/us | 0.293 V | 174 nA | 8.48 uA | 4.38 nA | off |
| 3.63 V | 17.9 us | 0.2028 V/us | 0.253 V | 75.6 nA | 5.33 uA | 4.23 nA | off |
| 3.63 V | **18.15 us (limit)** | 0.200 V/us | 0.251 V | 72.5 nA | 4.11 uA | 4.30 nA | off |
| 3.63 V | 18.65 us | 0.195 V/us | 0.250 V | 71.0 nA | 4.60 uA | 4.33 nA | off |
| 3.63 V | 50 us | 0.073 V/us | 0.210 V | 31.5 nA | 978 nA | 4.30 nA | off |

The full sweep, 38 rows per voltage, is in the [probe log](record/logs/probe.log) and `record/record.json`. The 1 us end-of-hold currents are the default-tolerance timestep artifact the follow-up probe identified (`sim/clamp-trigger-probe/`, finding 2); no 1 us row is read for leakage here.

The transition brackets (thresholds: peak GATE 0.5 V, peak GATE 1.0 V, peak `Id(XMCL)` 1 mA, as in the two earlier probes):

| Final voltage | Criterion | Off bracket (last above / first below) |
|---|---|---|
| 2.97 V | peak GATE < 1.0 V | (3.5 us, 3.75 us]: 1.247 V / 0.870 V |
| 2.97 V | peak Id(XMCL) < 1 mA | (3.75 us, 4 us]: 4.56 mA / 120 uA |
| 2.97 V | **combined (all three)** | **(4.25 us, 4.5 us]**: 0.520 V / 0.440 V, determined by GATE 0.5 V |
| 3.30 V | peak GATE < 1.0 V | (4 us, 4.25 us]: 1.058 V / 0.788 V |
| 3.30 V | peak Id(XMCL) < 1 mA | (4.25 us, 4.5 us]: 1.31 mA / 70.8 uA |
| 3.30 V | **combined (all three)** | **(4.75 us, 5 us]**: 0.516 V / 0.448 V, determined by GATE 0.5 V |
| 3.63 V | peak GATE < 1.0 V | (4.25 us, 4.5 us]: 1.248 V / 0.934 V |
| 3.63 V | peak Id(XMCL) < 1 mA | (4.5 us, 4.75 us]: 9.86 mA / 511 uA |
| 3.63 V | **combined (all three)** | **(5.25 us, 5.5 us]**: 0.513 V / 0.453 V, determined by GATE 0.5 V |

Once the clamp is off it stays off: at every voltage no rise time longer than the first off row reads on, through 50 us.

Read against the adopted limit:

| Final voltage | Limit point L = V / 0.2 V/us | Last on row | First off row | Limit rise over last on rise | Ratio of the off slope to 0.2 V/us |
|---|---|---|---|---|---|
| 2.97 V | 14.85 us, off | 4.25 us (0.699 V/us) | 4.5 us (0.660 V/us) | 3.49 | 3.30 |
| 3.30 V | 16.5 us, off | 4.75 us (0.695 V/us) | 5 us (0.660 V/us) | 3.47 | 3.30 |
| 3.63 V | 18.15 us, off | 5.25 us (0.691 V/us) | 5.5 us (0.660 V/us) | 3.46 | 3.30 |
| 5.0 V (follow-up probe, for comparison) | not a SUP.1 voltage | 7.25 us (0.690 V/us) | 7.5 us (0.667 V/us) | not applicable | 3.33 |

## Findings (a probe result for the reviewers; nothing is changed)

1. **The io clamp meets the adopted rise limit at every SUP.1 voltage, at tt, 27 C.** It is off at 0.200 V/us (14.85, 16.5 and 18.15 us) and at every longer recorded rise time to 50 us, with peak GATE 0.252, 0.252 and 0.251 V and peak `Id(XMCL)` 74.7, 74.4 and 72.5 nA at the limit points. The steeper neighbours L - 0.25 us (0.2031 and 0.2028 V/us at 3.30 and 3.63 V, 0.2034 V/us at 2.97 V) are off too.
2. **The false trigger is set by the slope, not by the final voltage, across 2.97 to 5.0 V.** The first off row is at 0.660 V/us at 2.97, 3.30 and 3.63 V and at 0.667 V/us at 5.0 V; the last on row is at 0.699, 0.695, 0.691 and 0.690 V/us. In rise time the bracket grows with the voltage, (4.25, 4.5] to (7.25, 7.5] us. That is what R1's first reason expected from a trigger node lagging the ramp by about the constant times the slope; it is now a record at four voltages, tt, 27 C, not an expectation. The off slope is 3.3 times the limit at every voltage.
3. **ESD.7: every io transistor of every ramp stays within 11.0 V / 5.5 V** (worst VDS 3.65 V and worst VGS 3.64 V, at 3.63 V); all 798 device rows read `within_esd7_model_range`. Unlike the unpowered pulse, no ramp leaves the model validity range.

These are for the spec review on 2AMLogic/sky130-io-ring#24 and #301 (gate G6); the trigger constant, the clamp sizing and the spec rows are not changed by this probe.

## What this does not show

Not a corner or temperature result; not a ramp to any voltage other than 2.97, 3.30 and 3.63 V (the follow-up probe holds 5.0 V; a 5.5 V rail is proposed by no row); not another rise shape (every ramp is linear from 0); not the pulse, the other rail's state, or recovery. The supply is ideal (no package or rail impedance), so the currents in the on region are upper-bound-style model numbers, not predictions. The thresholds are probe values, and the GATE-0.5 V bracket edges sit 13 to 20 mV above the threshold on the on side (0.520, 0.516 and 0.513 V) and 47 to 60 mV below it on the off side (0.440, 0.448 and 0.453 V), so a reviewer re-reading "off" with another threshold moves the bracket by one or two 0.25 us steps; the limit points are 18 to 72 nA and 0.25 V away from the thresholds and do not move. Not snapback, failure current or second breakdown; not the ESD.8 discharge paths; not an ESD rating.
