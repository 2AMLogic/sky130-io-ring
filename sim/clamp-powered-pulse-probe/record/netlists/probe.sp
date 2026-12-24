* clamp-powered-pulse-probe: G6 closing probe, HBM pulse into each rail powered through R_S, tt, 27 C
.lib $PDK_ROOT/sky130A/libs.tech/ngspice/sky130.lib.spice tt
.temp 27
.include ./sky130_ioring_clamp_io.spice
.include ./sky130_ioring_clamp_core.spice
Vp_io np_io 0 3.3
Rs_io np_io vp_io 33
Xpio vp_io 0 sky130_ioring_clamp_io
Vh_io hp_io 0 pulse(0 2000 1m 1p 1 1 1)
Rh_io hp_io ch_io 1500
Ch_io ch_io vp_io 100p
Vp_core np_core 0 1.8
Rs_core np_core vp_core 18
Xpcore vp_core 0 sky130_ioring_clamp_core
Vh_core hp_core 0 pulse(0 2000 1m 1p 1 1 1)
Rh_core hp_core ch_core 1500
Ch_core ch_core vp_core 100p
.control
set noaskquit
save all @m.xpio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id] @m.xpcore.xmcl.msky130_fd_pr__nfet_01v8[id]
op
let irsdc_io = -i(Vp_io)
let vpdc_io = v(vp_io)
echo "RESULT dcop_io vp_nom_V=3.3 rs_ohm=33 vp_dc_V=$&vpdc_io i_rs_dc_A=$&irsdc_io"
let irsdc_core = -i(Vp_core)
let vpdc_core = v(vp_core)
echo "RESULT dcop_core vp_nom_V=1.8 rs_ohm=18 vp_dc_V=$&vpdc_core i_rs_dc_A=$&irsdc_core"
alter Vh_io pulse = [ 0 2000 1u 1p 1 1 1 ]
alter Vh_core pulse = [ 0 2000 1u 1p 1 1 1 ]
tran 0.5n 13u 0 0.5n
let idpk_io = maximum(@m.xpio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk_io = maximum(v(xpio.gate))
let vppk_io = maximum(v(vp_io))
let irspk_io = maximum(abs(-i(Vp_io)))
let irs0_io = -i(Vp_io)[0]
let iphpk_io = maximum((v(hp_io) - v(ch_io)) / 1500)
meas tran tpk_io when @m.xpio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id] = {$&idpk_io * 0.999} RISE=1
meas tran irspraw_io find i(Vp_io) at=0.9u
meas tran irs10raw_io find i(Vp_io) at={$&tpk_io + 10u}
let irspr_io = -irspraw_io
let irs10_io = -irs10raw_io
meas tran vg10_io find v(xpio.gate) at={$&tpk_io + 10u}
meas tran vp10_io find v(vp_io) at={$&tpk_io + 10u}
let d10_io = irs10_io - irs0_io
echo "RESULT pulse_io_default vp_nom_V=3.3 rs_ohm=33 vhbm_V=2000 c_F=100p r_ohm=1500 window_s=13u tmax_s=0.5n tol=default id_xmcl_pk_A=$&idpk_io gate_pk_V=$&vgpk_io vp_pk_V=$&vppk_io i_rs_pk_A=$&irspk_io ipulse_pk_A=$&iphpk_io t_pk_s=$&tpk_io i_rs_t0_A=$&irs0_io i_rs_0p9us_A=$&irspr_io i_rs_10us_A=$&irs10_io i_rs_delta_10us_A=$&d10_io gate_10us_V=$&vg10_io vp_10us_V=$&vp10_io"
let pvds = maximum(abs(v(xpio.g1) - v(vp_io)))
let pvgs = maximum(abs(v(xpio.t) - v(vp_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_default_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xpio.g1) - 0))
let pvgs = maximum(abs(v(xpio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_default_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xpio.g2) - v(vp_io)))
let pvgs = maximum(abs(v(xpio.g1) - v(vp_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_default_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xpio.g2) - 0))
let pvgs = maximum(abs(v(xpio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_default_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xpio.gate) - v(vp_io)))
let pvgs = maximum(abs(v(xpio.g2) - v(vp_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_default_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xpio.gate) - 0))
let pvgs = maximum(abs(v(xpio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_default_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vp_io) - 0))
let pvgs = maximum(abs(v(xpio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_default_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let idpk_core = maximum(@m.xpcore.xmcl.msky130_fd_pr__nfet_01v8[id])
let vgpk_core = maximum(v(xpcore.gate))
let vppk_core = maximum(v(vp_core))
let irspk_core = maximum(abs(-i(Vp_core)))
let irs0_core = -i(Vp_core)[0]
let iphpk_core = maximum((v(hp_core) - v(ch_core)) / 1500)
meas tran tpk_core when @m.xpcore.xmcl.msky130_fd_pr__nfet_01v8[id] = {$&idpk_core * 0.999} RISE=1
meas tran irspraw_core find i(Vp_core) at=0.9u
meas tran irs10raw_core find i(Vp_core) at={$&tpk_core + 10u}
let irspr_core = -irspraw_core
let irs10_core = -irs10raw_core
meas tran vg10_core find v(xpcore.gate) at={$&tpk_core + 10u}
meas tran vp10_core find v(vp_core) at={$&tpk_core + 10u}
let d10_core = irs10_core - irs0_core
echo "RESULT pulse_core_default vp_nom_V=1.8 rs_ohm=18 vhbm_V=2000 c_F=100p r_ohm=1500 window_s=13u tmax_s=0.5n tol=default id_xmcl_pk_A=$&idpk_core gate_pk_V=$&vgpk_core vp_pk_V=$&vppk_core i_rs_pk_A=$&irspk_core ipulse_pk_A=$&iphpk_core t_pk_s=$&tpk_core i_rs_t0_A=$&irs0_core i_rs_0p9us_A=$&irspr_core i_rs_10us_A=$&irs10_core i_rs_delta_10us_A=$&d10_core gate_10us_V=$&vg10_core vp_10us_V=$&vp10_core"
let pvds = maximum(abs(v(xpcore.g1) - v(vp_core)))
let pvgs = maximum(abs(v(xpcore.t) - v(vp_core)))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_core_default_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xpcore.g1) - 0))
let pvgs = maximum(abs(v(xpcore.t) - 0))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_core_default_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xpcore.g2) - v(vp_core)))
let pvgs = maximum(abs(v(xpcore.g1) - v(vp_core)))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_core_default_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xpcore.g2) - 0))
let pvgs = maximum(abs(v(xpcore.g1) - 0))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_core_default_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xpcore.gate) - v(vp_core)))
let pvgs = maximum(abs(v(xpcore.g2) - v(vp_core)))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_core_default_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xpcore.gate) - 0))
let pvgs = maximum(abs(v(xpcore.g2) - 0))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_core_default_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vp_core) - 0))
let pvgs = maximum(abs(v(xpcore.gate) - 0))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_core_default_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
option reltol=1e-6 abstol=1e-15 vntol=1e-9
tran 0.5n 13u 0 0.5n
let idpk_io = maximum(@m.xpio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk_io = maximum(v(xpio.gate))
let vppk_io = maximum(v(vp_io))
let irspk_io = maximum(abs(-i(Vp_io)))
let irs0_io = -i(Vp_io)[0]
let iphpk_io = maximum((v(hp_io) - v(ch_io)) / 1500)
meas tran tpk_io when @m.xpio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id] = {$&idpk_io * 0.999} RISE=1
meas tran irspraw_io find i(Vp_io) at=0.9u
meas tran irs10raw_io find i(Vp_io) at={$&tpk_io + 10u}
let irspr_io = -irspraw_io
let irs10_io = -irs10raw_io
meas tran vg10_io find v(xpio.gate) at={$&tpk_io + 10u}
meas tran vp10_io find v(vp_io) at={$&tpk_io + 10u}
let d10_io = irs10_io - irs0_io
echo "RESULT pulse_io_tight vp_nom_V=3.3 rs_ohm=33 vhbm_V=2000 c_F=100p r_ohm=1500 window_s=13u tmax_s=0.5n tol=tight id_xmcl_pk_A=$&idpk_io gate_pk_V=$&vgpk_io vp_pk_V=$&vppk_io i_rs_pk_A=$&irspk_io ipulse_pk_A=$&iphpk_io t_pk_s=$&tpk_io i_rs_t0_A=$&irs0_io i_rs_0p9us_A=$&irspr_io i_rs_10us_A=$&irs10_io i_rs_delta_10us_A=$&d10_io gate_10us_V=$&vg10_io vp_10us_V=$&vp10_io"
let pvds = maximum(abs(v(xpio.g1) - v(vp_io)))
let pvgs = maximum(abs(v(xpio.t) - v(vp_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_tight_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xpio.g1) - 0))
let pvgs = maximum(abs(v(xpio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_tight_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xpio.g2) - v(vp_io)))
let pvgs = maximum(abs(v(xpio.g1) - v(vp_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_tight_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xpio.g2) - 0))
let pvgs = maximum(abs(v(xpio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_tight_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xpio.gate) - v(vp_io)))
let pvgs = maximum(abs(v(xpio.g2) - v(vp_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_tight_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xpio.gate) - 0))
let pvgs = maximum(abs(v(xpio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_tight_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vp_io) - 0))
let pvgs = maximum(abs(v(xpio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_tight_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let idpk_core = maximum(@m.xpcore.xmcl.msky130_fd_pr__nfet_01v8[id])
let vgpk_core = maximum(v(xpcore.gate))
let vppk_core = maximum(v(vp_core))
let irspk_core = maximum(abs(-i(Vp_core)))
let irs0_core = -i(Vp_core)[0]
let iphpk_core = maximum((v(hp_core) - v(ch_core)) / 1500)
meas tran tpk_core when @m.xpcore.xmcl.msky130_fd_pr__nfet_01v8[id] = {$&idpk_core * 0.999} RISE=1
meas tran irspraw_core find i(Vp_core) at=0.9u
meas tran irs10raw_core find i(Vp_core) at={$&tpk_core + 10u}
let irspr_core = -irspraw_core
let irs10_core = -irs10raw_core
meas tran vg10_core find v(xpcore.gate) at={$&tpk_core + 10u}
meas tran vp10_core find v(vp_core) at={$&tpk_core + 10u}
let d10_core = irs10_core - irs0_core
echo "RESULT pulse_core_tight vp_nom_V=1.8 rs_ohm=18 vhbm_V=2000 c_F=100p r_ohm=1500 window_s=13u tmax_s=0.5n tol=tight id_xmcl_pk_A=$&idpk_core gate_pk_V=$&vgpk_core vp_pk_V=$&vppk_core i_rs_pk_A=$&irspk_core ipulse_pk_A=$&iphpk_core t_pk_s=$&tpk_core i_rs_t0_A=$&irs0_core i_rs_0p9us_A=$&irspr_core i_rs_10us_A=$&irs10_core i_rs_delta_10us_A=$&d10_core gate_10us_V=$&vg10_core vp_10us_V=$&vp10_core"
let pvds = maximum(abs(v(xpcore.g1) - v(vp_core)))
let pvgs = maximum(abs(v(xpcore.t) - v(vp_core)))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_core_tight_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xpcore.g1) - 0))
let pvgs = maximum(abs(v(xpcore.t) - 0))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_core_tight_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xpcore.g2) - v(vp_core)))
let pvgs = maximum(abs(v(xpcore.g1) - v(vp_core)))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_core_tight_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xpcore.g2) - 0))
let pvgs = maximum(abs(v(xpcore.g1) - 0))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_core_tight_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xpcore.gate) - v(vp_core)))
let pvgs = maximum(abs(v(xpcore.g2) - v(vp_core)))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_core_tight_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xpcore.gate) - 0))
let pvgs = maximum(abs(v(xpcore.g2) - 0))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_core_tight_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vp_core) - 0))
let pvgs = maximum(abs(v(xpcore.gate) - 0))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_core_tight_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
quit
.endc
.end
