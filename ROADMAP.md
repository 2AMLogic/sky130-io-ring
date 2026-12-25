# Roadmap

An I/O ring on SkyWater sky130 (a bidirectional GPIO pad, I/O-supply and
core-supply pads with their ESD clamps, corner and filler cells, closed into a
demonstration ring around an empty core), drawn by a generator and checked
with klayout-tools (`klt`), xschem and ngspice. It exists to stress the rule
surface a core block never meets (thick-oxide devices, guard rings, latch-up
spacing, ESD path sizing, ring-rail continuity) and to be the master for its
port, `gf180-io-ring` ([`README.md`](README.md)). The deliverable it is driving
toward is all 11 items of the klayout-tools T1 checklist graded `met` in
[`signoff/signoff-record.json`](signoff/signoff-record.json); the next rung is
a ratified spec, which the four unmet items are ordered behind.

Status as of 2026-12-21, `main` @ `9f40317`. Tracker read 2026-12-21.
The verdict of record is [`signoff/signoff-record.json`](signoff/signoff-record.json);
this file explains it and orders the work, and never overrides it.

## Where it stands

The committed record, graded by klt 0.9.1, reads **7 of 11 T1 items met**, the
same count as at the last pin (2026-11-15):

| Item | Status | Evidence |
|---|---|---|
| 1 Design sources | met | xschem sources and derived netlists under `design/`, `signoff/evidence/item1.json` (#30) |
| 2 Layout | met | generated streams in `layout/gds/`, byte-reproducible in CI, `signoff/evidence/layout-attestation.json` (#31) |
| 3 DRC clean | met | `signoff/evidence/drc/ring.json`, clean against the curated `sky130` deck only (#32) |
| 4 LVS clean | met | `signoff/evidence/lvs/ring.json`, flat `match` (#33, #44); report contents are CI-gated and re-derived (#112) |
| 5 Corner verification vs a ratified spec | unmet, `no_evidence` | spec is not ratified (#2) |
| 6 Monte Carlo for statistical rows | unmet, `no_evidence` | waits on #2 |
| 7 Post-layout verification | unmet, `no_evidence` | waits on #2; one exploratory probe exists (#288) |
| 8 Characterization report | unmet, `no_evidence` | waits on #2 |
| 9 Testbenches shipped | met | `signoff/evidence/item9.json` (#34) |
| 10 Repo hygiene | met | `signoff/evidence/item10.json` (#35) |
| 11 Power delivery (structural) | met | `signoff/evidence/erc/ring.json` plus the ring LVS report (#36) |

Items 5 to 8 are `no_evidence` in the record; the "waits on #2" reasons are
this file's ordering, not the record's grading. What "met" does and does not
cover is stated in [`signoff/README.md`](signoff/README.md). In short:

- DRC is clean on the deck's modeled rules. Latch-up distance, guard-ring
  construction and ESD rules are **not checked by any klt sky130 deck**, and
  the thick-oxide marker width / spacing rules exist only in the PDK's native
  KLayout deck. That deck has been run on the ring, `gpio`, `vddio` and `vdd`:
  no items, status `coverage_unknown`, which is not `clean`
  ([`signoff/README.md`](signoff/README.md), "Regenerate the native-deck DRC
  reports"; [`spec/klt-rule-coverage.md`](spec/klt-rule-coverage.md)).
- LVS is a flat comparison. The GPIO resistor's geometry is not compared and
  its `R` is a placeholder. With klt 0.9.1 the `vddio` body check reads
  `verified` even though it inspected no thick-oxide MOS bodies. The fix for
  klayout-tools#5749 checks flavoured MOS classes and reports an empty
  inspection as `unchecked`.
  [klayout-tools PR #5979](https://github.com/2AMLogic/klayout-tools/pull/5979)
- Report regeneration already pins KLayout to 0.30.13 alongside klt 0.9.1.
  The upstream engine mismatch warning now prints the command to pin the
  engine (klayout-tools#5601). [Local regeneration commands](signoff/README.md) ·
  [klayout-tools PR #6109](https://github.com/2AMLogic/klayout-tools/pull/6109)
- The spec ([`spec/io-ring.md`](spec/io-ring.md), 58 rows, five decision
  records in [`spec/decisions/`](spec/decisions/)) is **proposed, not
  ratified**. Nine gates G1 to G9 remain the list of record in
  [`spec/review-2026-10.md`](spec/review-2026-10.md) section 5.
- The analog results are nine single-corner records under
  [`sim/`](sim/README.md): a PDK smoke and eight `kind: probe` records from
  seven probes. None is item-5 evidence.

Landed since the last pin, all as probes or fixes, none moving the count:

- **G6 follow-up** (#178, `sim/clamp-trigger-probe/`): the false trigger stops
  between 7.25 and 7.5 us of supply rise for the I/O clamp and between 5.75
  and 6 us for the core clamp, on round probe thresholds; settled leakage
  reported. It proposes no rise-time requirement.
- **First GPIO bench** (#177, `sim/gpio-probe/`), and the pull-up resize it
  prompted (#181): about 98 kohm before, about 40 kohm after, against the
  proposed 20 to 60 kohm of GE.10, at one corner.
- **Single-cell post-layout extraction** (#288, `sim/gpio-extract-probe/`):
  the binder, pin-map rejection and body-tie audit in `sim/lib/pex_bind.py`.
  The probe recorded unbound diode cards in the raw klt 0.9.1 extract and used
  the local binder for simulation. It does not supply item-7 evidence. Upstream
  fixed diode binding (klayout-tools#9882) on December 13.
  [klayout-tools PR #9885](https://github.com/2AMLogic/klayout-tools/pull/9885)
- **Tap n-well enclosure** at the abutment edges of the corner and edge cells
  (#270, #273), a rule the pinned deck does not carry.
- **Decision record 0005**, simulation-record integrity (operator ruling
  recorded on #100), plus the README corrections (#90, #92, #93) and the T1
  tracker's closure (#3).

## Now

The tracker has no dispatchable issue today; everything open waits on one of
the two steps below.

1. **Get both key reviews onto the ratification-scope PR.** PR #27 maps all
   five records, with 41 rows in scope and 18 held out. Those 18 include
   PVT.1 to PVT.5. The probe answered G2 by showing that the skew corners
   select distinct models for the 5 V devices. The operator still needs to
   decide whether to adopt the proposed 75-corner set
   and update [record 0003](spec/decisions/0003-pvt-corner-set.md) with the
   probe finding at ratification. [PVT row disposition on PR #27](https://github.com/2AMLogic/sky130-io-ring/blob/b092246d58a50a8a4584499320fa57331b653a30/spec/ratification-scope.md#L81-L103)

   PR #27's document findings are resolved at head `b092246`, but the EE-key
   and market-key reviews on file cover an older head, so both read missing.
   It is held on `loom:operator` for the independent,
   non-author reviews to be arranged. Issue #24. A new push to that branch
   moves the head and the reviews read missing again, which is why #191 is
   parked behind it.
2. **File the nine gates as one issue each.** The operator ruled on #2
   (2026-12-06) to split G1 to G9 into one `loom:triage` issue per gate, linked
   from #2, with #2 kept as the ratification tracker. None is filed yet. Done
   when each gate in review section 5 has an issue naming its closing
   evidence. For G2, cite the [completed skew probe](sim/corner-skew-probe/README.md)
   from issue #94.

## Next

- **Ratification, record by record** (#2). Under the same ruling each decision
  record comes back for the operator's ratification individually as its gates
  close, at a head carrying current key approval. Unparks #7.
- **Tighten the hold-out rule sentence** in `spec/ratification-scope.md` so it
  generates its own list (#191). No row moves. Rides the next change to that
  file after PR #27 lands.
- **Item 5, corner verification.** The path simulations P1 to P9 and any
  corner set are "not before ratification of 0004" (review section 7). Done
  when a corner-matrix record covers every ratified row with per-row pass/fail
  and item 5 reads `met`. The measurement deck `sim/lib/gpio_measurements.sp`
  is written to be reused unchanged.
- **Pad timing parameters** (#7): a decision record on adopting them, the
  named rows in `spec/io-ring.md`, and the corner runs that reuse the deck.
  Parked on #2.
- **Items 6, 7, 8** follow item 5: Monte Carlo for whichever ratified rows are
  statistical, a `klt pex` report over the full corner matrix, and one
  aggregated characterization report.

## Later

- **Regenerate the ten DRC reports when the klt pin moves** past
  klayout-tools#9037, so `tap.enclosed.nwell.1` is committed evidence and not
  an out-of-band measurement ([`signoff/README.md`](signoff/README.md)). A pin
  bump regenerates the record in the same PR.
- **Clamp trigger constant and sizing** (G5, G6): 1 us against the foundry
  clamp's documented 2 us, now with measured transition brackets.
- **5.5 V pad tolerance** (SUP.1 stretch, G3, #298). A topology is proposed in
  [decision 0002](spec/decisions/0002-supplies-and-device-flavors.md): a separate
  input / open-drain pad that stays within the G1 model ranges at one DC corner
  ([probe](sim/pad-tolerance-probe/README.md)). It cannot drive high, and the
  drawn GPIO stays outside those ranges at 5.5 V. Next is ESD sizing (G5, #300):
  its diode string adds three diode drops to the pad-to-VSS path.
- **Thick-oxide marker rules** (`hvi.*`, `hvntm.*`): checkable only through
  `klt drc --engine klayout`. The run is reproducible on a host with the PDK
  and its reports are committed (`signoff/evidence/drc-native/`); CI has no PDK
  and checks only that they match the streams. Rerunning the deck in CI would
  need the PDK and a `klayout` application there.
- **The rest of the maturity ladder** in the README: shuttle seat, then
  measured silicon. `measurements/` is empty until tape-out.

## Blocked and waiting

- **#2, spec ratification**: an operator step after the key reviews. Every
  unmet T1 item waits on it.
- **PR #27 / #24**: the two independent key reviews of the current head.
- **G4, G9**: need foundry or standards documents read by a person (the
  latch-up section, and a source for LU.3 or its deletion; JS-001 and JESD78
  text).
- **G7, bond-pad opening and pitch**: needs a shuttle's pad rule; none is
  selected. The drawn 55 um opening is provisional.
- **G8, latch-up and ESD rule coverage upstream**: the disposition is recorded
  (review section 11). klayout-tools #3802, #3803 and #3804 are closed by
  narrower changes; the remaining checker gap is tracked at
  [klayout-tools #10385](https://github.com/2AMLogic/klayout-tools/issues/10385),
  and SIGN.1 and SIGN.5 keep reading those classes "not checked" until a klt
  deck changes.

## Not planned

- The core, the package and bond-wire modelling ([`README.md`](README.md),
  Scope).
- Any ESD rating claim before measured silicon. Simulated clamp behaviour is
  a model figure, never a rating.
- Wrapping, re-tiling or copying the geometry of the foundry `sky130_fd_io`
  library; it is the reference and comparison ([`CLAUDE.md`](CLAUDE.md)).
- Relaxing a spec row to make a result pass.

## Open direction questions

1. G7: which shuttle's pad rule fixes the bond-pad opening and pitch? None is
   selected, and CELL.2 and CELL.4 are held out until one is.
2. G6: what supply rise time must the ring tolerate, and is a clamp held on
   after the pulse acceptable? The follow-up probe measured the transition and
   deliberately proposes no requirement.
3. While ratification waits on the key reviews, is there agent work beyond
   filing the nine gate issues that may start, or does the tracker stay empty?
