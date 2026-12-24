* clamp-powered-pulse-probe: pulse-source check, the step source into an open rail, tt, 27 C
.lib $PDK_ROOT/sky130A/libs.tech/ngspice/sky130.lib.spice tt
.temp 27
.include ./sky130_ioring_clamp_io.spice
.include ./sky130_ioring_clamp_core.spice
Vc_io hc_io 0 pulse(0 2000 1u 1p 1 1 1)
Rc_io hc_io cc_io 1500
Cc_io cc_io vc_io 100p
Xcio vc_io 0 sky130_ioring_clamp_io
Vc_core hc_core 0 pulse(0 2000 1u 1p 1 1 1)
Rc_core hc_core cc_core 1500
Cc_core cc_core vc_core 100p
Xccore vc_core 0 sky130_ioring_clamp_core
.control
set noaskquit
save all @m.xcio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id] @m.xccore.xmcl.msky130_fd_pr__nfet_01v8[id]
tran 0.2n 1.5u 0 0.2n uic
let idcpk_io = maximum(@m.xcio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vcpk_io = maximum(v(vc_io))
let ipcpk_io = maximum((v(hc_io) - v(cc_io)) / 1500)
meas tran vcend_io find v(vc_io) at=1.5u
echo "RESULT srcchk_io vhbm_V=2000 c_F=100p r_ohm=1500 window_s=1.5u tmax_s=0.2n start=uic vp_pk_V=$&vcpk_io id_xmcl_pk_A=$&idcpk_io ipulse_pk_A=$&ipcpk_io vp_end_V=$&vcend_io"
let pvds = maximum(abs(v(xcio.g1) - v(vc_io)))
let pvgs = maximum(abs(v(xcio.t) - v(vc_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_srcchk_io_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xcio.g1) - 0))
let pvgs = maximum(abs(v(xcio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_srcchk_io_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xcio.g2) - v(vc_io)))
let pvgs = maximum(abs(v(xcio.g1) - v(vc_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_srcchk_io_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xcio.g2) - 0))
let pvgs = maximum(abs(v(xcio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_srcchk_io_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xcio.gate) - v(vc_io)))
let pvgs = maximum(abs(v(xcio.g2) - v(vc_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_srcchk_io_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xcio.gate) - 0))
let pvgs = maximum(abs(v(xcio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_srcchk_io_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vc_io) - 0))
let pvgs = maximum(abs(v(xcio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_srcchk_io_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let idcpk_core = maximum(@m.xccore.xmcl.msky130_fd_pr__nfet_01v8[id])
let vcpk_core = maximum(v(vc_core))
let ipcpk_core = maximum((v(hc_core) - v(cc_core)) / 1500)
meas tran vcend_core find v(vc_core) at=1.5u
echo "RESULT srcchk_core vhbm_V=2000 c_F=100p r_ohm=1500 window_s=1.5u tmax_s=0.2n start=uic vp_pk_V=$&vcpk_core id_xmcl_pk_A=$&idcpk_core ipulse_pk_A=$&ipcpk_core vp_end_V=$&vcend_core"
let pvds = maximum(abs(v(xccore.g1) - v(vc_core)))
let pvgs = maximum(abs(v(xccore.t) - v(vc_core)))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_srcchk_core_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xccore.g1) - 0))
let pvgs = maximum(abs(v(xccore.t) - 0))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_srcchk_core_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xccore.g2) - v(vc_core)))
let pvgs = maximum(abs(v(xccore.g1) - v(vc_core)))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_srcchk_core_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xccore.g2) - 0))
let pvgs = maximum(abs(v(xccore.g1) - 0))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_srcchk_core_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xccore.gate) - v(vc_core)))
let pvgs = maximum(abs(v(xccore.g2) - v(vc_core)))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_srcchk_core_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xccore.gate) - 0))
let pvgs = maximum(abs(v(xccore.g2) - 0))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_srcchk_core_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vc_core) - 0))
let pvgs = maximum(abs(v(xccore.gate) - 0))
if ( pvds > 1.95 | pvgs > 1.95 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_srcchk_core_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
quit
.endc
.end
