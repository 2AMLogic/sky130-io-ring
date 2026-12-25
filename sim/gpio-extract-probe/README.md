# gpio-extract-probe

Exploratory single-cell post-layout extraction qualification for `sky130_ioring_gpio`, paired against the existing A-to-PAD output path (`delay_output_path_10pF` / GE.7 and `edge_rate_10pF` / GE.3–GE.4) from `sim/gpio-probe` and `sim/lib/gpio_measurements.sp`.

Operating point: `tt`, `27 °C`, nominal rails (`VDDIO = 3.30 V`, `VDD = 1.80 V`), pinned `sky130A` (`open_pdks` `f6eeac7dad085ffcc829ccfd721f7b4ce39edcf7`), pinned `klayout-tools==0.9.1` with `klayout==0.30.13`, `ngspice-47`.

This exploratory `kind: probe` record covers one cell, one signal path, and one corner while spec ratification (#2) is pending. The recorded ngspice run on the unmodified `klt extract --pdk` output reproduces the sky130 junction diode binding failure. [2AMLogic/klayout-tools#9882](https://github.com/2AMLogic/klayout-tools/issues/9882)

## Reproduce

```sh
python3 -I sim/lib/test_pex_bind.py                # PDK-free binder/audit/mismatch self-test
bash sim/gpio-extract-probe/run.sh /tmp/x          # ~30 s; default OUTDIR sim/gpio-extract-probe/record
diff -ru sim/gpio-extract-probe/record-pd2nw-11v0 /tmp/x  # empty unless tool versions differ
```

`run.sh` refuses an existing output directory (records are append-only). The PDK-independent binding, pin-map validation, parasitic/body-tie audit, deck-slicing, and delta helpers live in [`sim/lib/pex_bind.py`](../lib/pex_bind.py).

## Cell selection and provenance

`layout/gen_ring.py` writes `layout/gds/sky130_ioring_gpio.gds` and `layout/gds/sky130_ioring_ring.gds` from the same layout. `run.sh` verifies cell identity before extraction and records these results.

<!-- cite:begin source=sim/gpio-extract-probe/record/record.json -->

| Artifact | SHA-256 in `record.json` | Check |
|---|---|---|
| `layout/gds/sky130_ioring_gpio.gds` | `provenance.standalone_gds_sha256` is `sha256:36a952b934d163b4e08ed66e2ea88c8c5bca43ffea6beaf006716cfa5b6e3dea` | Matches `signoff/evidence/lvs/sky130_ioring_gpio.json` (`status: match`, `body_verification: verified`) |
| `layout/gds/sky130_ioring_ring.gds` | `provenance.ring_gds_sha256` is `sha256:e694e6e96e8f81e013c34f5008961cac2998ac885713542028c697db3cc420e0` | Matches the standalone cell geometry and text |
| `design/netlists/sky130_ioring_gpio.spice` | `provenance.schematic_source_sha256` is `sha256:93e923e362f984e26b4bc9996b49b6036f054baaab3afbfe2a177064475eebac` | Matches LVS `reference_sha256` |
| Extracted netlist | `provenance.extracted_netlist_sha256` is `sha256:42dc2757a392fd90aa0e05e2b24a4d6c1f66cb3d7d74d7d57cfcfd762cfcc756` | Byte-identical from the standalone and ring GDS streams |
| Normalized extracted netlist | `provenance.extracted_netlist_normalized_sha256` is `sha256:0301e428d6969afcd7dcdcdb03361d87f0d09b4a2640aa4adb167b967ad6df15` | Matches across both GDS streams |

The ring instantiates `sky130_ioring_gpio` eight times (`cell_identity.ring_instance_count` is 8). The cell comparison found zero geometry or text differences (`cell_identity.geometry_and_text_diffs` is 0) across `cell_identity.geometry_layers_compared` (25), `cell_identity.text_labels_compared` (19), and `cell_identity.subcell_count` (10), with bounding box `(-180,0;80180,195000)` dbu.

<!-- cite:end -->

## Pin mapping and rejected mismatch

`klt extract --pins A,OE,IE,PU,PD,Y,PAD,VDDIO,VDD,VSS` promotes the 10 declared pins and keeps the 9 internal labelled nets (`NG`, `NG_C`, `PDP`, `PD_C`, `PG`, `PG_C`, `PUN`, `PUN_C`, `RXG`) internal. It emits `.SUBCKT sky130_ioring_gpio` in alphabetical pin order. The table gives each pin's position in both headers.

| `gpio_dut` pin | Schematic index | Extracted index | Layout label layer | Label owner cell | Label (x, y) um | Role in A-to-PAD path |
|---|---|---|---|---|---|---|
| `A` | 0 | 0 | `69/5` (`met2.label`) | `sky130_ioring_gpio_asm_a` | (14.100, 89.140) | Pulsed input (0 -> 1.8 V -> 0, 0.1 ns edges) |
| `OE` | 1 | 2 | `69/5` (`met2.label`) | `sky130_ioring_gpio_asm_a` | (14.950, 89.640) | Held at `VDD` (output enabled) |
| `IE` | 2 | 1 | `69/5` (`met2.label`) | `sky130_ioring_gpio_asm_b` | (36.450, 155.080) | Held at `VDD` (receiver enabled) |
| `PU` | 3 | 5 | `69/5` (`met2.label`) | `sky130_ioring_gpio_asm_a` | (15.800, 90.840) | Held at `0` (pull-up off) |
| `PD` | 4 | 4 | `69/5` (`met2.label`) | `sky130_ioring_gpio_asm_a` | (16.650, 92.040) | Held at `0` (pull-down off) |
| `Y` | 5 | 9 | `69/5` (`met2.label`) | `sky130_ioring_gpio_asm_b` | (37.300, 154.580) | Receiver output (unloaded) |
| `PAD` | 6 | 3 | `72/5` (`met5.label`) | `sky130_ioring_gpio` | (40.000, 147.500) | Measured output (`Cl = 10 pF`) |
| `VDDIO` | 7 | 7 | `71/5` (`met4.label`) | `sky130_ioring_gpio` | (40.000, 36.000) | 3.30 V I/O supply rail |
| `VDD` | 8 | 6 | `70/5` (`met3.label`) | `sky130_ioring_gpio` | (40.000, 56.000) | 1.80 V core supply rail |
| `VSS` | 9 | 8 | `72/5` (`met5.label`) | `sky130_ioring_gpio` | (40.000, 16.000) | 0 V ground rail / substrate |

`sim/lib/pex_bind.py bind` parses the emitted `.SUBCKT` header before generating the `gpio_dut` adapter. `run.sh` also executes a mandatory negative control passing a deliberately swapped `OE`/`IE` argument list (`A,OE,IE,PAD,PD,PU,VDD,VDDIO,VSS,Y`) against the extracted header (`A IE OE PAD PD PU VDD VDDIO VSS Y`): `pex_bind.py` exits with status `2` and refuses before ngspice is invoked:

```text
pex_bind: pin-map mismatch rejected before simulation: pin[1]: header declares 'IE' (expected 'IE'), adapter binds 'OE'; pin[2]: header declares 'OE' (expected 'OE'), adapter binds 'IE'
```

## Device-body ties and parasitic substrate node (`vsubs`)

<!-- cite:begin source=sim/gpio-extract-probe/record/record.json -->

The audit accounted for all extracted devices (`body_ties.total_devices` is 111). It checked the body or well ties on 106 MOSFETs and one `res_high_po` (`body_ties.checked_body_devices` is 107). The audit requires every checked tie to reach an allowed rail, so `body_ties.unbiased_device_count` is 0 on a successful run. The audit lists the ESD diodes separately in `body_ties.diodes` (4).

<!-- cite:end -->

`run.sh` reads the expected rail counts for each leaf cell, device class and gate length from [`expected_body_ties.json`](expected_body_ties.json). For the receiver PMOS devices with `L=0.5 µm`, the audit also checks width. The 1 µm-wide level-down device (XMP4) must tie to `VDD`. The Schmitt devices must tie to `VDDIO` (XMP1 and XMP2 at 2 µm, XMP3 at 0.5 µm). The audit fails on a wrong rail, a missing or extra device, or a MOSFET or `res_*` device with no body (`b`) or well (`w`) terminal.

The negative controls count only for their specific diagnostics (the OE/IE pin-map rejection, and the unresolved diode models in the raw ngspice log). A non-zero ngspice exit on a measured leg fails the probe and keeps the scrubbed log in `logs/`.

- **A-to-PAD output path (`sky130_ioring_gpio_logic`, `sky130_ioring_gpio_ls` × 2, `sky130_ioring_gpio_drv`)**:
  - `sky130_ioring_gpio_logic`: 14 thin-oxide NMOS (`L=0.15 um`) -> `VSS`; 14 thin-oxide PMOS (`L=0.15 um`) -> `VDD`.
  - `sky130_ioring_gpio_ls` (all 4 instances; 3 in `asm_a`, 1 in `asm_b`): 4 thin-oxide NMOS -> `VSS`, 16 thick-oxide NMOS (`L=0.5 um`) -> `VSS`, 4 thin-oxide PMOS -> `VDD`, 8 thick-oxide PMOS (`L=0.5 um`) -> `VDDIO`.
  - `sky130_ioring_gpio_drv`: 10 thick-oxide NMOS (`L=0.5 um`) -> `VSS`; 20 thick-oxide PMOS (`L=0.5 um`) -> `VDDIO`.
- **Remaining cell devices (`pulls`, `esd`, `rcv`)**: all NMOS bodies and the `res_high_po` well terminal (`w`) tie to `VSS`; thin-oxide PMOS and receiver level-down thick-oxide PMOS (`XMP4`) tie to `VDD`; thick-oxide `pulls` and receiver Schmitt PMOS tie to `VDDIO`. All 4 diodes match the schematic polarity and geometry (`$108`/`$109` on `PAD`: 200 um^2 / 60 um; `$107`/`$110` on `RXG`: 10 um^2 / 14 um).
- **Parasitic substrate node (`vsubs`)**: `klt extract --parasitics` declares `.GLOBAL vsubs`, connects all 43 parasitic ground capacitors (`713.507 fF` total) between each net and `vsubs`, and adds `Rvsubs_dctie vsubs 0 1e+12` (1 TΩ DC-reference shunt). Zero active device bodies connect to `vsubs`. Because the physical layout ties the p-substrate to `VSS` through continuous p+ tap strips and guard rings, the primary `extracted` leg grounds `.GLOBAL vsubs` via `Vvsubs vsubs 0 dc 0` in the testbench so the substrate does not float capacitively over the 60 ns transient. A companion leg (`extracted_vsubs_shunt`) omits `Vvsubs` and leaves `vsubs` on the 1 TΩ shunt alone; the measured sensitivity is `-3.61 ps` (-0.14%) on rise delay and `+10.38 ps` (+0.20%) on fall delay.

## Parasitics verification

`pex_bind.py audit` checks the `klt extract --parasitics` counts against the emitted SPICE cards.

<!-- cite:begin source=sim/gpio-extract-probe/record/record.json -->

| Quantity | Recorded count |
|---|---|
| Parasitic resistors | `parasitics.r_count` is 435 |
| Ground capacitors | `parasitics.c_count` is 43 |
| Vertical-overlap coupling capacitors | `parasitics.cc_count` is 256 |
| Nets with integrity findings | `parasitics.integrity_nets_with_findings` is 0 |

<!-- cite:end -->

- **Totals**: `107,769.35 ohm` summed net star resistance, `713.507 fF` ground capacitance, `12.636 fF` coupling capacitance.
- **A-to-PAD path nets**: `A` (1408.2 ohm / 7.55 fF), `OE` (1406.5 ohm / 7.18 fF), `PG_C` (1921.6 ohm / 10.34 fF), `NG_C` (1948.9 ohm / 12.16 fF), `PG` (7522.1 ohm / 22.91 fF), `NG` (4191.6 ohm / 18.75 fF), `PAD` (8028.7 ohm / 92.56 fF), `VDD` (8018.7 ohm / 77.27 fF), `VDDIO` (14707.3 ohm / 119.95 fF), `VSS` (21170.1 ohm / 151.79 fF).

Note on the lumped-star R model: `klt extract` sums every `li1` finger/contact bar on multi-finger nets (`PAD`, `VDDIO`, `VSS`) into one lumped star resistance distributed across terminal legs, which is conservative compared to parallel multi-finger routing.

## Remaining tool gap and reproducer

Running ngspice directly on the unmodified `klt extract --deck sky130 --pdk sky130A` output (`record/netlists/raw_unmodified_extract.sp`) fails before analysis (`exit_code = 1`, `record/logs/raw_unmodified_extract.log`):

```text
Error on line 341 or its substitute:
  d.xo.xd.x1.d$107 xo.xd.x1.vss__t45 xo.xd.x1.rxg__t1 diode_pw2nd_05v5 a=10p p=14u
could not find a valid modelname
```

With pinned `klayout-tools==0.9.1`, `klt extract --deck sky130 --pdk sky130A` binds the MOSFETs and `res_high_po` to PDK subcircuits in um units. It emits the four sky130 junction diodes as bare `D` cards with unqualified model names (`diode_pw2nd_05v5` / `diode_pd2nw_05v5`) and SI `A=...P P=...U` parameters. The `sky130_fd_pr__diode_*` subcircuits take area and perimeter in um^2 and um, as measured in [diode-unit-probe](../diode-unit-probe/README.md).

To complete the exploratory paired simulation without altering any tool pin, `run.sh` applies `pex_bind.py bind-diodes`, which cross-checks each of the 4 diode cards against `extract.json` (`area_um2`, `perimeter_um`, class) and rewrites only those 4 lines to `X$... sky130_fd_pr__diode_{pw2nd,pd2nw}_05v5 area=... perim=...` (`record/netlists/gpio_extracted_bound.spice`). The extracted ESD resistor (`X$111 ... sky130_fd_pr__res_high_po l=1 w=1.41`, vs schematic `sky130_fd_pr__res_high_po_1p41 L=1.0`) is left unmodified. In the paired records under "#340" below the pd2nw class is `diode_pd2nw_11v0`; `run.sh` reads it from the schematic.

## Measured paired comparison (`tt`, 27 °C, VDDIO 3.30 V, VDD 1.80 V)

Stimulus and `.meas` definitions are sliced verbatim from `sim/lib/gpio_measurements.sp` (`gpio_tb_out`: `A` pulses `0 -> 1.80 V -> 0` with `0.1 ns` edges, `OE = IE = 1.80 V`, `PU = PD = 0`, `Cl = 10 pF`, `tran 20p 60n 0 20p`):

| Measurement (`row`) | Schematic | Extracted (device-only) | Extracted (`vsubs=0`, primary) | Delta (extracted − schematic) | Extracted (`vsubs` 1 TΩ shunt) |
|---|---|---|---|---|---|
| `delay_output_path_10pF.a_rise_to_pad_rise_s` (GE.7) | `2.07186 ns` | `2.07104 ns` (-0.04%) | `2.50884 ns` | `+0.43698 ns` (+21.09%) | `2.50523 ns` (-3.61 ps vs `vsubs=0`) |
| `delay_output_path_10pF.a_fall_to_pad_fall_s` (GE.7) | `4.21478 ns` | `4.20544 ns` (-0.22%) | `5.20280 ns` | `+0.98802 ns` (+23.44%) | `5.21318 ns` (+10.38 ps vs `vsubs=0`) |
| `edge_rate_10pF.tr_20_80_s` (GE.3/GE.4) | `1.63985 ns` | `1.63725 ns` (-0.16%) | `1.84527 ns` | `+0.20542 ns` (+12.53%) | `1.84714 ns` (+1.87 ps vs `vsubs=0`) |
| `edge_rate_10pF.tf_80_20_s` (GE.3/GE.4) | `2.25205 ns` | `2.24873 ns` (-0.15%) | `2.65790 ns` | `+0.40585 ns` (+18.02%) | `2.69642 ns` (+38.52 ps vs `vsubs=0`) |
| `edge_rate_10pF.slew_rise_V_per_ns` (GE.3/GE.4) | `1.20742 V/ns` | `1.20934 V/ns` (+0.16%) | `1.07301 V/ns` | `-0.13441 V/ns` (-11.13%) | `1.07193 V/ns` |
| `edge_rate_10pF.slew_fall_V_per_ns` (GE.3/GE.4) | `0.87920 V/ns` | `0.88050 V/ns` (+0.15%) | `0.74495 V/ns` | `-0.13425 V/ns` (-15.27%) | `0.73431 V/ns` |

Observations (no pass/fail verdicts):

- **Device-only agreement**: removing parasitics (`extracted_device_only`) matches the schematic within `-0.04%` (rise) and `-0.22%` (fall), confirming pin binding, body ties, and device-model equivalence.
- **Parasitic delay increase**: full lumped-RC parasitics add `+0.437 ns` (+21.1%) on rise and `+0.988 ns` (+23.4%) on fall, pushing `a_fall_to_pad_fall_s` to `5.20 ns` even at `tt / 27 °C` (the proposed GE.7 target is `<= 5 ns` at `ss / 125 °C`). Both parasitic C on internal logic/level-shifter nodes (`PG`, `NG`, `PG_C`, `NG_C`) and the lumped-star series R on `VDDIO`/`VSS`/`PAD` contribute.

## Paired records for the pad diode model (#340, 2026-12-25)

Since #340 the pad diodes `XDP` and `XDLP` are netlisted as
`sky130_fd_pr__diode_pd2nw_11v0`: their n-well is enclosed by `hvi`, and the
deck extracts that construction as the 11 V device. `record/` above was made
on an earlier stream (`e694e6e9…`, before the contact-enclosure and HV n-well
fixes), so it is no baseline for that change. Two records made the same day on
one host, by this `run.sh` at the same pins, are:

| Record | Stream and schematic | p+ diode class |
|---|---|---|
| `record-pd2nw-05v5/` | `main` at `0b1b4df` | `diode_pd2nw_05v5` |
| `record-pd2nw-11v0/` | this tree | `diode_pd2nw_11v0` |

`run.sh` no longer spells the pd2nw class into its control. It reads `XDP`'s
model from the schematic, so the raw-extract needle and the record's summary
name the class the deck leaves unbound. Run against `main`'s tree, the edited
script reproduces `record-pd2nw-05v5/` byte for byte (checked 2026-12-25), so
the script change is not a variable between the two records.

<!-- cite:begin source=sim/gpio-extract-probe/record-pd2nw-11v0/record.json -->
| Artifact | SHA-256 in `record-pd2nw-11v0/record.json` | Check |
|---|---|---|
| `layout/gds/sky130_ioring_gpio.gds` | `provenance.standalone_gds_sha256` is `sha256:091011fcefd251c5e1b08069500b1b40df3486b1bd9c3d3d17b1ddb6a5ea32e0` | Matches `signoff/evidence/lvs/sky130_ioring_gpio.json` (`status: match`, `body_verification: verified`) |
| `layout/gds/sky130_ioring_ring.gds` | `provenance.ring_gds_sha256` is `sha256:4b9fc9bc73ad6d9c21ca8c6d14aecba07d1dad5adc3e0ad9b079a94cd675bfca` | Matches the standalone cell geometry and text |
| `design/netlists/sky130_ioring_gpio.spice` | `provenance.schematic_source_sha256` is `sha256:83b19922815ff24f968ef2511041aa46e90d122347b46115ca43d74535853c2a` | Matches LVS `reference_sha256` |
| Extracted netlist | `provenance.extracted_netlist_sha256` is `sha256:98a50e9e0f7119d449ac0b18d40c3e75869775e803f4c0799f5d821f3ee2c8f1` | Byte-identical from the standalone and ring GDS streams |

The audit accounted for all extracted devices (`body_ties.total_devices` is
111), and the parasitic counts are those of `record-pd2nw-05v5/`:
`parasitics.r_count` is 435, `parasitics.c_count` is 43 and `parasitics.cc_count`
is 252.

<!-- cite:end -->

The binder binds `$109` and `$110` to `sky130_fd_pr__diode_pd2nw_11v0` at
200 um² / 60 um and 10 um² / 14 um, the two `pw2nd` diodes as before, and the
raw-extract control exits 1 on `can't find model 'diode_pd2nw_11v0'`: at the
pinned klt 0.9.1 the gap of klayout-tools#9882 reproduces under the new class.

| Measurement (schematic; extracted, `vsubs = 0`) | 5.5 V card | 11 V card | Largest move |
|---|---|---|---|
| `a_rise_to_pad_rise_s` (GE.7) | 2.07186; 2.51002 ns | 2.07259; 2.51074 ns | +0.035 % |
| `a_fall_to_pad_fall_s` (GE.7) | 4.21478; 5.20506 ns | 4.21560; 5.20597 ns | +0.019 % |
| `tr_20_80_s` (GE.3 / GE.4) | 1.63985; 1.84563 ns | 1.64094; 1.84684 ns | +0.067 % |
| `tf_80_20_s` (GE.3 / GE.4) | 2.25205; 2.65859 ns | 2.25265; 2.65935 ns | +0.029 % |
| `slew_rise_V_per_ns` (GE.3 / GE.4) | 1.20742; 1.07280 V/ns | 1.20662; 1.07210 V/ns | −0.066 % |
| `slew_fall_V_per_ns` (GE.3 / GE.4) | 0.87920; 0.744755 V/ns | 0.878965; 0.744543 V/ns | −0.028 % |

The device-only leg (rise 2.07104 → 2.07177 ns, fall 4.20544 → 4.20626 ns) and
the `vsubs` 1 TΩ leg (2.50641 → 2.50713 ns, 5.21569 → 5.21659 ns) move by the
same amounts, so the parasitic delta is unchanged: extracted minus schematic
is +0.438 ns on the rise and +0.990 ns on the fall in both records. Nothing on
this path moves by more than 0.07 %. On this bench the pad diodes are
reverse-biased junctions, so only their capacitance is in the circuit, and
`XDP`'s rises from 0.098 to 0.105 pF against a 10 pF load.

## What this probe does not show

- **T1 item 7** requires a `klt pex` JSON report over the full corner matrix against a ratified spec (#2). This record is exploratory.
- **Single cell, single path, single corner**: covers only `sky130_ioring_gpio` on `A -> PAD` at `tt / 27 °C` nominal rails — no `ss`/`ff`/`sf`/`fs` corners, no temperature or supply sweep, no receiver/pull/leakage/hysteresis paths, no Monte Carlo.
- **No ESD qualification and no whole-ring coverage**: ESD diodes are passive reverse-biased junctions here (no stress applied, not ESD-rated), and ring-level rail IR/parasitics across abutting cells are not extracted or simulated.
