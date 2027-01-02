# Ratification scope for issue #2

**Status: preparation only. Nothing is ratified by this file, by its author, or
by the key reviewers.** The operator ratifies (2am#5864, ruling 2026-10-22).
This inventory and gate map give the EE-key and market-key reviewers a fixed
scope. Under the operator's 2026-12-06 ruling on #2 (option `b`), each decision
record comes back for ratification individually as its gates close. #2 stays
open as the ratification tracker. This file changes no row value, no
`spec/io-ring.json` status and no decision-record Status line.

It was re-derived on 2026-12-25 from `main` at `5dd9135`
([operator ruling on PR #27](https://github.com/2AMLogic/sky130-io-ring/pull/27),
same date): `spec/io-ring.json` (58 rows), section 5 of
[`review-2026-10.md`](review-2026-10.md#5-gates-that-remain-and-the-evidence-that-closes-each)
and the five decision records. It replaces the 2026-12-10 inventory. The
October key reviews covered an earlier version (`96026fe`), not this one.

## Gates

| Gate | State on `main` | Rows it holds here |
|---|---|---|
| G1, stress limit (#296) | Answered: model validity ranges adopted as the only limit | none |
| G2, 5 V corner skew (#297) | Answered; the operator adopted the 75-corner set | none |
| G3, 5.5 V pad (#298) | Answered for a separate input / open-drain pad; unratified | none |
| G4, latch-up and guard rings (#299) | **Open**: a named person has to read the DRM and rule on the dispositions | LU.1, LU.2, LU.4, SIGN.3 |
| G5, ESD path and clamp sizing (#300) | **Open** | CELL.5, ESD.3, ESD.4, ESD.5 |
| G6, clamp trigger (#301) | Closed as provisional (2026-12-24); four pulse rows moved to G5 | none |
| G7, pad opening and pitch (#302) | **Open**: no shuttle selected | CELL.2, CELL.4 |
| G8, tool coverage (#303) | Disposition recorded; a tool gap, not a value to ratify | none |
| G9, HBM and latch-up test standards (#304) | **Open** | ESD.2, LU.5 |

## Decision record gate map

All five records are *Proposed*. "Eligible" means that this inventory holds no
row of the record; key review and the operator's ruling are still required.

| Record | Rows it governs | Rows held (gate) | Next eligible for ratification |
|---|---|---|---|
| `decisions/0001-draw-vs-adopt.md` | No row range; decided before every other row (cell set and geometry) | none | Eligible; the operator decides when |
| `decisions/0002-supplies-and-device-flavors.md` | SUP.1 to SUP.6 | none | Eligible; see the SUP flags below. Its "Gate G3" topology and the ESD.3 stretch value also await key review, and ESD.3 itself is held |
| `decisions/0003-pvt-corner-set.md` | PVT.1 to PVT.5 | none | Eligible; see the PVT flags below |
| `decisions/0004-esd-network-topology.md` | ESD.1 to ESD.10 | ESD.2 (G9); ESD.3, ESD.4, ESD.5 (G5) | When G5 and G9 close, or the operator rules those four rows held out of the record |
| `decisions/0005-sim-record-integrity.md` | SIGN.6 | none | Eligible; the operator decides when |

**Ordering conflict on record 0004, for the operator.** It waits on G5 here, but
G5 (#300) asks for path results P1 to P9 only *after* record 0004 is ratified
([review section 7](review-2026-10.md#7-bounded-validation-and-resource-plan),
item 3) and spend is authorised. The two cannot both be satisfied as written.
Ratifying the record's topology with the four rows above held out would break
the loop; that is the operator's choice, not this file's.

## Rule used to hold a row out

A row is **held out** when a gate that is still open is tied to it in one of
these ways:

1. section 3 or section 5 of `spec/review-2026-10.md` names the row id;
2. the row's own text names the gate;
3. the gate's text in section 5 names the row's parameter (CELL.2: "pitch";
   ESD.3: "series resistance, local clamp"; ESD.4 and ESD.5: "clamp width";
   CELL.5: "rail width"; LU.1: "guard-ring construction"); or
4. the row's rationale adopts a held row's rationale by reference (ESD.5:
   "As ESD.4").

A closed or answered gate holds nothing, even where a row's text still cites
it. A row the review calls "provisional" without tying it to an open gate is
**in scope** as a design target. The list is a floor: it does not say that every
other row is settled.

## In scope (46 rows)

- **SUP** (6): SUP.1, SUP.2, SUP.3, SUP.4, SUP.5, SUP.6
- **GF** (8): GF.1, GF.2, GF.3, GF.4, GF.5, GF.6, GF.7, GF.8
- **GE** (10): GE.1, GE.2, GE.3, GE.4, GE.5, GE.6, GE.7, GE.8, GE.9, GE.10
- **CELL** (6): CELL.1, CELL.3, CELL.6, CELL.7, CELL.8, CELL.9
- **ESD** (6): ESD.1, ESD.6, ESD.7, ESD.8, ESD.9, ESD.10
- **PVT** (5): PVT.1, PVT.2, PVT.3, PVT.4, PVT.5
- **SIGN** (5): SIGN.1, SIGN.2, SIGN.4, SIGN.5, SIGN.6

No LU row is in scope.

## Held out (12 rows)

| Row | Gate | Basis |
|---|---|---|
| CELL.2 | G7 | §5 G7 names "Bond-pad opening, pitch". The 60 µm stretch also leaves about 5 µm between openings at CELL.4's >= 55 µm |
| CELL.4 | G7 | §3 "Open": the bond-pad opening depends on the shuttle / package |
| CELL.5 | G5 | §3: rail widths are sized against an ESD peak current not yet computed |
| ESD.2 | G9 | §5 G9: HBM network values need the standard text |
| ESD.3 | G5 | §5 G5: series resistance and local clamp are unsized (G1, which its text cites, is answered) |
| ESD.4 | G5 | §5 G5: clamp width is unsized. G6 is closed as provisional; its four pulse rows are G5 sizing (§12.3) |
| ESD.5 | G5 | Rationale is "As ESD.4"; the core clamp's two pulse rows are G5 sizing too |
| LU.1 | G4 | §5 G4 asks about guard-ring construction; §10.4 puts an LU.1 disposition to the DRM reviewer |
| LU.2 | G4 | 6 µm is taken from the published layer table; the DRM text is unread |
| LU.4 | G4 | §5 G4 names the identifiers added to LU.4; the reviewer has not ruled |
| LU.5 | G9 | §5 G9: the latch-up test needs the standard text |
| SIGN.3 | G4 | §5 G4 names the recorded SIGN.3 procedure; the reviewer has not ruled |

## Flags on in-scope rows

These rows stay in scope; the operator should read the following before
ratifying them.

- **SUP.1 (5.5 V stretch).** The drawn GPIO stays outside the model ranges at
  5.5 V. The proposed NMOS-only pad is a separate, unsized variant read at one
  DC corner, and its P1 path looks too high at 2 kV by arithmetic from two
  separate records, not a simulation (decision 0002, "Gate G3").
  A pass there means within model validity, not 5.5 V tolerant.
- **SUP.3.** Some off devices of the drawn receiver sit past the zero end of
  their signed model ranges at a normal pad. Decision 0002 proposes keeping the
  receiver.
- **SUP.2, PVT.4, PVT.5 (1.98 V core point).** The `nfet_01v8` / `pfet_01v8`
  models are valid to 1.95 V in magnitude (decision 0003). The 30 `hh` and `lh`
  corners are extrapolation corners for 1.8 V devices, and a pass there needs
  bias evidence for every such device. The core clamp's rise limit at 1.98 V
  reads "not established" and closes at ratification of PVT.4 or SUP.2
  (decision 0004). Lowering the point is the operator's choice.
- **PVT.1.** The base matrix holds at typical R and C only. No claim across
  passive spread is made from it; the RC-skew sections stay stretch.
- **PVT rows generally.** The EE-key review of record 0003 at `2a30dc4`
  requested changes. The record answers with limits on claims, including signed
  bias evidence for every device at every corner; those limits have not been
  re-reviewed. The G2 probe ran `tt` / 27 C only, and no corner-to-corner
  figure exists.
- **GE.1 to GE.4 and GE.6 to GE.9 depend on PVT.** Each states its value at a
  named corner. Ratify the PVT rows with them or first.
- **ESD.7.** The limit is model validity, not a rating. The drawn clamps do not
  show it being met: in the single-corner pulse probes, three I/O
  trigger-chain devices and all seven core-clamp transistors leave their ranges
  (decision 0004, items 8 and 9). Ratifying it sets a target.
- **ESD.7 and ESD.8 depend on ESD.2.** Both are stated for the ESD.2 pulse,
  which is held on G9. Ratifying them binds a method, not a stimulus.
- **ESD.1 and ESD.6** are arguable holds: ESD.6's path relies on unsized supply
  clamps (G5), and the review groups ESD.1 with ESD.2, though G9 names only
  ESD.2. Neither is tied by the rule above. The operator decides.

## Arithmetic

In scope 46 + held out 12 = 58 rows in `spec/io-ring.json`; no row is in both
lists. LU.3 was deleted (PR #307) and its id is not reused.
