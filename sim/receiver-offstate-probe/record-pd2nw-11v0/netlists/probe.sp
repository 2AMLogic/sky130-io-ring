* receiver-offstate-probe: tt, 27 C, VDDIO 3.3 V, VDD 1.8 V
.lib $PDK_ROOT/sky130A/libs.tech/ngspice/sky130.lib.spice tt
.temp 27
.include $PDK_ROOT/sky130A/libs.ref/sky130_fd_sc_hvl/spice/sky130_fd_sc_hvl.spice
.include sky130_ioring_gpio.spice
* foundry Schmitt buffer, pins: A VGND VNB VPB VPWR X
Va a 0 0
Vh vph 0 3.3
Xs a 0 0 vph vph xo sky130_fd_sc_hvl__schmittbuf_1
* drawn GPIO, pins: A OE IE PU PD Y PAD VDDIO VDD VSS
Vpad pad 0 0
Vie ie 0 1.8
Vio vio 0 3.3
Vdd vdd 0 1.8
Xd 0 0 ie 0 0 yd pad vio vdd 0 sky130_ioring_gpio
.control
set noaskquit
dc Va 0 3.3 0.05
let v1 = v(a) - v(xs.a_217_207#)
let v0 = v(a) - v(xs.a_231_463#)
let lo1 = minimum(v1)
let hi1 = maximum(v1)
let lo0 = minimum(v0)
let hi0 = maximum(v0)
echo "RESULT foundry_schmittbuf_1_up x1_vgs_min_V=$&lo1 x1_vgs_max_V=$&hi1 x0_vgs_min_V=$&lo0 x0_vgs_max_V=$&hi0"
dc Va 3.3 0 -0.05
let v1 = v(a) - v(xs.a_217_207#)
let v0 = v(a) - v(xs.a_231_463#)
let lo1 = minimum(v1)
let hi1 = maximum(v1)
let lo0 = minimum(v0)
let hi0 = maximum(v0)
echo "RESULT foundry_schmittbuf_1_down x1_vgs_min_V=$&lo1 x1_vgs_max_V=$&hi1 x0_vgs_min_V=$&lo0 x0_vgs_max_V=$&hi0"
dc Vpad 5.5 0 -0.05
let off = v(xd.x5.schn) - v(xd.x5.p1)
let offx = maximum(off * (v(pad) < 3.3+1e-6))
let pad13 = v(pad)[84]
let schn13 = v(xd.x5.schn)[84] - 3.3
let p113 = v(xd.x5.p1)[84] - 3.3
echo "RESULT drawn_down_reltol_default pad_V=$&pad13 schn_minus_vddio_V=$&schn13 p1_minus_vddio_V=$&p113 xmp3_vgs_above_zero_V=$&offx"
option reltol=1e-5
dc Vpad 5.5 0 -0.05
let off = v(xd.x5.schn) - v(xd.x5.p1)
let offx = maximum(off * (v(pad) < 3.3+1e-6))
let pad13 = v(pad)[84]
let schn13 = v(xd.x5.schn)[84] - 3.3
let p113 = v(xd.x5.p1)[84] - 3.3
echo "RESULT drawn_down_reltol_1e-5 pad_V=$&pad13 schn_minus_vddio_V=$&schn13 p1_minus_vddio_V=$&p113 xmp3_vgs_above_zero_V=$&offx"
quit
.endc
.end
