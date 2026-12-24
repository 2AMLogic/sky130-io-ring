# clamp-pulse-convergence-probe

Gate G6 **convergence single-corner probe** of the VDDIO clamp `sky130_ioring_clamp_io` (ESD.4): the pulse window probe's unpowered ESD.2 HBM pulse (2 kV, 100 pF, 1.5 kohm, `sim/clamp-probe/`) into the io clamp alone, at the **tightened solver tolerances**, at maximum timesteps halved from 2 ns to 0.0625 ns. It is the study item 16 of [decision 0004](../../spec/decisions/0004-esd-network-topology.md) names, after `sim/clamp-pulse-window-probe/` read the io clamp's unpowered recovery (R2-U: with the rail unpowered, GATE above 0.5 V for at most 10 us in total) as more than 9.9 us, 3.14 us, 4.09 us and 0.93 us in four runs that differ in step and tolerances. `tt`, 27 C, one ngspice process per step, the netlist in `design/netlists/` included unchanged. The record is `kind: probe`: it is **not** item-5 evidence, covers no other corner, says nothing about ESD rating (ESD.10), and changes no netlist, trigger constant or row.

```sh
bash sim/clamp-pulse-convergence-probe/run.sh /tmp/x       # about 6 min on a shared host; default OUTDIR sim/clamp-pulse-convergence-probe/record
diff -r sim/clamp-pulse-convergence-probe/record /tmp/x     # should differ only in tool versions
```

`run.sh` refuses to overwrite an existing output directory. The six transients run one after another, each in its own ngspice process, so no solver option or state carries from one step to the next and a step that does not complete leaves the other logs intact; there is no corner or Monte Carlo set here (`spec/review-2026-10.md` section 7 item 3 holds those). A named subset of steps runs on its own (`run.sh /tmp/x 2n`), to time one step before the whole set.

## What is simulated

The circuit is the first probe's, for the io clamp alone: a 100 pF capacitor charged to 2 kV discharges through 1.5 kohm into VP of the clamp, VSS grounded, no supply on the rail, started with `uic`. Two 0/1 indicators mark GATE above 0.5 V and above 1.0 V (round probe values, not extracted thresholds); each is integrated over the window for the time above. The window is 100 us and the tolerances are the pulse window probe's tightened ones (`reltol=1e-6`, `abstol=1e-15`, `vntol=1e-9`, set before the transient) in every run; the runs differ only in the maximum timestep:

| Run | Maximum step | Saved points | Wall time on the shared host |
|---|---|---|---|
| `s2n_tight` | 2 ns | 51 230 | 27 s |
| `s1n_tight` | 1 ns | 101 105 | 22 s |
| `s0p5n_tight` | 0.5 ns | 200 998 | 33 s |
| `s0p25n_tight` | 0.25 ns | 400 910 | 47 s |
| `s0p125n_tight` | 0.125 ns | 800 798 | 84 s |
| `s0p0625n_tight` | 0.0625 ns | 1 600 660 | 129 s |

About 20 s of each run is loading the sky130 library; the host's load average was about 14 on 16 cores.

Reported per run: peak VP, peak clamp NMOS current `Id(XMCL)`, peak pulse current (the voltage across the 1.5 kohm over 1.5 kohm), their ratio and the conduction precondition (met when the clamp NMOS's peak is at least half the pulse peak), peak GATE, the time GATE is above 1.0 V and above 0.5 V, the first instant GATE falls below 0.5 V (-1: it does not, within the window), GATE and VP at the end of the window, the number of saved points and the last time in them, and the GATE, G1, G2, T, T1 and VP voltages at fixed sample times. The ESD.7 rows compare each transistor's peak |VDS| and |VGS| with the io model range (11.0 V / 5.5 V, unsigned, VBS not checked).

**Agreement, fixed before the runs** (it is in the record's note): two consecutive steps agree when their readings of the time above 0.5 V differ by at most 1 % of the finer step's reading, and both show GATE falling below 0.5 V within the window, or both show that it does not. The reading stops moving at the coarsest step from which every finer step agrees with the one before it.

## Results (tt, 27 C)

| Maximum step | **GATE above 0.5 V** | first below 0.5 V | change from the next coarser step | GATE above 1.0 V | peak VP | peak `Id(XMCL)` | pulse peak | precondition | peak GATE | GATE at 100 us |
|---|---|---|---|---|---|---|---|---|---|---|
| 2 ns | **4.08594 us** | 4.08607 us | | 0.6585 us | 8.489 V | 1.3115 A | 1.328 A | met, 98.8 % | 5.189 V | 0.3303 V |
| 1 ns | **4.07609 us** | 4.07595 us | 0.24 %, 9.85 ns | 0.6590 us | 8.508 V | 1.3115 A | 1.328 A | met, 98.7 % | 5.189 V | 0.3297 V |
| 0.5 ns | **4.06646 us** | 4.06669 us | 0.24 %, 9.63 ns | 0.6588 us | 8.511 V | 1.3115 A | 1.329 A | met, 98.7 % | 5.189 V | 0.3291 V |
| 0.25 ns | **4.06050 us** | 4.06048 us | 0.15 %, 5.96 ns | 0.6587 us | 8.511 V | 1.3115 A | 1.331 A | met, 98.5 % | 5.189 V | 0.3287 V |
| 0.125 ns | **4.05646 us** | 4.05647 us | 0.10 %, 4.04 ns | 0.6588 us | 8.510 V | 1.3115 A | 1.332 A | met, 98.4 % | 5.189 V | 0.3285 V |
| 0.0625 ns | **4.05395 us** | 4.05396 us | 0.06 %, 2.51 ns | 0.6587 us | 8.510 V | 1.3115 A | 1.333 A | met, 98.4 % | 5.189 V | 0.3283 V |

Every run reached the end of its window (100 us) and none reports an error. Half the pulse peak is 0.664 to 0.666 A; the clamp NMOS peaks at 1.3115 A in every run. The full figures and the sample rows are in the logs, `record/logs/probe_s2n_tight.log` to `probe_s0p0625n_tight.log`, and in `record/record.json`.

Where the clamp sits after the pulse, in the coarsest and the finest run (`VP` is the stressed node). At every sample the other four runs read between these two, to within 5 µV:

| t | 2 ns: GATE | T | G1 | G2 | VP | 0.0625 ns: GATE | T | G1 | G2 | VP |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 us | 0.839 V | 0.849 V | -0.0016 V | 0.348 V | 0.494 V | 0.839 V | 0.849 V | -0.0015 V | 0.346 V | 0.495 V |
| 2 us | 0.611 V | 0.425 V | -0.034 V | 0.109 V | 0.086 V | 0.611 V | 0.426 V | -0.034 V | 0.107 V | 0.088 V |
| 3 us | 0.536 V | 0.191 V | -0.065 V | 0.066 V | 0.041 V | 0.535 V | 0.193 V | -0.065 V | 0.064 V | 0.043 V |
| 4 us | 0.502 V | 0.090 V | -0.078 V | 0.050 V | 0.026 V | 0.501 V | 0.092 V | -0.078 V | 0.048 V | 0.028 V |
| 5 us | 0.481 V | 0.047 V | -0.085 V | 0.041 V | 0.019 V | 0.480 V | 0.048 V | -0.085 V | 0.038 V | 0.020 V |
| 6 us | 0.467 V | 0.028 V | -0.089 V | 0.035 V | 0.014 V | 0.465 V | 0.029 V | -0.089 V | 0.032 V | 0.015 V |
| 8 us | 0.446 V | 0.013 V | -0.093 V | 0.027 V | 0.009 V | 0.445 V | 0.014 V | -0.094 V | 0.024 V | 0.010 V |
| 9.9 us | 0.433 V | 8.2 mV | -0.095 V | 0.022 V | 6.5 mV | 0.432 V | 8.9 mV | -0.096 V | 0.019 V | 7.1 mV |
| 20 us | 0.397 V | 2.2 mV | -0.098 V | 0.011 V | 2.0 mV | 0.395 V | 2.5 mV | -0.099 V | 0.008 V | 2.3 mV |
| 99.9 us | 0.330 V | 0.2 mV | -0.087 V | -0.006 V | 0.2 mV | 0.328 V | 0.2 mV | -0.087 V | -0.009 V | 0.2 mV |

## Finding (a probe result for the reviewers; nothing is changed)

1. **At the tightened tolerances the io clamp's unpowered recovery reading does not depend on the maximum step beyond 1 %: GATE is above 0.5 V for 4.09 us at 2 ns and 4.05 us at 0.0625 ns.** Every consecutive pair agrees within the 1 % fixed before the runs; the largest change is 0.24 %, between 2 ns and 1 ns. By that rule the reading stops moving at 2 ns. Over the 32-fold refinement the reading moves by 32 ns in all, 0.79 % of itself. It does not become constant: it falls at each halving, by 9.85, 9.63, 5.96, 4.04 and 2.51 ns, and each decrement after the second is 0.62 to 0.68 of the one before. If that went on, the readings beyond 0.0625 ns would move by 4 to 6 ns more (arithmetic on the sequence, not a record). GATE falls through 0.5 V slowly, at 34 mV/us between 3 and 4 us and 21 mV/us between 4 and 5 us, so the 32 ns spread is a difference of under 1 mV in GATE at 4 us (0.5014 to 0.5022 V). In every run the time above 0.5 V equals the first fall through 0.5 V to within 0.23 ns: one downward crossing and no return, to 100 us.
2. **The reading is within the limit, and it is not a model-backed result.** 4.05 us at the finest step is 2.5 times inside the 10 us limit of R2-U, and the conduction precondition is met in every run (1.3115 A, 98.4 to 98.8 % of the pulse peak). But `XMP1` (VGS 8.48 to 8.51 V), `XMN2` (6.82 to 6.86 V) and `XMP3` (6.83 to 6.85 V) of the trigger chain are outside the 5.5 V range in every run, as in the earlier records (decision 0004, item 8). The other four transistors, the clamp NMOS included, are within 11.0 V / 5.5 V. The VDDIO R2-U row stays "not established" on that ground.
3. **The spread item 16 records goes with the default tolerances, not with the step.** With the default tolerances the same deck read more than 9.9 us at 0.2 ns (the first probe's own setting), 3.14 us at 2 ns and 0.93 us at 20 ns (pulse window probe). At the tightened tolerances no step from 2 ns to 0.0625 ns reads outside 4.054 to 4.086 us. At one step of 2 ns the tolerances alone move the reading by 30 % (3.14 against 4.09 us); at 0.2 ns, which the 0.25 and 0.125 ns runs bracket at 4.06 us, by more than a factor of 2.4. The record does not run the default tolerances at fine steps, so it does not say which default-tolerance run, if any, is near the converged value, nor why the default tolerances move the reading; decision 0004's item 13 records an artifact of the same kind in the follow-up probe's currents. The default-tolerance rows stay on record as what those runs read.
4. **What the 2 ns step under-resolves is the fast part of the pulse.** Peak VP reads 8.489 V at 2 ns and 8.510 to 8.511 V from 0.5 ns on (8.508 V at 1 ns); the VDS peaks on `XMN2` (4.45 to 4.73 V) and `XMP1` (2.66 to 3.02 V) move with the step the same way, and from 0.25 ns on every peak in the record is within 10 mV. The pulse peak rises as the step is halved, from 1.328 to 1.333 A. The first probe read a peak of 8.593 V at 0.2 ns with the default tolerances, about 1 % above the converged figure. Peak GATE (5.189 V) and the time above 1.0 V (0.6585 to 0.6590 us) do not move.
5. **The 2 ns run is the pulse window probe's tightened run.** This deck holds the io clamp alone, where that deck ran both clamps in one matrix; the row here matches the committed one: 4.08594 us against 4.08587 us above 0.5 V, peak VP 8.48876 V against 8.48875 V, peak `Id(XMCL)` 1.31152 A against 1.31151 A, the pulse peak 1.32779 A in both, and every ESD.7 row within 0.01 %.

These are for the spec review on 2AMLogic/sky130-io-ring#24 and #301 (gate G6); the trigger constant, the clamp sizing and the spec rows are not changed by this probe.

## What this does not show

Not a corner or temperature result; not a model-backed recovery time (finding 2); not the core clamp; not the default tolerances at fine steps, nor any other tolerance setting, integration method or order (ngspice's defaults were used and not varied); not a settled GATE at 100 us (0.3283 to 0.3304 V, still moving by 2 mV across the steps); not the pulse into a powered rail (`sim/clamp-powered-pulse-probe/` holds that); not snapback, failure current or second breakdown (the models do not represent them); not the ESD.8 discharge paths; not an ESD rating. The HBM figure is a simulation figure of a model. Nothing recharges the rail after the pulse, so every state after it is the network relaxing without a supply. The thresholds are round probe values.
