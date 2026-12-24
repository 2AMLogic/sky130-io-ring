* clamp-io-sup-ramp-probe: G6 closing probe, VDDIO clamp rise-time sweep at the SUP.1 voltages, tt, 27 C
.lib $PDK_ROOT/sky130A/libs.tech/ngspice/sky130.lib.spice tt
.temp 27
.include ./sky130_ioring_clamp_io.spice
Vr_io vr_io 0 pulse(0 5.0 0 1u 1 1 1)
Xrio vr_io 0 sky130_ioring_clamp_io
.control
set noaskquit
save all @m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id]
alter Vr_io pulse = [ 0 2.97 0 1u 1 1 1 ]
tran 1.275e-08 5.1e-05 0 5.1e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v2p97_t1u vp_V=2.97 tr_s=1u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t1u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t1u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t1u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t1u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t1u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t1u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t1u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 2.97 0 2u 1 1 1 ]
tran 1.3e-08 5.2e-05 0 5.2e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v2p97_t2u vp_V=2.97 tr_s=2u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t2u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t2u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t2u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t2u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t2u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t2u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t2u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 2.97 0 3u 1 1 1 ]
tran 1.325e-08 5.3e-05 0 5.3e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v2p97_t3u vp_V=2.97 tr_s=3u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t3u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t3u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t3u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t3u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t3u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t3u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t3u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 2.97 0 3.25u 1 1 1 ]
tran 1.331e-08 5.325e-05 0 5.325e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v2p97_t3p25u vp_V=2.97 tr_s=3.25u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t3p25u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t3p25u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t3p25u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t3p25u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t3p25u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t3p25u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t3p25u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 2.97 0 3.5u 1 1 1 ]
tran 1.338e-08 5.35e-05 0 5.35e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v2p97_t3p5u vp_V=2.97 tr_s=3.5u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t3p5u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t3p5u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t3p5u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t3p5u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t3p5u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t3p5u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t3p5u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 2.97 0 3.75u 1 1 1 ]
tran 1.344e-08 5.375e-05 0 5.375e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v2p97_t3p75u vp_V=2.97 tr_s=3.75u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t3p75u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t3p75u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t3p75u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t3p75u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t3p75u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t3p75u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t3p75u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 2.97 0 4u 1 1 1 ]
tran 1.35e-08 5.4e-05 0 5.4e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v2p97_t4u vp_V=2.97 tr_s=4u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t4u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t4u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t4u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t4u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t4u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t4u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t4u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 2.97 0 4.25u 1 1 1 ]
tran 1.356e-08 5.425e-05 0 5.425e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v2p97_t4p25u vp_V=2.97 tr_s=4.25u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t4p25u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t4p25u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t4p25u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t4p25u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t4p25u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t4p25u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t4p25u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 2.97 0 4.5u 1 1 1 ]
tran 1.363e-08 5.45e-05 0 5.45e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v2p97_t4p5u vp_V=2.97 tr_s=4.5u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t4p5u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t4p5u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t4p5u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t4p5u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t4p5u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t4p5u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t4p5u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 2.97 0 4.75u 1 1 1 ]
tran 1.369e-08 5.475e-05 0 5.475e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v2p97_t4p75u vp_V=2.97 tr_s=4.75u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t4p75u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t4p75u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t4p75u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t4p75u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t4p75u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t4p75u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t4p75u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 2.97 0 5u 1 1 1 ]
tran 1.375e-08 5.5e-05 0 5.5e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v2p97_t5u vp_V=2.97 tr_s=5u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t5u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t5u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t5u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t5u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t5u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t5u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t5u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 2.97 0 5.25u 1 1 1 ]
tran 1.381e-08 5.525e-05 0 5.525e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v2p97_t5p25u vp_V=2.97 tr_s=5.25u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t5p25u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t5p25u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t5p25u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t5p25u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t5p25u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t5p25u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t5p25u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 2.97 0 5.5u 1 1 1 ]
tran 1.388e-08 5.55e-05 0 5.55e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v2p97_t5p5u vp_V=2.97 tr_s=5.5u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t5p5u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t5p5u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t5p5u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t5p5u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t5p5u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t5p5u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t5p5u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 2.97 0 5.75u 1 1 1 ]
tran 1.394e-08 5.575e-05 0 5.575e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v2p97_t5p75u vp_V=2.97 tr_s=5.75u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t5p75u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t5p75u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t5p75u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t5p75u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t5p75u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t5p75u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t5p75u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 2.97 0 6u 1 1 1 ]
tran 1.4e-08 5.6e-05 0 5.6e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v2p97_t6u vp_V=2.97 tr_s=6u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t6u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t6u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t6u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t6u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t6u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t6u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t6u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 2.97 0 6.25u 1 1 1 ]
tran 1.406e-08 5.625e-05 0 5.625e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v2p97_t6p25u vp_V=2.97 tr_s=6.25u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t6p25u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t6p25u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t6p25u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t6p25u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t6p25u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t6p25u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t6p25u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 2.97 0 6.5u 1 1 1 ]
tran 1.412e-08 5.65e-05 0 5.65e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v2p97_t6p5u vp_V=2.97 tr_s=6.5u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t6p5u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t6p5u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t6p5u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t6p5u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t6p5u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t6p5u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t6p5u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 2.97 0 6.75u 1 1 1 ]
tran 1.419e-08 5.675e-05 0 5.675e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v2p97_t6p75u vp_V=2.97 tr_s=6.75u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t6p75u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t6p75u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t6p75u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t6p75u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t6p75u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t6p75u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t6p75u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 2.97 0 7u 1 1 1 ]
tran 1.425e-08 5.7e-05 0 5.7e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v2p97_t7u vp_V=2.97 tr_s=7u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t7u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t7u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t7u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t7u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t7u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t7u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t7u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 2.97 0 7.25u 1 1 1 ]
tran 1.431e-08 5.725e-05 0 5.725e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v2p97_t7p25u vp_V=2.97 tr_s=7.25u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t7p25u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t7p25u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t7p25u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t7p25u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t7p25u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t7p25u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t7p25u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 2.97 0 7.5u 1 1 1 ]
tran 1.437e-08 5.75e-05 0 5.75e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v2p97_t7p5u vp_V=2.97 tr_s=7.5u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t7p5u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t7p5u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t7p5u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t7p5u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t7p5u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t7p5u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t7p5u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 2.97 0 7.75u 1 1 1 ]
tran 1.444e-08 5.775e-05 0 5.775e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v2p97_t7p75u vp_V=2.97 tr_s=7.75u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t7p75u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t7p75u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t7p75u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t7p75u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t7p75u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t7p75u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t7p75u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 2.97 0 8u 1 1 1 ]
tran 1.45e-08 5.8e-05 0 5.8e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v2p97_t8u vp_V=2.97 tr_s=8u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t8u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t8u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t8u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t8u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t8u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t8u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t8u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 2.97 0 8.25u 1 1 1 ]
tran 1.456e-08 5.825e-05 0 5.825e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v2p97_t8p25u vp_V=2.97 tr_s=8.25u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t8p25u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t8p25u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t8p25u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t8p25u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t8p25u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t8p25u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t8p25u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 2.97 0 8.5u 1 1 1 ]
tran 1.463e-08 5.85e-05 0 5.85e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v2p97_t8p5u vp_V=2.97 tr_s=8.5u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t8p5u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t8p5u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t8p5u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t8p5u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t8p5u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t8p5u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t8p5u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 2.97 0 8.75u 1 1 1 ]
tran 1.469e-08 5.875e-05 0 5.875e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v2p97_t8p75u vp_V=2.97 tr_s=8.75u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t8p75u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t8p75u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t8p75u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t8p75u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t8p75u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t8p75u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t8p75u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 2.97 0 9u 1 1 1 ]
tran 1.475e-08 5.9e-05 0 5.9e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v2p97_t9u vp_V=2.97 tr_s=9u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t9u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t9u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t9u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t9u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t9u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t9u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t9u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 2.97 0 9.25u 1 1 1 ]
tran 1.481e-08 5.925e-05 0 5.925e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v2p97_t9p25u vp_V=2.97 tr_s=9.25u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t9p25u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t9p25u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t9p25u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t9p25u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t9p25u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t9p25u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t9p25u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 2.97 0 9.5u 1 1 1 ]
tran 1.488e-08 5.95e-05 0 5.95e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v2p97_t9p5u vp_V=2.97 tr_s=9.5u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t9p5u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t9p5u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t9p5u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t9p5u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t9p5u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t9p5u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t9p5u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 2.97 0 9.75u 1 1 1 ]
tran 1.494e-08 5.975e-05 0 5.975e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v2p97_t9p75u vp_V=2.97 tr_s=9.75u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t9p75u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t9p75u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t9p75u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t9p75u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t9p75u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t9p75u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t9p75u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 2.97 0 10u 1 1 1 ]
tran 1.5e-08 6e-05 0 6e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v2p97_t10u vp_V=2.97 tr_s=10u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t10u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t10u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t10u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t10u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t10u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t10u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t10u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 2.97 0 12u 1 1 1 ]
tran 1.55e-08 6.2e-05 0 6.2e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v2p97_t12u vp_V=2.97 tr_s=12u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t12u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t12u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t12u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t12u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t12u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t12u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t12u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 2.97 0 14.6u 1 1 1 ]
tran 1.615e-08 6.46e-05 0 6.46e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v2p97_t14p6u vp_V=2.97 tr_s=14.6u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t14p6u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t14p6u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t14p6u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t14p6u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t14p6u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t14p6u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t14p6u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 2.97 0 14.85u 1 1 1 ]
tran 1.621e-08 6.485e-05 0 6.485e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v2p97_t14p85u vp_V=2.97 tr_s=14.85u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t14p85u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t14p85u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t14p85u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t14p85u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t14p85u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t14p85u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t14p85u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 2.97 0 15u 1 1 1 ]
tran 1.625e-08 6.5e-05 0 6.5e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v2p97_t15u vp_V=2.97 tr_s=15u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t15u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t15u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t15u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t15u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t15u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t15u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t15u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 2.97 0 15.35u 1 1 1 ]
tran 1.634e-08 6.535e-05 0 6.535e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v2p97_t15p35u vp_V=2.97 tr_s=15.35u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t15p35u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t15p35u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t15p35u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t15p35u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t15p35u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t15p35u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t15p35u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 2.97 0 20u 1 1 1 ]
tran 1.75e-08 7e-05 0 7e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v2p97_t20u vp_V=2.97 tr_s=20u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t20u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t20u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t20u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t20u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t20u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t20u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t20u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 2.97 0 50u 1 1 1 ]
tran 2.5e-08 0.0001 0 1e-07
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v2p97_t50u vp_V=2.97 tr_s=50u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t50u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t50u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t50u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t50u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t50u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t50u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v2p97_t50u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.3 0 1u 1 1 1 ]
tran 1.275e-08 5.1e-05 0 5.1e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p3_t1u vp_V=3.3 tr_s=1u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t1u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t1u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t1u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t1u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t1u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t1u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t1u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.3 0 2u 1 1 1 ]
tran 1.3e-08 5.2e-05 0 5.2e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p3_t2u vp_V=3.3 tr_s=2u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t2u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t2u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t2u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t2u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t2u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t2u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t2u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.3 0 3u 1 1 1 ]
tran 1.325e-08 5.3e-05 0 5.3e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p3_t3u vp_V=3.3 tr_s=3u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t3u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t3u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t3u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t3u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t3u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t3u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t3u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.3 0 3.25u 1 1 1 ]
tran 1.331e-08 5.325e-05 0 5.325e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p3_t3p25u vp_V=3.3 tr_s=3.25u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t3p25u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t3p25u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t3p25u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t3p25u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t3p25u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t3p25u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t3p25u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.3 0 3.5u 1 1 1 ]
tran 1.338e-08 5.35e-05 0 5.35e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p3_t3p5u vp_V=3.3 tr_s=3.5u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t3p5u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t3p5u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t3p5u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t3p5u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t3p5u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t3p5u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t3p5u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.3 0 3.75u 1 1 1 ]
tran 1.344e-08 5.375e-05 0 5.375e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p3_t3p75u vp_V=3.3 tr_s=3.75u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t3p75u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t3p75u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t3p75u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t3p75u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t3p75u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t3p75u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t3p75u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.3 0 4u 1 1 1 ]
tran 1.35e-08 5.4e-05 0 5.4e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p3_t4u vp_V=3.3 tr_s=4u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t4u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t4u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t4u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t4u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t4u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t4u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t4u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.3 0 4.25u 1 1 1 ]
tran 1.356e-08 5.425e-05 0 5.425e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p3_t4p25u vp_V=3.3 tr_s=4.25u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t4p25u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t4p25u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t4p25u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t4p25u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t4p25u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t4p25u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t4p25u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.3 0 4.5u 1 1 1 ]
tran 1.363e-08 5.45e-05 0 5.45e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p3_t4p5u vp_V=3.3 tr_s=4.5u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t4p5u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t4p5u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t4p5u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t4p5u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t4p5u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t4p5u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t4p5u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.3 0 4.75u 1 1 1 ]
tran 1.369e-08 5.475e-05 0 5.475e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p3_t4p75u vp_V=3.3 tr_s=4.75u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t4p75u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t4p75u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t4p75u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t4p75u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t4p75u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t4p75u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t4p75u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.3 0 5u 1 1 1 ]
tran 1.375e-08 5.5e-05 0 5.5e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p3_t5u vp_V=3.3 tr_s=5u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t5u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t5u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t5u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t5u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t5u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t5u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t5u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.3 0 5.25u 1 1 1 ]
tran 1.381e-08 5.525e-05 0 5.525e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p3_t5p25u vp_V=3.3 tr_s=5.25u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t5p25u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t5p25u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t5p25u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t5p25u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t5p25u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t5p25u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t5p25u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.3 0 5.5u 1 1 1 ]
tran 1.388e-08 5.55e-05 0 5.55e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p3_t5p5u vp_V=3.3 tr_s=5.5u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t5p5u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t5p5u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t5p5u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t5p5u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t5p5u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t5p5u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t5p5u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.3 0 5.75u 1 1 1 ]
tran 1.394e-08 5.575e-05 0 5.575e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p3_t5p75u vp_V=3.3 tr_s=5.75u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t5p75u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t5p75u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t5p75u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t5p75u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t5p75u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t5p75u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t5p75u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.3 0 6u 1 1 1 ]
tran 1.4e-08 5.6e-05 0 5.6e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p3_t6u vp_V=3.3 tr_s=6u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t6u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t6u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t6u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t6u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t6u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t6u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t6u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.3 0 6.25u 1 1 1 ]
tran 1.406e-08 5.625e-05 0 5.625e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p3_t6p25u vp_V=3.3 tr_s=6.25u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t6p25u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t6p25u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t6p25u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t6p25u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t6p25u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t6p25u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t6p25u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.3 0 6.5u 1 1 1 ]
tran 1.412e-08 5.65e-05 0 5.65e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p3_t6p5u vp_V=3.3 tr_s=6.5u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t6p5u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t6p5u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t6p5u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t6p5u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t6p5u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t6p5u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t6p5u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.3 0 6.75u 1 1 1 ]
tran 1.419e-08 5.675e-05 0 5.675e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p3_t6p75u vp_V=3.3 tr_s=6.75u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t6p75u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t6p75u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t6p75u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t6p75u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t6p75u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t6p75u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t6p75u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.3 0 7u 1 1 1 ]
tran 1.425e-08 5.7e-05 0 5.7e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p3_t7u vp_V=3.3 tr_s=7u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t7u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t7u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t7u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t7u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t7u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t7u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t7u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.3 0 7.25u 1 1 1 ]
tran 1.431e-08 5.725e-05 0 5.725e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p3_t7p25u vp_V=3.3 tr_s=7.25u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t7p25u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t7p25u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t7p25u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t7p25u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t7p25u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t7p25u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t7p25u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.3 0 7.5u 1 1 1 ]
tran 1.437e-08 5.75e-05 0 5.75e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p3_t7p5u vp_V=3.3 tr_s=7.5u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t7p5u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t7p5u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t7p5u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t7p5u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t7p5u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t7p5u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t7p5u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.3 0 7.75u 1 1 1 ]
tran 1.444e-08 5.775e-05 0 5.775e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p3_t7p75u vp_V=3.3 tr_s=7.75u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t7p75u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t7p75u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t7p75u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t7p75u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t7p75u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t7p75u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t7p75u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.3 0 8u 1 1 1 ]
tran 1.45e-08 5.8e-05 0 5.8e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p3_t8u vp_V=3.3 tr_s=8u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t8u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t8u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t8u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t8u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t8u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t8u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t8u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.3 0 8.25u 1 1 1 ]
tran 1.456e-08 5.825e-05 0 5.825e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p3_t8p25u vp_V=3.3 tr_s=8.25u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t8p25u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t8p25u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t8p25u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t8p25u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t8p25u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t8p25u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t8p25u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.3 0 8.5u 1 1 1 ]
tran 1.463e-08 5.85e-05 0 5.85e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p3_t8p5u vp_V=3.3 tr_s=8.5u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t8p5u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t8p5u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t8p5u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t8p5u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t8p5u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t8p5u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t8p5u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.3 0 8.75u 1 1 1 ]
tran 1.469e-08 5.875e-05 0 5.875e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p3_t8p75u vp_V=3.3 tr_s=8.75u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t8p75u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t8p75u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t8p75u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t8p75u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t8p75u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t8p75u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t8p75u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.3 0 9u 1 1 1 ]
tran 1.475e-08 5.9e-05 0 5.9e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p3_t9u vp_V=3.3 tr_s=9u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t9u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t9u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t9u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t9u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t9u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t9u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t9u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.3 0 9.25u 1 1 1 ]
tran 1.481e-08 5.925e-05 0 5.925e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p3_t9p25u vp_V=3.3 tr_s=9.25u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t9p25u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t9p25u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t9p25u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t9p25u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t9p25u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t9p25u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t9p25u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.3 0 9.5u 1 1 1 ]
tran 1.488e-08 5.95e-05 0 5.95e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p3_t9p5u vp_V=3.3 tr_s=9.5u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t9p5u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t9p5u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t9p5u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t9p5u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t9p5u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t9p5u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t9p5u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.3 0 9.75u 1 1 1 ]
tran 1.494e-08 5.975e-05 0 5.975e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p3_t9p75u vp_V=3.3 tr_s=9.75u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t9p75u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t9p75u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t9p75u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t9p75u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t9p75u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t9p75u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t9p75u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.3 0 10u 1 1 1 ]
tran 1.5e-08 6e-05 0 6e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p3_t10u vp_V=3.3 tr_s=10u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t10u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t10u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t10u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t10u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t10u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t10u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t10u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.3 0 12u 1 1 1 ]
tran 1.55e-08 6.2e-05 0 6.2e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p3_t12u vp_V=3.3 tr_s=12u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t12u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t12u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t12u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t12u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t12u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t12u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t12u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.3 0 15u 1 1 1 ]
tran 1.625e-08 6.5e-05 0 6.5e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p3_t15u vp_V=3.3 tr_s=15u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t15u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t15u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t15u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t15u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t15u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t15u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t15u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.3 0 16.25u 1 1 1 ]
tran 1.656e-08 6.625e-05 0 6.625e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p3_t16p25u vp_V=3.3 tr_s=16.25u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t16p25u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t16p25u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t16p25u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t16p25u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t16p25u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t16p25u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t16p25u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.3 0 16.5u 1 1 1 ]
tran 1.663e-08 6.65e-05 0 6.65e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p3_t16p5u vp_V=3.3 tr_s=16.5u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t16p5u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t16p5u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t16p5u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t16p5u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t16p5u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t16p5u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t16p5u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.3 0 17u 1 1 1 ]
tran 1.675e-08 6.7e-05 0 6.7e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p3_t17u vp_V=3.3 tr_s=17u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t17u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t17u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t17u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t17u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t17u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t17u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t17u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.3 0 20u 1 1 1 ]
tran 1.75e-08 7e-05 0 7e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p3_t20u vp_V=3.3 tr_s=20u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t20u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t20u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t20u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t20u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t20u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t20u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t20u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.3 0 50u 1 1 1 ]
tran 2.5e-08 0.0001 0 1e-07
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p3_t50u vp_V=3.3 tr_s=50u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t50u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t50u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t50u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t50u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t50u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t50u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p3_t50u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.63 0 1u 1 1 1 ]
tran 1.275e-08 5.1e-05 0 5.1e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p63_t1u vp_V=3.63 tr_s=1u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t1u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t1u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t1u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t1u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t1u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t1u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t1u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.63 0 2u 1 1 1 ]
tran 1.3e-08 5.2e-05 0 5.2e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p63_t2u vp_V=3.63 tr_s=2u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t2u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t2u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t2u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t2u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t2u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t2u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t2u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.63 0 3u 1 1 1 ]
tran 1.325e-08 5.3e-05 0 5.3e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p63_t3u vp_V=3.63 tr_s=3u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t3u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t3u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t3u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t3u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t3u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t3u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t3u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.63 0 3.25u 1 1 1 ]
tran 1.331e-08 5.325e-05 0 5.325e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p63_t3p25u vp_V=3.63 tr_s=3.25u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t3p25u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t3p25u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t3p25u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t3p25u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t3p25u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t3p25u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t3p25u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.63 0 3.5u 1 1 1 ]
tran 1.338e-08 5.35e-05 0 5.35e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p63_t3p5u vp_V=3.63 tr_s=3.5u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t3p5u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t3p5u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t3p5u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t3p5u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t3p5u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t3p5u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t3p5u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.63 0 3.75u 1 1 1 ]
tran 1.344e-08 5.375e-05 0 5.375e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p63_t3p75u vp_V=3.63 tr_s=3.75u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t3p75u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t3p75u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t3p75u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t3p75u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t3p75u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t3p75u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t3p75u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.63 0 4u 1 1 1 ]
tran 1.35e-08 5.4e-05 0 5.4e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p63_t4u vp_V=3.63 tr_s=4u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t4u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t4u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t4u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t4u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t4u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t4u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t4u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.63 0 4.25u 1 1 1 ]
tran 1.356e-08 5.425e-05 0 5.425e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p63_t4p25u vp_V=3.63 tr_s=4.25u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t4p25u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t4p25u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t4p25u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t4p25u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t4p25u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t4p25u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t4p25u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.63 0 4.5u 1 1 1 ]
tran 1.363e-08 5.45e-05 0 5.45e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p63_t4p5u vp_V=3.63 tr_s=4.5u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t4p5u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t4p5u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t4p5u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t4p5u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t4p5u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t4p5u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t4p5u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.63 0 4.75u 1 1 1 ]
tran 1.369e-08 5.475e-05 0 5.475e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p63_t4p75u vp_V=3.63 tr_s=4.75u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t4p75u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t4p75u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t4p75u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t4p75u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t4p75u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t4p75u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t4p75u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.63 0 5u 1 1 1 ]
tran 1.375e-08 5.5e-05 0 5.5e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p63_t5u vp_V=3.63 tr_s=5u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t5u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t5u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t5u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t5u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t5u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t5u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t5u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.63 0 5.25u 1 1 1 ]
tran 1.381e-08 5.525e-05 0 5.525e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p63_t5p25u vp_V=3.63 tr_s=5.25u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t5p25u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t5p25u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t5p25u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t5p25u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t5p25u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t5p25u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t5p25u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.63 0 5.5u 1 1 1 ]
tran 1.388e-08 5.55e-05 0 5.55e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p63_t5p5u vp_V=3.63 tr_s=5.5u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t5p5u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t5p5u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t5p5u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t5p5u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t5p5u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t5p5u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t5p5u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.63 0 5.75u 1 1 1 ]
tran 1.394e-08 5.575e-05 0 5.575e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p63_t5p75u vp_V=3.63 tr_s=5.75u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t5p75u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t5p75u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t5p75u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t5p75u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t5p75u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t5p75u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t5p75u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.63 0 6u 1 1 1 ]
tran 1.4e-08 5.6e-05 0 5.6e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p63_t6u vp_V=3.63 tr_s=6u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t6u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t6u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t6u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t6u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t6u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t6u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t6u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.63 0 6.25u 1 1 1 ]
tran 1.406e-08 5.625e-05 0 5.625e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p63_t6p25u vp_V=3.63 tr_s=6.25u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t6p25u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t6p25u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t6p25u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t6p25u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t6p25u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t6p25u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t6p25u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.63 0 6.5u 1 1 1 ]
tran 1.412e-08 5.65e-05 0 5.65e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p63_t6p5u vp_V=3.63 tr_s=6.5u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t6p5u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t6p5u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t6p5u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t6p5u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t6p5u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t6p5u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t6p5u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.63 0 6.75u 1 1 1 ]
tran 1.419e-08 5.675e-05 0 5.675e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p63_t6p75u vp_V=3.63 tr_s=6.75u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t6p75u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t6p75u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t6p75u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t6p75u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t6p75u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t6p75u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t6p75u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.63 0 7u 1 1 1 ]
tran 1.425e-08 5.7e-05 0 5.7e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p63_t7u vp_V=3.63 tr_s=7u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t7u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t7u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t7u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t7u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t7u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t7u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t7u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.63 0 7.25u 1 1 1 ]
tran 1.431e-08 5.725e-05 0 5.725e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p63_t7p25u vp_V=3.63 tr_s=7.25u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t7p25u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t7p25u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t7p25u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t7p25u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t7p25u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t7p25u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t7p25u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.63 0 7.5u 1 1 1 ]
tran 1.437e-08 5.75e-05 0 5.75e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p63_t7p5u vp_V=3.63 tr_s=7.5u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t7p5u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t7p5u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t7p5u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t7p5u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t7p5u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t7p5u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t7p5u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.63 0 7.75u 1 1 1 ]
tran 1.444e-08 5.775e-05 0 5.775e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p63_t7p75u vp_V=3.63 tr_s=7.75u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t7p75u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t7p75u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t7p75u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t7p75u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t7p75u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t7p75u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t7p75u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.63 0 8u 1 1 1 ]
tran 1.45e-08 5.8e-05 0 5.8e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p63_t8u vp_V=3.63 tr_s=8u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t8u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t8u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t8u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t8u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t8u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t8u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t8u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.63 0 8.25u 1 1 1 ]
tran 1.456e-08 5.825e-05 0 5.825e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p63_t8p25u vp_V=3.63 tr_s=8.25u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t8p25u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t8p25u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t8p25u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t8p25u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t8p25u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t8p25u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t8p25u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.63 0 8.5u 1 1 1 ]
tran 1.463e-08 5.85e-05 0 5.85e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p63_t8p5u vp_V=3.63 tr_s=8.5u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t8p5u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t8p5u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t8p5u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t8p5u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t8p5u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t8p5u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t8p5u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.63 0 8.75u 1 1 1 ]
tran 1.469e-08 5.875e-05 0 5.875e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p63_t8p75u vp_V=3.63 tr_s=8.75u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t8p75u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t8p75u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t8p75u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t8p75u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t8p75u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t8p75u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t8p75u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.63 0 9u 1 1 1 ]
tran 1.475e-08 5.9e-05 0 5.9e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p63_t9u vp_V=3.63 tr_s=9u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t9u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t9u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t9u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t9u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t9u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t9u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t9u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.63 0 9.25u 1 1 1 ]
tran 1.481e-08 5.925e-05 0 5.925e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p63_t9p25u vp_V=3.63 tr_s=9.25u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t9p25u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t9p25u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t9p25u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t9p25u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t9p25u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t9p25u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t9p25u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.63 0 9.5u 1 1 1 ]
tran 1.488e-08 5.95e-05 0 5.95e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p63_t9p5u vp_V=3.63 tr_s=9.5u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t9p5u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t9p5u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t9p5u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t9p5u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t9p5u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t9p5u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t9p5u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.63 0 9.75u 1 1 1 ]
tran 1.494e-08 5.975e-05 0 5.975e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p63_t9p75u vp_V=3.63 tr_s=9.75u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t9p75u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t9p75u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t9p75u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t9p75u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t9p75u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t9p75u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t9p75u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.63 0 10u 1 1 1 ]
tran 1.5e-08 6e-05 0 6e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p63_t10u vp_V=3.63 tr_s=10u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t10u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t10u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t10u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t10u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t10u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t10u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t10u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.63 0 12u 1 1 1 ]
tran 1.55e-08 6.2e-05 0 6.2e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p63_t12u vp_V=3.63 tr_s=12u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t12u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t12u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t12u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t12u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t12u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t12u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t12u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.63 0 15u 1 1 1 ]
tran 1.625e-08 6.5e-05 0 6.5e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p63_t15u vp_V=3.63 tr_s=15u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t15u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t15u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t15u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t15u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t15u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t15u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t15u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.63 0 17.9u 1 1 1 ]
tran 1.697e-08 6.79e-05 0 6.79e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p63_t17p9u vp_V=3.63 tr_s=17.9u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t17p9u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t17p9u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t17p9u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t17p9u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t17p9u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t17p9u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t17p9u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.63 0 18.15u 1 1 1 ]
tran 1.704e-08 6.815e-05 0 6.815e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p63_t18p15u vp_V=3.63 tr_s=18.15u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t18p15u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t18p15u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t18p15u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t18p15u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t18p15u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t18p15u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t18p15u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.63 0 18.65u 1 1 1 ]
tran 1.716e-08 6.865e-05 0 6.865e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p63_t18p65u vp_V=3.63 tr_s=18.65u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t18p65u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t18p65u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t18p65u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t18p65u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t18p65u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t18p65u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t18p65u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.63 0 20u 1 1 1 ]
tran 1.75e-08 7e-05 0 7e-08
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p63_t20u vp_V=3.63 tr_s=20u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t20u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t20u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t20u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t20u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t20u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t20u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t20u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
alter Vr_io pulse = [ 0 3.63 0 50u 1 1 1 ]
tran 2.5e-08 0.0001 0 1e-07
let nn = length(time)
let idpk = maximum(@m.xrio.xmcl.msky130_fd_pr__nfet_g5v0d10v5[id])
let vgpk = maximum(v(xrio.gate))
let ilk = -i(Vr_io)[nn-1]
let ipk = maximum(abs(i(Vr_io)))
if ( vgpk < 0.5 & idpk < 1e-3 )
  set st = off
else
  set st = on
end
echo "RESULT ramp_io_v3p63_t50u vp_V=3.63 tr_s=50u id_xmcl_pk_A=$&idpk gate_pk_V=$&vgpk isup_pk_A=$&ipk ileak_end_A=$&ilk state=$st"
let pvds = maximum(abs(v(xrio.g1) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.t) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t50u_mp1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g1) - 0))
let pvgs = maximum(abs(v(xrio.t) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t50u_mn1 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g1) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t50u_mp2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.g2) - 0))
let pvgs = maximum(abs(v(xrio.g1) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t50u_mn2 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - v(vr_io)))
let pvgs = maximum(abs(v(xrio.g2) - v(vr_io)))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t50u_mp3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(xrio.gate) - 0))
let pvgs = maximum(abs(v(xrio.g2) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t50u_mn3 vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
let pvds = maximum(abs(v(vr_io) - 0))
let pvgs = maximum(abs(v(xrio.gate) - 0))
if ( pvds > 11.0 | pvgs > 5.5 )
  set lab = outside_model_validity
else
  set lab = within_esd7_model_range
end
echo "RESULT esd7_ramp_io_v3p63_t50u_mcl vds_pk_V=$&pvds vgs_pk_V=$&pvgs validity=$lab"
quit
.endc
.end
