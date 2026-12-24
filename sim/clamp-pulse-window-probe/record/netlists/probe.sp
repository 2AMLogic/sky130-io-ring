* clamp-pulse-window-probe: G6 closing probe, unpowered HBM pulse with 10 us, 100 us and 1 ms windows, tt, 27 C
.lib $PDK_ROOT/sky130A/libs.tech/ngspice/sky130.lib.spice tt
.temp 27
.include ./sky130_ioring_clamp_io.spice
.include ./sky130_ioring_clamp_core.spice
Ch_io ch_io 0 100p ic=2000
Rh_io ch_io vh_io 1500
Xhio vh_io 0 sky130_ioring_clamp_io
.ic v(ch_io)=2000 v(vh_io)=0
Bi05_io ia05_io 0 V = v(xhio.gate) > 0.5 ? 1 : 0
Bi10_io ia10_io 0 V = v(xhio.gate) > 1.0 ? 1 : 0
Ch_core ch_core 0 100p ic=2000
Rh_core ch_core vh_core 1500
Xhcore vh_core 0 sky130_ioring_clamp_core
.ic v(ch_core)=2000 v(vh_core)=0
Bi05_core ia05_core 0 V = v(xhcore.gate) > 0.5 ? 1 : 0
Bi10_core ia10_core 0 V = v(xhcore.gate) > 1.0 ? 1 : 0
.control
set noaskquit
save all @m.xhio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id] @m.xhcore.xmcl.msky130_fd_pr__nfet_01v8[id]
tran 0.2n 10u 0 0.2n uic
let vpk_io = maximum(v(vh_io))
let idpk_io = maximum(@m.xhio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let ipk_io = maximum(abs(v(ch_io) - v(vh_io))) / 1500
let vgpk_io = maximum(v(xhio.gate))
let nn_io = length(time)
let tl_io = time[nn_io-1]
let vpe_io = v(vh_io)[nn_io-1]
meas tran tab05_io integ v(ia05_io)
meas tran tab10_io integ v(ia10_io)
let lim_io = tl_io * 0.99
if ( tab05_io > 0 & tab05_io < lim_io )
  meas tran tf05_io when v(xhio.gate) = 0.5 FALL=1
else
  let tf05_io = -1
end
echo "RESULT pulse_io_w10u_s0p2n_default window_s=10u tmax_s=0.2n tol=default vhbm_V=2000 c_F=100p r_ohm=1500 vp_pk_V=$&vpk_io id_xmcl_pk_A=$&idpk_io ipulse_pk_A=$&ipk_io gate_pk_V=$&vgpk_io gate_above_0p5V_s=$&tab05_io gate_above_1p0V_s=$&tab10_io gate_first_below_0p5V_s=$&tf05_io vp_end_V=$&vpe_io"
let pvds = maximum(abs(v(xhio.g1) - v(vh_io)))
let pvgs = maximum(abs(v(xhio.t) - v(vh_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_w10u_s0p2n_default_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhio.g1) - 0))
let pvgs = maximum(abs(v(xhio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_w10u_s0p2n_default_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhio.g2) - v(vh_io)))
let pvgs = maximum(abs(v(xhio.g1) - v(vh_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_w10u_s0p2n_default_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhio.g2) - 0))
let pvgs = maximum(abs(v(xhio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_w10u_s0p2n_default_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhio.gate) - v(vh_io)))
let pvgs = maximum(abs(v(xhio.g2) - v(vh_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_w10u_s0p2n_default_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhio.gate) - 0))
let pvgs = maximum(abs(v(xhio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_w10u_s0p2n_default_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vh_io) - 0))
let pvgs = maximum(abs(v(xhio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_w10u_s0p2n_default_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
meas tran ga_io_1u find v(xhio.gate) at=1u
meas tran g1_io_1u find v(xhio.g1) at=1u
meas tran g2_io_1u find v(xhio.g2) at=1u
meas tran tt_io_1u find v(xhio.t) at=1u
meas tran t1_io_1u find v(xhio.t1) at=1u
meas tran vh_io_1u find v(vh_io) at=1u
echo "RESULT sample_io_w10u_s0p2n_default_t1u t_s=1u gate_V=$&ga_io_1u g1_V=$&g1_io_1u g2_V=$&g2_io_1u t_V=$&tt_io_1u t1_V=$&t1_io_1u vp_V=$&vh_io_1u"
meas tran ga_io_2u find v(xhio.gate) at=2u
meas tran g1_io_2u find v(xhio.g1) at=2u
meas tran g2_io_2u find v(xhio.g2) at=2u
meas tran tt_io_2u find v(xhio.t) at=2u
meas tran t1_io_2u find v(xhio.t1) at=2u
meas tran vh_io_2u find v(vh_io) at=2u
echo "RESULT sample_io_w10u_s0p2n_default_t2u t_s=2u gate_V=$&ga_io_2u g1_V=$&g1_io_2u g2_V=$&g2_io_2u t_V=$&tt_io_2u t1_V=$&t1_io_2u vp_V=$&vh_io_2u"
meas tran ga_io_5u find v(xhio.gate) at=5u
meas tran g1_io_5u find v(xhio.g1) at=5u
meas tran g2_io_5u find v(xhio.g2) at=5u
meas tran tt_io_5u find v(xhio.t) at=5u
meas tran t1_io_5u find v(xhio.t1) at=5u
meas tran vh_io_5u find v(vh_io) at=5u
echo "RESULT sample_io_w10u_s0p2n_default_t5u t_s=5u gate_V=$&ga_io_5u g1_V=$&g1_io_5u g2_V=$&g2_io_5u t_V=$&tt_io_5u t1_V=$&t1_io_5u vp_V=$&vh_io_5u"
meas tran ga_io_9p9u find v(xhio.gate) at=9.9u
meas tran g1_io_9p9u find v(xhio.g1) at=9.9u
meas tran g2_io_9p9u find v(xhio.g2) at=9.9u
meas tran tt_io_9p9u find v(xhio.t) at=9.9u
meas tran t1_io_9p9u find v(xhio.t1) at=9.9u
meas tran vh_io_9p9u find v(vh_io) at=9.9u
echo "RESULT sample_io_w10u_s0p2n_default_t9p9u t_s=9.9u gate_V=$&ga_io_9p9u g1_V=$&g1_io_9p9u g2_V=$&g2_io_9p9u t_V=$&tt_io_9p9u t1_V=$&t1_io_9p9u vp_V=$&vh_io_9p9u"
let vpk_core = maximum(v(vh_core))
let idpk_core = maximum(@m.xhcore.xmcl.msky130_fd_pr__nfet_01v8[id])
let ipk_core = maximum(abs(v(ch_core) - v(vh_core))) / 1500
let vgpk_core = maximum(v(xhcore.gate))
let nn_core = length(time)
let tl_core = time[nn_core-1]
let vpe_core = v(vh_core)[nn_core-1]
meas tran tab05_core integ v(ia05_core)
meas tran tab10_core integ v(ia10_core)
let lim_core = tl_core * 0.99
if ( tab05_core > 0 & tab05_core < lim_core )
  meas tran tf05_core when v(xhcore.gate) = 0.5 FALL=1
else
  let tf05_core = -1
end
echo "RESULT pulse_core_w10u_s0p2n_default window_s=10u tmax_s=0.2n tol=default vhbm_V=2000 c_F=100p r_ohm=1500 vp_pk_V=$&vpk_core id_xmcl_pk_A=$&idpk_core ipulse_pk_A=$&ipk_core gate_pk_V=$&vgpk_core gate_above_0p5V_s=$&tab05_core gate_above_1p0V_s=$&tab10_core gate_first_below_0p5V_s=$&tf05_core vp_end_V=$&vpe_core"
let pvds = maximum(abs(v(xhcore.g1) - v(vh_core)))
let pvgs = maximum(abs(v(xhcore.t) - v(vh_core)))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_core_w10u_s0p2n_default_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhcore.g1) - 0))
let pvgs = maximum(abs(v(xhcore.t) - 0))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_core_w10u_s0p2n_default_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhcore.g2) - v(vh_core)))
let pvgs = maximum(abs(v(xhcore.g1) - v(vh_core)))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_core_w10u_s0p2n_default_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhcore.g2) - 0))
let pvgs = maximum(abs(v(xhcore.g1) - 0))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_core_w10u_s0p2n_default_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhcore.gate) - v(vh_core)))
let pvgs = maximum(abs(v(xhcore.g2) - v(vh_core)))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_core_w10u_s0p2n_default_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhcore.gate) - 0))
let pvgs = maximum(abs(v(xhcore.g2) - 0))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_core_w10u_s0p2n_default_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vh_core) - 0))
let pvgs = maximum(abs(v(xhcore.gate) - 0))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_core_w10u_s0p2n_default_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
meas tran ga_core_1u find v(xhcore.gate) at=1u
meas tran g1_core_1u find v(xhcore.g1) at=1u
meas tran g2_core_1u find v(xhcore.g2) at=1u
meas tran tt_core_1u find v(xhcore.t) at=1u
meas tran t1_core_1u find v(xhcore.t1) at=1u
meas tran vh_core_1u find v(vh_core) at=1u
echo "RESULT sample_core_w10u_s0p2n_default_t1u t_s=1u gate_V=$&ga_core_1u g1_V=$&g1_core_1u g2_V=$&g2_core_1u t_V=$&tt_core_1u t1_V=$&t1_core_1u vp_V=$&vh_core_1u"
meas tran ga_core_2u find v(xhcore.gate) at=2u
meas tran g1_core_2u find v(xhcore.g1) at=2u
meas tran g2_core_2u find v(xhcore.g2) at=2u
meas tran tt_core_2u find v(xhcore.t) at=2u
meas tran t1_core_2u find v(xhcore.t1) at=2u
meas tran vh_core_2u find v(vh_core) at=2u
echo "RESULT sample_core_w10u_s0p2n_default_t2u t_s=2u gate_V=$&ga_core_2u g1_V=$&g1_core_2u g2_V=$&g2_core_2u t_V=$&tt_core_2u t1_V=$&t1_core_2u vp_V=$&vh_core_2u"
meas tran ga_core_5u find v(xhcore.gate) at=5u
meas tran g1_core_5u find v(xhcore.g1) at=5u
meas tran g2_core_5u find v(xhcore.g2) at=5u
meas tran tt_core_5u find v(xhcore.t) at=5u
meas tran t1_core_5u find v(xhcore.t1) at=5u
meas tran vh_core_5u find v(vh_core) at=5u
echo "RESULT sample_core_w10u_s0p2n_default_t5u t_s=5u gate_V=$&ga_core_5u g1_V=$&g1_core_5u g2_V=$&g2_core_5u t_V=$&tt_core_5u t1_V=$&t1_core_5u vp_V=$&vh_core_5u"
meas tran ga_core_9p9u find v(xhcore.gate) at=9.9u
meas tran g1_core_9p9u find v(xhcore.g1) at=9.9u
meas tran g2_core_9p9u find v(xhcore.g2) at=9.9u
meas tran tt_core_9p9u find v(xhcore.t) at=9.9u
meas tran t1_core_9p9u find v(xhcore.t1) at=9.9u
meas tran vh_core_9p9u find v(vh_core) at=9.9u
echo "RESULT sample_core_w10u_s0p2n_default_t9p9u t_s=9.9u gate_V=$&ga_core_9p9u g1_V=$&g1_core_9p9u g2_V=$&g2_core_9p9u t_V=$&tt_core_9p9u t1_V=$&t1_core_9p9u vp_V=$&vh_core_9p9u"
tran 2n 100u 0 2n uic
let vpk_io = maximum(v(vh_io))
let idpk_io = maximum(@m.xhio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let ipk_io = maximum(abs(v(ch_io) - v(vh_io))) / 1500
let vgpk_io = maximum(v(xhio.gate))
let nn_io = length(time)
let tl_io = time[nn_io-1]
let vpe_io = v(vh_io)[nn_io-1]
meas tran tab05_io integ v(ia05_io)
meas tran tab10_io integ v(ia10_io)
let lim_io = tl_io * 0.99
if ( tab05_io > 0 & tab05_io < lim_io )
  meas tran tf05_io when v(xhio.gate) = 0.5 FALL=1
else
  let tf05_io = -1
end
echo "RESULT pulse_io_w100u_s2n_default window_s=100u tmax_s=2n tol=default vhbm_V=2000 c_F=100p r_ohm=1500 vp_pk_V=$&vpk_io id_xmcl_pk_A=$&idpk_io ipulse_pk_A=$&ipk_io gate_pk_V=$&vgpk_io gate_above_0p5V_s=$&tab05_io gate_above_1p0V_s=$&tab10_io gate_first_below_0p5V_s=$&tf05_io vp_end_V=$&vpe_io"
let pvds = maximum(abs(v(xhio.g1) - v(vh_io)))
let pvgs = maximum(abs(v(xhio.t) - v(vh_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_w100u_s2n_default_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhio.g1) - 0))
let pvgs = maximum(abs(v(xhio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_w100u_s2n_default_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhio.g2) - v(vh_io)))
let pvgs = maximum(abs(v(xhio.g1) - v(vh_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_w100u_s2n_default_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhio.g2) - 0))
let pvgs = maximum(abs(v(xhio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_w100u_s2n_default_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhio.gate) - v(vh_io)))
let pvgs = maximum(abs(v(xhio.g2) - v(vh_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_w100u_s2n_default_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhio.gate) - 0))
let pvgs = maximum(abs(v(xhio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_w100u_s2n_default_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vh_io) - 0))
let pvgs = maximum(abs(v(xhio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_w100u_s2n_default_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
meas tran ga_io_1u find v(xhio.gate) at=1u
meas tran g1_io_1u find v(xhio.g1) at=1u
meas tran g2_io_1u find v(xhio.g2) at=1u
meas tran tt_io_1u find v(xhio.t) at=1u
meas tran t1_io_1u find v(xhio.t1) at=1u
meas tran vh_io_1u find v(vh_io) at=1u
echo "RESULT sample_io_w100u_s2n_default_t1u t_s=1u gate_V=$&ga_io_1u g1_V=$&g1_io_1u g2_V=$&g2_io_1u t_V=$&tt_io_1u t1_V=$&t1_io_1u vp_V=$&vh_io_1u"
meas tran ga_io_2u find v(xhio.gate) at=2u
meas tran g1_io_2u find v(xhio.g1) at=2u
meas tran g2_io_2u find v(xhio.g2) at=2u
meas tran tt_io_2u find v(xhio.t) at=2u
meas tran t1_io_2u find v(xhio.t1) at=2u
meas tran vh_io_2u find v(vh_io) at=2u
echo "RESULT sample_io_w100u_s2n_default_t2u t_s=2u gate_V=$&ga_io_2u g1_V=$&g1_io_2u g2_V=$&g2_io_2u t_V=$&tt_io_2u t1_V=$&t1_io_2u vp_V=$&vh_io_2u"
meas tran ga_io_5u find v(xhio.gate) at=5u
meas tran g1_io_5u find v(xhio.g1) at=5u
meas tran g2_io_5u find v(xhio.g2) at=5u
meas tran tt_io_5u find v(xhio.t) at=5u
meas tran t1_io_5u find v(xhio.t1) at=5u
meas tran vh_io_5u find v(vh_io) at=5u
echo "RESULT sample_io_w100u_s2n_default_t5u t_s=5u gate_V=$&ga_io_5u g1_V=$&g1_io_5u g2_V=$&g2_io_5u t_V=$&tt_io_5u t1_V=$&t1_io_5u vp_V=$&vh_io_5u"
meas tran ga_io_9p9u find v(xhio.gate) at=9.9u
meas tran g1_io_9p9u find v(xhio.g1) at=9.9u
meas tran g2_io_9p9u find v(xhio.g2) at=9.9u
meas tran tt_io_9p9u find v(xhio.t) at=9.9u
meas tran t1_io_9p9u find v(xhio.t1) at=9.9u
meas tran vh_io_9p9u find v(vh_io) at=9.9u
echo "RESULT sample_io_w100u_s2n_default_t9p9u t_s=9.9u gate_V=$&ga_io_9p9u g1_V=$&g1_io_9p9u g2_V=$&g2_io_9p9u t_V=$&tt_io_9p9u t1_V=$&t1_io_9p9u vp_V=$&vh_io_9p9u"
meas tran ga_io_10u find v(xhio.gate) at=10u
meas tran g1_io_10u find v(xhio.g1) at=10u
meas tran g2_io_10u find v(xhio.g2) at=10u
meas tran tt_io_10u find v(xhio.t) at=10u
meas tran t1_io_10u find v(xhio.t1) at=10u
meas tran vh_io_10u find v(vh_io) at=10u
echo "RESULT sample_io_w100u_s2n_default_t10u t_s=10u gate_V=$&ga_io_10u g1_V=$&g1_io_10u g2_V=$&g2_io_10u t_V=$&tt_io_10u t1_V=$&t1_io_10u vp_V=$&vh_io_10u"
meas tran ga_io_10p5u find v(xhio.gate) at=10.5u
meas tran g1_io_10p5u find v(xhio.g1) at=10.5u
meas tran g2_io_10p5u find v(xhio.g2) at=10.5u
meas tran tt_io_10p5u find v(xhio.t) at=10.5u
meas tran t1_io_10p5u find v(xhio.t1) at=10.5u
meas tran vh_io_10p5u find v(vh_io) at=10.5u
echo "RESULT sample_io_w100u_s2n_default_t10p5u t_s=10.5u gate_V=$&ga_io_10p5u g1_V=$&g1_io_10p5u g2_V=$&g2_io_10p5u t_V=$&tt_io_10p5u t1_V=$&t1_io_10p5u vp_V=$&vh_io_10p5u"
meas tran ga_io_11u find v(xhio.gate) at=11u
meas tran g1_io_11u find v(xhio.g1) at=11u
meas tran g2_io_11u find v(xhio.g2) at=11u
meas tran tt_io_11u find v(xhio.t) at=11u
meas tran t1_io_11u find v(xhio.t1) at=11u
meas tran vh_io_11u find v(vh_io) at=11u
echo "RESULT sample_io_w100u_s2n_default_t11u t_s=11u gate_V=$&ga_io_11u g1_V=$&g1_io_11u g2_V=$&g2_io_11u t_V=$&tt_io_11u t1_V=$&t1_io_11u vp_V=$&vh_io_11u"
meas tran ga_io_12u find v(xhio.gate) at=12u
meas tran g1_io_12u find v(xhio.g1) at=12u
meas tran g2_io_12u find v(xhio.g2) at=12u
meas tran tt_io_12u find v(xhio.t) at=12u
meas tran t1_io_12u find v(xhio.t1) at=12u
meas tran vh_io_12u find v(vh_io) at=12u
echo "RESULT sample_io_w100u_s2n_default_t12u t_s=12u gate_V=$&ga_io_12u g1_V=$&g1_io_12u g2_V=$&g2_io_12u t_V=$&tt_io_12u t1_V=$&t1_io_12u vp_V=$&vh_io_12u"
meas tran ga_io_15u find v(xhio.gate) at=15u
meas tran g1_io_15u find v(xhio.g1) at=15u
meas tran g2_io_15u find v(xhio.g2) at=15u
meas tran tt_io_15u find v(xhio.t) at=15u
meas tran t1_io_15u find v(xhio.t1) at=15u
meas tran vh_io_15u find v(vh_io) at=15u
echo "RESULT sample_io_w100u_s2n_default_t15u t_s=15u gate_V=$&ga_io_15u g1_V=$&g1_io_15u g2_V=$&g2_io_15u t_V=$&tt_io_15u t1_V=$&t1_io_15u vp_V=$&vh_io_15u"
meas tran ga_io_20u find v(xhio.gate) at=20u
meas tran g1_io_20u find v(xhio.g1) at=20u
meas tran g2_io_20u find v(xhio.g2) at=20u
meas tran tt_io_20u find v(xhio.t) at=20u
meas tran t1_io_20u find v(xhio.t1) at=20u
meas tran vh_io_20u find v(vh_io) at=20u
echo "RESULT sample_io_w100u_s2n_default_t20u t_s=20u gate_V=$&ga_io_20u g1_V=$&g1_io_20u g2_V=$&g2_io_20u t_V=$&tt_io_20u t1_V=$&t1_io_20u vp_V=$&vh_io_20u"
meas tran ga_io_30u find v(xhio.gate) at=30u
meas tran g1_io_30u find v(xhio.g1) at=30u
meas tran g2_io_30u find v(xhio.g2) at=30u
meas tran tt_io_30u find v(xhio.t) at=30u
meas tran t1_io_30u find v(xhio.t1) at=30u
meas tran vh_io_30u find v(vh_io) at=30u
echo "RESULT sample_io_w100u_s2n_default_t30u t_s=30u gate_V=$&ga_io_30u g1_V=$&g1_io_30u g2_V=$&g2_io_30u t_V=$&tt_io_30u t1_V=$&t1_io_30u vp_V=$&vh_io_30u"
meas tran ga_io_50u find v(xhio.gate) at=50u
meas tran g1_io_50u find v(xhio.g1) at=50u
meas tran g2_io_50u find v(xhio.g2) at=50u
meas tran tt_io_50u find v(xhio.t) at=50u
meas tran t1_io_50u find v(xhio.t1) at=50u
meas tran vh_io_50u find v(vh_io) at=50u
echo "RESULT sample_io_w100u_s2n_default_t50u t_s=50u gate_V=$&ga_io_50u g1_V=$&g1_io_50u g2_V=$&g2_io_50u t_V=$&tt_io_50u t1_V=$&t1_io_50u vp_V=$&vh_io_50u"
meas tran ga_io_99p9u find v(xhio.gate) at=99.9u
meas tran g1_io_99p9u find v(xhio.g1) at=99.9u
meas tran g2_io_99p9u find v(xhio.g2) at=99.9u
meas tran tt_io_99p9u find v(xhio.t) at=99.9u
meas tran t1_io_99p9u find v(xhio.t1) at=99.9u
meas tran vh_io_99p9u find v(vh_io) at=99.9u
echo "RESULT sample_io_w100u_s2n_default_t99p9u t_s=99.9u gate_V=$&ga_io_99p9u g1_V=$&g1_io_99p9u g2_V=$&g2_io_99p9u t_V=$&tt_io_99p9u t1_V=$&t1_io_99p9u vp_V=$&vh_io_99p9u"
let vpk_core = maximum(v(vh_core))
let idpk_core = maximum(@m.xhcore.xmcl.msky130_fd_pr__nfet_01v8[id])
let ipk_core = maximum(abs(v(ch_core) - v(vh_core))) / 1500
let vgpk_core = maximum(v(xhcore.gate))
let nn_core = length(time)
let tl_core = time[nn_core-1]
let vpe_core = v(vh_core)[nn_core-1]
meas tran tab05_core integ v(ia05_core)
meas tran tab10_core integ v(ia10_core)
let lim_core = tl_core * 0.99
if ( tab05_core > 0 & tab05_core < lim_core )
  meas tran tf05_core when v(xhcore.gate) = 0.5 FALL=1
else
  let tf05_core = -1
end
echo "RESULT pulse_core_w100u_s2n_default window_s=100u tmax_s=2n tol=default vhbm_V=2000 c_F=100p r_ohm=1500 vp_pk_V=$&vpk_core id_xmcl_pk_A=$&idpk_core ipulse_pk_A=$&ipk_core gate_pk_V=$&vgpk_core gate_above_0p5V_s=$&tab05_core gate_above_1p0V_s=$&tab10_core gate_first_below_0p5V_s=$&tf05_core vp_end_V=$&vpe_core"
let pvds = maximum(abs(v(xhcore.g1) - v(vh_core)))
let pvgs = maximum(abs(v(xhcore.t) - v(vh_core)))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_core_w100u_s2n_default_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhcore.g1) - 0))
let pvgs = maximum(abs(v(xhcore.t) - 0))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_core_w100u_s2n_default_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhcore.g2) - v(vh_core)))
let pvgs = maximum(abs(v(xhcore.g1) - v(vh_core)))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_core_w100u_s2n_default_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhcore.g2) - 0))
let pvgs = maximum(abs(v(xhcore.g1) - 0))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_core_w100u_s2n_default_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhcore.gate) - v(vh_core)))
let pvgs = maximum(abs(v(xhcore.g2) - v(vh_core)))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_core_w100u_s2n_default_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhcore.gate) - 0))
let pvgs = maximum(abs(v(xhcore.g2) - 0))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_core_w100u_s2n_default_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vh_core) - 0))
let pvgs = maximum(abs(v(xhcore.gate) - 0))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_core_w100u_s2n_default_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
meas tran ga_core_1u find v(xhcore.gate) at=1u
meas tran g1_core_1u find v(xhcore.g1) at=1u
meas tran g2_core_1u find v(xhcore.g2) at=1u
meas tran tt_core_1u find v(xhcore.t) at=1u
meas tran t1_core_1u find v(xhcore.t1) at=1u
meas tran vh_core_1u find v(vh_core) at=1u
echo "RESULT sample_core_w100u_s2n_default_t1u t_s=1u gate_V=$&ga_core_1u g1_V=$&g1_core_1u g2_V=$&g2_core_1u t_V=$&tt_core_1u t1_V=$&t1_core_1u vp_V=$&vh_core_1u"
meas tran ga_core_2u find v(xhcore.gate) at=2u
meas tran g1_core_2u find v(xhcore.g1) at=2u
meas tran g2_core_2u find v(xhcore.g2) at=2u
meas tran tt_core_2u find v(xhcore.t) at=2u
meas tran t1_core_2u find v(xhcore.t1) at=2u
meas tran vh_core_2u find v(vh_core) at=2u
echo "RESULT sample_core_w100u_s2n_default_t2u t_s=2u gate_V=$&ga_core_2u g1_V=$&g1_core_2u g2_V=$&g2_core_2u t_V=$&tt_core_2u t1_V=$&t1_core_2u vp_V=$&vh_core_2u"
meas tran ga_core_5u find v(xhcore.gate) at=5u
meas tran g1_core_5u find v(xhcore.g1) at=5u
meas tran g2_core_5u find v(xhcore.g2) at=5u
meas tran tt_core_5u find v(xhcore.t) at=5u
meas tran t1_core_5u find v(xhcore.t1) at=5u
meas tran vh_core_5u find v(vh_core) at=5u
echo "RESULT sample_core_w100u_s2n_default_t5u t_s=5u gate_V=$&ga_core_5u g1_V=$&g1_core_5u g2_V=$&g2_core_5u t_V=$&tt_core_5u t1_V=$&t1_core_5u vp_V=$&vh_core_5u"
meas tran ga_core_9p9u find v(xhcore.gate) at=9.9u
meas tran g1_core_9p9u find v(xhcore.g1) at=9.9u
meas tran g2_core_9p9u find v(xhcore.g2) at=9.9u
meas tran tt_core_9p9u find v(xhcore.t) at=9.9u
meas tran t1_core_9p9u find v(xhcore.t1) at=9.9u
meas tran vh_core_9p9u find v(vh_core) at=9.9u
echo "RESULT sample_core_w100u_s2n_default_t9p9u t_s=9.9u gate_V=$&ga_core_9p9u g1_V=$&g1_core_9p9u g2_V=$&g2_core_9p9u t_V=$&tt_core_9p9u t1_V=$&t1_core_9p9u vp_V=$&vh_core_9p9u"
meas tran ga_core_10u find v(xhcore.gate) at=10u
meas tran g1_core_10u find v(xhcore.g1) at=10u
meas tran g2_core_10u find v(xhcore.g2) at=10u
meas tran tt_core_10u find v(xhcore.t) at=10u
meas tran t1_core_10u find v(xhcore.t1) at=10u
meas tran vh_core_10u find v(vh_core) at=10u
echo "RESULT sample_core_w100u_s2n_default_t10u t_s=10u gate_V=$&ga_core_10u g1_V=$&g1_core_10u g2_V=$&g2_core_10u t_V=$&tt_core_10u t1_V=$&t1_core_10u vp_V=$&vh_core_10u"
meas tran ga_core_10p5u find v(xhcore.gate) at=10.5u
meas tran g1_core_10p5u find v(xhcore.g1) at=10.5u
meas tran g2_core_10p5u find v(xhcore.g2) at=10.5u
meas tran tt_core_10p5u find v(xhcore.t) at=10.5u
meas tran t1_core_10p5u find v(xhcore.t1) at=10.5u
meas tran vh_core_10p5u find v(vh_core) at=10.5u
echo "RESULT sample_core_w100u_s2n_default_t10p5u t_s=10.5u gate_V=$&ga_core_10p5u g1_V=$&g1_core_10p5u g2_V=$&g2_core_10p5u t_V=$&tt_core_10p5u t1_V=$&t1_core_10p5u vp_V=$&vh_core_10p5u"
meas tran ga_core_11u find v(xhcore.gate) at=11u
meas tran g1_core_11u find v(xhcore.g1) at=11u
meas tran g2_core_11u find v(xhcore.g2) at=11u
meas tran tt_core_11u find v(xhcore.t) at=11u
meas tran t1_core_11u find v(xhcore.t1) at=11u
meas tran vh_core_11u find v(vh_core) at=11u
echo "RESULT sample_core_w100u_s2n_default_t11u t_s=11u gate_V=$&ga_core_11u g1_V=$&g1_core_11u g2_V=$&g2_core_11u t_V=$&tt_core_11u t1_V=$&t1_core_11u vp_V=$&vh_core_11u"
meas tran ga_core_12u find v(xhcore.gate) at=12u
meas tran g1_core_12u find v(xhcore.g1) at=12u
meas tran g2_core_12u find v(xhcore.g2) at=12u
meas tran tt_core_12u find v(xhcore.t) at=12u
meas tran t1_core_12u find v(xhcore.t1) at=12u
meas tran vh_core_12u find v(vh_core) at=12u
echo "RESULT sample_core_w100u_s2n_default_t12u t_s=12u gate_V=$&ga_core_12u g1_V=$&g1_core_12u g2_V=$&g2_core_12u t_V=$&tt_core_12u t1_V=$&t1_core_12u vp_V=$&vh_core_12u"
meas tran ga_core_15u find v(xhcore.gate) at=15u
meas tran g1_core_15u find v(xhcore.g1) at=15u
meas tran g2_core_15u find v(xhcore.g2) at=15u
meas tran tt_core_15u find v(xhcore.t) at=15u
meas tran t1_core_15u find v(xhcore.t1) at=15u
meas tran vh_core_15u find v(vh_core) at=15u
echo "RESULT sample_core_w100u_s2n_default_t15u t_s=15u gate_V=$&ga_core_15u g1_V=$&g1_core_15u g2_V=$&g2_core_15u t_V=$&tt_core_15u t1_V=$&t1_core_15u vp_V=$&vh_core_15u"
meas tran ga_core_20u find v(xhcore.gate) at=20u
meas tran g1_core_20u find v(xhcore.g1) at=20u
meas tran g2_core_20u find v(xhcore.g2) at=20u
meas tran tt_core_20u find v(xhcore.t) at=20u
meas tran t1_core_20u find v(xhcore.t1) at=20u
meas tran vh_core_20u find v(vh_core) at=20u
echo "RESULT sample_core_w100u_s2n_default_t20u t_s=20u gate_V=$&ga_core_20u g1_V=$&g1_core_20u g2_V=$&g2_core_20u t_V=$&tt_core_20u t1_V=$&t1_core_20u vp_V=$&vh_core_20u"
meas tran ga_core_30u find v(xhcore.gate) at=30u
meas tran g1_core_30u find v(xhcore.g1) at=30u
meas tran g2_core_30u find v(xhcore.g2) at=30u
meas tran tt_core_30u find v(xhcore.t) at=30u
meas tran t1_core_30u find v(xhcore.t1) at=30u
meas tran vh_core_30u find v(vh_core) at=30u
echo "RESULT sample_core_w100u_s2n_default_t30u t_s=30u gate_V=$&ga_core_30u g1_V=$&g1_core_30u g2_V=$&g2_core_30u t_V=$&tt_core_30u t1_V=$&t1_core_30u vp_V=$&vh_core_30u"
meas tran ga_core_50u find v(xhcore.gate) at=50u
meas tran g1_core_50u find v(xhcore.g1) at=50u
meas tran g2_core_50u find v(xhcore.g2) at=50u
meas tran tt_core_50u find v(xhcore.t) at=50u
meas tran t1_core_50u find v(xhcore.t1) at=50u
meas tran vh_core_50u find v(vh_core) at=50u
echo "RESULT sample_core_w100u_s2n_default_t50u t_s=50u gate_V=$&ga_core_50u g1_V=$&g1_core_50u g2_V=$&g2_core_50u t_V=$&tt_core_50u t1_V=$&t1_core_50u vp_V=$&vh_core_50u"
meas tran ga_core_99p9u find v(xhcore.gate) at=99.9u
meas tran g1_core_99p9u find v(xhcore.g1) at=99.9u
meas tran g2_core_99p9u find v(xhcore.g2) at=99.9u
meas tran tt_core_99p9u find v(xhcore.t) at=99.9u
meas tran t1_core_99p9u find v(xhcore.t1) at=99.9u
meas tran vh_core_99p9u find v(vh_core) at=99.9u
echo "RESULT sample_core_w100u_s2n_default_t99p9u t_s=99.9u gate_V=$&ga_core_99p9u g1_V=$&g1_core_99p9u g2_V=$&g2_core_99p9u t_V=$&tt_core_99p9u t1_V=$&t1_core_99p9u vp_V=$&vh_core_99p9u"
option reltol=1e-6 abstol=1e-15 vntol=1e-9
tran 2n 100u 0 2n uic
let vpk_io = maximum(v(vh_io))
let idpk_io = maximum(@m.xhio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let ipk_io = maximum(abs(v(ch_io) - v(vh_io))) / 1500
let vgpk_io = maximum(v(xhio.gate))
let nn_io = length(time)
let tl_io = time[nn_io-1]
let vpe_io = v(vh_io)[nn_io-1]
meas tran tab05_io integ v(ia05_io)
meas tran tab10_io integ v(ia10_io)
let lim_io = tl_io * 0.99
if ( tab05_io > 0 & tab05_io < lim_io )
  meas tran tf05_io when v(xhio.gate) = 0.5 FALL=1
else
  let tf05_io = -1
end
echo "RESULT pulse_io_w100u_s2n_tight window_s=100u tmax_s=2n tol=tight vhbm_V=2000 c_F=100p r_ohm=1500 vp_pk_V=$&vpk_io id_xmcl_pk_A=$&idpk_io ipulse_pk_A=$&ipk_io gate_pk_V=$&vgpk_io gate_above_0p5V_s=$&tab05_io gate_above_1p0V_s=$&tab10_io gate_first_below_0p5V_s=$&tf05_io vp_end_V=$&vpe_io"
let pvds = maximum(abs(v(xhio.g1) - v(vh_io)))
let pvgs = maximum(abs(v(xhio.t) - v(vh_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_w100u_s2n_tight_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhio.g1) - 0))
let pvgs = maximum(abs(v(xhio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_w100u_s2n_tight_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhio.g2) - v(vh_io)))
let pvgs = maximum(abs(v(xhio.g1) - v(vh_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_w100u_s2n_tight_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhio.g2) - 0))
let pvgs = maximum(abs(v(xhio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_w100u_s2n_tight_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhio.gate) - v(vh_io)))
let pvgs = maximum(abs(v(xhio.g2) - v(vh_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_w100u_s2n_tight_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhio.gate) - 0))
let pvgs = maximum(abs(v(xhio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_w100u_s2n_tight_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vh_io) - 0))
let pvgs = maximum(abs(v(xhio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_w100u_s2n_tight_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
meas tran ga_io_1u find v(xhio.gate) at=1u
meas tran g1_io_1u find v(xhio.g1) at=1u
meas tran g2_io_1u find v(xhio.g2) at=1u
meas tran tt_io_1u find v(xhio.t) at=1u
meas tran t1_io_1u find v(xhio.t1) at=1u
meas tran vh_io_1u find v(vh_io) at=1u
echo "RESULT sample_io_w100u_s2n_tight_t1u t_s=1u gate_V=$&ga_io_1u g1_V=$&g1_io_1u g2_V=$&g2_io_1u t_V=$&tt_io_1u t1_V=$&t1_io_1u vp_V=$&vh_io_1u"
meas tran ga_io_2u find v(xhio.gate) at=2u
meas tran g1_io_2u find v(xhio.g1) at=2u
meas tran g2_io_2u find v(xhio.g2) at=2u
meas tran tt_io_2u find v(xhio.t) at=2u
meas tran t1_io_2u find v(xhio.t1) at=2u
meas tran vh_io_2u find v(vh_io) at=2u
echo "RESULT sample_io_w100u_s2n_tight_t2u t_s=2u gate_V=$&ga_io_2u g1_V=$&g1_io_2u g2_V=$&g2_io_2u t_V=$&tt_io_2u t1_V=$&t1_io_2u vp_V=$&vh_io_2u"
meas tran ga_io_5u find v(xhio.gate) at=5u
meas tran g1_io_5u find v(xhio.g1) at=5u
meas tran g2_io_5u find v(xhio.g2) at=5u
meas tran tt_io_5u find v(xhio.t) at=5u
meas tran t1_io_5u find v(xhio.t1) at=5u
meas tran vh_io_5u find v(vh_io) at=5u
echo "RESULT sample_io_w100u_s2n_tight_t5u t_s=5u gate_V=$&ga_io_5u g1_V=$&g1_io_5u g2_V=$&g2_io_5u t_V=$&tt_io_5u t1_V=$&t1_io_5u vp_V=$&vh_io_5u"
meas tran ga_io_9p9u find v(xhio.gate) at=9.9u
meas tran g1_io_9p9u find v(xhio.g1) at=9.9u
meas tran g2_io_9p9u find v(xhio.g2) at=9.9u
meas tran tt_io_9p9u find v(xhio.t) at=9.9u
meas tran t1_io_9p9u find v(xhio.t1) at=9.9u
meas tran vh_io_9p9u find v(vh_io) at=9.9u
echo "RESULT sample_io_w100u_s2n_tight_t9p9u t_s=9.9u gate_V=$&ga_io_9p9u g1_V=$&g1_io_9p9u g2_V=$&g2_io_9p9u t_V=$&tt_io_9p9u t1_V=$&t1_io_9p9u vp_V=$&vh_io_9p9u"
meas tran ga_io_10u find v(xhio.gate) at=10u
meas tran g1_io_10u find v(xhio.g1) at=10u
meas tran g2_io_10u find v(xhio.g2) at=10u
meas tran tt_io_10u find v(xhio.t) at=10u
meas tran t1_io_10u find v(xhio.t1) at=10u
meas tran vh_io_10u find v(vh_io) at=10u
echo "RESULT sample_io_w100u_s2n_tight_t10u t_s=10u gate_V=$&ga_io_10u g1_V=$&g1_io_10u g2_V=$&g2_io_10u t_V=$&tt_io_10u t1_V=$&t1_io_10u vp_V=$&vh_io_10u"
meas tran ga_io_10p5u find v(xhio.gate) at=10.5u
meas tran g1_io_10p5u find v(xhio.g1) at=10.5u
meas tran g2_io_10p5u find v(xhio.g2) at=10.5u
meas tran tt_io_10p5u find v(xhio.t) at=10.5u
meas tran t1_io_10p5u find v(xhio.t1) at=10.5u
meas tran vh_io_10p5u find v(vh_io) at=10.5u
echo "RESULT sample_io_w100u_s2n_tight_t10p5u t_s=10.5u gate_V=$&ga_io_10p5u g1_V=$&g1_io_10p5u g2_V=$&g2_io_10p5u t_V=$&tt_io_10p5u t1_V=$&t1_io_10p5u vp_V=$&vh_io_10p5u"
meas tran ga_io_11u find v(xhio.gate) at=11u
meas tran g1_io_11u find v(xhio.g1) at=11u
meas tran g2_io_11u find v(xhio.g2) at=11u
meas tran tt_io_11u find v(xhio.t) at=11u
meas tran t1_io_11u find v(xhio.t1) at=11u
meas tran vh_io_11u find v(vh_io) at=11u
echo "RESULT sample_io_w100u_s2n_tight_t11u t_s=11u gate_V=$&ga_io_11u g1_V=$&g1_io_11u g2_V=$&g2_io_11u t_V=$&tt_io_11u t1_V=$&t1_io_11u vp_V=$&vh_io_11u"
meas tran ga_io_12u find v(xhio.gate) at=12u
meas tran g1_io_12u find v(xhio.g1) at=12u
meas tran g2_io_12u find v(xhio.g2) at=12u
meas tran tt_io_12u find v(xhio.t) at=12u
meas tran t1_io_12u find v(xhio.t1) at=12u
meas tran vh_io_12u find v(vh_io) at=12u
echo "RESULT sample_io_w100u_s2n_tight_t12u t_s=12u gate_V=$&ga_io_12u g1_V=$&g1_io_12u g2_V=$&g2_io_12u t_V=$&tt_io_12u t1_V=$&t1_io_12u vp_V=$&vh_io_12u"
meas tran ga_io_15u find v(xhio.gate) at=15u
meas tran g1_io_15u find v(xhio.g1) at=15u
meas tran g2_io_15u find v(xhio.g2) at=15u
meas tran tt_io_15u find v(xhio.t) at=15u
meas tran t1_io_15u find v(xhio.t1) at=15u
meas tran vh_io_15u find v(vh_io) at=15u
echo "RESULT sample_io_w100u_s2n_tight_t15u t_s=15u gate_V=$&ga_io_15u g1_V=$&g1_io_15u g2_V=$&g2_io_15u t_V=$&tt_io_15u t1_V=$&t1_io_15u vp_V=$&vh_io_15u"
meas tran ga_io_20u find v(xhio.gate) at=20u
meas tran g1_io_20u find v(xhio.g1) at=20u
meas tran g2_io_20u find v(xhio.g2) at=20u
meas tran tt_io_20u find v(xhio.t) at=20u
meas tran t1_io_20u find v(xhio.t1) at=20u
meas tran vh_io_20u find v(vh_io) at=20u
echo "RESULT sample_io_w100u_s2n_tight_t20u t_s=20u gate_V=$&ga_io_20u g1_V=$&g1_io_20u g2_V=$&g2_io_20u t_V=$&tt_io_20u t1_V=$&t1_io_20u vp_V=$&vh_io_20u"
meas tran ga_io_30u find v(xhio.gate) at=30u
meas tran g1_io_30u find v(xhio.g1) at=30u
meas tran g2_io_30u find v(xhio.g2) at=30u
meas tran tt_io_30u find v(xhio.t) at=30u
meas tran t1_io_30u find v(xhio.t1) at=30u
meas tran vh_io_30u find v(vh_io) at=30u
echo "RESULT sample_io_w100u_s2n_tight_t30u t_s=30u gate_V=$&ga_io_30u g1_V=$&g1_io_30u g2_V=$&g2_io_30u t_V=$&tt_io_30u t1_V=$&t1_io_30u vp_V=$&vh_io_30u"
meas tran ga_io_50u find v(xhio.gate) at=50u
meas tran g1_io_50u find v(xhio.g1) at=50u
meas tran g2_io_50u find v(xhio.g2) at=50u
meas tran tt_io_50u find v(xhio.t) at=50u
meas tran t1_io_50u find v(xhio.t1) at=50u
meas tran vh_io_50u find v(vh_io) at=50u
echo "RESULT sample_io_w100u_s2n_tight_t50u t_s=50u gate_V=$&ga_io_50u g1_V=$&g1_io_50u g2_V=$&g2_io_50u t_V=$&tt_io_50u t1_V=$&t1_io_50u vp_V=$&vh_io_50u"
meas tran ga_io_99p9u find v(xhio.gate) at=99.9u
meas tran g1_io_99p9u find v(xhio.g1) at=99.9u
meas tran g2_io_99p9u find v(xhio.g2) at=99.9u
meas tran tt_io_99p9u find v(xhio.t) at=99.9u
meas tran t1_io_99p9u find v(xhio.t1) at=99.9u
meas tran vh_io_99p9u find v(vh_io) at=99.9u
echo "RESULT sample_io_w100u_s2n_tight_t99p9u t_s=99.9u gate_V=$&ga_io_99p9u g1_V=$&g1_io_99p9u g2_V=$&g2_io_99p9u t_V=$&tt_io_99p9u t1_V=$&t1_io_99p9u vp_V=$&vh_io_99p9u"
let vpk_core = maximum(v(vh_core))
let idpk_core = maximum(@m.xhcore.xmcl.msky130_fd_pr__nfet_01v8[id])
let ipk_core = maximum(abs(v(ch_core) - v(vh_core))) / 1500
let vgpk_core = maximum(v(xhcore.gate))
let nn_core = length(time)
let tl_core = time[nn_core-1]
let vpe_core = v(vh_core)[nn_core-1]
meas tran tab05_core integ v(ia05_core)
meas tran tab10_core integ v(ia10_core)
let lim_core = tl_core * 0.99
if ( tab05_core > 0 & tab05_core < lim_core )
  meas tran tf05_core when v(xhcore.gate) = 0.5 FALL=1
else
  let tf05_core = -1
end
echo "RESULT pulse_core_w100u_s2n_tight window_s=100u tmax_s=2n tol=tight vhbm_V=2000 c_F=100p r_ohm=1500 vp_pk_V=$&vpk_core id_xmcl_pk_A=$&idpk_core ipulse_pk_A=$&ipk_core gate_pk_V=$&vgpk_core gate_above_0p5V_s=$&tab05_core gate_above_1p0V_s=$&tab10_core gate_first_below_0p5V_s=$&tf05_core vp_end_V=$&vpe_core"
let pvds = maximum(abs(v(xhcore.g1) - v(vh_core)))
let pvgs = maximum(abs(v(xhcore.t) - v(vh_core)))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_core_w100u_s2n_tight_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhcore.g1) - 0))
let pvgs = maximum(abs(v(xhcore.t) - 0))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_core_w100u_s2n_tight_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhcore.g2) - v(vh_core)))
let pvgs = maximum(abs(v(xhcore.g1) - v(vh_core)))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_core_w100u_s2n_tight_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhcore.g2) - 0))
let pvgs = maximum(abs(v(xhcore.g1) - 0))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_core_w100u_s2n_tight_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhcore.gate) - v(vh_core)))
let pvgs = maximum(abs(v(xhcore.g2) - v(vh_core)))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_core_w100u_s2n_tight_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhcore.gate) - 0))
let pvgs = maximum(abs(v(xhcore.g2) - 0))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_core_w100u_s2n_tight_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vh_core) - 0))
let pvgs = maximum(abs(v(xhcore.gate) - 0))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_core_w100u_s2n_tight_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
meas tran ga_core_1u find v(xhcore.gate) at=1u
meas tran g1_core_1u find v(xhcore.g1) at=1u
meas tran g2_core_1u find v(xhcore.g2) at=1u
meas tran tt_core_1u find v(xhcore.t) at=1u
meas tran t1_core_1u find v(xhcore.t1) at=1u
meas tran vh_core_1u find v(vh_core) at=1u
echo "RESULT sample_core_w100u_s2n_tight_t1u t_s=1u gate_V=$&ga_core_1u g1_V=$&g1_core_1u g2_V=$&g2_core_1u t_V=$&tt_core_1u t1_V=$&t1_core_1u vp_V=$&vh_core_1u"
meas tran ga_core_2u find v(xhcore.gate) at=2u
meas tran g1_core_2u find v(xhcore.g1) at=2u
meas tran g2_core_2u find v(xhcore.g2) at=2u
meas tran tt_core_2u find v(xhcore.t) at=2u
meas tran t1_core_2u find v(xhcore.t1) at=2u
meas tran vh_core_2u find v(vh_core) at=2u
echo "RESULT sample_core_w100u_s2n_tight_t2u t_s=2u gate_V=$&ga_core_2u g1_V=$&g1_core_2u g2_V=$&g2_core_2u t_V=$&tt_core_2u t1_V=$&t1_core_2u vp_V=$&vh_core_2u"
meas tran ga_core_5u find v(xhcore.gate) at=5u
meas tran g1_core_5u find v(xhcore.g1) at=5u
meas tran g2_core_5u find v(xhcore.g2) at=5u
meas tran tt_core_5u find v(xhcore.t) at=5u
meas tran t1_core_5u find v(xhcore.t1) at=5u
meas tran vh_core_5u find v(vh_core) at=5u
echo "RESULT sample_core_w100u_s2n_tight_t5u t_s=5u gate_V=$&ga_core_5u g1_V=$&g1_core_5u g2_V=$&g2_core_5u t_V=$&tt_core_5u t1_V=$&t1_core_5u vp_V=$&vh_core_5u"
meas tran ga_core_9p9u find v(xhcore.gate) at=9.9u
meas tran g1_core_9p9u find v(xhcore.g1) at=9.9u
meas tran g2_core_9p9u find v(xhcore.g2) at=9.9u
meas tran tt_core_9p9u find v(xhcore.t) at=9.9u
meas tran t1_core_9p9u find v(xhcore.t1) at=9.9u
meas tran vh_core_9p9u find v(vh_core) at=9.9u
echo "RESULT sample_core_w100u_s2n_tight_t9p9u t_s=9.9u gate_V=$&ga_core_9p9u g1_V=$&g1_core_9p9u g2_V=$&g2_core_9p9u t_V=$&tt_core_9p9u t1_V=$&t1_core_9p9u vp_V=$&vh_core_9p9u"
meas tran ga_core_10u find v(xhcore.gate) at=10u
meas tran g1_core_10u find v(xhcore.g1) at=10u
meas tran g2_core_10u find v(xhcore.g2) at=10u
meas tran tt_core_10u find v(xhcore.t) at=10u
meas tran t1_core_10u find v(xhcore.t1) at=10u
meas tran vh_core_10u find v(vh_core) at=10u
echo "RESULT sample_core_w100u_s2n_tight_t10u t_s=10u gate_V=$&ga_core_10u g1_V=$&g1_core_10u g2_V=$&g2_core_10u t_V=$&tt_core_10u t1_V=$&t1_core_10u vp_V=$&vh_core_10u"
meas tran ga_core_10p5u find v(xhcore.gate) at=10.5u
meas tran g1_core_10p5u find v(xhcore.g1) at=10.5u
meas tran g2_core_10p5u find v(xhcore.g2) at=10.5u
meas tran tt_core_10p5u find v(xhcore.t) at=10.5u
meas tran t1_core_10p5u find v(xhcore.t1) at=10.5u
meas tran vh_core_10p5u find v(vh_core) at=10.5u
echo "RESULT sample_core_w100u_s2n_tight_t10p5u t_s=10.5u gate_V=$&ga_core_10p5u g1_V=$&g1_core_10p5u g2_V=$&g2_core_10p5u t_V=$&tt_core_10p5u t1_V=$&t1_core_10p5u vp_V=$&vh_core_10p5u"
meas tran ga_core_11u find v(xhcore.gate) at=11u
meas tran g1_core_11u find v(xhcore.g1) at=11u
meas tran g2_core_11u find v(xhcore.g2) at=11u
meas tran tt_core_11u find v(xhcore.t) at=11u
meas tran t1_core_11u find v(xhcore.t1) at=11u
meas tran vh_core_11u find v(vh_core) at=11u
echo "RESULT sample_core_w100u_s2n_tight_t11u t_s=11u gate_V=$&ga_core_11u g1_V=$&g1_core_11u g2_V=$&g2_core_11u t_V=$&tt_core_11u t1_V=$&t1_core_11u vp_V=$&vh_core_11u"
meas tran ga_core_12u find v(xhcore.gate) at=12u
meas tran g1_core_12u find v(xhcore.g1) at=12u
meas tran g2_core_12u find v(xhcore.g2) at=12u
meas tran tt_core_12u find v(xhcore.t) at=12u
meas tran t1_core_12u find v(xhcore.t1) at=12u
meas tran vh_core_12u find v(vh_core) at=12u
echo "RESULT sample_core_w100u_s2n_tight_t12u t_s=12u gate_V=$&ga_core_12u g1_V=$&g1_core_12u g2_V=$&g2_core_12u t_V=$&tt_core_12u t1_V=$&t1_core_12u vp_V=$&vh_core_12u"
meas tran ga_core_15u find v(xhcore.gate) at=15u
meas tran g1_core_15u find v(xhcore.g1) at=15u
meas tran g2_core_15u find v(xhcore.g2) at=15u
meas tran tt_core_15u find v(xhcore.t) at=15u
meas tran t1_core_15u find v(xhcore.t1) at=15u
meas tran vh_core_15u find v(vh_core) at=15u
echo "RESULT sample_core_w100u_s2n_tight_t15u t_s=15u gate_V=$&ga_core_15u g1_V=$&g1_core_15u g2_V=$&g2_core_15u t_V=$&tt_core_15u t1_V=$&t1_core_15u vp_V=$&vh_core_15u"
meas tran ga_core_20u find v(xhcore.gate) at=20u
meas tran g1_core_20u find v(xhcore.g1) at=20u
meas tran g2_core_20u find v(xhcore.g2) at=20u
meas tran tt_core_20u find v(xhcore.t) at=20u
meas tran t1_core_20u find v(xhcore.t1) at=20u
meas tran vh_core_20u find v(vh_core) at=20u
echo "RESULT sample_core_w100u_s2n_tight_t20u t_s=20u gate_V=$&ga_core_20u g1_V=$&g1_core_20u g2_V=$&g2_core_20u t_V=$&tt_core_20u t1_V=$&t1_core_20u vp_V=$&vh_core_20u"
meas tran ga_core_30u find v(xhcore.gate) at=30u
meas tran g1_core_30u find v(xhcore.g1) at=30u
meas tran g2_core_30u find v(xhcore.g2) at=30u
meas tran tt_core_30u find v(xhcore.t) at=30u
meas tran t1_core_30u find v(xhcore.t1) at=30u
meas tran vh_core_30u find v(vh_core) at=30u
echo "RESULT sample_core_w100u_s2n_tight_t30u t_s=30u gate_V=$&ga_core_30u g1_V=$&g1_core_30u g2_V=$&g2_core_30u t_V=$&tt_core_30u t1_V=$&t1_core_30u vp_V=$&vh_core_30u"
meas tran ga_core_50u find v(xhcore.gate) at=50u
meas tran g1_core_50u find v(xhcore.g1) at=50u
meas tran g2_core_50u find v(xhcore.g2) at=50u
meas tran tt_core_50u find v(xhcore.t) at=50u
meas tran t1_core_50u find v(xhcore.t1) at=50u
meas tran vh_core_50u find v(vh_core) at=50u
echo "RESULT sample_core_w100u_s2n_tight_t50u t_s=50u gate_V=$&ga_core_50u g1_V=$&g1_core_50u g2_V=$&g2_core_50u t_V=$&tt_core_50u t1_V=$&t1_core_50u vp_V=$&vh_core_50u"
meas tran ga_core_99p9u find v(xhcore.gate) at=99.9u
meas tran g1_core_99p9u find v(xhcore.g1) at=99.9u
meas tran g2_core_99p9u find v(xhcore.g2) at=99.9u
meas tran tt_core_99p9u find v(xhcore.t) at=99.9u
meas tran t1_core_99p9u find v(xhcore.t1) at=99.9u
meas tran vh_core_99p9u find v(vh_core) at=99.9u
echo "RESULT sample_core_w100u_s2n_tight_t99p9u t_s=99.9u gate_V=$&ga_core_99p9u g1_V=$&g1_core_99p9u g2_V=$&g2_core_99p9u t_V=$&tt_core_99p9u t1_V=$&t1_core_99p9u vp_V=$&vh_core_99p9u"
option reltol=1e-3 abstol=1e-12 vntol=1e-6
tran 20n 1m 0 20n uic
let vpk_io = maximum(v(vh_io))
let idpk_io = maximum(@m.xhio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let ipk_io = maximum(abs(v(ch_io) - v(vh_io))) / 1500
let vgpk_io = maximum(v(xhio.gate))
let nn_io = length(time)
let tl_io = time[nn_io-1]
let vpe_io = v(vh_io)[nn_io-1]
meas tran tab05_io integ v(ia05_io)
meas tran tab10_io integ v(ia10_io)
let lim_io = tl_io * 0.99
if ( tab05_io > 0 & tab05_io < lim_io )
  meas tran tf05_io when v(xhio.gate) = 0.5 FALL=1
else
  let tf05_io = -1
end
echo "RESULT pulse_io_w1m_s20n_default window_s=1m tmax_s=20n tol=default vhbm_V=2000 c_F=100p r_ohm=1500 vp_pk_V=$&vpk_io id_xmcl_pk_A=$&idpk_io ipulse_pk_A=$&ipk_io gate_pk_V=$&vgpk_io gate_above_0p5V_s=$&tab05_io gate_above_1p0V_s=$&tab10_io gate_first_below_0p5V_s=$&tf05_io vp_end_V=$&vpe_io"
let pvds = maximum(abs(v(xhio.g1) - v(vh_io)))
let pvgs = maximum(abs(v(xhio.t) - v(vh_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_w1m_s20n_default_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhio.g1) - 0))
let pvgs = maximum(abs(v(xhio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_w1m_s20n_default_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhio.g2) - v(vh_io)))
let pvgs = maximum(abs(v(xhio.g1) - v(vh_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_w1m_s20n_default_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhio.g2) - 0))
let pvgs = maximum(abs(v(xhio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_w1m_s20n_default_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhio.gate) - v(vh_io)))
let pvgs = maximum(abs(v(xhio.g2) - v(vh_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_w1m_s20n_default_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhio.gate) - 0))
let pvgs = maximum(abs(v(xhio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_w1m_s20n_default_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vh_io) - 0))
let pvgs = maximum(abs(v(xhio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_w1m_s20n_default_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
meas tran ga_io_1u find v(xhio.gate) at=1u
meas tran g1_io_1u find v(xhio.g1) at=1u
meas tran g2_io_1u find v(xhio.g2) at=1u
meas tran tt_io_1u find v(xhio.t) at=1u
meas tran t1_io_1u find v(xhio.t1) at=1u
meas tran vh_io_1u find v(vh_io) at=1u
echo "RESULT sample_io_w1m_s20n_default_t1u t_s=1u gate_V=$&ga_io_1u g1_V=$&g1_io_1u g2_V=$&g2_io_1u t_V=$&tt_io_1u t1_V=$&t1_io_1u vp_V=$&vh_io_1u"
meas tran ga_io_2u find v(xhio.gate) at=2u
meas tran g1_io_2u find v(xhio.g1) at=2u
meas tran g2_io_2u find v(xhio.g2) at=2u
meas tran tt_io_2u find v(xhio.t) at=2u
meas tran t1_io_2u find v(xhio.t1) at=2u
meas tran vh_io_2u find v(vh_io) at=2u
echo "RESULT sample_io_w1m_s20n_default_t2u t_s=2u gate_V=$&ga_io_2u g1_V=$&g1_io_2u g2_V=$&g2_io_2u t_V=$&tt_io_2u t1_V=$&t1_io_2u vp_V=$&vh_io_2u"
meas tran ga_io_5u find v(xhio.gate) at=5u
meas tran g1_io_5u find v(xhio.g1) at=5u
meas tran g2_io_5u find v(xhio.g2) at=5u
meas tran tt_io_5u find v(xhio.t) at=5u
meas tran t1_io_5u find v(xhio.t1) at=5u
meas tran vh_io_5u find v(vh_io) at=5u
echo "RESULT sample_io_w1m_s20n_default_t5u t_s=5u gate_V=$&ga_io_5u g1_V=$&g1_io_5u g2_V=$&g2_io_5u t_V=$&tt_io_5u t1_V=$&t1_io_5u vp_V=$&vh_io_5u"
meas tran ga_io_9p9u find v(xhio.gate) at=9.9u
meas tran g1_io_9p9u find v(xhio.g1) at=9.9u
meas tran g2_io_9p9u find v(xhio.g2) at=9.9u
meas tran tt_io_9p9u find v(xhio.t) at=9.9u
meas tran t1_io_9p9u find v(xhio.t1) at=9.9u
meas tran vh_io_9p9u find v(vh_io) at=9.9u
echo "RESULT sample_io_w1m_s20n_default_t9p9u t_s=9.9u gate_V=$&ga_io_9p9u g1_V=$&g1_io_9p9u g2_V=$&g2_io_9p9u t_V=$&tt_io_9p9u t1_V=$&t1_io_9p9u vp_V=$&vh_io_9p9u"
meas tran ga_io_10u find v(xhio.gate) at=10u
meas tran g1_io_10u find v(xhio.g1) at=10u
meas tran g2_io_10u find v(xhio.g2) at=10u
meas tran tt_io_10u find v(xhio.t) at=10u
meas tran t1_io_10u find v(xhio.t1) at=10u
meas tran vh_io_10u find v(vh_io) at=10u
echo "RESULT sample_io_w1m_s20n_default_t10u t_s=10u gate_V=$&ga_io_10u g1_V=$&g1_io_10u g2_V=$&g2_io_10u t_V=$&tt_io_10u t1_V=$&t1_io_10u vp_V=$&vh_io_10u"
meas tran ga_io_10p5u find v(xhio.gate) at=10.5u
meas tran g1_io_10p5u find v(xhio.g1) at=10.5u
meas tran g2_io_10p5u find v(xhio.g2) at=10.5u
meas tran tt_io_10p5u find v(xhio.t) at=10.5u
meas tran t1_io_10p5u find v(xhio.t1) at=10.5u
meas tran vh_io_10p5u find v(vh_io) at=10.5u
echo "RESULT sample_io_w1m_s20n_default_t10p5u t_s=10.5u gate_V=$&ga_io_10p5u g1_V=$&g1_io_10p5u g2_V=$&g2_io_10p5u t_V=$&tt_io_10p5u t1_V=$&t1_io_10p5u vp_V=$&vh_io_10p5u"
meas tran ga_io_11u find v(xhio.gate) at=11u
meas tran g1_io_11u find v(xhio.g1) at=11u
meas tran g2_io_11u find v(xhio.g2) at=11u
meas tran tt_io_11u find v(xhio.t) at=11u
meas tran t1_io_11u find v(xhio.t1) at=11u
meas tran vh_io_11u find v(vh_io) at=11u
echo "RESULT sample_io_w1m_s20n_default_t11u t_s=11u gate_V=$&ga_io_11u g1_V=$&g1_io_11u g2_V=$&g2_io_11u t_V=$&tt_io_11u t1_V=$&t1_io_11u vp_V=$&vh_io_11u"
meas tran ga_io_12u find v(xhio.gate) at=12u
meas tran g1_io_12u find v(xhio.g1) at=12u
meas tran g2_io_12u find v(xhio.g2) at=12u
meas tran tt_io_12u find v(xhio.t) at=12u
meas tran t1_io_12u find v(xhio.t1) at=12u
meas tran vh_io_12u find v(vh_io) at=12u
echo "RESULT sample_io_w1m_s20n_default_t12u t_s=12u gate_V=$&ga_io_12u g1_V=$&g1_io_12u g2_V=$&g2_io_12u t_V=$&tt_io_12u t1_V=$&t1_io_12u vp_V=$&vh_io_12u"
meas tran ga_io_15u find v(xhio.gate) at=15u
meas tran g1_io_15u find v(xhio.g1) at=15u
meas tran g2_io_15u find v(xhio.g2) at=15u
meas tran tt_io_15u find v(xhio.t) at=15u
meas tran t1_io_15u find v(xhio.t1) at=15u
meas tran vh_io_15u find v(vh_io) at=15u
echo "RESULT sample_io_w1m_s20n_default_t15u t_s=15u gate_V=$&ga_io_15u g1_V=$&g1_io_15u g2_V=$&g2_io_15u t_V=$&tt_io_15u t1_V=$&t1_io_15u vp_V=$&vh_io_15u"
meas tran ga_io_20u find v(xhio.gate) at=20u
meas tran g1_io_20u find v(xhio.g1) at=20u
meas tran g2_io_20u find v(xhio.g2) at=20u
meas tran tt_io_20u find v(xhio.t) at=20u
meas tran t1_io_20u find v(xhio.t1) at=20u
meas tran vh_io_20u find v(vh_io) at=20u
echo "RESULT sample_io_w1m_s20n_default_t20u t_s=20u gate_V=$&ga_io_20u g1_V=$&g1_io_20u g2_V=$&g2_io_20u t_V=$&tt_io_20u t1_V=$&t1_io_20u vp_V=$&vh_io_20u"
meas tran ga_io_30u find v(xhio.gate) at=30u
meas tran g1_io_30u find v(xhio.g1) at=30u
meas tran g2_io_30u find v(xhio.g2) at=30u
meas tran tt_io_30u find v(xhio.t) at=30u
meas tran t1_io_30u find v(xhio.t1) at=30u
meas tran vh_io_30u find v(vh_io) at=30u
echo "RESULT sample_io_w1m_s20n_default_t30u t_s=30u gate_V=$&ga_io_30u g1_V=$&g1_io_30u g2_V=$&g2_io_30u t_V=$&tt_io_30u t1_V=$&t1_io_30u vp_V=$&vh_io_30u"
meas tran ga_io_50u find v(xhio.gate) at=50u
meas tran g1_io_50u find v(xhio.g1) at=50u
meas tran g2_io_50u find v(xhio.g2) at=50u
meas tran tt_io_50u find v(xhio.t) at=50u
meas tran t1_io_50u find v(xhio.t1) at=50u
meas tran vh_io_50u find v(vh_io) at=50u
echo "RESULT sample_io_w1m_s20n_default_t50u t_s=50u gate_V=$&ga_io_50u g1_V=$&g1_io_50u g2_V=$&g2_io_50u t_V=$&tt_io_50u t1_V=$&t1_io_50u vp_V=$&vh_io_50u"
meas tran ga_io_100u find v(xhio.gate) at=100u
meas tran g1_io_100u find v(xhio.g1) at=100u
meas tran g2_io_100u find v(xhio.g2) at=100u
meas tran tt_io_100u find v(xhio.t) at=100u
meas tran t1_io_100u find v(xhio.t1) at=100u
meas tran vh_io_100u find v(vh_io) at=100u
echo "RESULT sample_io_w1m_s20n_default_t100u t_s=100u gate_V=$&ga_io_100u g1_V=$&g1_io_100u g2_V=$&g2_io_100u t_V=$&tt_io_100u t1_V=$&t1_io_100u vp_V=$&vh_io_100u"
meas tran ga_io_200u find v(xhio.gate) at=200u
meas tran g1_io_200u find v(xhio.g1) at=200u
meas tran g2_io_200u find v(xhio.g2) at=200u
meas tran tt_io_200u find v(xhio.t) at=200u
meas tran t1_io_200u find v(xhio.t1) at=200u
meas tran vh_io_200u find v(vh_io) at=200u
echo "RESULT sample_io_w1m_s20n_default_t200u t_s=200u gate_V=$&ga_io_200u g1_V=$&g1_io_200u g2_V=$&g2_io_200u t_V=$&tt_io_200u t1_V=$&t1_io_200u vp_V=$&vh_io_200u"
meas tran ga_io_500u find v(xhio.gate) at=500u
meas tran g1_io_500u find v(xhio.g1) at=500u
meas tran g2_io_500u find v(xhio.g2) at=500u
meas tran tt_io_500u find v(xhio.t) at=500u
meas tran t1_io_500u find v(xhio.t1) at=500u
meas tran vh_io_500u find v(vh_io) at=500u
echo "RESULT sample_io_w1m_s20n_default_t500u t_s=500u gate_V=$&ga_io_500u g1_V=$&g1_io_500u g2_V=$&g2_io_500u t_V=$&tt_io_500u t1_V=$&t1_io_500u vp_V=$&vh_io_500u"
meas tran ga_io_999u find v(xhio.gate) at=999u
meas tran g1_io_999u find v(xhio.g1) at=999u
meas tran g2_io_999u find v(xhio.g2) at=999u
meas tran tt_io_999u find v(xhio.t) at=999u
meas tran t1_io_999u find v(xhio.t1) at=999u
meas tran vh_io_999u find v(vh_io) at=999u
echo "RESULT sample_io_w1m_s20n_default_t999u t_s=999u gate_V=$&ga_io_999u g1_V=$&g1_io_999u g2_V=$&g2_io_999u t_V=$&tt_io_999u t1_V=$&t1_io_999u vp_V=$&vh_io_999u"
let vpk_core = maximum(v(vh_core))
let idpk_core = maximum(@m.xhcore.xmcl.msky130_fd_pr__nfet_01v8[id])
let ipk_core = maximum(abs(v(ch_core) - v(vh_core))) / 1500
let vgpk_core = maximum(v(xhcore.gate))
let nn_core = length(time)
let tl_core = time[nn_core-1]
let vpe_core = v(vh_core)[nn_core-1]
meas tran tab05_core integ v(ia05_core)
meas tran tab10_core integ v(ia10_core)
let lim_core = tl_core * 0.99
if ( tab05_core > 0 & tab05_core < lim_core )
  meas tran tf05_core when v(xhcore.gate) = 0.5 FALL=1
else
  let tf05_core = -1
end
echo "RESULT pulse_core_w1m_s20n_default window_s=1m tmax_s=20n tol=default vhbm_V=2000 c_F=100p r_ohm=1500 vp_pk_V=$&vpk_core id_xmcl_pk_A=$&idpk_core ipulse_pk_A=$&ipk_core gate_pk_V=$&vgpk_core gate_above_0p5V_s=$&tab05_core gate_above_1p0V_s=$&tab10_core gate_first_below_0p5V_s=$&tf05_core vp_end_V=$&vpe_core"
let pvds = maximum(abs(v(xhcore.g1) - v(vh_core)))
let pvgs = maximum(abs(v(xhcore.t) - v(vh_core)))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_core_w1m_s20n_default_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhcore.g1) - 0))
let pvgs = maximum(abs(v(xhcore.t) - 0))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_core_w1m_s20n_default_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhcore.g2) - v(vh_core)))
let pvgs = maximum(abs(v(xhcore.g1) - v(vh_core)))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_core_w1m_s20n_default_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhcore.g2) - 0))
let pvgs = maximum(abs(v(xhcore.g1) - 0))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_core_w1m_s20n_default_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhcore.gate) - v(vh_core)))
let pvgs = maximum(abs(v(xhcore.g2) - v(vh_core)))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_core_w1m_s20n_default_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhcore.gate) - 0))
let pvgs = maximum(abs(v(xhcore.g2) - 0))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_core_w1m_s20n_default_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vh_core) - 0))
let pvgs = maximum(abs(v(xhcore.gate) - 0))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_core_w1m_s20n_default_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
meas tran ga_core_1u find v(xhcore.gate) at=1u
meas tran g1_core_1u find v(xhcore.g1) at=1u
meas tran g2_core_1u find v(xhcore.g2) at=1u
meas tran tt_core_1u find v(xhcore.t) at=1u
meas tran t1_core_1u find v(xhcore.t1) at=1u
meas tran vh_core_1u find v(vh_core) at=1u
echo "RESULT sample_core_w1m_s20n_default_t1u t_s=1u gate_V=$&ga_core_1u g1_V=$&g1_core_1u g2_V=$&g2_core_1u t_V=$&tt_core_1u t1_V=$&t1_core_1u vp_V=$&vh_core_1u"
meas tran ga_core_2u find v(xhcore.gate) at=2u
meas tran g1_core_2u find v(xhcore.g1) at=2u
meas tran g2_core_2u find v(xhcore.g2) at=2u
meas tran tt_core_2u find v(xhcore.t) at=2u
meas tran t1_core_2u find v(xhcore.t1) at=2u
meas tran vh_core_2u find v(vh_core) at=2u
echo "RESULT sample_core_w1m_s20n_default_t2u t_s=2u gate_V=$&ga_core_2u g1_V=$&g1_core_2u g2_V=$&g2_core_2u t_V=$&tt_core_2u t1_V=$&t1_core_2u vp_V=$&vh_core_2u"
meas tran ga_core_5u find v(xhcore.gate) at=5u
meas tran g1_core_5u find v(xhcore.g1) at=5u
meas tran g2_core_5u find v(xhcore.g2) at=5u
meas tran tt_core_5u find v(xhcore.t) at=5u
meas tran t1_core_5u find v(xhcore.t1) at=5u
meas tran vh_core_5u find v(vh_core) at=5u
echo "RESULT sample_core_w1m_s20n_default_t5u t_s=5u gate_V=$&ga_core_5u g1_V=$&g1_core_5u g2_V=$&g2_core_5u t_V=$&tt_core_5u t1_V=$&t1_core_5u vp_V=$&vh_core_5u"
meas tran ga_core_9p9u find v(xhcore.gate) at=9.9u
meas tran g1_core_9p9u find v(xhcore.g1) at=9.9u
meas tran g2_core_9p9u find v(xhcore.g2) at=9.9u
meas tran tt_core_9p9u find v(xhcore.t) at=9.9u
meas tran t1_core_9p9u find v(xhcore.t1) at=9.9u
meas tran vh_core_9p9u find v(vh_core) at=9.9u
echo "RESULT sample_core_w1m_s20n_default_t9p9u t_s=9.9u gate_V=$&ga_core_9p9u g1_V=$&g1_core_9p9u g2_V=$&g2_core_9p9u t_V=$&tt_core_9p9u t1_V=$&t1_core_9p9u vp_V=$&vh_core_9p9u"
meas tran ga_core_10u find v(xhcore.gate) at=10u
meas tran g1_core_10u find v(xhcore.g1) at=10u
meas tran g2_core_10u find v(xhcore.g2) at=10u
meas tran tt_core_10u find v(xhcore.t) at=10u
meas tran t1_core_10u find v(xhcore.t1) at=10u
meas tran vh_core_10u find v(vh_core) at=10u
echo "RESULT sample_core_w1m_s20n_default_t10u t_s=10u gate_V=$&ga_core_10u g1_V=$&g1_core_10u g2_V=$&g2_core_10u t_V=$&tt_core_10u t1_V=$&t1_core_10u vp_V=$&vh_core_10u"
meas tran ga_core_10p5u find v(xhcore.gate) at=10.5u
meas tran g1_core_10p5u find v(xhcore.g1) at=10.5u
meas tran g2_core_10p5u find v(xhcore.g2) at=10.5u
meas tran tt_core_10p5u find v(xhcore.t) at=10.5u
meas tran t1_core_10p5u find v(xhcore.t1) at=10.5u
meas tran vh_core_10p5u find v(vh_core) at=10.5u
echo "RESULT sample_core_w1m_s20n_default_t10p5u t_s=10.5u gate_V=$&ga_core_10p5u g1_V=$&g1_core_10p5u g2_V=$&g2_core_10p5u t_V=$&tt_core_10p5u t1_V=$&t1_core_10p5u vp_V=$&vh_core_10p5u"
meas tran ga_core_11u find v(xhcore.gate) at=11u
meas tran g1_core_11u find v(xhcore.g1) at=11u
meas tran g2_core_11u find v(xhcore.g2) at=11u
meas tran tt_core_11u find v(xhcore.t) at=11u
meas tran t1_core_11u find v(xhcore.t1) at=11u
meas tran vh_core_11u find v(vh_core) at=11u
echo "RESULT sample_core_w1m_s20n_default_t11u t_s=11u gate_V=$&ga_core_11u g1_V=$&g1_core_11u g2_V=$&g2_core_11u t_V=$&tt_core_11u t1_V=$&t1_core_11u vp_V=$&vh_core_11u"
meas tran ga_core_12u find v(xhcore.gate) at=12u
meas tran g1_core_12u find v(xhcore.g1) at=12u
meas tran g2_core_12u find v(xhcore.g2) at=12u
meas tran tt_core_12u find v(xhcore.t) at=12u
meas tran t1_core_12u find v(xhcore.t1) at=12u
meas tran vh_core_12u find v(vh_core) at=12u
echo "RESULT sample_core_w1m_s20n_default_t12u t_s=12u gate_V=$&ga_core_12u g1_V=$&g1_core_12u g2_V=$&g2_core_12u t_V=$&tt_core_12u t1_V=$&t1_core_12u vp_V=$&vh_core_12u"
meas tran ga_core_15u find v(xhcore.gate) at=15u
meas tran g1_core_15u find v(xhcore.g1) at=15u
meas tran g2_core_15u find v(xhcore.g2) at=15u
meas tran tt_core_15u find v(xhcore.t) at=15u
meas tran t1_core_15u find v(xhcore.t1) at=15u
meas tran vh_core_15u find v(vh_core) at=15u
echo "RESULT sample_core_w1m_s20n_default_t15u t_s=15u gate_V=$&ga_core_15u g1_V=$&g1_core_15u g2_V=$&g2_core_15u t_V=$&tt_core_15u t1_V=$&t1_core_15u vp_V=$&vh_core_15u"
meas tran ga_core_20u find v(xhcore.gate) at=20u
meas tran g1_core_20u find v(xhcore.g1) at=20u
meas tran g2_core_20u find v(xhcore.g2) at=20u
meas tran tt_core_20u find v(xhcore.t) at=20u
meas tran t1_core_20u find v(xhcore.t1) at=20u
meas tran vh_core_20u find v(vh_core) at=20u
echo "RESULT sample_core_w1m_s20n_default_t20u t_s=20u gate_V=$&ga_core_20u g1_V=$&g1_core_20u g2_V=$&g2_core_20u t_V=$&tt_core_20u t1_V=$&t1_core_20u vp_V=$&vh_core_20u"
meas tran ga_core_30u find v(xhcore.gate) at=30u
meas tran g1_core_30u find v(xhcore.g1) at=30u
meas tran g2_core_30u find v(xhcore.g2) at=30u
meas tran tt_core_30u find v(xhcore.t) at=30u
meas tran t1_core_30u find v(xhcore.t1) at=30u
meas tran vh_core_30u find v(vh_core) at=30u
echo "RESULT sample_core_w1m_s20n_default_t30u t_s=30u gate_V=$&ga_core_30u g1_V=$&g1_core_30u g2_V=$&g2_core_30u t_V=$&tt_core_30u t1_V=$&t1_core_30u vp_V=$&vh_core_30u"
meas tran ga_core_50u find v(xhcore.gate) at=50u
meas tran g1_core_50u find v(xhcore.g1) at=50u
meas tran g2_core_50u find v(xhcore.g2) at=50u
meas tran tt_core_50u find v(xhcore.t) at=50u
meas tran t1_core_50u find v(xhcore.t1) at=50u
meas tran vh_core_50u find v(vh_core) at=50u
echo "RESULT sample_core_w1m_s20n_default_t50u t_s=50u gate_V=$&ga_core_50u g1_V=$&g1_core_50u g2_V=$&g2_core_50u t_V=$&tt_core_50u t1_V=$&t1_core_50u vp_V=$&vh_core_50u"
meas tran ga_core_100u find v(xhcore.gate) at=100u
meas tran g1_core_100u find v(xhcore.g1) at=100u
meas tran g2_core_100u find v(xhcore.g2) at=100u
meas tran tt_core_100u find v(xhcore.t) at=100u
meas tran t1_core_100u find v(xhcore.t1) at=100u
meas tran vh_core_100u find v(vh_core) at=100u
echo "RESULT sample_core_w1m_s20n_default_t100u t_s=100u gate_V=$&ga_core_100u g1_V=$&g1_core_100u g2_V=$&g2_core_100u t_V=$&tt_core_100u t1_V=$&t1_core_100u vp_V=$&vh_core_100u"
meas tran ga_core_200u find v(xhcore.gate) at=200u
meas tran g1_core_200u find v(xhcore.g1) at=200u
meas tran g2_core_200u find v(xhcore.g2) at=200u
meas tran tt_core_200u find v(xhcore.t) at=200u
meas tran t1_core_200u find v(xhcore.t1) at=200u
meas tran vh_core_200u find v(vh_core) at=200u
echo "RESULT sample_core_w1m_s20n_default_t200u t_s=200u gate_V=$&ga_core_200u g1_V=$&g1_core_200u g2_V=$&g2_core_200u t_V=$&tt_core_200u t1_V=$&t1_core_200u vp_V=$&vh_core_200u"
meas tran ga_core_500u find v(xhcore.gate) at=500u
meas tran g1_core_500u find v(xhcore.g1) at=500u
meas tran g2_core_500u find v(xhcore.g2) at=500u
meas tran tt_core_500u find v(xhcore.t) at=500u
meas tran t1_core_500u find v(xhcore.t1) at=500u
meas tran vh_core_500u find v(vh_core) at=500u
echo "RESULT sample_core_w1m_s20n_default_t500u t_s=500u gate_V=$&ga_core_500u g1_V=$&g1_core_500u g2_V=$&g2_core_500u t_V=$&tt_core_500u t1_V=$&t1_core_500u vp_V=$&vh_core_500u"
meas tran ga_core_999u find v(xhcore.gate) at=999u
meas tran g1_core_999u find v(xhcore.g1) at=999u
meas tran g2_core_999u find v(xhcore.g2) at=999u
meas tran tt_core_999u find v(xhcore.t) at=999u
meas tran t1_core_999u find v(xhcore.t1) at=999u
meas tran vh_core_999u find v(vh_core) at=999u
echo "RESULT sample_core_w1m_s20n_default_t999u t_s=999u gate_V=$&ga_core_999u g1_V=$&g1_core_999u g2_V=$&g2_core_999u t_V=$&tt_core_999u t1_V=$&t1_core_999u vp_V=$&vh_core_999u"
quit
.endc
.end
