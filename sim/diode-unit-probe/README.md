# diode-unit-probe

Settles the **unit convention of the instance `area` / `perim` parameters** of
`sky130_fd_pr__diode_pd2nw_05v5` and `sky130_fd_pr__diode_pw2nd_05v5`
(2AMLogic/sky130-io-ring#107), so that G1 sizing (decision 0004) has a defined
starting point. PR #105's `sim/diode-probe/` deliberately declined to infer
the unit; this probe settles it by measurement. The 11 V card
`sky130_fd_pr__diode_pd2nw_11v0`, which the GPIO pad diodes carry since #340,
is measured the same way ("The 11 V card" below).

`tt` corner, 27 C, plus a companion deck at 30 C (the cards' own `tref`).
Two ngspice processes, each a single-corner run of operating points only — no
corners, no Monte Carlo, no parallel jobs. No device is resized and no ESD
rating is stated anywhere.

```sh
bash sim/diode-unit-probe/run.sh /tmp/x     # ~10 s; default OUTDIR sim/diode-unit-probe/record
diff -r sim/diode-unit-probe/record /tmp/x  # differs only in the cards_* field names, units_comment and tools
```

The committed record predates the corrected `cards_*` field names and the
qualified `units_comment` (erratum below), so those lines always differ, and
`tools` reports the installed versions; no measured value differs when the
tool versions match.

`run.sh` refuses to overwrite an existing output directory.

## The 11 V card (2026-12-25, #340)

Since #340 the GPIO pad diodes `XDP` and `XDLP` are netlisted as
`sky130_fd_pr__diode_pd2nw_11v0`, because their n-well sits under `hvi` and
the deck extracts that construction as the 11 V device. A model change
invalidates the unit statement for that card until it is measured, so the
same method was run on it: `run.sh` takes the pd2nw card as a second argument
and refuses a card with no conclusion on record.

```sh
bash sim/diode-unit-probe/run.sh /tmp/x sky130_fd_pr__diode_pd2nw_11v0   # record-pd2nw-11v0/
```

`record-pd2nw-11v0/` is that run. `record/` and the `main` tree reproduce each
other (checked 2026-12-25: byte-identical apart from the erratum below), so
the `record/` column below is the 5.5 V card measured the same way on the same
host. The `pw2nd` rows are the same card in both records and are bit-identical.

| coefficient | 5.5 V card | 11 V card | What the ratio is |
|---|---|---|---|
| `cj_eff` (27 C) | 7.380e-16 F/unit, × 0.9963 | 7.793e-16 F/unit, × 1.0050 | the tt `ajunction_mult` of the family each card names: 0.99626 (`pfet_01v8`), 1.0050 (`pfet_g5v0d10v5`) |
| `cjsw_eff` (27 C) | 9.889e-17 F/unit, × 1.0009 | 9.961e-17 F/unit, × 1.0090 | the tt `pjunction_mult` of the same family: 1.0009, 1.0090 |
| `cj_eff`, `cjsw_eff` (30 C) | × 1.0000, × 1.0020 | × 1.0079, × 1.0091 | the multiplier times three degrees of the card's own temperature coefficients |
| `js_eff` (30 C) | 2.151e-17 A/unit, × 1.0010 | 2.148e-17 A/unit, × 1.0000 | raw card figure, per instance unit |
| `jsw_eff` (30 C) | 8.015e-16 A/unit, × 0.9969 | 4.020e-18 A/unit, × 1.0000 | raw card figure, per instance unit |
| `js_eff`, `jsw_eff` (27 C) | × 0.7175, × 0.6339 | × 0.6924, × 0.6058 | the temperature artifact of running 3 C below `tref`; larger here because `xti` is 10.0 against 5.2 |

**The instance `area` is um^2 and `perim` is um for the 11 V card.** The 11 V
card carries the same pre-scaling as the 5.5 V card (`cj` × 1e-12, `cjsw` ×
1e-6, `ik` / 1e-12; `js`, `jsw`, `rs` with no factor), and the measured
per-unit coefficients land on it: under the refuted C3 reading each would be
1e12 times off. The forced-current anchors at 1.33333 A fit
`V = n*Vt*ln(I/isat + 1) + I*rs/area` with `isat = js*area + jsw*perim` to
4e-4 % at 30 C (1.41783 V measured against 1.417832 V at `a=2500 p=200`;
1.04783 against 1.047834 V at `a=25000 p=2000`; 0.204439 against 0.204439 V
at `a=2e14 p=6e7`), so the current is linear in instance area for this card
too. The `perim=` / `pj=` alias reads back `perim = 1` on the `pj=` instance
as before.

What differs is the physics, not the unit. `jsw` is 4.02e-18 against
8.04e-16, so the sidewall no longer dominates a small diode's saturation
current: at the design placeholders `isat` is 4.54e-15 A for `XDP`
(`area=200 perim=60`) against 5.25e-14 A, and 2.71e-16 A for `XDLP`
(`area=10 perim=14`) against 1.15e-14 A. `cj` is 4.7 % higher and `cjsw`
about equal; near 0 V the `a=2500 p=200` instance holds 1.968 pF against
1.865 pF.

## Conclusion

**The instance `area` is um^2 and `perim` is um.** With `area=2500 perim=200`
the device is a plausible pad diode (1.0 pF at the 3.3 V rail, 1.37 V forward
drop at the ESD.2 peak current).

*Historical frame for the large-area examples below:* when this probe ran
(before PR #123 / #116), the design netlists carried C3-scaled placeholders of
`area=2e14 perim=6e7` (pad pair) and `area=1e13 perim=1.4e7` (local pair).
Under the settled um^2 / um unit those pre-PR #123 inputs instantiated a
**2e14 um^2 = 200 m^2** pad diode and a 1e13 um^2 local diode — ~11 to 12
orders of magnitude above any plausible pad diode. PR #123 reconciled the
netlists and layout generator to the settled unit, leaving a **200 um^2** pad
placeholder (`area=200 perim=60`) while gate G1 sizing remains open; see
[`design/README.md`](../../design/README.md) for present geometry.

All three candidate conventions are disposed of explicitly:

| Candidate | Meaning | Verdict |
|---|---|---|
| C1 | instance value is um^2 / um | **confirmed** (both paths, both models) |
| C2 | instance value is m^2 / m — the cards' literal `; Units:` comments | numerically indistinguishable from C1 at the same instance values, but **refuted on physical consistency**: under C2 the measured capacitance density would be 1e12 times below the cards' own stated F/m^2 figure, and one instance unit would be 1 m^2 of diode |
| C3 | instance value is um^2 x 1e12 / um x 1e6 — the reading `design/README.md` recorded before this probe | **refuted by a factor 1e12 on BOTH paths**: the measured per-unit coefficients are 1e12 times the C3 prediction, on the capacitance path and the current path alike |

## Method

Instantiate each model at known instance values, then read **ngspice's own
output** — junction capacitance `@d<name>[cd]`, device current
`@d<name>[id]`, and the node voltage under a forced 1.33333 A (the ESD.2 peak
current, 2000 V / 1500 ohm) — and compare the per-unit coefficients against
the model cards under each candidate.

The per-unit coefficients are extracted by **differences between instances**,
which cancels the second (area or perimeter) term and any bias derating
exactly, and needs no corner-multiplier evaluation:

- `cj_eff  = (cd(area=10, perim=1) - cd(area=1, perim=1)) / 9`
- `cjsw_eff = (cd(area=1, perim=10) - cd(area=1, perim=1)) / 9`
- implied saturation current at 0.6 V forward: `s_i = id / exp(0.6/(n*Vt))`,
  then `js_eff = (s2-s1)/9`, `jsw_eff = (s3-s1)/9`

Instance matrix: `a=1 p=1`, `a=10 p=1`, `a=1 p=10`, `a=1 pj=1` (the
`perim=`/`pj=` alias check), and `a=2500 p=200` (realistic scale). Anchors at
the forced current: `a=2500 p=200`, `a=25000 p=2000` (1x and 10x — the
linearity-in-area check at high current), and `a=2e14 p=6e7` (the pre-PR #123
pad-diode placeholder). Both models (`pd2nw`, `pw2nd`) get the full set.

## Why the forward point is 0.6 V: the GMIN floor

ngspice's default `GMIN = 1e-12 S` conductance is in parallel with every
junction. At a raw diode with `js`-scale saturation current, the floor's
`GMIN*V` dominates below ~0.4 V — and below that, current is **not linear in
instance area**. The deck records the low-bias rows as a measured
demonstration of exactly that, not as results (27 C, `pd2nw`):

| bias | measured id (a=1,p=1) | hand, junction only | ratio | hand + GMIN*V | ratio | id(a=10)/id(a=1) |
|---|---|---|---|---|---|---|
| 0.2 V | 3.525e-13 A | 1.524e-13 A | 2.3x | 3.524e-13 A | 1.000 | **1.114** (not 10) |
| 0.3 V | 2.908e-12 A | 2.608e-12 A | 1.1x | 2.908e-12 A | 1.000 | 1.236 |
| 0.4 V | 4.488e-11 A | 4.447e-11 A | 1.0x | 4.487e-11 A | 1.000 | 1.261 |

(A hand formula with only the junction term cannot reproduce the measured
current at 0.2 V; adding `GMIN*V` reproduces it exactly. `pw2nd` shows the
same effect more weakly because its `js` is 128x larger, so its junction term
stays above the floor further down.) **A low-bias operating point cannot
settle this unit question**; the 0.6 V primary point sits far above the floor.

## Results (tt, 27 C; the 30 C companion where stated)

### Capacitance path — `cj` / `cjsw` (cards pre-scale these: `*1e-12`, `*1e-6`)

Measured per-unit coefficient vs the card's pre-scaled figure:

| coefficient | pd2nw | ratio to card | pw2nd | ratio to card |
|---|---|---|---|---|
| `cj_eff` (27 C) | 7.380191e-16 F/unit | 0.9963 | 1.339747e-15 F/unit | 0.9954 |
| `cjsw_eff` (27 C) | 9.888911e-17 F/unit | 1.0009 | 3.673556e-17 F/unit | 1.0204 |
| `cj_eff` (30 C) | 7.407660e-16 F/unit | 1.0000 | 1.342937e-15 F/unit | 0.9978 |
| `cjsw_eff` (30 C) | 9.899933e-17 F/unit | 1.0020 | 3.673667e-17 F/unit | 1.0204 |

The measured coefficients equal the pre-scaled card figures to ~2% — and are
**1e12 times the C3 prediction** (7.4079e-28 F/unit for pd2nw's `cj`). The
derating check agrees: at 3.3 V reverse the measured `cd` of the `a=1 p=1`
device is 0.997x the hand value
`cj_ps*(1+3.3/pb)^-mj + cjsw_ps*(1+3.3/php)^-mjsw` for both models.

Only under C1 (instance = um^2) is the card's `; Units: farad/meter^2`
comment physically true post-conversion: measured `cj_eff` per 1e-12 m^2
gives back the comment's 0.00074079 F/m^2 (x1.0000 at 30 C). Under C2 the
same measurement would have to mean 7.4079e-16 F/m^2 — the comment's figure
divided by 1e12.

### Current path — `js` / `jsw` (cards pre-scale nothing here)

Measured per-unit coefficient vs the card's raw figure:

| coefficient | pd2nw | ratio to card | pw2nd | ratio to card |
|---|---|---|---|---|
| `js_eff` (27 C) | 1.541477e-17 A/unit | 0.7175 | 1.977586e-15 A/unit | 0.7191 |
| `jsw_eff` (27 C) | 5.096842e-16 A/unit | 0.6339 | 3.877480e-16 A/unit | 0.6462 |
| `js_eff` (30 C) | 2.150535e-17 A/unit | 1.0010 | 2.738704e-15 A/unit | 0.9959 |
| `jsw_eff` (30 C) | 8.015139e-16 A/unit | 0.9969 | 5.892806e-16 A/unit | 0.9821 |

At the cards' own `tref = 30` the raw figures apply **per instance unit** to
within 0.2-1.8% for both models and both coefficients. At 27 C the ratio is
0.63-0.72 — a temperature artifact (the cards' `eg`/`xti`/`tref = 30`
temperature scaling of the saturation current, run 3 C below the reference),
**common to every candidate hypothesis, and far too small to restore any
1e12 factor**. The companion deck exists precisely to show that.

The forced-current anchors confirm the whole form, at the ESD.2 peak
1.33333 A, against
`V = n*Vt*ln(I/isat + 1) + I*rs/area` with `isat = js*area + jsw*perim`
(raw application) and `rs` scaled by the instance area:

| instance | pd2nw meas / hand (27 C) | rel | pd2nw meas / hand (30 C) | rel |
|---|---|---|---|---|
| a=2500 p=200 | 1.37354 / 1.35866 V | +1.1% | 1.36905 / 1.36905 V | +2.8e-6 |
| a=25000 p=2000 | 1.00435 / 0.989478 V | +1.5% | 0.999048 / 0.999048 V | -4.3e-7 |
| a=2e14 p=6e7 | 0.214112 / 0.202416 V | +5.8% | 0.204439 / 0.204439 V | +2.7e-8 |

`pw2nd` at 30 C: 1.40041 / 1.40039 V (+1.7e-5), 0.85175 / 0.851743 (+7.7e-6),
0.0415697 / 0.0415697 (-1.8e-7). The 10x-area anchor pair shifts by exactly
the predicted amount (isat x10 and rs /10), so current **is linear in
instance area** at high current for both models. At the pre-PR #123
placeholder `a=2e14`: `isat` = 4.30 mA (`pd2nw`) / **0.550 A** (`pw2nd`) —
reproducing `sim/diode-probe`'s recorded figures and explaining its "below the
turn-on of a silicon junction" drops as pure placeholder scaling, under the
settled unit.

### The `perim=` / `pj=` alias — asserted, not assumed

The `a=1 pj=1` and `a=1 perim=1` instances return **bit-identical** `cd` and
`id` at every recorded bias in both decks, and both report `perim = 1` from
the device's own readback (`@d<name>[perim]`). The repo's `perim=` spelling
reaches the device.

## What the cards' `; Units:` comments actually describe

The card pre-scaling is **not uniform**, which is why the two paths were
checked separately:

| parameter | card figure (pd2nw) | on-card factor | comment says | effective with instance um^2/um |
|---|---|---|---|---|
| `cj` | 0.00074079 x 1e-12 | *1e-12 | farad/meter^2 | F/**um^2** — comment describes the pre-conversion source unit |
| `cjsw` | 9.88e-011 x 1e-6 | *1e-6 | farad/meter | F/**um** — same |
| `ik` | 4.76e-008/1e-12 | /1e-12 | amper/meter^2 | A/**um^2** — same |
| `js` | 2.1483e-017 | **none** | amper/meter^2 | applied raw per instance unit = A/**um^2**; comment describes units the simulator never converts |
| `jsw` | 8.04e-016 | **none** | amper/meter | applied raw per instance unit = A/**um**; same |
| `rs` | 600 | **none** | ohm (ohm/meter^2 if area defined) | applied as 600/area per instance unit = ohm x um^2; the anchors fit it to 0.003% |

So: for `cj` / `cjsw` / `ik` the meter comments are the *source* units that
the on-card factor converts from; for `js` / `jsw` / `rs` there is no
conversion and the meter comments do **not** describe the units the instance
numbers are in. `sim/diode-probe`'s `model_limits_*` lines (`js*area`,
`ik*area`) were already computing the correct per-instance-unit arithmetic;
this probe supplies the unit those numbers are in.

Cross-check against the PDK's own usage: its FET subcircuits instantiate
`diode_pw2nd_05v5` with `area=8.7 pj=60.58` for a `w=60u` device
(`sky130_fd_pr__nfet_20v0_iso__subcircuit.pm3.spice`) — 8.7 um^2 / 60.58 um,
physically sensible only under C1. (The `res_generic_nd__hv`
`area='w*l*0.5'` usage that once looked like counter-evidence is a different
wrapper whose `w`/`l` are themselves in um.)

## Context rows (what the pre-PR #123 placeholders meant; nothing is resized)

| instance (probe input) | cd at ~0 V | forward drop at 1.33333 A |
|---|---|---|
| `pd2nw a=2500 p=200` (plausible scale) | 1.865 pF | 1.374 V (27 C) |
| `pw2nd a=2500 p=200` | 3.357 pF | 1.403 V (27 C) |
| `pd2nw a=2e14 p=6e7` (pre-PR #123 placeholder) | **0.1476 F** | **0.214 V** |
| `pw2nd a=2e14 p=6e7` | **0.268 F** | **0.0492 V** |

The pre-PR #123 placeholder rows reproduce `sim/diode-probe`'s recorded 0.0793 F
(`pd2nw` at the 3.3 V rail, i.e. this 0.1476 F derated) and 0.2679 F
(`pw2nd`) junction capacitances and the 0.2014 V / 0.0492 V forced-current
drops: those numbers are the behaviour of a 2e14 um^2 = 200 m^2 device, not
of anything buildable. At `a=2500 p=200` the same model gives 1.0 pF at the
3.3 V rail and a normal junction forward drop. **This table records what the
pre-PR #123 placeholder meant, not a sizing proposal** — sizing is gate G1 /
decision 0004, and every number here is single-corner (`tt`) at that.

## What this does not show

Not a corner or temperature result: `tt` at 27 C (plus the 30 C
`tref`-reference deck for the unit question itself). No ESD rating and no
sizing recommendation — the 2500/200 rows exist to show the unit produces
physically sensible devices, nothing more. Not an assertion about the
*drawn* layout — see [`design/README.md`](../../design/README.md) for present
geometry. `sim/diode-probe/` was not touched (the `sim/` tree is append-only;
this probe is a new directory).

## Notes on the record

- `record/record.json` carries both decks as runs: `main_tt27` and
  `tref30_check`, `all_converged: true`, `errors` empty. The only simulator
  message is the known benign warning already documented in
  `sim/diode-probe` ("IKR too small - model effect disabled", the cards'
  `ikr = 0`).
- The low-bias rows (0.2 / 0.3 / 0.4 V) are recorded with the junction-only
  and junction+GMIN hand values in the table above; in the record they are
  raw `id_A` rows (`fwd_*`), and `cap_*` rows carry `cd_F`. The
  current-sourced instances rest at ~0 V during the capacitance stages
  (forced current still 0 A), so their `cd` rows are labelled
  `bias_source=0A_current_source` rather than inheriting the stage bias.
- `record/netlists/probe_tt27.sp` and `probe_tref30.sp` are the generated
  decks with `$PDK_ROOT` in place of absolute paths;
  `record/logs/*.log` are scrubbed the same way. Nothing in `record/`
  contains an absolute path.
- `tools.ngspice` in the record is the version this host ran (47);
  `tools.ciel` is `unavailable`, as in `sim/clamp-probe` and
  `sim/diode-probe`. The committed log needed `git add -f` (blanket `*.log`
  gitignore; tracked for removal by #106).
- `sim/README.md`'s probe index carries this probe's row (added when the
  #109 guard carve-out landed, which also made this README and the harness
  index editable again; only `record/` stays append-only).

### Erratum — three record field names assert the refuted C2 reading

`record/record.json` is append-only evidence, so its field names stand
uncorrected — and three of them state exactly the C2 reading (instance values
in m^2 / m, the cards' literal `; Units:` comments) that the Conclusion and
the table above refute:

- `cj_card_F_per_m2` (= `7.4079e-16` pd2nw / `1.3459e-15` pw2nd) and
  `cjsw_card_F_per_m` (= `9.88e-17` / `3.6001e-17`) carry `_per_m2` / `_per_m`
  suffixes, but the numbers they hold are the **post-conversion per-um^2 /
  per-um** values — the same figures as their `cj_prescaled` / `cjsw_prescaled`
  neighbours, not the cards' source-domain `0.00074079` F/m^2 and
  `9.88e-011` F/m. A reader who trusts the suffix gets the refuted C2 unit
  back. The correct reading of these figures is the table in ["What the cards'
  `; Units:` comments actually describe"](#what-the-cards--units-comments-actually-describe)
  above.
- `units_comment` restates the cards' `; Units:` text bare —
  `cj_farad_per_meter^2_cjsw_farad_per_meter_...` — with no
  "pre-conversion source units" qualifier, contradicting the record's own
  `conclusion`, which states the comments "describe pre-conversion source
  units, not the units the instance numbers are in".

Neither defect touches any measured number or the settled unit (C1); the
record's `conclusion` string is correct. The convention that prevents the
shape in future records is R1/R2 in `sim/README.md` ("Record field
conventions"), enforced by `scripts/ci/check_evidence_format.py` with this
record grandfathered.

`run.sh` now emits the corrected names: `cj_prescaled_F_per_um2` and
`cjsw_prescaled_F_per_um`, one key per figure, and `units_comment` prefixed
`pre-conversion_source_units_`. A fresh run's record therefore passes
`check_evidence_format.py` without the grandfather; `scripts/ci/test_checkers.py`
runs the emitted card line through the parser and the checker on every CI run.
Only the committed `record/` keeps the old names, which is why the grandfather
entry stays.
