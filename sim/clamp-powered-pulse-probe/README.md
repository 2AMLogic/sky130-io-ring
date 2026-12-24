# clamp-powered-pulse-probe

Gate G6 **closing single-corner probe** of the two RC supply clamps, `sky130_ioring_clamp_io` (ESD.4, VDDIO-VSS) and `sky130_ioring_clamp_core` (ESD.5, VDD-VSS): the ESD.2 HBM pulse (2 kV, 100 pF, 1.5 kohm) into each rail **while that rail is powered at nominal through a series resistance**, read against the recovery limit the operator adopted on 2AMLogic/sky130-io-ring#301 (2026-12-23, option a). The limit is R2-P of [decision 0004](../../spec/decisions/0004-esd-network-topology.md): the stressed rail at nominal (3.3 V or 1.8 V) fed from an ideal source through R_S = nominal / 100 mA (33 ohm for VDDIO, 18 ohm for core), with no source and no capacitance directly across the rail; the current the source delivers through R_S, less its value before the pulse, within 1 us 10 us after the clamp NMOS's peak drain current; scored only if that peak is at least half the pulse's peak current. `tt`, 27 C, the netlists in `design/netlists/` included unchanged. The record is `kind: probe`: it is **not** item-5 evidence, covers no other corner, says nothing about ESD rating (ESD.10), and changes no netlist, trigger constant or row.

```sh
bash sim/clamp-powered-pulse-probe/run.sh /tmp/x        # a few minutes; default OUTDIR sim/clamp-powered-pulse-probe/record
diff -r sim/clamp-powered-pulse-probe/record /tmp/x      # should differ only in tool versions
```

`run.sh` refuses to overwrite an existing output directory. Two ngspice processes, each a single-corner run and not a grid: the powered transients (default, then tightened tolerances) in one, the pulse-source check in the other.

## What is simulated

- **Powered pulse, each rail.** An ideal source at nominal behind R_S feeds the stressed rail; the other rail is powered the same way at its own nominal. The pulse source is the Thevenin form of the first probe's charged capacitor: a source stepping 0 to 2 kV at 1 us (over 1 ps), then 1.5 kohm, then an uncharged 100 pF into the stressed node. Between them the two forms deliver the same current to the node, I = (V0 - v_rail) / R exp(-t / 150 ns), and the same 200 nC. The step form lets the transient start from the settled operating point, which is the R2-P supply state; the first probe's `uic` start cannot. The transient runs 13 us with a 0.5 ns maximum timestep, at default tolerances and again at `reltol=1e-6`, `abstol=1e-15`, `vntol=1e-9` (decision 0004, gap 13).
- **Pulse-source check (`srcchk`).** The same step source into an open, unpowered rail, in a second process started with `uic` as the first probe is, for comparison with its `hbm` rows. With a 1 ns edge instead of 1 ps this check did not reproduce the first probe's peak rail voltage (5.87 V against 8.59 V for io): at 1.3 A the rail rises within a few nanoseconds, so the edge matters. That run was discarded and is not part of the record.
- **Reported per rail and tolerance setting:** peak clamp NMOS current `Id(XMCL)` and its instant `t_pk` (the first upward crossing of 0.999 times the peak, which precedes the peak by a few ns at most), peak GATE, peak rail voltage, peak pulse current, peak current in R_S, the R_S current at t = 0 (the operating point), just before the pulse and 10 us after `t_pk`, their difference, and GATE and the rail 10 us after `t_pk`. The R_S current is read as the current of the ideal source behind it, positive when the source delivers. The ESD.7 rows compare each transistor's peak |VDS| and |VGS| with the model range (io 11.0 V / 5.5 V; core 1.95 V, unsigned, VBS not checked).

## Results (tt, 27 C)

Half the pulse peak is 0.666 A. The limit on the change in source current is 1 us.

| Rail | Tolerances | peak Id(XMCL) | Share of pulse peak (1.333 A) | Precondition | peak GATE | peak rail | peak current in R_S | R_S current before | R_S current 10 us after | **Change** | GATE 10 us after | Rail 10 us after |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| VDDIO (3.3 V, 33 ohm) | default | 1.262 A | 94.7 % | met | 5.039 V | 9.838 V | 0.198 A | 3.885 nA | 80.0 nA | **+76.1 nA** | -0.51 uV | 3.300 V |
| VDDIO | tight | 1.262 A | 94.7 % | met | 5.040 V | 9.822 V | 0.198 A | 3.885 nA | 3.35 nA | **-0.54 nA** | 0.003 uV | 3.300 V |
| Core VDD (1.8 V, 18 ohm) | default | 1.248 A | 93.6 % | met | 1.299 V | 6.665 V | 0.270 A | 14.88 nA | 314 nA | **+299 nA** | -2.1 uV | 1.800 V |
| Core VDD | tight | 1.287 A | 96.5 % | met | 1.338 V | 6.636 V | 0.269 A | 14.88 nA | 14.5 nA | **-0.39 nA** | 0.18 uV | 1.800 V |

"Before" is the operating-point current; 0.1 us before the pulse the run reads it again within 6 pA (3.884 nA and 14.886 nA). `t_pk` is 1.0008 us (io) and 1.0003 to 1.0004 us (core), 0.3 to 0.8 ns after the step. The peak current in R_S is the pulse current that the source takes at the clamp's peak: (9.838 - 3.3) / 33 = 0.198 A and (6.665 - 1.8) / 18 = 0.270 A. The full figures are in the [probe log](record/logs/probe.log) and `record/record.json`.

Pulse-source check, against the first probe's unpowered pulse (`sim/clamp-probe`):

| Clamp | Step source, open rail: peak rail | peak Id(XMCL) | pulse peak | First probe: peak rail | peak Id(XMCL) | pulse peak |
|---|---|---|---|---|---|---|
| io | 8.510 V | 1.314 A | 1.333 A | 8.593 V | 1.311 A | 1.332 A |
| core | 4.780 V | 1.352 A | 1.333 A | 4.778 V | 1.349 A | 1.333 A |

The peak currents agree within 0.3 % and the core peak rail voltage within 2 mV; the io peak rail voltage is 1.0 % lower. The check's ESD.7 rows match the first probe's: `XMP1`, `XMN2` and `XMP3` of the io trigger chain outside the 5.5 V VGS range, the clamp NMOS within (VDS 8.510 V, VGS 5.200 V); all seven core transistors outside 1.95 V ([source-check log](record/logs/srcchk.log)).

ESD.7 in the powered pulse: the io clamp NMOS `XMCL` itself stays within 11.0 V / 5.5 V (VDS 9.84 V, VGS 5.04 V), and five trigger-chain devices leave the 5.5 V range on VGS: `XMP1` 6.51 V, `XMP2` 6.18 V, `XMN2` 6.43 V, `XMP3` 6.48 V and `XMN3` 7.50 V (default run; the tight run's rows are in the log). In the first probe's unpowered pulse three of them do. All seven core-clamp transistors are outside the 1.95 V range, the clamp NMOS at VDS 6.66 V included.

## Findings (a probe result for the reviewers; nothing is changed)

1. **In simulation both clamps conduct the pulse and release, and 10 us later the source is back at its pre-pulse current.** The conduction precondition is met in every run: the clamp NMOS peaks at 1.25 to 1.29 A, 94 to 97 % of the pulse peak, against the half-of-peak test of 0.67 A. The change in source current 10 us after the peak is +76 nA and -0.5 nA (VDDIO) and +299 nA and -0.4 nA (core), against the 1 us limit: 13 and 3.3 times inside it at default tolerances, about 2000 times at tightened tolerances. GATE is below 3 uV and the rail at nominal at that instant, in every run.
2. **The default-tolerance readings carry the residue decision 0004's item 13 names.** At default tolerances the change reads tens to hundreds of nA with both signs across the two rails; tightened, both read within 0.6 nA of zero. The scored reading is the tightened one, as R2-P requires; either is inside the limit.
3. **It is not a model-backed result.** The pulse leaves the io trigger chain and the whole core clamp outside their model ranges, so the state from which each clamp recovers is outside model validity (decision 0004, items 8 and 9). With the rail powered the excursion is wider than in the unpowered pulse: the io rail peaks at 9.84 V against 8.59 V and five io trigger devices, not three, leave the range. By the limit adopted for gate G1 that blocks the pulse behaviour the recovery reading rests on; closing it is gate G5 (#300) sizing, not another G6 probe.
4. **The split of the pulse is on record.** At the clamp's peak the source through R_S takes 0.198 A (io) and 0.270 A (core) of the 1.33 A, the rest through the clamp; the rail peaks at 9.84 V and 6.66 V, above the 8.59 V and 4.78 V of the unpowered pulse, because the trigger network starts charged to nominal and the chain switches only once the rail is well above it.

These are for the spec review on 2AMLogic/sky130-io-ring#24 and #301 (gate G6); the trigger constant, the clamp sizing and the spec rows are not changed by this probe.

## What this does not show

Not a corner or temperature result; not the unpowered recovery (`sim/clamp-pulse-window-probe/` holds that); not what a real source or board does (the source is ideal behind a resistor, with none of the 1 uF decoupling of A2, by design of R2-P); not the io trigger's or the core clamp's pulse behaviour within model validity; not snapback, failure current or second breakdown (the models do not represent them); not the ESD.8 discharge paths; not an ESD rating. The HBM figure is a simulation figure of a model. The peak instant is the 0.999 crossing, a few ns before the true maximum, which moves the observation instant by that much on a 10 us interval. The model-range comparison uses unsigned peaks and does not check VBS.
