* pad-tolerance-probe: gate G3, tt, 27 C, VDDIO 3.3 V, VDD 1.8 V
.lib $PDK_ROOT/sky130A/libs.tech/ngspice/sky130.lib.spice tt
.temp 27
.include sky130_ioring_gpio.spice
.include candidate_tolerant_pad.spice
Vpad pad 0 0
Vie ie 0 1.8
* one zero-volt ammeter and one pair of supplies per cell
Vamd pad padd 0
Viod viod 0 3.3
Vddd vddd 0 1.8
Vamc pad padc 0
Vioc vioc 0 3.3
Vddc vddc 0 1.8
* pins: A OE IE PU PD Y PAD VDDIO VDD VSS
Xd 0 0 ie 0 0 yd padd viod vddd 0 sky130_ioring_gpio
Xc 0 0 ie 0 0 yc padc vioc vddc 0 tolerant_pad_candidate
.control
set noaskquit
dc Vpad 0 5.5 0.05
let p0 = v(pad)[0]
let pn = v(pad)[66]
let ps = v(pad)[110]
echo "RESULT sweep_up pad_first_V=$&p0 pad_normal_V=$&pn pad_stretch_V=$&ps"
let ip = i(vamd)
let is = -i(viod)
let ipn = ip[66]
let ips = ip[110]
let ipx = maximum(abs(ip) * (v(pad) < 3.300001))
let isn = is[66]
let iss = is[110]
let isx = maximum(is)
meas dc prise when v(yd)=0.9 rise=1
echo "RESULT drawn_current ipad_at_3p3_A=$&ipn ipad_at_5p5_A=$&ips ipad_abs_max_0_to_3p3_A=$&ipx ivddio_at_3p3_A=$&isn ivddio_at_5p5_A=$&iss ivddio_max_A=$&isx"
echo "RESULT drawn_y_rise pad_V=$&prise"
let ip = i(vamc)
let is = -i(vioc)
let ipn = ip[66]
let ips = ip[110]
let ipx = maximum(abs(ip) * (v(pad) < 3.300001))
let isn = is[66]
let iss = is[110]
let isx = maximum(is)
meas dc prise when v(yc)=0.9 rise=1
echo "RESULT cand_current ipad_at_3p3_A=$&ipn ipad_at_5p5_A=$&ips ipad_abs_max_0_to_3p3_A=$&ipx ivddio_at_3p3_A=$&isn ivddio_at_5p5_A=$&iss ivddio_max_A=$&isx"
echo "RESULT cand_y_rise pad_V=$&prise"
let w1 = v(xc.w1)[110]
let rxd = v(xd.rxg)[110]
let rxc = v(xc.rxg)[110]
echo "RESULT nodes_at_5p5 drawn_rxg_V=$&rxd cand_rxg_V=$&rxc cand_w1_V=$&w1"
let vds = v(xd.xl1.outb) - 0*v(pad)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.pg_c) - 0*v(pad)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_up_xl1_xmna model=nfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xd.pg) - 0*v(pad)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.xl1.inb) - 0*v(pad)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_up_xl1_xmnb model=nfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xd.xl1.outb) - v(viod)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.pg) - v(viod)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(viod) - v(viod)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_up_xl1_xmpa model=pfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xd.pg) - v(viod)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.xl1.outb) - v(viod)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(viod) - v(viod)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_up_xl1_xmpb model=pfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xd.xl2.outb) - 0*v(pad)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.ng_c) - 0*v(pad)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_up_xl2_xmna model=nfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xd.ng) - 0*v(pad)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.xl2.inb) - 0*v(pad)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_up_xl2_xmnb model=nfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xd.xl2.outb) - v(viod)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.ng) - v(viod)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(viod) - v(viod)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_up_xl2_xmpa model=pfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xd.ng) - v(viod)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.xl2.outb) - v(viod)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(viod) - v(viod)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_up_xl2_xmpb model=pfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xd.xl3.outb) - 0*v(pad)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.pun_c) - 0*v(pad)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_up_xl3_xmna model=nfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xd.pun) - 0*v(pad)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.xl3.inb) - 0*v(pad)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_up_xl3_xmnb model=nfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xd.xl3.outb) - v(viod)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.pun) - v(viod)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(viod) - v(viod)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_up_xl3_xmpa model=pfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xd.pun) - v(viod)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.xl3.outb) - v(viod)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(viod) - v(viod)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_up_xl3_xmpb model=pfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xd.xl4.outb) - 0*v(pad)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.pd_c) - 0*v(pad)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_up_xl4_xmna model=nfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xd.pdp) - 0*v(pad)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.xl4.inb) - 0*v(pad)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_up_xl4_xmnb model=nfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xd.xl4.outb) - v(viod)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.pdp) - v(viod)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(viod) - v(viod)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_up_xl4_xmpa model=pfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xd.pdp) - v(viod)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.xl4.outb) - v(viod)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(viod) - v(viod)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_up_xl4_xmpb model=pfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(padd) - v(viod)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.pg) - v(viod)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(viod) - v(viod)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_up_x2_xmp model=pfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(padd) - 0*v(pad)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.ng) - 0*v(pad)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_up_x2_xmn model=nfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(padd) - v(viod)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.pun) - v(viod)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(viod) - v(viod)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_up_x3_xmpu model=pfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(padd) - 0*v(pad)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.pdp) - 0*v(pad)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_up_x3_xmpd model=nfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let v = v(padd) - v(viod)
let vn = v[66]
let vs = v[110]
let vlo = minimum(v)
let vhi = maximum(v)
let bad = (v < -5.0-1e-6) | (v > 5.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_up_x4_xdp model=diode_pd2nw_11v0 v_at_3p3_V=$&vn v_at_5p5_V=$&vs v_min_V=$&vlo v_max_V=$&vhi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let v = 0*v(pad) - v(padd)
let vn = v[66]
let vs = v[110]
let vlo = minimum(v)
let vhi = maximum(v)
let bad = (v < -5.0-1e-6) | (v > 5.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_up_x4_xdn model=diode_pw2nd_05v5 v_at_3p3_V=$&vn v_at_5p5_V=$&vs v_min_V=$&vlo v_max_V=$&vhi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let v = v(xd.rxg) - v(viod)
let vn = v[66]
let vs = v[110]
let vlo = minimum(v)
let vhi = maximum(v)
let bad = (v < -5.0-1e-6) | (v > 5.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_up_x4_xdlp model=diode_pd2nw_11v0 v_at_3p3_V=$&vn v_at_5p5_V=$&vs v_min_V=$&vlo v_max_V=$&vhi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let v = 0*v(pad) - v(xd.rxg)
let vn = v[66]
let vs = v[110]
let vlo = minimum(v)
let vhi = maximum(v)
let bad = (v < -5.0-1e-6) | (v > 5.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_up_x4_xdln model=diode_pw2nd_05v5 v_at_3p3_V=$&vn v_at_5p5_V=$&vs v_min_V=$&vlo v_max_V=$&vhi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xd.x5.p1) - v(viod)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.rxg) - v(viod)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(viod) - v(viod)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_up_x5_xmp1 model=pfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xd.x5.schn) - v(xd.x5.p1)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.rxg) - v(xd.x5.p1)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(viod) - v(xd.x5.p1)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_up_x5_xmp2 model=pfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xd.x5.schn) - v(xd.x5.n1)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.rxg) - v(xd.x5.n1)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - v(xd.x5.n1)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_up_x5_xmn1 model=nfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xd.x5.n1) - 0*v(pad)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.rxg) - 0*v(pad)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_up_x5_xmn2 model=nfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(viod) - v(xd.x5.n1)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.x5.schn) - v(xd.x5.n1)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - v(xd.x5.n1)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_up_x5_xmn3 model=nfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = 0*v(pad) - v(xd.x5.p1)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.x5.schn) - v(xd.x5.p1)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(viod) - v(xd.x5.p1)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_up_x5_xmp3 model=pfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xd.x5.rxl) - v(vddd)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.x5.schn) - v(vddd)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(vddd) - v(vddd)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_up_x5_xmp4 model=pfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xd.x5.rxl) - 0*v(pad)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.x5.schn) - 0*v(pad)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_up_x5_xmn4 model=nfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xc.xl2.outb) - 0*v(pad)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.ng_c) - 0*v(pad)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_up_xl2_xmna model=nfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xc.ng) - 0*v(pad)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.xl2.inb) - 0*v(pad)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_up_xl2_xmnb model=nfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xc.xl2.outb) - v(vioc)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.ng) - v(vioc)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(vioc) - v(vioc)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_up_xl2_xmpa model=pfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xc.ng) - v(vioc)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.xl2.outb) - v(vioc)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(vioc) - v(vioc)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_up_xl2_xmpb model=pfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xc.xl3.outb) - 0*v(pad)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.pun_c) - 0*v(pad)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_up_xl3_xmna model=nfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xc.pun) - 0*v(pad)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.xl3.inb) - 0*v(pad)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_up_xl3_xmnb model=nfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xc.xl3.outb) - v(vioc)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.pun) - v(vioc)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(vioc) - v(vioc)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_up_xl3_xmpa model=pfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xc.pun) - v(vioc)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.xl3.outb) - v(vioc)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(vioc) - v(vioc)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_up_xl3_xmpb model=pfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xc.xl4.outb) - 0*v(pad)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.pd_c) - 0*v(pad)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_up_xl4_xmna model=nfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xc.pdp) - 0*v(pad)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.xl4.inb) - 0*v(pad)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_up_xl4_xmnb model=nfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xc.xl4.outb) - v(vioc)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.pdp) - v(vioc)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(vioc) - v(vioc)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_up_xl4_xmpa model=pfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xc.pdp) - v(vioc)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.xl4.outb) - v(vioc)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(vioc) - v(vioc)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_up_xl4_xmpb model=pfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(padc) - 0*v(pad)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.ng) - 0*v(pad)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_up_xmn model=nfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(padc) - 0*v(pad)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.pdp) - 0*v(pad)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_up_xmpd model=nfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xc.pux) - v(vioc)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.pun) - v(vioc)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(vioc) - v(vioc)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_up_xmpu model=pfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(padc) - v(xc.pux)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(vioc) - v(xc.pux)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - v(xc.pux)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_up_xmnpu model=nfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let v = v(padc) - v(xc.w1)
let vn = v[66]
let vs = v[110]
let vlo = minimum(v)
let vhi = maximum(v)
let bad = (v < -5.0-1e-6) | (v > 5.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_up_xdp1 model=diode_pd2nw_05v5 v_at_3p3_V=$&vn v_at_5p5_V=$&vs v_min_V=$&vlo v_max_V=$&vhi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let v = v(xc.w1) - v(xc.w2)
let vn = v[66]
let vs = v[110]
let vlo = minimum(v)
let vhi = maximum(v)
let bad = (v < -5.0-1e-6) | (v > 5.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_up_xdp2 model=diode_pd2nw_05v5 v_at_3p3_V=$&vn v_at_5p5_V=$&vs v_min_V=$&vlo v_max_V=$&vhi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let v = v(xc.w2) - v(xc.w3)
let vn = v[66]
let vs = v[110]
let vlo = minimum(v)
let vhi = maximum(v)
let bad = (v < -5.0-1e-6) | (v > 5.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_up_xdp3 model=diode_pd2nw_05v5 v_at_3p3_V=$&vn v_at_5p5_V=$&vs v_min_V=$&vlo v_max_V=$&vhi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let v = v(xc.w3) - v(vioc)
let vn = v[66]
let vs = v[110]
let vlo = minimum(v)
let vhi = maximum(v)
let bad = (v < -5.0-1e-6) | (v > 5.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_up_xdp4 model=diode_pd2nw_05v5 v_at_3p3_V=$&vn v_at_5p5_V=$&vs v_min_V=$&vlo v_max_V=$&vhi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let v = 0*v(pad) - v(xc.w1)
let vn = v[66]
let vs = v[110]
let vlo = minimum(v)
let vhi = maximum(v)
let bad = (v < -5.0-1e-6) | (v > 5.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_up_dw1 model=model__parasitic__diode_ps2nw v_at_3p3_V=$&vn v_at_5p5_V=$&vs v_min_V=$&vlo v_max_V=$&vhi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let v = 0*v(pad) - v(xc.w2)
let vn = v[66]
let vs = v[110]
let vlo = minimum(v)
let vhi = maximum(v)
let bad = (v < -5.0-1e-6) | (v > 5.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_up_dw2 model=model__parasitic__diode_ps2nw v_at_3p3_V=$&vn v_at_5p5_V=$&vs v_min_V=$&vlo v_max_V=$&vhi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let v = 0*v(pad) - v(xc.w3)
let vn = v[66]
let vs = v[110]
let vlo = minimum(v)
let vhi = maximum(v)
let bad = (v < -5.0-1e-6) | (v > 5.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_up_dw3 model=model__parasitic__diode_ps2nw v_at_3p3_V=$&vn v_at_5p5_V=$&vs v_min_V=$&vlo v_max_V=$&vhi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(padc) - 0*v(pad)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = 0*v(pad) - 0*v(pad)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_up_xmne model=nfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xc.rxp) - v(xc.rxg)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(vioc) - v(xc.rxg)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - v(xc.rxg)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_up_xmni model=nfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let v = v(xc.rxg) - v(vioc)
let vn = v[66]
let vs = v[110]
let vlo = minimum(v)
let vhi = maximum(v)
let bad = (v < -5.0-1e-6) | (v > 5.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_up_xdlp model=diode_pd2nw_05v5 v_at_3p3_V=$&vn v_at_5p5_V=$&vs v_min_V=$&vlo v_max_V=$&vhi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let v = 0*v(pad) - v(xc.rxg)
let vn = v[66]
let vs = v[110]
let vlo = minimum(v)
let vhi = maximum(v)
let bad = (v < -5.0-1e-6) | (v > 5.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_up_xdln model=diode_pw2nd_05v5 v_at_3p3_V=$&vn v_at_5p5_V=$&vs v_min_V=$&vlo v_max_V=$&vhi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xc.n1) - v(vioc)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.rxg) - v(vioc)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(vioc) - v(vioc)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_up_xmp1 model=pfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xc.n1) - 0*v(pad)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.rxg) - 0*v(pad)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_up_xmn1 model=nfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xc.n2) - v(vioc)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.n1) - v(vioc)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(vioc) - v(vioc)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_up_xmp2 model=pfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xc.n2) - 0*v(pad)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.n1) - 0*v(pad)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_up_xmn2 model=nfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xc.n1) - v(vioc)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.n2) - v(vioc)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(vioc) - v(vioc)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_up_xmpk model=pfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xc.n1) - 0*v(pad)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.n2) - 0*v(pad)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_up_xmnk model=nfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xc.rxl) - 0*v(pad)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.n1) - 0*v(pad)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_up_xmn5 model=nfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xc.rxlb) - 0*v(pad)
let vdsn = vds[66]
let vdss = vds[110]
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.n2) - 0*v(pad)
let vgsn = vgs[66]
let vgss = vgs[110]
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbsn = vbs[66]
let vbss = vbs[110]
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
let at_n = bad[66]
let at_s = bad[110]
if ( at_n > 0.5 )
  set l_at_n = outside_model_validity
else
  set l_at_n = within_model_validity
end
if ( at_s > 0.5 )
  set l_at_s = outside_model_validity
else
  set l_at_s = within_model_validity
end
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_up_xmn6 model=nfet_g5v0d10v5 vds_at_3p3_V=$&vdsn vds_at_5p5_V=$&vdss vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_at_3p3_V=$&vgsn vgs_at_5p5_V=$&vgss vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_at_3p3_V=$&vbsn vbs_at_5p5_V=$&vbss vbs_min_V=$&vbslo vbs_max_V=$&vbshi at_3p3=$l_at_n at_5p5=$l_at_s pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
dc Vpad 5.5 0 -0.05
meas dc pfall when v(yd)=0.9 fall=1
echo "RESULT drawn_y_fall pad_V=$&pfall"
meas dc pfall when v(yc)=0.9 fall=1
echo "RESULT cand_y_fall pad_V=$&pfall"
let vds = v(xd.xl1.outb) - 0*v(pad)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.pg_c) - 0*v(pad)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_down_xl1_xmna model=nfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xd.pg) - 0*v(pad)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.xl1.inb) - 0*v(pad)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_down_xl1_xmnb model=nfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xd.xl1.outb) - v(viod)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.pg) - v(viod)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(viod) - v(viod)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_down_xl1_xmpa model=pfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xd.pg) - v(viod)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.xl1.outb) - v(viod)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(viod) - v(viod)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_down_xl1_xmpb model=pfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xd.xl2.outb) - 0*v(pad)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.ng_c) - 0*v(pad)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_down_xl2_xmna model=nfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xd.ng) - 0*v(pad)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.xl2.inb) - 0*v(pad)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_down_xl2_xmnb model=nfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xd.xl2.outb) - v(viod)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.ng) - v(viod)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(viod) - v(viod)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_down_xl2_xmpa model=pfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xd.ng) - v(viod)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.xl2.outb) - v(viod)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(viod) - v(viod)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_down_xl2_xmpb model=pfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xd.xl3.outb) - 0*v(pad)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.pun_c) - 0*v(pad)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_down_xl3_xmna model=nfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xd.pun) - 0*v(pad)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.xl3.inb) - 0*v(pad)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_down_xl3_xmnb model=nfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xd.xl3.outb) - v(viod)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.pun) - v(viod)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(viod) - v(viod)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_down_xl3_xmpa model=pfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xd.pun) - v(viod)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.xl3.outb) - v(viod)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(viod) - v(viod)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_down_xl3_xmpb model=pfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xd.xl4.outb) - 0*v(pad)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.pd_c) - 0*v(pad)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_down_xl4_xmna model=nfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xd.pdp) - 0*v(pad)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.xl4.inb) - 0*v(pad)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_down_xl4_xmnb model=nfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xd.xl4.outb) - v(viod)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.pdp) - v(viod)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(viod) - v(viod)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_down_xl4_xmpa model=pfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xd.pdp) - v(viod)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.xl4.outb) - v(viod)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(viod) - v(viod)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_down_xl4_xmpb model=pfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(padd) - v(viod)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.pg) - v(viod)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(viod) - v(viod)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_down_x2_xmp model=pfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(padd) - 0*v(pad)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.ng) - 0*v(pad)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_down_x2_xmn model=nfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(padd) - v(viod)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.pun) - v(viod)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(viod) - v(viod)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_down_x3_xmpu model=pfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(padd) - 0*v(pad)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.pdp) - 0*v(pad)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_down_x3_xmpd model=nfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let v = v(padd) - v(viod)
let vlo = minimum(v)
let vhi = maximum(v)
let bad = (v < -5.0-1e-6) | (v > 5.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_down_x4_xdp model=diode_pd2nw_11v0 v_min_V=$&vlo v_max_V=$&vhi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let v = 0*v(pad) - v(padd)
let vlo = minimum(v)
let vhi = maximum(v)
let bad = (v < -5.0-1e-6) | (v > 5.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_down_x4_xdn model=diode_pw2nd_05v5 v_min_V=$&vlo v_max_V=$&vhi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let v = v(xd.rxg) - v(viod)
let vlo = minimum(v)
let vhi = maximum(v)
let bad = (v < -5.0-1e-6) | (v > 5.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_down_x4_xdlp model=diode_pd2nw_11v0 v_min_V=$&vlo v_max_V=$&vhi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let v = 0*v(pad) - v(xd.rxg)
let vlo = minimum(v)
let vhi = maximum(v)
let bad = (v < -5.0-1e-6) | (v > 5.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_down_x4_xdln model=diode_pw2nd_05v5 v_min_V=$&vlo v_max_V=$&vhi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xd.x5.p1) - v(viod)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.rxg) - v(viod)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(viod) - v(viod)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_down_x5_xmp1 model=pfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xd.x5.schn) - v(xd.x5.p1)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.rxg) - v(xd.x5.p1)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(viod) - v(xd.x5.p1)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_down_x5_xmp2 model=pfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xd.x5.schn) - v(xd.x5.n1)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.rxg) - v(xd.x5.n1)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - v(xd.x5.n1)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_down_x5_xmn1 model=nfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xd.x5.n1) - 0*v(pad)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.rxg) - 0*v(pad)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_down_x5_xmn2 model=nfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(viod) - v(xd.x5.n1)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.x5.schn) - v(xd.x5.n1)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - v(xd.x5.n1)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_down_x5_xmn3 model=nfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = 0*v(pad) - v(xd.x5.p1)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.x5.schn) - v(xd.x5.p1)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(viod) - v(xd.x5.p1)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_down_x5_xmp3 model=pfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xd.x5.rxl) - v(vddd)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.x5.schn) - v(vddd)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(vddd) - v(vddd)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_down_x5_xmp4 model=pfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xd.x5.rxl) - 0*v(pad)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xd.x5.schn) - 0*v(pad)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT drawn_down_x5_xmn4 model=nfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xc.xl2.outb) - 0*v(pad)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.ng_c) - 0*v(pad)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_down_xl2_xmna model=nfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xc.ng) - 0*v(pad)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.xl2.inb) - 0*v(pad)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_down_xl2_xmnb model=nfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xc.xl2.outb) - v(vioc)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.ng) - v(vioc)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(vioc) - v(vioc)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_down_xl2_xmpa model=pfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xc.ng) - v(vioc)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.xl2.outb) - v(vioc)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(vioc) - v(vioc)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_down_xl2_xmpb model=pfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xc.xl3.outb) - 0*v(pad)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.pun_c) - 0*v(pad)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_down_xl3_xmna model=nfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xc.pun) - 0*v(pad)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.xl3.inb) - 0*v(pad)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_down_xl3_xmnb model=nfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xc.xl3.outb) - v(vioc)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.pun) - v(vioc)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(vioc) - v(vioc)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_down_xl3_xmpa model=pfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xc.pun) - v(vioc)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.xl3.outb) - v(vioc)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(vioc) - v(vioc)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_down_xl3_xmpb model=pfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xc.xl4.outb) - 0*v(pad)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.pd_c) - 0*v(pad)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_down_xl4_xmna model=nfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xc.pdp) - 0*v(pad)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.xl4.inb) - 0*v(pad)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_down_xl4_xmnb model=nfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xc.xl4.outb) - v(vioc)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.pdp) - v(vioc)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(vioc) - v(vioc)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_down_xl4_xmpa model=pfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xc.pdp) - v(vioc)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.xl4.outb) - v(vioc)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(vioc) - v(vioc)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_down_xl4_xmpb model=pfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(padc) - 0*v(pad)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.ng) - 0*v(pad)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_down_xmn model=nfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(padc) - 0*v(pad)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.pdp) - 0*v(pad)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_down_xmpd model=nfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xc.pux) - v(vioc)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.pun) - v(vioc)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(vioc) - v(vioc)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_down_xmpu model=pfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(padc) - v(xc.pux)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(vioc) - v(xc.pux)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - v(xc.pux)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_down_xmnpu model=nfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let v = v(padc) - v(xc.w1)
let vlo = minimum(v)
let vhi = maximum(v)
let bad = (v < -5.0-1e-6) | (v > 5.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_down_xdp1 model=diode_pd2nw_05v5 v_min_V=$&vlo v_max_V=$&vhi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let v = v(xc.w1) - v(xc.w2)
let vlo = minimum(v)
let vhi = maximum(v)
let bad = (v < -5.0-1e-6) | (v > 5.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_down_xdp2 model=diode_pd2nw_05v5 v_min_V=$&vlo v_max_V=$&vhi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let v = v(xc.w2) - v(xc.w3)
let vlo = minimum(v)
let vhi = maximum(v)
let bad = (v < -5.0-1e-6) | (v > 5.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_down_xdp3 model=diode_pd2nw_05v5 v_min_V=$&vlo v_max_V=$&vhi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let v = v(xc.w3) - v(vioc)
let vlo = minimum(v)
let vhi = maximum(v)
let bad = (v < -5.0-1e-6) | (v > 5.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_down_xdp4 model=diode_pd2nw_05v5 v_min_V=$&vlo v_max_V=$&vhi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let v = 0*v(pad) - v(xc.w1)
let vlo = minimum(v)
let vhi = maximum(v)
let bad = (v < -5.0-1e-6) | (v > 5.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_down_dw1 model=model__parasitic__diode_ps2nw v_min_V=$&vlo v_max_V=$&vhi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let v = 0*v(pad) - v(xc.w2)
let vlo = minimum(v)
let vhi = maximum(v)
let bad = (v < -5.0-1e-6) | (v > 5.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_down_dw2 model=model__parasitic__diode_ps2nw v_min_V=$&vlo v_max_V=$&vhi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let v = 0*v(pad) - v(xc.w3)
let vlo = minimum(v)
let vhi = maximum(v)
let bad = (v < -5.0-1e-6) | (v > 5.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_down_dw3 model=model__parasitic__diode_ps2nw v_min_V=$&vlo v_max_V=$&vhi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(padc) - 0*v(pad)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = 0*v(pad) - 0*v(pad)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_down_xmne model=nfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xc.rxp) - v(xc.rxg)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(vioc) - v(xc.rxg)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - v(xc.rxg)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_down_xmni model=nfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let v = v(xc.rxg) - v(vioc)
let vlo = minimum(v)
let vhi = maximum(v)
let bad = (v < -5.0-1e-6) | (v > 5.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_down_xdlp model=diode_pd2nw_05v5 v_min_V=$&vlo v_max_V=$&vhi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let v = 0*v(pad) - v(xc.rxg)
let vlo = minimum(v)
let vhi = maximum(v)
let bad = (v < -5.0-1e-6) | (v > 5.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_down_xdln model=diode_pw2nd_05v5 v_min_V=$&vlo v_max_V=$&vhi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xc.n1) - v(vioc)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.rxg) - v(vioc)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(vioc) - v(vioc)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_down_xmp1 model=pfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xc.n1) - 0*v(pad)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.rxg) - 0*v(pad)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_down_xmn1 model=nfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xc.n2) - v(vioc)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.n1) - v(vioc)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(vioc) - v(vioc)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_down_xmp2 model=pfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xc.n2) - 0*v(pad)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.n1) - 0*v(pad)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_down_xmn2 model=nfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xc.n1) - v(vioc)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.n2) - v(vioc)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = v(vioc) - v(vioc)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < -11.0-1e-6) | (vds > 0.0+1e-6) | (vgs < -5.5-1e-6) | (vgs > 0.0+1e-6) | (vbs < 0.0-1e-6) | (vbs > 5.5+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_down_xmpk model=pfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xc.n1) - 0*v(pad)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.n2) - 0*v(pad)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_down_xmnk model=nfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xc.rxl) - 0*v(pad)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.n1) - 0*v(pad)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_down_xmn5 model=nfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
let vds = v(xc.rxlb) - 0*v(pad)
let vdslo = minimum(vds)
let vdshi = maximum(vds)
let vgs = v(xc.n2) - 0*v(pad)
let vgslo = minimum(vgs)
let vgshi = maximum(vgs)
let vbs = 0*v(pad) - 0*v(pad)
let vbslo = minimum(vbs)
let vbshi = maximum(vbs)
let bad = (vds < 0.0-1e-6) | (vds > 11.0+1e-6) | (vgs < 0.0-1e-6) | (vgs > 5.5+1e-6) | (vbs < -5.5-1e-6) | (vbs > 0.0+1e-6)
let badn = maximum(bad * (v(pad) < 3.3+1e-6))
let bads = maximum(bad * (v(pad) > 3.3+1e-6))
if ( badn > 0.5 )
  set l_badn = outside_model_validity
else
  set l_badn = within_model_validity
end
if ( bads > 0.5 )
  set l_bads = outside_model_validity
else
  set l_bads = within_model_validity
end
echo "RESULT cand_down_xmn6 model=nfet_g5v0d10v5 vds_min_V=$&vdslo vds_max_V=$&vdshi vgs_min_V=$&vgslo vgs_max_V=$&vgshi vbs_min_V=$&vbslo vbs_max_V=$&vbshi pad_0_to_3p3=$l_badn pad_above_3p3=$l_bads"
quit
.endc
.end
