* clamp-pulse-convergence-probe: G6 convergence probe, unpowered HBM pulse into the io clamp, 100 us window, tightened tolerances, maximum step 0.0625n, tt, 27 C
.lib $PDK_ROOT/sky130A/libs.tech/ngspice/sky130.lib.spice tt
.temp 27
.include ./sky130_ioring_clamp_io.spice
Ch_io ch_io 0 100p ic=2000
Rh_io ch_io vh_io 1500
Xhio vh_io 0 sky130_ioring_clamp_io
.ic v(ch_io)=2000 v(vh_io)=0
Bi05_io ia05_io 0 V = v(xhio.gate) > 0.5 ? 1 : 0
Bi10_io ia10_io 0 V = v(xhio.gate) > 1.0 ? 1 : 0
.control
set noaskquit
save all @m.xhio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id]
option reltol=1e-6 abstol=1e-15 vntol=1e-9
tran 0.0625n 100u 0 0.0625n uic
let vpk_io = maximum(v(vh_io))
let idpk_io = maximum(@m.xhio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let ipk_io = maximum(abs(v(ch_io) - v(vh_io))) / 1500
let vgpk_io = maximum(v(xhio.gate))
let nn_io = length(time)
let tl_io = time[nn_io-1]
let vpe_io = v(vh_io)[nn_io-1]
let vge_io = v(xhio.gate)[nn_io-1]
meas tran tab05_io integ v(ia05_io)
meas tran tab10_io integ v(ia10_io)
let lim_io = tl_io * 0.99
if ( tab05_io > 0 & tab05_io < lim_io )
  meas tran tf05_io when v(xhio.gate) = 0.5 FALL=1
else
  let tf05_io = -1
end
let ratio_io = idpk_io / ipk_io
if ( idpk_io >= 0.5 * ipk_io )
  set precond_io = met
else
  set precond_io = not_met
end
echo "RESULT pulse_io_s0p0625n_tight window_s=100u tmax_s=0.0625n tol=tight reltol=1e-6 abstol=1e-15 vntol=1e-9 vhbm_V=2000 c_F=100p r_ohm=1500 vp_pk_V=$&vpk_io id_xmcl_pk_A=$&idpk_io ipulse_pk_A=$&ipk_io id_over_ipulse=$&ratio_io precond=$precond_io gate_pk_V=$&vgpk_io gate_above_0p5V_s=$&tab05_io gate_above_1p0V_s=$&tab10_io gate_first_below_0p5V_s=$&tf05_io gate_end_V=$&vge_io vp_end_V=$&vpe_io n_points=$&nn_io t_end_s=$&tl_io"
let pvds = maximum(abs(v(xhio.g1) - v(vh_io)))
let pvgs = maximum(abs(v(xhio.t) - v(vh_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_s0p0625n_tight_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhio.g1) - 0))
let pvgs = maximum(abs(v(xhio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_s0p0625n_tight_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhio.g2) - v(vh_io)))
let pvgs = maximum(abs(v(xhio.g1) - v(vh_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_s0p0625n_tight_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhio.g2) - 0))
let pvgs = maximum(abs(v(xhio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_s0p0625n_tight_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhio.gate) - v(vh_io)))
let pvgs = maximum(abs(v(xhio.g2) - v(vh_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_s0p0625n_tight_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xhio.gate) - 0))
let pvgs = maximum(abs(v(xhio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_s0p0625n_tight_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vh_io) - 0))
let pvgs = maximum(abs(v(xhio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_pulse_io_s0p0625n_tight_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
meas tran ga_io_1u find v(xhio.gate) at=1u
meas tran g1_io_1u find v(xhio.g1) at=1u
meas tran g2_io_1u find v(xhio.g2) at=1u
meas tran tt_io_1u find v(xhio.t) at=1u
meas tran t1_io_1u find v(xhio.t1) at=1u
meas tran vh_io_1u find v(vh_io) at=1u
echo "RESULT sample_io_s0p0625n_tight_t1u t_s=1u gate_V=$&ga_io_1u g1_V=$&g1_io_1u g2_V=$&g2_io_1u t_V=$&tt_io_1u t1_V=$&t1_io_1u vp_V=$&vh_io_1u"
meas tran ga_io_2u find v(xhio.gate) at=2u
meas tran g1_io_2u find v(xhio.g1) at=2u
meas tran g2_io_2u find v(xhio.g2) at=2u
meas tran tt_io_2u find v(xhio.t) at=2u
meas tran t1_io_2u find v(xhio.t1) at=2u
meas tran vh_io_2u find v(vh_io) at=2u
echo "RESULT sample_io_s0p0625n_tight_t2u t_s=2u gate_V=$&ga_io_2u g1_V=$&g1_io_2u g2_V=$&g2_io_2u t_V=$&tt_io_2u t1_V=$&t1_io_2u vp_V=$&vh_io_2u"
meas tran ga_io_3u find v(xhio.gate) at=3u
meas tran g1_io_3u find v(xhio.g1) at=3u
meas tran g2_io_3u find v(xhio.g2) at=3u
meas tran tt_io_3u find v(xhio.t) at=3u
meas tran t1_io_3u find v(xhio.t1) at=3u
meas tran vh_io_3u find v(vh_io) at=3u
echo "RESULT sample_io_s0p0625n_tight_t3u t_s=3u gate_V=$&ga_io_3u g1_V=$&g1_io_3u g2_V=$&g2_io_3u t_V=$&tt_io_3u t1_V=$&t1_io_3u vp_V=$&vh_io_3u"
meas tran ga_io_4u find v(xhio.gate) at=4u
meas tran g1_io_4u find v(xhio.g1) at=4u
meas tran g2_io_4u find v(xhio.g2) at=4u
meas tran tt_io_4u find v(xhio.t) at=4u
meas tran t1_io_4u find v(xhio.t1) at=4u
meas tran vh_io_4u find v(vh_io) at=4u
echo "RESULT sample_io_s0p0625n_tight_t4u t_s=4u gate_V=$&ga_io_4u g1_V=$&g1_io_4u g2_V=$&g2_io_4u t_V=$&tt_io_4u t1_V=$&t1_io_4u vp_V=$&vh_io_4u"
meas tran ga_io_5u find v(xhio.gate) at=5u
meas tran g1_io_5u find v(xhio.g1) at=5u
meas tran g2_io_5u find v(xhio.g2) at=5u
meas tran tt_io_5u find v(xhio.t) at=5u
meas tran t1_io_5u find v(xhio.t1) at=5u
meas tran vh_io_5u find v(vh_io) at=5u
echo "RESULT sample_io_s0p0625n_tight_t5u t_s=5u gate_V=$&ga_io_5u g1_V=$&g1_io_5u g2_V=$&g2_io_5u t_V=$&tt_io_5u t1_V=$&t1_io_5u vp_V=$&vh_io_5u"
meas tran ga_io_6u find v(xhio.gate) at=6u
meas tran g1_io_6u find v(xhio.g1) at=6u
meas tran g2_io_6u find v(xhio.g2) at=6u
meas tran tt_io_6u find v(xhio.t) at=6u
meas tran t1_io_6u find v(xhio.t1) at=6u
meas tran vh_io_6u find v(vh_io) at=6u
echo "RESULT sample_io_s0p0625n_tight_t6u t_s=6u gate_V=$&ga_io_6u g1_V=$&g1_io_6u g2_V=$&g2_io_6u t_V=$&tt_io_6u t1_V=$&t1_io_6u vp_V=$&vh_io_6u"
meas tran ga_io_8u find v(xhio.gate) at=8u
meas tran g1_io_8u find v(xhio.g1) at=8u
meas tran g2_io_8u find v(xhio.g2) at=8u
meas tran tt_io_8u find v(xhio.t) at=8u
meas tran t1_io_8u find v(xhio.t1) at=8u
meas tran vh_io_8u find v(vh_io) at=8u
echo "RESULT sample_io_s0p0625n_tight_t8u t_s=8u gate_V=$&ga_io_8u g1_V=$&g1_io_8u g2_V=$&g2_io_8u t_V=$&tt_io_8u t1_V=$&t1_io_8u vp_V=$&vh_io_8u"
meas tran ga_io_9p9u find v(xhio.gate) at=9.9u
meas tran g1_io_9p9u find v(xhio.g1) at=9.9u
meas tran g2_io_9p9u find v(xhio.g2) at=9.9u
meas tran tt_io_9p9u find v(xhio.t) at=9.9u
meas tran t1_io_9p9u find v(xhio.t1) at=9.9u
meas tran vh_io_9p9u find v(vh_io) at=9.9u
echo "RESULT sample_io_s0p0625n_tight_t9p9u t_s=9.9u gate_V=$&ga_io_9p9u g1_V=$&g1_io_9p9u g2_V=$&g2_io_9p9u t_V=$&tt_io_9p9u t1_V=$&t1_io_9p9u vp_V=$&vh_io_9p9u"
meas tran ga_io_10u find v(xhio.gate) at=10u
meas tran g1_io_10u find v(xhio.g1) at=10u
meas tran g2_io_10u find v(xhio.g2) at=10u
meas tran tt_io_10u find v(xhio.t) at=10u
meas tran t1_io_10u find v(xhio.t1) at=10u
meas tran vh_io_10u find v(vh_io) at=10u
echo "RESULT sample_io_s0p0625n_tight_t10u t_s=10u gate_V=$&ga_io_10u g1_V=$&g1_io_10u g2_V=$&g2_io_10u t_V=$&tt_io_10u t1_V=$&t1_io_10u vp_V=$&vh_io_10u"
meas tran ga_io_20u find v(xhio.gate) at=20u
meas tran g1_io_20u find v(xhio.g1) at=20u
meas tran g2_io_20u find v(xhio.g2) at=20u
meas tran tt_io_20u find v(xhio.t) at=20u
meas tran t1_io_20u find v(xhio.t1) at=20u
meas tran vh_io_20u find v(vh_io) at=20u
echo "RESULT sample_io_s0p0625n_tight_t20u t_s=20u gate_V=$&ga_io_20u g1_V=$&g1_io_20u g2_V=$&g2_io_20u t_V=$&tt_io_20u t1_V=$&t1_io_20u vp_V=$&vh_io_20u"
meas tran ga_io_50u find v(xhio.gate) at=50u
meas tran g1_io_50u find v(xhio.g1) at=50u
meas tran g2_io_50u find v(xhio.g2) at=50u
meas tran tt_io_50u find v(xhio.t) at=50u
meas tran t1_io_50u find v(xhio.t1) at=50u
meas tran vh_io_50u find v(vh_io) at=50u
echo "RESULT sample_io_s0p0625n_tight_t50u t_s=50u gate_V=$&ga_io_50u g1_V=$&g1_io_50u g2_V=$&g2_io_50u t_V=$&tt_io_50u t1_V=$&t1_io_50u vp_V=$&vh_io_50u"
meas tran ga_io_99p9u find v(xhio.gate) at=99.9u
meas tran g1_io_99p9u find v(xhio.g1) at=99.9u
meas tran g2_io_99p9u find v(xhio.g2) at=99.9u
meas tran tt_io_99p9u find v(xhio.t) at=99.9u
meas tran t1_io_99p9u find v(xhio.t1) at=99.9u
meas tran vh_io_99p9u find v(vh_io) at=99.9u
echo "RESULT sample_io_s0p0625n_tight_t99p9u t_s=99.9u gate_V=$&ga_io_99p9u g1_V=$&g1_io_99p9u g2_V=$&g2_io_99p9u t_V=$&tt_io_99p9u t1_V=$&t1_io_99p9u vp_V=$&vh_io_99p9u"
quit
.endc
.end
