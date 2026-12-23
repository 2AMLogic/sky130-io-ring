# 0002 — Supplies, ground topology and device flavors

- **Status**: proposed; ratification pending (human). Ratified by: _unrecorded_.
- **Date**: 2026-10-17
- **Rows**: SUP.1 to SUP.6.

## Decision

- Three supply nets: VDDIO (3.3 V ±10 %), VDD (1.8 V ±10 %), and a single VSS.
- I/O-domain devices are the 5 V gate-oxide family (`nfet_g5v0d10v5`,
  `pfet_g5v0d10v5`), run at no more than 3.63 V. Core-side and level-shifter
  core half use the 1.8 V thin-oxide family.
- One ground net: the substrate is common, so separate I/O and core ground pads
  would not isolate anything and would add pad-type pairs. Separate grounds are
  the fallback.
- 5 V-tolerant input is stretch. It needs a different pad, not only a different
  receiver: at a 5.5 V pad the ESD diodes and the pad PMOS of the drawn GPIO
  leave their model ranges too. "Gate G3" below proposes a topology.

## Review addendum, 2026-10-22

The PDK states model validity for the 5 V family as VDS 0 to 11.0 V and VGS 0 to
5.5 V (NMOS), mirrored for the PMOS. 3.63 V VDDIO is inside it. These are model
ranges, not absolute maxima. The foundry `gpiov2` is not over-voltage tolerant
(Table 101), which confirms the stretch placement. Status: still proposed.

## Gate G3: the 5.5 V pad stretch, 2026-12-23

**Outcome: a topology that stays inside the adopted ranges exists, as a separate
pad variant that receives and pulls low but cannot drive high. The one push-pull
topology compared does not fit.** The evidence is one DC probe at `tt`, 27 C,
[`sim/pad-tolerance-probe`](../../sim/pad-tolerance-probe/README.md). It covers
PAD 0 to 5.5 V with VDDIO = 3.3 V, VDD = 1.8 V, output and pulls off.

**What the limit is.** The operator adopted the model validity ranges for
simulated ESD results
([decision 0004](0004-esd-network-topology.md#adopted-limit-2026-12-22)). Review
section 5 reuses them for this DC condition. So a pass here means "within model
validity". It does not mean 5.5 V tolerant or safe over lifetime, and absolute
maxima stay unknown.

### The drawn GPIO at a 5.5 V pad

Source and drain are as the netlist names them. Bold values are outside the
range.

| Device | At PAD = 5.5 V | Range | Result |
|---|---|---|---|
| `XMP`, `XMPU`, driver and pull-up PMOS | VDS **+2.2 V** | 0 to -11.0 V | Outside, added by the stretch |
| `XDN`, VSS to pad diode | **5.5 V** reverse | 5.0 V magnitude | Outside, added by the stretch |
| `XMP1`, receiver PMOS | VGS **+1.07 V** | 0 to -5.5 V | Outside, added by the stretch |
| `XMP2`, receiver PMOS | VGS **+3.45 V** | 0 to -5.5 V | Outside, and already outside at a 3.3 V pad |
| `XDP`, pad to VDDIO diode | 2.2 V forward | 5.0 V magnitude | In range, but the pad drives 1.05 A into VDDIO |
| `XMN`, `XMPD`, driver and pull-down NMOS | VDS 5.5 V, VGS 0 V | 11.0 V, 5.5 V | In range |
| `XMN1`, `XMN2`, receiver NMOS | VGS 4.37 V | 5.5 V | In range only because `XDLP` clamps the receiver gate |

Swapping source and drain does not clear the two pad PMOS: their well would
then sit 2.2 V below the source.

**Already outside at a normal pad.** These come from the Schmitt receiver
(GF.7) and the VDDIO to VDD step, not from the stretch:

| Device | Worst value for PAD 0 to 3.3 V | Range |
|---|---|---|
| `XMP2` | VGS +2.38 V, at PAD = 3.3 V | 0 to -5.5 V |
| `XMN1` | VGS -2.59 V | 0 to 5.5 V |
| `XMP4` | VGS +1.50 V, while the receiver sees a low pad | 0 to -5.5 V |
| `XMP3` | VGS +53 µV, only while PAD falls | 0 to -5.5 V |

All four are gate voltages past the zero end, on devices that are off.

### Topologies compared

| | A. Floating well, push-pull | B. NMOS-only pad, diode string (proposed) | C. NMOS-only pad, ESD bus |
|---|---|---|---|
| Driver PMOS | Kept. Its n-well and gate follow PAD above VDDIO | None. The pad pulls low only | As B |
| Pull-up PMOS | As the driver | Kept behind an NMOS gated by VDDIO. It pulls PAD to about VDDIO less one threshold | As B |
| Receiver gate | Behind an NMOS gated by VDDIO | Same. The gate reaches 2.74 V | As B |
| Pad to VDDIO | P+ junction into the floating well, then switches | Four diodes in series | One diode into a separate floating rail with its own clamp |
| VSS to pad | NMOS drain junction | NMOS drain junction | As B |
| Outside the ranges at 5.5 V | The well to substrate junction, at 5.5 V against 5.0 V. The pad PMOS too, with source and drain as named | **Nothing** | The rail's n-wells, by an estimated 0.1 V |
| Other cost | Well and gate tracking circuits | No high drive; one more pad type | One more rail through every cell, with its own clamp |

A and C are judged by construction, not simulated.

- **The well junction decides A.** The foundry page lists the n-well to
  substrate models under the same 0 to 5.0 V range as the other junction diodes
  ([device details](https://skywater-pdk.readthedocs.io/en/main/rules/device-details.html),
  "Diodes", read 2026-12-23). The table in decision 0004 does not name them.
  Applying 5.0 V to them is this record's reading.
- **A is the foundry's own approach.** In the installed library,
  `sky130_fd_io__top_gpio_ovtv2` puts its pull-up drivers in a net,
  `VPB_DRVR`, that PMOS switches connect to VDDIO or to PAD. It also takes its
  receiver gates to PAD through a 250 ohm resistor cell, which leaves VGS no
  margin at 5.5 V. The user guide calls that cell over-voltage tolerant
  (Table 101). So A fails a model range here. It is not shown to fail in silicon.
- **C misses narrowly, and is the option to revisit if B cannot be sized.** With
  the 6.49 nA that the drawn io clamp leaks at 5.0 V
  ([probe](../../sim/clamp-trigger-probe/README.md)) as the rail's only load, one
  200 µm² diode drops about 0.4 V, so the rail and its wells sit near 5.1 V.
  That is an estimate from the diode model card. A deliberate load could bring
  the rail to about 5.0 V, with no margin left. In return P1 has one diode drop
  instead of four.
- **A new receiver alone is not enough.** The pad PMOS and `XDN` would still be
  outside, and `XDP` would still conduct.

### Proposed: topology B

Only NMOS drains, one series resistor and the diode string touch PAD. At
PAD = 5.5 V all 26 of its 5 V MOS and all 9 diodes are in range, and they stay in
range over the whole sweep in both directions. The pad draws 202 nA.

It is an additional input / open-drain pad, in the spirit of the GF.1 fallback.
The bidirectional GPIO stays as drawn and stays outside the ranges at 5.5 V. The
receiver replaces the Schmitt stage with two inverters and weak feedback, which
also clears the four normal-pad excursions above. Its hysteresis read 200 mV in
0.05 V steps, against the 200 mV of GF.7.

What carries each discharge path of `io-ring.md` section 5.2 for this pad:

| Path | Route |
|---|---|
| P1 | String to VDDIO, then the VDDIO-VSS clamp |
| P2 | NMOS drain junctions, substrate to PAD, forward |
| P3 | String, forward |
| P4 | VDDIO-VSS clamp, then the NMOS drain junctions |
| P8 | String into VDDIO, then P7 |
| P9 | String of pad A, VDDIO, VDDIO-VSS clamp, then the NMOS drain junctions of pad B |

No path is credited with snapback. The added NMOS has its gate on VSS, which is
the shape of the fallback clamp in decision 0004, but here it counts only for
its forward drain junction.

### Risks this leaves open

1. **P1 looks too high at 2 kV.** The clamp probe recorded a VDDIO peak of
   8.59 V, and the diode unit probe 1.37 V across one 2500 µm² diode at the
   ESD.2 current. One diode puts the pad near 10.0 V; four put it near 14.1 V,
   above the 11.0 V VDS range of the pad NMOS. That is arithmetic from two
   separate records, not a simulation. Sizing belongs to #300, which needs a
   VDDIO peak below about 5.5 V for this pad with diodes of that size.
2. **50 mV of margin.** The first well of the string sits at 4.95 V against
   5.0 V. Three diodes would lower the well to about 4.77 V, but each would
   take 0.73 V instead of 0.55 V, and the current rises steeply with that.
3. **Hot leakage.** The string current at other corners and temperatures is not
   simulated. The diode models also leave out the PNP each stage forms with the
   substrate, so the real pad current is likely higher.
4. **The VSS to pad change is one of models.** An N+ drain in the substrate is
   the same kind of junction as `XDN`. The MOS model covers it to 11.0 V and the
   diode model to 5.0 V.
5. **P2, P4 and P9 leave the NMOS range during a pulse**, because PAD goes below
   VSS and VDS turns negative. Any pad with an NMOS driver does this, the drawn
   GPIO included.

## Alternatives rejected

- 1.8 V I/O on the thin-oxide family: no thick-oxide rules exercised.
- 5 V nominal I/O: removes the headroom that makes the 3.3 V case a check.

## PDK-independent part

Three supply nets, one ground, thick-oxide devices for the I/O domain, thin
oxide in the core domain, 5 V tolerance as stretch.

## PDK-specific part

Device names, the 3.3 V and 1.8 V values, and the `_g5v0d10v5` family. The
`gf180mcu` port uses its own thick-oxide family and its own supply values.
