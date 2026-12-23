# receiver-offstate-probe

The simulated figures behind the proposed disposition in
[decision 0002, "Already outside at a normal pad"](../../spec/decisions/0002-supplies-and-device-flavors.md#already-outside-at-a-normal-pad).
The drawn receiver's excursions themselves are recorded by
[`pad-tolerance-probe`](../pad-tolerance-probe/README.md). This probe adds two
things, at `tt`, 27 C, VDDIO = 3.3 V, VDD = 1.8 V, DC only:

1. the signed VGS of two devices in the foundry
   `sky130_fd_sc_hvl__schmittbuf_1`, input swept 0 to 3.3 V and back. `X1`
   matches the drawn `XMN1` and `X0` matches `XMP2`. The netlist is included from
   the installed PDK and is not copied into this repo;
2. the offset behind the `XMP3` verdict (`SCHN - p1`, which is its VGS), on the
   drawn GPIO with PAD swept 5.5 to 0 V, at the default `reltol` (1e-3) and at
   1e-5.

The record is `kind: probe`: it is **not** item-5 evidence.

```sh
bash sim/receiver-offstate-probe/run.sh /tmp/x        # ~10 s; default OUTDIR .../record
diff -r sim/receiver-offstate-probe/record /tmp/x     # empty unless tool versions differ
```

## Results

| Foundry `schmittbuf_1` | Sweeping up | Sweeping down | Model range |
|---|---|---|---|
| `X1` (NMOS), lowest VGS | -2.595 V | -2.595 V | 0 to 5.5 V |
| `X0` (PMOS), highest VGS | +2.389 V | +2.389 V | 0 to -5.5 V |

| Drawn GPIO, falling sweep | `reltol` 1e-3 | `reltol` 1e-5 |
|---|---|---|
| `SCHN` minus VDDIO at PAD = 1.3 V | +54 µV | -39 nV |
| `p1` minus VDDIO at PAD = 1.3 V | +0.5 µV | -20 nV |
| Largest positive `SCHN - p1` for PAD 0 to 3.3 V | +53 µV | none |

At the default tolerance `SCHN` solves above VDDIO, the highest potential in the
circuit, so the +53 µV is solver residue.

## Not simulated: `lsbufhv2lv_simple_1`

Decision 0002 also compares `XMP4` with the foundry level shifter. That figure
(+1.5 V, the 3.3 V input minus the 1.8 V supply) follows from the netlist. The
installed SPICE view of this cell connects no device to `VGND`: the node where
`VGND` belongs is a floating internal net. The CDL view
(`libs.ref/sky130_fd_sc_hvl/cdl/sky130_fd_sc_hvl.cdl`) connects it. The cell is
therefore cited from the CDL and not simulated.

## What this does not show

- **One corner, DC only.**
- **Nothing about model validity or stress.** A foundry cell that biases a device
  the same way does not make the models valid there, and is not a rating.
- The `reltol` check covers the `XMP3` offset only. The other excursions are
  volt-scale.
