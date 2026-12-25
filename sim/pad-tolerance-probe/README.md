# pad-tolerance-probe

Gate **G3** single-corner DC probe. PAD is swept 0 to 5.5 V and back in 0.05 V
steps with VDDIO = 3.3 V, VDD = 1.8 V, output off (OE = 0), pulls off, receiver
on (IE = 1), at `tt`, 27 C, with ideal sources. Two cells sit in one deck:

- `drawn`: `design/netlists/sky130_ioring_gpio.spice`, included unchanged;
- `cand`: `candidate_tolerant_pad.spice`, the input-mode topology proposed in
  [decision 0002](../../spec/decisions/0002-supplies-and-device-flavors.md),
  "Gate G3". It exists only here: no schematic, no layout, placeholder sizes.

The record is `kind: probe`: it is **not** item-5 evidence and it is not an ESD
result. **`within_model_validity` means inside the model ranges adopted for
gate G1, at this one corner. It does not mean 5.5 V tolerant.**

```sh
bash sim/pad-tolerance-probe/run.sh /tmp/x        # ~15 s; default OUTDIR .../record
diff -r sim/pad-tolerance-probe/record-pd2nw-11v0 /tmp/x  # empty unless tool versions differ
```

## What is checked

`emit_checks.py` walks each netlist and emits one check per 5 V MOS and per
diode, so the list cannot miss a device; a primitive it does not know is an
error. The ranges are those of
[decision 0004](../../spec/decisions/0004-esd-network-topology.md#validity-ranges-confirmed-against-the-page):

- each 5 V MOS: signed VDS, VGS and VBS, both ends of each interval, with
  source and drain **as the netlist names them**. They are not swapped when the
  current reverses;
- each diode: magnitude up to 5.0 V. This includes the n-well to substrate
  junctions of the candidate's three separate wells
  (`model__parasitic__diode_ps2nw`). The foundry page gives that model the same
  range; decision 0004's table does not name it. The drawn cell's
  `diode_pd2nw_11v0` (since #340) is judged the same way: decision 0004 states
  the 5.0 V range for the 11 V variants.

An offset below 1 µV at an endpoint counts as zero. The largest the candidate
shows is 1.3 nV. The 1.8 V devices and the series resistor are not judged.

| RESULT | Content |
|---|---|
| `<cell>_up_<device>` | values at PAD = 3.3 and 5.5 V, extremes over the sweep, and a verdict at each point and over PAD 0 to 3.3 V and above 3.3 V |
| `<cell>_down_<device>` | extremes and the two range verdicts, sweeping down |
| `<cell>_current` | current into the pad, and current drawn from VDDIO (negative: the cell pushes current into the rail) |
| `<cell>_y_rise`, `<cell>_y_fall` | PAD at which Y crosses VDD/2 |

## Results

| | Drawn GPIO | Candidate |
|---|---|---|
| Devices judged | 28 MOS, 4 diodes | 26 MOS, 9 diodes |
| Outside at PAD = 5.5 V | **5**: `XMP`, `XMPU`, `XDN`, `XMP1`, `XMP2` | **0** |
| Outside at PAD = 3.3 V | 1: `XMP2` | 0 |
| Outside anywhere, both directions | 8 | 0 |
| Pad current at 5.5 V | 1.05 A, into VDDIO | 202 nA, into VDDIO |
| Pad current at 3.3 V | 0.11 nA | 0.50 nA |
| Y rises / falls at PAD | 1.875 / 1.375 V | 1.475 / 1.275 V |
| Most VDDIO current in the sweep | 97 µA | 29 µA |

The per-device figures for the drawn cell are in decision 0002.

The drawn cell also leaves the signed ranges at a normal pad (`XMP2`, `XMN1`,
`XMP4`, `XMP3`). Decision 0002 proposes keeping the receiver and gives the
reasons:
[Already outside at a normal pad](../../spec/decisions/0002-supplies-and-device-flavors.md#already-outside-at-a-normal-pad).
The record and its verdicts are unchanged.

The smallest margins of the candidate at PAD = 5.5 V:

| Item | Value | Limit | Margin |
|---|---|---|---|
| `DW1`, first string well to substrate | 4.950 V | 5.0 V | **50 mV** |
| `XMNPU`, VGS | +0.525 V | 0 V | 0.525 V |
| `XMNI`, VGS | +0.557 V | 0 V | 0.557 V |
| `XMN`, `XMPD`, `XMNE`, VDS | 5.5 V | 11.0 V | 5.5 V |

Always-off gates and grounded sources sit on the zero end of a range by design,
and are not listed.

## Re-recorded with the 11 V pad diodes (2026-12-25, #340)

`record-pd2nw-11v0/` is the same deck after `XDP` and `XDLP` of the drawn cell
were re-netlisted as `sky130_fd_pr__diode_pd2nw_11v0` (#340).
`main` at `0b1b4df` reproduces `record/` byte for byte on the host that made
it (checked 2026-12-25), so `record/` is its baseline. The candidate netlist
is not changed: it has no layout, and the direction on #340 names the drawn
`XDP` and `XDLP` only, so its diodes stay `diode_pd2nw_05v5`.

**No verdict differs.** Device for device, the table above reads the same in
both records: outside at PAD = 5.5 V `XMP`, `XMPU`, `XDN`, `XMP1`, `XMP2`; at
3.3 V `XMP2`; `XDP`, `XDLP` and `XDLN` within range at every point and over
both halves of the sweep. What moved is where the receiver gate rests at
PAD = 5.5 V:

| Drawn cell at PAD = 5.5 V | `record/` | `record-pd2nw-11v0/` | Range |
|---|---|---|---|
| `RXG` | 4.372 V | 4.483 V | |
| `XDLP`, forward | 1.072 V | 1.183 V | 5.0 V |
| `XDLN`, reverse | 4.372 V | 4.483 V | 5.0 V |
| `XMN1`, `XMN2`, VGS | 4.372 V | 4.483 V | 5.5 V |
| `XMP1`, VGS | +1.072 V | +1.183 V | 0 to −5.5 V, outside before and after |
| `XMP2`, VGS | +3.453 V | +3.564 V | 0 to −5.5 V, outside before and after |
| Pad current into the cell | 1.055 A | 1.027 A | |

The local diode's saturation current is 42 times smaller on the 11 V card
(`jsw` 200 times smaller), so for the same current it needs about 0.13 V more
forward bias (`n·Vt·ln` of the ratio); `RXG` follows, and every receiver
figure referenced to it. The narrowest margin of the drawn cell shrinks from
0.63 V to 0.52 V (`XDLN` against 5.0 V). That smaller margin is reported as
found; nothing was resized. The candidate half of the deck moved only at
solver-noise level (largest 0.06 %, on figures of 2e-7 V).

## What this does not show

- **One corner, DC only.** No other process, temperature or supply. The string
  current grows with temperature and process, and nothing here bounds it.
- **The string current is likely understated.** Each P+/n-well diode over the
  substrate is also a PNP transistor, which these diode models leave out.
- **Floating nodes rest on leakage.** Above about 2.5 V on PAD, `RXG` (2.74 V at
  5.5 V) and `PUX` settle where leakage currents balance, which includes the
  simulator's own minimum conductance. Anywhere between there and VDDIO they
  stay in range.
- **No edges, no ESD pulse, no 5.5 V while driving, no unpowered VDDIO.**
- **The pull-up is off.** With it on, current runs from `PUX` to PAD, so the
  signed VDS of `XMNPU` is negative and outside the range.
