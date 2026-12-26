# signoff

| File | Role |
|---|---|
| `block-manifest.json` | Input to `klt signoff`: `block`, `kind`, and an `evidence` map. Cites the item-1 design-sources attestation (`evidence/item1.json`, from `design/attest-inventory.json`), the item-2 layout attestation (`evidence/layout-attestation.json`), the item-3 ring DRC report (`evidence/drc/ring.json`), the item-9 testbench attestation (`evidence/item9.json`), the item-10 hygiene attestation (`evidence/item10.json`) the item-4 ring LVS report (`evidence/lvs/ring.json`) and the item-11 ERC report plus the same ring LVS report (see "Regenerate the ERC report"); paths are relative to the repo root where `klt` runs. Every other T1 row except 11 is `unmet` / `no_evidence`, which is the honest statement. |
| `attest/item9.json` | Attestation inventory for T1 item 9: the testbenches (`sim/pdk-smoke/run.sh`, `cold-start.sh`, the G6 probe `sim/clamp-probe/run.sh` and the GPIO probe runner `sim/gpio-probe/run.sh` and deck `sim/lib/gpio_measurements.sp`, plus the shared `sim/lib/` helpers that shape the emitted netlists — the clamp/device tables and ESD.7 limits in `clamp_common.sh` and the smoke-device table in `smoke_devices.sh`; PDK-independent plumbing such as `run_common.sh` stays out), the cold-start command and the PDK/tool pins (same values as `sim/pdk.json`, plus `klt`). |
| `evidence/item9.json` | Envelope produced by `klt signoff --attest 9`; never hand-written. It pins the inventory's hash and each listed file's hash. |
| `attest/item10.json` | Inventory for T1 item 10 (repo hygiene): `README.md`, `LICENSE`, `.github/workflows/ci.yml` must exist, and each listed PDK-free CI command must exit 0. |
| `evidence/item10.json` | The envelope `klt signoff --attest 10` produced from that inventory. Never hand-written; the grader refuses anything it did not produce. |
| `gen_drc_reports.py` | Runs `klt drc --deck sky130` on the ring and each cell stream in `layout/gds/` and writes the envelopes under `evidence/drc/`. |
| `evidence/drc-native/*.json` | `klt drc --engine klayout` envelopes of the PDK's `sky130A_mr.drc` for the ring, `gpio`, `vddio` and `vdd` (see "Regenerate the native-deck DRC reports"). Not cited by the manifest. |
| `evidence/drc/*.json` | `klt drc` envelopes, never hand-written: `ring.json` (cited for item 3) and one per cell stream beside it. |
| `gen_lvs_reports.py` | Runs `klt lvs` (sky130 deck, `reference.form: "subckt-call"`) on each stream in `layout/gds/` against `design/netlists/<cell>.spice` and writes the reports under `evidence/lvs/`. |
| `evidence/lvs/*.json` | `klt lvs --format json` reports, never hand-written. One per stream (table below); `ring.json` is the report cited for item 4. |
| `erc-supply-spec.json` | The `klt erc` supply spec for the assembled ring: `VDDIO`, `VDD`, `VSS` as `"kind": "supply"` nets, a poly-li1-met5 stackup with labels on met3/met4/met5, three checked `ties[]` (n+ tap in n-well on VDDIO, n+ tap in the VDD-body wells on VDD, p+ tap in the substrate on VSS; the VDD-body wells are the four `vdd`-cell clamp wells and 7 wells per GPIO core, listed as boxes by `gen_erc_spec.py`) and a `devices[]` carve-out for the MIM cap body. `VDDIO` and `VDD` declare `roles` (met4, met3) so a severed rail shows as unlabelled conductor (the GPIO core's internal signal nets are labelled on their met2 tracks, `label_layer` `69/5`, so no `VDD` met3 island needs an allowance). `VSS` does not: met5 also carries the pad metal. |
| `gen_erc_spec.py` | Rewrites the ring-coordinate boxes of `erc-supply-spec.json` (VDD-body wells) from the generator's record of each well's body net; `--check` exits 1 if the committed spec is out of date. Needs the pip `klayout` module. |
| `gen_erc_report.py` | Runs `klt erc --findings-only` on the ring and writes `evidence/erc/ring.json`; `--negative` also writes `evidence/erc/ring-negative.json` from a scratch copy cut in two places. |
| `evidence/erc/*.json` | `klt erc` reports, never hand-written: `ring.json` (cited for item 11) and `ring-negative.json` (the same spec on a ring cut at two opposite sides, which must fail). |
| `signoff-record.json` | The verdict of record: the stdout of the pinned grader on the manifest. Never edited by hand. |

Every `klt` report and envelope under `evidence/` records klt `0.10.10` (`evidence/layout-attestation.json` is written by `layout/gen_ring.py`, not by `klt`, and records no version), and every DRC, LVS and ERC command runs the engine at `klayout==0.30.14`, the version klt 0.10.10 was tested against, so the curated-engine reports carry `klayout_version_mismatch: false`. (`layout/README.md` pins `klayout==0.30.10` for the layout generator only; `klt` never reads that pin.)

The klt pin does not constrain the klayout engine (2AMLogic/klayout-tools#5601): left to resolve on its own, a later `klayout` release is picked up and a report regenerated that way records it. The commands below therefore pin the engine (`--with klayout==0.30.14`), the same version CI's `--rerun` step takes from `environment.engine_version` of `evidence/lvs/ring.json`. One version for the whole set is not optional: that step reruns all ten LVS reports with the ring's engine and reports `drifted` for any report that records another one. To move the engine, regenerate all ten LVS reports together and change the pin here with them.

## Regenerate the record

```sh
uvx --with klayout==0.30.14 --from "klayout-tools==0.10.10" klt signoff --manifest signoff/block-manifest.json --format json > signoff/signoff-record.json
```

Redirect stdout (`-o` is only for `--attest`, below; `--repo-root` is not used here). Exit code 3 (report produced, items unmet) is expected.

The grader version is pinned in one place: `KLT_VERSION` in `.github/workflows/ci.yml`. The record embeds `source_doc_content_hash` and `grading_ruleset_id`, which change with the pin, so **a pin bump must regenerate the record in the same PR** (update the version in the command above too). Adding evidence to the manifest likewise requires regenerating.

## Regenerate the DRC reports (item 3)

```sh
python3 signoff/gen_drc_reports.py --klt "uvx --with klayout==0.30.14 --from klayout-tools==0.10.10 klt"
```

No PDK or standalone klayout is needed (curated deck). Exit 4 means a report is not clean; it is still written. If `ring.json` changes, update the item-3 `content_hash` in `block-manifest.json` (the input stream hash, equal to the item-2 hash) and regenerate the record. The manifest holds one file per item, so only `ring.json` is cited; the per-cell reports sit beside it.

<!-- cite:begin source=signoff/evidence/drc/ring.json requires=rules_checked,rules_skipped,deck_scope -->
What the ring report says: the closed ring stream has no violation of the curated `sky130` deck's modeled rules, and its `status` is **`clean_partial`, not `clean`**: `coverage.skipped` names two geometry-scoped families the deck does not model although the stream draws their markers (`capm`, 10 rules; `hvi`, 30 rules). T1 item 3 therefore reads `unmet` / `partial_coverage`. The drawing includes the GPIO's transistors, diodes and resistor and the supply clamps in `vddio` / `vdd` (`layout/README.md`), with the spec still proposed (the CELL rows are re-checked on ratification). `coverage.rules_checked` (118) includes `tap.enclosed.nwell.1`; `coverage.layers_in_stream_without_rules` is `69/5`, `70/5`, `71/5`, `72/5`, `81/23`, `235/4` (the diode marker, the label purposes and the placement boundary, `prBoundary`, that every edge cell draws); `coverage.rules_skipped` is 36 rule ids, all `no_applicable_geometry`; `deck_scope` is 23 layers/groups (m1-m5, via-via4, nwell, difftap, poly, licon, li, npc, nsdm, psdm, capm, cap2m, rpm, urpm, ct, x); deck hash `provenance.deck.content_hash` is `sha256:293a797e...fa257`. It does **not** claim thick-oxide, latch-up, guard-ring-construction or ESD compliance: the deck does not check them (`spec/klt-rule-coverage.md`, "Reconciliation"; the report's `voltage_domain_warnings` says no rule but `nwell.enclosed.hvi.1` reads `hvi`, so the 5 V devices are held only to the general-case thresholds).
<!-- cite:end -->

`tap.enclosed.nwell.1` (sky130 `difftap.10`, the n-well enclosure of an n+ tap) is a rule of the pinned deck and is listed in `coverage.rules_checked` of all ten reports. Result per stream:

| Stream | `tap.enclosed.nwell.1` | Report `status` | Families recorded as skipped |
|---|---|---|---|
| `ring` | checked, 0 violations | `clean_partial` | `capm`, `hvi` |
| `gpio` | checked, 0 violations | `clean_partial` | `hvi` |
| `vddio` | checked, 0 violations | `clean_partial` | `capm`, `hvi` |
| `vdd` | checked, 0 violations | `clean_partial` | `capm` |
| `vss` | checked, 0 violations | `clean` | none |
| `corner` | checked, 0 violations | `clean` | none |
| `fill_1` (tiled, below) | checked, 0 violations | `clean` | none |
| `fill_5` | checked, 0 violations | `clean` | none |
| `fill_10` | checked, 0 violations | `clean` | none |
| `fill_20` | checked, 0 violations | `clean` | none |

A `clean` or `clean_partial` here still says nothing about the deck's `coverage.unmodeled_rules`. Every edge cell and the corner end their n-well with a 0.18 um cap past each abutment edge (`layout/sky130_cells.py` `_edge_nwell_caps` and `_corner_nwell_caps`, each inside the abutting cell's n-well band, so the assembled ring gains nothing).

**Negative control (2026-12-25).** A scratch copy of `sky130_ioring_vss.gds` with the n-well (`64/20`) left of x = 0 removed, i.e. its west end cap (4.32 um2; SHA-256 of the scratch stream `b93364c8...e9d1c3`), through the pinned command:

```sh
mkdir -p /tmp/cap-neg
uvx --with klayout==0.30.14 --from klayout-tools==0.10.10 python - <<'PY'
import klayout.db as db
ly = db.Layout(); ly.read("layout/gds/sky130_ioring_vss.gds")
cell = ly.top_cell(); cell.flatten(True)
li = ly.layer(64, 20)
west = db.Region(db.Box(-1000, -1000000, 0, 1000000))
nwell = db.Region(cell.shapes(li)) - west
cell.clear(li); cell.shapes(li).insert(nwell)
ly.write("/tmp/cap-neg/sky130_ioring_vss.gds")
PY
uvx --with klayout==0.30.14 --from klayout-tools==0.10.10 klt drc --deck sky130 --top sky130_ioring_vss --format json /tmp/cap-neg/sky130_ioring_vss.gds
```

gives exit 3, `status: violations`, `violation_count: 1`: `tap.enclosed.nwell.1` on `tap.drawing` at x = 0, y = 32.82 to 39.18 um. The unmodified stream reports none.

`sky130_ioring_fill_1.json` is judged in abutment context: `--tile 3x1`, the 1 µm filler as the centre of three copies along the rail (`status: clean`; `1x3` stacked across the rail is not an abutment and does flag `met5.width.1`). The tiler pitches the copies at the cell's `prBoundary`, which the filler draws at its nominal 1 µm width. Its two Nwell caps reach 0.18 um past the cell edges and make the bounding box 1.36 um wide: a scratch copy with the boundary removed tiles at that pitch and reports seven violations (`met5.space.1` ×2, `met5.width.1`, `nsdm.space.1` ×2, `psdm.space.1` ×2; measured with klt 0.9.1). Checked alone without `--tile` it reported one `met5.width.1` (the 12 µm-wide rail is 1 µm long); that was the tool gap 2AMLogic/klayout-tools#4226, fixed by klayout-tools#4253, and the operator ruled (2026-10-30, #32) to close the criterion on the tiled report, with no waiver and no spec change. `--tile` ships in klt 0.9.0, so this report is produced and CI-checked with the same pin as the other nine (its earlier unreleased-commit pin, `KLT_TILE_COMMIT`, is retired). Regenerate all ten with:

```sh
python3 signoff/gen_drc_reports.py --klt "uvx --with klayout==0.30.14 --from klayout-tools==0.10.10 klt" --tile fill_1=3x1
```

## Regenerate the native-deck DRC reports

On a host with the pinned PDK (`sim/pdk.json`) and a standalone `klayout` application:

```sh
python3 signoff/gen_drc_native_reports.py --klt "uvx --with klayout==0.30.14 --from klayout-tools==0.10.10 klt"
```

This runs the PDK's own `libs.tech/klayout/drc/sky130A_mr.drc` with `feol`, `beol` and `offgrid` on over the ring, `gpio`, `vddio` and `vdd` streams and writes `evidence/drc-native/*.json`. It names the deck file explicitly: `--pdk sky130A` alone can resolve a different deck. `seal` is left unset, which the deck reads as on, and `thr` unset, which it reads as four threads; `klt` warns about both. A missing PDK, deck or `klayout`, or a failed run, exits 1 and leaves the committed reports untouched. Exit 0 means every report was written with no items, exit 3 that at least one has violations.

These reports use the signoff pin. They are not cited by `block-manifest.json`, and item 3 still cites the curated-deck ring report.

**Result (2026-12-25).** All four streams: `status: coverage_unknown`, 0 items (regenerated 2026-12-26 on the streams after #316, whose resistor terminals changed: same result). That is **not** a `clean` verdict: `klt` cannot measure which rules a native deck executed. Deck `sha256:caf4a6b0…`, open_pdks `f6eeac7d`, KLayout application 0.30.12 (`provenance.klayout_version`). The reports also record `klayout_version_mismatch: true`, because klt 0.10.10 was tested against KLayout 0.30.14 and this engine is the host's `klayout` application, not the pip module (`klayout_module_version`, 0.30.14). Neither deck has latch-up, guard-ring or ESD rules.

**Negative control.** The 2026-12-22 ring, which had real findings, through the same command:

```sh
mkdir -p /tmp/drc-neg
git show 8e0a0f5:layout/gds/sky130_ioring_ring.gds > /tmp/drc-neg/sky130_ioring_ring.gds   # SHA-256 e694e6e9...
python3 signoff/gen_drc_native_reports.py --klt "uvx --with klayout==0.30.14 --from klayout-tools==0.10.10 klt" \
    --gds-dir /tmp/drc-neg --out-dir /tmp/drc-neg/out --streams ring
```

gives exit 3, `violations`, `li.5` 150 and `m1.5` 384.

**Reproducibility.** Two runs of `klt` on the same ring stream differ only in `deck_output`, the deck's log with elapsed times and memory use. The generator removes that field, the only edit it makes, and two regenerations are then byte-identical on one host. On another host `provenance.pdk.install`, `provenance.pdk.source` and `environment.klayout_binary_sha256` may differ. One ring run takes about 6 to 9 s and the four streams about 17 s on an 8-vCPU host.

CI has no PDK and does not rerun the deck. `scripts/ci/check_drc_native_reports.py` checks that each report still names the committed stream's SHA-256, so a stream change fails CI until the reports are regenerated.

## Regenerate the LVS reports (item 4)

```sh
python3 signoff/gen_lvs_reports.py --klt "uvx --with klayout==0.30.14 --from klayout-tools==0.10.10 klt"
for f in signoff/evidence/lvs/*.json; do uvx --with klayout==0.30.14 --from klayout-tools==0.10.10 klt lvs --check "$f"; done
```

No hints, tolerances, `device_map` or ignored devices are passed. Exit 4: a report is `mismatch` (still written). Exit 5: `klt lvs` refused a request, so no report exists for that cell (the refusal is printed). Exit 6: a report compares `match` but its body check is not acceptable — anything but `verified` with a nonzero `inspected_count`, or `unchecked` on a stream with zero devices (the #95 class: bodies that do not resolve to a named net).

`klt lvs` extracts the layout flat. A reference that defines sub-circuits (the `gpio` netlist defines 15) is therefore sent with `options.flatten_reference: true` (`--flatten-reference auto`, the default); the comparison is one flat circuit, so the sub-block boundaries of the netlist are not compared. A reference without sub-circuits is not flattened.

`options.compare_mos_flavour` is on for every request: by default `klt lvs` compares a thick-oxide and a thin-oxide MOS of the same polarity as equal (checked by hand with klt 0.8.0 on the pull-network block: its thick `pfet_g5v0d10v5` against a reference that declares `pfet_01v8` is `match` by default and `mismatch` with the option), which would hide the error an I/O cell is built around. The `corner`, `fill_*` and `vss` reports differ from the previous ones only in echoing this option.

Body ties: `body_verification` is `verified` for `gpio` because the three rails carry `VSS` / `VDDIO` / `VDD` labels; without them klt reported 106 bodies `unverified` with a message about missing tap geometry although the taps were drawn (2AMLogic/klayout-tools#4361). The supply cells had the same defect in a narrower form: each named only its own pad net, so in `vdd` the tap-connected conductor had no name and all 815 thin-oxide clamp bodies resolved to the deck-synthesized `vsubs` net instead of `VSS` (`unverified`, every NMOS finger of the clamp). Every edge cell now names all three rail bands where it draws them (`layout/sky130_cells.py` `_edge_common`), which flips `vdd` to `verified` — the cause was fixed, not the symptom: no waiver, hint or `device_map`.

| Cell | `status` | `body_verification` | `inspected_count` | Note |
|---|---|---|---|---|
| `corner`, `fill_1`, `fill_5`, `fill_10`, `fill_20`, `vss` | `match` | `unchecked` | 0 | Vacuous: schematic and layout both have zero devices, so there is no body to inspect. The fill and `vss` cells name all three rails (labels in `_edge_common`), so their three nets pair by name; the corner names none, so its 1 layout net sits against 3 reference pins and the pins were paired by the comparer (a `warning`, "paired ambiguously"). This shows the flow runs, not that supply wiring is right. |
| `gpio` | `match` | `verified` | 106 | All devices, pins and nets compare; the two p+ diodes extract as `diode_pd2nw_11v0`, their anode under `hvi` (#340). Not compared: the resistor `L`/`W`/`A`/`P` (`device.geometry_not_compared`), and its `R` is a placeholder (`device.placeholder_value`). |
| `vddio` | `match` | `verified` | 440 | The clamp is entirely thick-oxide; with `compare_mos_flavour: true` its bodies are in the flavoured device class, which the body check now reads (2AMLogic/klayout-tools#5749). Under klt 0.9.1 this report read `verified` over an empty inspection. |
| `vdd` | `match` | `verified` | 840 | The thin-oxide clamp bodies resolve to the named `VSS` because every cell labels its rail bands; before that they sat on the deck-synthesized `vsubs` net and the report read `unverified`. |
| `ring` | `match` | `verified` | 5968 | `net_correspondence` pairs `VDDIO`, `VDD` and `VSS` and every pad/signal pin. |

`inspected_count` is one total; the report gives no thick-oxide / thin-oxide split. The reference nests the clamp subckt, so the generator flattens it (`--flatten-reference auto`). No `device_map`, ignored devices or netlist edits. `power_connectivity` is `unchecked` for all ten: with `reference.form: "subckt-call"` the supply pins take part in the ordinary compare, so klt does not run that check.

CI gates these reports' contents (`scripts/ci/check_lvs_reports.py`): every report must compare `match` and match the per-stream `counts.devices`, `body_verification.device_count` (bodies that failed to resolve; 0 is the healthy value) and `body_verification.inspected_count` pinned in that checker's `EXPECTATIONS`. A stream with devices must read `verified`; a zero-device stream must read `unchecked`; no stream may read `verified` with `inspected_count: 0`. Regenerating a report that moves any of those fields means updating `EXPECTATIONS` in the same PR. CI also re-derives every report from its stream (`klt lvs --check --rerun`, with the engine pinned to the `environment.engine_version` the reports record; unpinned, the rerun drifts on version fields alone — 2AMLogic/klayout-tools#5601).

Item 4 is `met` with klt 0.10.10, citing `evidence/lvs/ring.json` (`match`, `content_hash` of the ring stream). The manifest also cites it as the `lvs` part of item 11 (see "Regenerate the ERC report"). `match` here covers the flat device, pin and net comparison only: the resistor `L`/`W`/`A`/`P` are not compared and its `R` is a placeholder, and the netlist's sub-circuit boundaries are not compared (flattened).

## Regenerate the ERC report (item 11)

```sh
python3 signoff/gen_erc_report.py --klt "uvx --with klayout==0.30.14 --from klayout-tools==0.10.10 klt" --negative
uvx --with klayout==0.30.14 --from klayout-tools==0.10.10 klt erc --check signoff/evidence/erc/ring.json
```

`--negative` needs the pip `klayout` module in the Python that runs the script (`uvx --with klayout==0.30.14 --from klayout-tools==0.10.10 python signoff/gen_erc_report.py ...` supplies it). Exit 4: the ring has findings, or the cut ring was not reported as split.

Result on the current ring stream (with the GPIO devices, the guard rings, the supply clamps and the met2/met5 straps): `erc_status` is **`clean`**, no findings: one island each for `VDDIO`, `VDD` and `VSS`, and every tie holds. Before the spec modelled the GPIO's wells it reported 57 findings, 56 `erc.missing_tie` on `ntap_vddio` and 1 `erc.unlabelled_conductor` on `VDD`; neither was a drawing defect, and neither was waived. (1) Each GPIO core draws 7 n-wells whose body is `VDD` (the 1.8 V logic, and the receiver's thick-oxide `pfet` whose body is `VDD` in the netlist), next to the `VDDIO` wells; `ntap_vddio` required every well outside the four clamp wells to tie to `VDDIO`. A flood fill over the stream from a tap in each class showed the taps in these wells sit on the labelled `VDD` net, so they were modelled wrongly, not floating. No layer separates the classes (since #340 `hvi` sits on both: the ESD diode wells and the receiver's `VDD` pfet well), so the 56 wells are declared as boxes, derived from the body net the generator drew each well for (`layout/sky130_blocks.py` `WELLS`, from the netlist) and never from the drawn connectivity, in `ntap_vddio.well_excludes_boxes` and `ntap_vdd.well_requires_boxes`; the `VDD` tie now checks their taps. Cutting the mcon contacts over one such well makes that tie report `erc.missing_tie` on `ntap_vdd` (checked on a scratch copy). (2) `VDD` declares `roles: [met3]`, which asserts met3 is the rail's own layer; the GPIO cores route signals between their blocks on met3, and with those nets unnamed that was 112 unlabelled islands. The layout now names them: every net of a core assembly that is not shared with the other assembly, and the nets that only cross between the two assemblies, carry a name label on their met2 track (`layout/sky130_cells.py` `_core_block`, `layout/sky130_blocks.py` `label_nets`), and the spec reads that purpose through `label_layer` `69/5` on its met2 stackup entry. So no `unlabelled_allowed_boxes` allowance is declared: a severed `VDD` stub or an unlabelled island anywhere in the ring, a core included, is reported. The VDD-body well boxes come from `python3 signoff/gen_erc_spec.py` (`--check` for drift); re-run it when the GPIO cell or the ring placement moves. The cut copy (2 um slab through every stackup conductor at the south and north edges) still splits all three supplies into two islands each (`erc.unconnected_net` x3). `--findings-only` skips antenna accumulation, so the envelope's `status` is `not_checked`; `erc_status` is the verdict. `layers_in_stream_without_declaration` is `65/20`, `66/13`, `75/20`, `76/20`, `79/20`, `81/23`, `86/20`, `93/44`, `94/20`, `95/20`, `235/4`; the spec declares none of them as conductors (`69/5` is read as the met2 label purpose).

What this shows: the supply nets are still each one island through the abutment seams, a cut still splits them, so the seam check can fail, and the well-tap ties pass on the drawn GPIO guard rings and logic wells. It says nothing about final geometry, latch-up sufficiency, ESD or IR drop.

**Substrate continuity.** The spec declares `common_native_substrate: true`. klt 0.10.10 otherwise discloses `erc.supply_short` as `substrate_isolation_undecidable` and grades item 11 `unmet`, because without `--deck` it cannot tell whether the supplies meet through the substrate or sit in isolated p-wells. The declaration is a statement about the layout: no stream in `layout/gds/` draws deep n-well (`64/18`), the only isolation layer the sky130 deck knows, so there is no isolated p-well, and every p+ tap outside a drawn n-well reaches one native p-substrate. It enables a check rather than waiving one: `erc.supply_short` and `erc.supply_short.substrate` are now in `erc_coverage.checked`, the latter also in `checked_by_assertion`, and the report records `provenance.common_native_substrate: true`. Remove the declaration if a deep n-well is ever drawn. **Negative control (2026-12-25, one-off):** on a scratch ring where a 10 um window (x = 408.5 to 418.5 um) of the `VDDIO` guard strip had its n-well removed and its n+ implant over tap changed to p+, the same spec reports exit 3 and one `erc.supply_short`, `VDDIO` to `VSS`, `via: "substrate"`.

`--deck sky130` is not passed, and no committed report carries what it adds. A one-off run with it on the committed ring (the report command plus `--deck sky130`, klt 0.10.10, KLayout 0.30.14, 2026-12-25, #363) exits 3 with 9 findings. The deck cuts the poly resistor bodies (`66/13`) out of `poly`, which separates the supply clamps' internal nodes from the rail (`VP - XR1 - T1 - XR2 - T` in `design/netlists/sky130_ioring_clamp_{core,io}.spice`; the ring LVS report matches the drawn resistors and caps). There is one clamp in each of the four `vdd` and four `vddio` instances. Neither class of finding indicates a layout defect; both are gaps in this spec:

- **8 `erc.floating_gate`**, one per clamp: each box is the poly head joining the two resistor bars, node `T1`. It has no licon and does not overlap diffusion, so it is not a transistor gate. The spec declares no `stackup[0].active_layer`, so klt counts any poly net as a gate. On a scratch copy of the spec with `active_layer: "65/20"`, the `--deck` run reports none of the 8.
- **1 `erc.unlabelled_conductor`** on `VDD`, 8 met3 islands, one per clamp: each island is node `T`. A KLayout connectivity trace with the bodies cut puts the two MIM bottom plates, one PFET gate and one NFET gate (`XMP1`, `XMN1`) and one end of the resistor `XR2`, whose other end is that clamp's `T1` head, on one net with no supply label. With the bodies conducting, the same plates read `VDD` (four, in the `vdd` cells) or `VDDIO` (four, in the `vddio` cells). All eight are reported under `VDD` because `VDD` claims met3 by `roles`, and `T` is an unnamed internal node on that layer. The finding remains on the scratch copy with `active_layer`.

So in the committed run, without `--deck`, the resistor bodies read as wire and `T1` and `T` count as part of the clamp's `VP` rail. The committed spec and reports are unchanged.

Item 11 is `met` with klt 0.10.10: the ERC part is clean and the `lvs` part, the ring report (`evidence/lvs/ring.json`, `match`, the one item 4 cites), matches. Related tool gap: 2AMLogic/klayout-tools#4193.

## Regenerate the item-9 envelope

```sh
uvx --with klayout==0.30.14 --from "klayout-tools==0.10.10" klt signoff --attest 9 --inventory signoff/attest/item9.json -o signoff/evidence/item9.json
```

Needs the pinned PDK and ngspice (`sim/pdk.json`): it runs `sim/pdk-smoke/cold-start.sh` (one smoke run, about a minute) into a temporary directory. Then update the `content_hash` for item 9 in `block-manifest.json` (the inventory's `sha256`, printed as `inventory:`) and regenerate the record. `--attest` first ships in klt 0.8.0. Any edit to the inventory, or to a listed file, requires re-attesting.

The cold start is declared `local_only`: CI's `--attest 9 --check` re-checks file presence and hashes and lists it as `[SKIP]`; it never re-runs the smoke. The committed `pass` comes from a local run. The 2026-12-25 run used ngspice 47 on the host, while the inventory's pin (and `sim/pdk.json`) says ngspice 46: the pin records the version the committed smoke record was made with, and `--attest` does not compare it with the host. Item 9 grades that testbenches, a cold start and pins exist, not that any number is right; the smoke only shows the models load and converge.

## Re-attest item 10

```sh
uvx --with klayout==0.30.14 --from "klayout-tools==0.10.10" klt signoff --attest 10 --inventory signoff/attest/item10.json -o signoff/evidence/item10.json
```

Then copy the envelope's `provenance.input.content_hash` into the `10` entry of `block-manifest.json` and regenerate the record (above). The envelope pins the raw-byte hash of `README.md`, `LICENSE` and `.github/workflows/ci.yml`, so **any later edit to those files is drift and fails CI's `--check`** (exit 3) until you re-attest. Make all edits to them first, attest last. Do not list the signoff freshness step or the `--attest --check` step itself in the inventory (circular).

## What CI checks (`.github/workflows/ci.yml`, no PDK, ngspice or klayout)

The PDK-free Python and bash gates are one list, `scripts/ci/pdk_free_gates.sh`, which the workflow runs as one step and `pnpm check:ci` runs locally; the bullets below name those commands as the script does. The steps that need `klt` or the `klayout` module are spelled out in `ci.yml` itself.

- `klt signoff --attest 9 --check`: the item-9 envelope still reproduces from the inventory and listed files (cold start skipped, see above).
- `scripts/ci/test_checkers.py`: the checkers reject seeded defects (run first).
- `scripts/ci/check_evidence_format.py`: `design/ layout/ sim/ measurements/ spec/` each have a README; every sim record (`sim/<experiment>/record{,s}/*.json`) has `kind`, `pdk_revision` (40-hex), `pdk_variant`, `runs`, and only repo-relative paths (keys such as `log`, `netlist`, `path`, `file`, `dir`), each of which must resolve — relative to the record's own directory — to an existing file or directory. The separator in a path key is load-bearing: the key counts as path-shaped only when the path word is the whole key or follows an underscore (`log`, `log_dir`, `out_file`). A bare-suffix spelling (`logdir`, `logfile`, `basedir`, `netlistdir`) is malformed by convention (2AMLogic/sky130-io-ring#134) and silently unchecked — the checker never inspects such a key's value, so a dangling or absolute path under it passes CI. Passes trivially with no records.
- `klt signoff --attest 1 --check` on the item-1 envelope (`--attest` needs klt >= 0.8.0, hence the pin): re-hashes every source and netlist in `design/attest-inventory.json`. The re-netlist freshness commands are `local_only`, so CI does not re-run xschem; they run locally via `design/regen.sh --check`.
- `klt drc --check` on every `evidence/drc/*.json`: the input stream and deck still hash as recorded (cheap mode; the DRC is not re-run, so a stale report after a stream edit fails).
- `scripts/ci/check_drc_native_reports.py`: each of the four `evidence/drc-native/` reports exists, names the committed stream's SHA-256, the pinned `sky130A_mr.drc` hash and PDK revision, has `feol`, `beol` and `offgrid` on, holds no host path, and reads `coverage_unknown` with 0 items. A binding check only; the deck is not rerun.
- `klt lvs --check` on every `evidence/lvs/*.json` (cheap mode, like DRC: the input stream and netlist still hash as recorded), then a `--rerun` pass in an isolated venv pinned to the engine the reports record (`environment.engine_version`): each report's contents are re-derived from the committed streams and netlists, so a hand-edited or stale verdict fails.
- `scripts/ci/check_lvs_reports.py`: every LVS report compares `match`, its `counts.devices`, `body_verification.device_count` and `inspected_count` equal the per-stream expectations pinned in the checker (a silent change in what the compare covered fails), streams with devices read `verified` over a nonzero `inspected_count`, and only the zero-device streams read `unchecked`.
- `scripts/ci/check_prose_citations.py`: prose wrapped in `<!-- cite:begin source=... -->` / `<!-- cite:end -->` markers (the "What item 3 claims" paragraph above and `spec/klt-rule-coverage.md`'s "Reconciliation" section) must quote the evidence honestly — every `sha256:` token in a marked region is pinned to its role and matches the named source, and every `` `field` is N `` / `` `field` (N) `` count equals the source's value. A pin is written `` `dotted.path` is `sha256:...` `` on one line: the cited hash must equal the value at that JSON path in the source, so a current hash quoted in the wrong role (the input-stream hash where the deck hash belongs) fails. A bare hash fails even if the source contains it, so pin a passing mention or move it outside the region; a hash held only in a list or array in the source cannot be cited, because pins follow object keys. A region may also declare `requires=<field>,...`, the coverage fields it must count-cite; closing such a region without asserting each is a hard error, so an omitted citation — the half of #130 set-membership cannot see — fails too. The spec region requires its six asserted coverage fields; this region requires `rules_checked`, `rules_skipped` and `deck_scope` (`layers_in_stream_without_rules` appears above only as a quoted contents list, deliberately not asserted, so it must not be required). Fenced code blocks (three or more backticks or tildes) are inert: example syntax inside a fence opens no region, and hashes or counts inside a fence are illustrative, never asserted. A deliberate stale reference (the one unpinned hash allowed) carries an inline `<!-- cite:historical -->`, which fails the check if the hash it excuses is in fact current. Unmarked prose is never scanned, so the historical pins in the append-only record stay untouched.
- Re-grade with the pinned grader; `signoff-record.json` must match byte for byte.
- `layout/tests/test_ring.py` and `scripts/ci/check_layout_reproducible.py` (installs the pip `klayout` module, no PDK): the generator's spec/seam checks reject seeded defects, and a fresh regeneration of `layout/gds/` is byte-identical to what is committed and to the attestation's hashes.
- Item-10 attestation: `klt signoff --attest 10 --inventory signoff/attest/item10.json --check signoff/evidence/item10.json` must match (the hygiene files are unchanged since attested and the inventory's commands exit 0).
- `scripts/ci/check_append_only.py` (pull requests): files under a `record`/`records` directory inside `sim/` may be added, not modified, deleted or renamed (the evidence: `record.json`, logs, netlists). The harness and index files around the records (`sim/README.md`, each probe's `README.md` and `run.sh`, `sim/lib/*`, `sim/pdk.json`) stay modifiable.

## What CI does not check

- That any number in a record is correct, or that a record was produced by a real run.
- Simulation or ESD behaviour, or that a DRC report's rules are the right ones. T1 items 1, 2, 4, 9, 10 and 11 are `met`; item 3 is `unmet` / `partial_coverage`. Item 1 says schematics and freshness-checked netlists exist (CI does not re-netlist); item 2 says a stream exists and is reproducibly generated; item 3 is not met: the curated-deck ring report has no violations but is `clean_partial` (coverage above); item 4 says the ring's flat comparison against its reference netlist matches — CI re-derives the LVS reports and gates their `body_verification` and per-stream counts, and the body check reports one inspected total with no thick-oxide / thin-oxide split; item 9 says testbenches, a cold start and pins exist; item 10 says the README, license and CI exist and their commands run.
- Append-only on direct pushes to `main` (branch protection covers that), or records outside `sim/`.
- That the manifest's `evidence` is honest; the grader judges only what it cites.
