# clamp-core-sup-ramp-probe

Gate G6 **closing single-corner probe** of the core clamp `sky130_ioring_clamp_core` (ESD.5, VDD-VSS): a rise-time sweep at the SUP.2 voltages **1.62, 1.80 and 1.98 V**, read against the supply rise limit the operator adopted on 2AMLogic/sky130-io-ring#301 (2026-12-23, option a). The limit is R1 of [decision 0004](../../spec/decisions/0004-esd-network-topology.md): the ring powers up with no clamp conduction for a linear rise at 0.2 V/us or less, where "no clamp conduction" is read with the follow-up probe's criteria (peak GATE below 0.5 V and peak `Id(XMCL)` below 1 mA: round probe values). `tt`, 27 C, one ngspice process, the netlist in `design/netlists/` included unchanged. The record is `kind: probe`: it is **not** item-5 evidence, covers no other corner, says nothing about ESD rating (ESD.10), and changes no netlist, trigger constant or row.

```sh
bash sim/clamp-core-sup-ramp-probe/run.sh /tmp/x    # about 12 min on a shared host; default OUTDIR sim/clamp-core-sup-ramp-probe/record
diff -r sim/clamp-core-sup-ramp-probe/record /tmp/x  # should differ only in tool versions
```

`run.sh` refuses to overwrite an existing output directory. The 111 ramp transients run one after another in a single ngspice process (the sky130 library is loaded once); there is no corner or Monte Carlo set here (`spec/review-2026-10.md` section 7 item 3 holds those).

## What is simulated

- **Rise-time sweep at each SUP.2 voltage.** VP from 0 to 1.62, 1.80 or 1.98 V with a linear rise, then 50 us held: the earlier probes' 1, 2 and 3 us; 0.25 us steps from 3.25 us to 9.75 us; 10, 12, 15, 20 and 50 us; and three points on the adopted limit L = V / 0.2 V/us, which is 8.1 us at 1.62 V, 9 us at 1.80 V and 9.9 us at 1.98 V: L - 0.25 us (steeper than the limit), L and L + 0.5 us. 38 rise times at 1.62 V and at 1.98 V and 35 at 1.80 V, where the limit points fall on the common list. The ramp circuit, the hold and the tran-step scheme are those of the two earlier probes (`emit_ramp_case` in `sim/lib/clamp_common.sh`), so the 1.80 V rows compare with the follow-up probe's record directly. Reported per rise time: peak GATE voltage, peak clamp NMOS current `Id(XMCL)` (the total, `mult` included), peak supply current, the signed supply current at the end of the run, and `state`, which is `off` when peak GATE is below 0.5 V and peak `Id(XMCL)` below 1 mA.
- **ESD.7 comparison**: for every rise time, the peak |VDS| and |VGS| of each clamp transistor (`esd7_*` rows) against the 1.95 V range of `nfet/pfet_01v8` ([decision 0003](../../spec/decisions/0003-pvt-corner-set.md#core-vdd-high-point-against-the-18-v-model-range-pvt4-pvt5)). The peaks are unsigned and VBS is not checked, so a `within_esd7_model_range` label on a core row is not an ESD.7 pass.

## Results (tt, 27 C)

`Id(XMCL)` is the peak clamp NMOS drain current; `Isup` the peak supply current; `Ileak(end)` the signed supply current 50 us after the ramp ended (positive: supply delivers). Slope is the final voltage over the rise time.

| Final voltage | Rise | Slope | peak GATE | peak Id(XMCL) | peak Isup | Ileak(end) | State |
|---|---|---|---|---|---|---|---|
| 1.62 V | 1 us | 1.620 V/us | 1.620 V | 1.72 A | 1.72 A | -22.5 uA (artifact) | on |
| 1.62 V | 3 us | 0.540 V/us | 1.010 V | 383 mA | 383 mA | +9.52 nA | on |
| 1.62 V | 5 us | 0.324 V/us | 0.687 V | 12.9 mA | 12.9 mA | +11.5 nA | on |
| 1.62 V | 5.25 us | 0.309 V/us | 0.506 V | 286 uA | 288 uA | +10.3 nA | on |
| 1.62 V | **5.5 us** | 0.295 V/us | 0.398 V | 22.1 uA | 24.4 uA | +11.2 nA | **off** |
| 1.62 V | 5.75 us | 0.282 V/us | 0.331 V | 4.28 uA | 11.1 uA | +10.7 nA | off |
| 1.62 V | 6 us | 0.270 V/us | 0.290 V | 1.56 uA | 6.18 uA | +10.7 nA | off |
| 1.62 V | 7 us | 0.231 V/us | 0.226 V | 309 nA | 8.28 uA | +10.7 nA | off |
| 1.62 V | 7.85 us | 0.2064 V/us | 0.207 V | 181 nA | 6.30 uA | +10.7 nA | off |
| 1.62 V | **8.1 us (limit)** | 0.200 V/us | 0.203 V | 164 nA | 6.24 uA | +10.7 nA | off |
| 1.62 V | 8.6 us | 0.188 V/us | 0.197 V | 139 nA | 5.82 uA | +10.8 nA | off |
| 1.62 V | 10 us | 0.162 V/us | 0.186 V | 101 nA | 3.84 uA | +10.8 nA | off |
| 1.62 V | 50 us | 0.032 V/us | 0.137 V | 22.6 nA | 379 nA | +10.8 nA | off |
| 1.80 V | 1 us | 1.800 V/us | 1.800 V | 2.11 A | 2.12 A | -26.0 uA (artifact) | on |
| 1.80 V | 3 us | 0.600 V/us | 1.088 V | 540 mA | 540 mA | +12.3 nA | on |
| 1.80 V | 5.5 us | 0.327 V/us | 0.730 V | 26.7 mA | 26.7 mA | +16.4 nA | on |
| 1.80 V | 5.75 us | 0.313 V/us | 0.556 V | 927 uA | 928 uA | +16.0 nA | on |
| 1.80 V | **6 us** | 0.300 V/us | 0.437 V | 56.6 uA | 58.9 uA | +14.1 nA | **off** |
| 1.80 V | 6.25 us | 0.288 V/us | 0.359 V | 8.65 uA | 15.2 uA | +15.4 nA | off |
| 1.80 V | 7 us | 0.257 V/us | 0.258 V | 711 nA | 9.46 uA | +14.7 nA | off |
| 1.80 V | **9 us (limit)** | 0.200 V/us | 0.203 V | 164 nA | 6.33 uA | +14.7 nA | off |
| 1.80 V | 10 us | 0.180 V/us | 0.193 V | 125 nA | 3.65 uA | +14.8 nA | off |
| 1.80 V | 50 us | 0.036 V/us | 0.139 V | 24.2 nA | 432 nA | +14.9 nA | off |
| 1.98 V | 1 us | 1.980 V/us | 1.980 V | 2.50 A | 2.51 A | +30.5 uA (artifact) | on |
| 1.98 V | 3 us | 0.660 V/us | 1.130 V | 625 mA | 625 mA | +16.0 nA | on |
| 1.98 V | 6 us | 0.330 V/us | 0.772 V | 49.6 mA | 49.6 mA | +21.9 nA | on |
| 1.98 V | 6.25 us | 0.317 V/us | 0.601 V | 2.42 mA | 2.42 mA | +19.3 nA | on |
| 1.98 V | **6.5 us** | 0.305 V/us | 0.476 V | 144 uA | 146 uA | +21.6 nA | **off** |
| 1.98 V | 7 us | 0.283 V/us | 0.332 V | 4.47 uA | 14.2 uA | +21.3 nA | off |
| 1.98 V | 9.65 us | 0.2052 V/us | 0.206 V | 181 nA | 5.97 uA | +20.5 nA | off |
| 1.98 V | **9.9 us (limit)** | 0.200 V/us | 0.203 V | 165 nA | 6.35 uA | +20.7 nA | off |
| 1.98 V | 10.4 us | 0.1904 V/us | 0.198 V | 144 nA | 4.40 uA | +20.7 nA | off |
| 1.98 V | 20 us | 0.099 V/us | 0.165 V | 54.2 nA | 2.01 uA | +20.6 nA | off |
| 1.98 V | 50 us | 0.040 V/us | 0.141 V | 25.8 nA | 487 nA | +20.6 nA | off |

The full sweep is in the [probe log](record/logs/probe.log) and `record/record.json`. The 1 us end-of-hold currents are the default-tolerance timestep artifact the follow-up probe identified (`sim/clamp-trigger-probe/`, finding 2); no 1 us row is read for leakage here.

The transition brackets (thresholds: peak GATE 0.5 V, peak GATE 1.0 V, peak `Id(XMCL)` 1 mA, as in the two earlier probes):

| Final voltage | Criterion | Off bracket (last above / first below) |
|---|---|---|
| 1.62 V | peak GATE < 1.0 V | (3 us, 3.25 us]: 1.010 V / 0.991 V |
| 1.62 V | peak Id(XMCL) < 1 mA | (5 us, 5.25 us]: 12.9 mA / 286 uA |
| 1.62 V | **combined (all three)** | **(5.25 us, 5.5 us]**: 0.506 V / 0.398 V, determined by GATE 0.5 V |
| 1.80 V | peak GATE < 1.0 V | (3.25 us, 3.5 us]: 1.036 V / 0.999 V |
| 1.80 V | peak Id(XMCL) < 1 mA | (5.5 us, 5.75 us]: 26.7 mA / 927 uA |
| 1.80 V | **combined (all three)** | **(5.75 us, 6 us]**: 0.556 V / 0.437 V, determined by GATE 0.5 V |
| 1.98 V | peak GATE < 1.0 V | (3.75 us, 4 us]: 1.002 V / 0.995 V |
| 1.98 V | peak Id(XMCL) < 1 mA | (6.25 us, 6.5 us]: 2.42 mA / 144 uA |
| 1.98 V | **combined (all three)** | **(6.25 us, 6.5 us]**: 0.601 V / 0.476 V, determined by GATE 0.5 V |

The 1.80 V bracket is the follow-up probe's: (5.75, 6] us, there 0.556 V / 0.432 V and 909 uA / 49.6 uA at its ends. Here the same two rows read 0.556 V / 0.437 V and 927 uA / 56.6 uA. Once the clamp is off it stays off: at every voltage no rise time longer than the first off row reads on, through 50 us.

Read against the adopted limit:

| Final voltage | Limit point L = V / 0.2 V/us | Last on row | First off row | Limit rise over last on rise | Ratio of the off slope to 0.2 V/us |
|---|---|---|---|---|---|
| 1.62 V | 8.1 us, off | 5.25 us (0.309 V/us) | 5.5 us (0.295 V/us) | 1.54 | 1.47 |
| 1.80 V | 9 us, off | 5.75 us (0.313 V/us) | 6 us (0.300 V/us) | 1.57 | 1.50 |
| 1.98 V | 9.9 us, off | 6.25 us (0.317 V/us) | 6.5 us (0.305 V/us) | 1.58 | 1.52 |

Model range of the core devices (1.95 V in VDS and VGS, decision 0003):

| Final voltage | Worst VDS | Worst VGS | Device rows outside the range |
|---|---|---|---|
| 1.62 V | 1.63 V | 1.62 V | 0 of 266 |
| 1.80 V | 1.81 V | 1.80 V | 0 of 245 |
| 1.98 V | 1.99 V | 1.98 V | 266 of 266: every row |

At 1.98 V every row reads `outside_model_validity` in every state, on and off, because a device biased across the rail sits at the rail voltage and the rail is 30 mV above the range. That is the high core supply decision 0003 records for PVT.4 and PVT.5, not a property of the ramp: the off rows at 1.98 V differ from those at 1.80 V by the rail voltage alone.

## Findings (a probe result for the reviewers; nothing is changed)

1. **The core clamp is off at the adopted limit point at every SUP.2 voltage, at tt, 27 C**: at 0.200 V/us (8.1, 9 and 9.9 us) and at every longer recorded rise time to 50 us, with peak GATE 0.203 V and peak `Id(XMCL)` 164 to 165 nA at the three limit points. The steeper neighbours L - 0.25 us (0.2064, 0.2052 V/us) are off too.
2. **Of the three voltages, 1.62 V and 1.80 V are a model-backed pass and 1.98 V is not.** At 1.62 V and 1.80 V every device row is within the 1.95 V range in every ramp. At 1.98 V the reading is the same but every device row is above the range, so by decision 0003 ("a pass claim at 1.98 V requires a passing result and bias evidence for every 1.8 V device") the 1.98 V rows are an extrapolation result and support no pass.
3. **The false trigger is set by the slope, with a weak dependence on the final voltage.** The first off row is at 0.295 V/us (1.62 V), 0.300 V/us (1.80 V) and 0.305 V/us (1.98 V); the last on row at 0.309, 0.313 and 0.317 V/us. The off slope is 1.5 times the limit at every voltage, against 3.3 for the io clamp (`sim/clamp-io-sup-ramp-probe/`): the core clamp is the closer of the two to the limit.
4. **The 1.80 V rows reproduce the follow-up probe's bracket**, (5.75, 6] us, at the same thresholds.

These are for the spec review on 2AMLogic/sky130-io-ring#24 and #301 (gate G6); the trigger constant, the clamp sizing and the spec rows are not changed by this probe.

## What this does not show

Not a corner or temperature result; not a ramp to any voltage other than 1.62, 1.80 and 1.98 V; not another rise shape (every ramp is linear from 0); not the pulse, the other rail's state, or recovery. The supply is ideal (no package or rail impedance), so the currents in the on region are upper-bound-style model numbers, not predictions. The thresholds are probe values: the GATE-0.5 V boundary sits 6 mV above the bracket's on edge at 1.62 V (0.506 V) and 56 to 101 mV at 1.80 and 1.98 V, so a reviewer re-reading "off" with another threshold moves the bracket by one or two 0.25 us steps; the limit points are 0.20 V and more than 140 nA away from the thresholds and do not move. The model-range comparison uses unsigned peaks and does not check VBS. Not snapback, failure current or second breakdown; not the ESD.8 discharge paths; not an ESD rating.
