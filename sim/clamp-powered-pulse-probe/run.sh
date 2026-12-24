#!/usr/bin/env bash
# G6 closing probe (operator ruling on 2AMLogic/sky130-io-ring#301, 2026-12-23):
# the ESD.2 HBM pulse (2 kV, 100 pF, 1.5 kohm) into each rail while that rail
# is POWERED at nominal through the series resistance of decision 0004 (R2-P:
# 33 ohm for VDDIO at 3.3 V, 18 ohm for core VDD at 1.8 V, each a 100 mA short
# circuit current). It reads the source current through R_S 10 us after the
# clamp NMOS's peak drain current, less its pre-pulse value, at default and at
# tightened solver tolerances (decision 0004, gap 13). tt / 27 C only. A probe,
# not item-5 evidence: it reads the drawn clamps against an adopted criterion,
# changes no netlist, trigger constant or spec row, and says nothing about ESD
# rating.
#
#   bash sim/clamp-powered-pulse-probe/run.sh [OUTDIR]  # default OUTDIR: sim/clamp-powered-pulse-probe/record
#
# Writes OUTDIR/{netlists/,logs/,record.json}; refuses to overwrite an existing
# OUTDIR (records are append-only). Two ngspice processes: one runs the powered
# transients (default and tightened tolerances), the other the 1.5 us
# pulse-source check that has to start with `uic`. Loading the sky130 library
# is paid once per process, and this is a single-corner run, not a grid (no
# corners, no Monte Carlo, no parallel jobs).
set -euo pipefail
# shellcheck source=../lib/run_common.sh
source "$(dirname "$0")/../lib/run_common.sh"
# shellcheck source=../lib/clamp_common.sh
source "$(dirname "$0")/../lib/clamp_common.sh"
run_common_setup "${1:-}"

nl="${repo}/design/netlists"
clamp_snapshot "${nl}"

hbm_v=2000; hbm_c=100p; hbm_r=1500
hbm_td=1u; hbm_tr=1p   # a pulse source steps at 1 us, over 1 ps: the first probe edge is instantaneous
idle_td=1m             # a pulse source delayed past every window: idle
win=13u; tmax=0.5n     # the pulse, then the 10 us reading
chk_win=1.5u; chk_tmax=0.2n

# tag|rail voltage before the pulse|series resistance R_S (decision 0004, R2-P)
powered='
io|3.3|33
core|1.8|18
'

emit_header() { # libpath includepath-prefix
  echo "* clamp-powered-pulse-probe: G6 closing probe, HBM pulse into each rail powered through R_S, tt, 27 C"
  echo ".lib $1 tt"
  echo ".temp 27"
  echo ".include $2/sky130_ioring_clamp_io.spice"
  echo ".include $2/sky130_ioring_clamp_core.spice"
}

# The pulse source is the Thevenin form of the first probe's charged capacitor:
# a source stepping 0 -> 2 kV, then 1.5 kohm, then an uncharged 100 pF into the
# stressed node. Between them the two deliver the same current to the stressed
# node, I = (V0 - v_rail) / R exp(-t / 150 ns), and the same 200 nC, and the
# step form lets the transient start from the settled operating point instead
# of `uic`. The `srcchk` deck checks that claim: the same source into an open
# (unpowered) rail, started with `uic` like the first probe, for comparison
# with its `hbm` rows.
emit_body() {
  local tag vnom rs sub
  while IFS='|' read -r tag vnom rs; do
    [ -n "${tag}" ] || continue
    sub="$(clamp_subckt "${tag}")"
    echo "Vp_${tag} np_${tag} 0 ${vnom}"
    echo "Rs_${tag} np_${tag} vp_${tag} ${rs}"
    echo "Xp${tag} vp_${tag} 0 ${sub}"
    echo "Vh_${tag} hp_${tag} 0 pulse(0 ${hbm_v} ${idle_td} ${hbm_tr} 1 1 1)"
    echo "Rh_${tag} hp_${tag} ch_${tag} ${hbm_r}"
    echo "Ch_${tag} ch_${tag} vp_${tag} ${hbm_c}"
  done <<< "${powered}"
  echo ".control"
  echo "set noaskquit"
  local sv="save all"
  while IFS='|' read -r tag vnom rs; do
    [ -n "${tag}" ] || continue
    sv+=" @m.xp${tag}.xmcl.m$(clamp_model "${tag}")[id]"
  done <<< "${powered}"
  echo "${sv}"
  echo "op"
  while IFS='|' read -r tag vnom rs; do
    [ -n "${tag}" ] || continue
    echo "let irsdc_${tag} = -i(Vp_${tag})"
    echo "let vpdc_${tag} = v(vp_${tag})"
    echo "echo \"RESULT dcop_${tag} vp_nom_V=${vnom} rs_ohm=${rs} vp_dc_V=\$&vpdc_${tag} i_rs_dc_A=\$&irsdc_${tag}\""
  done <<< "${powered}"
  # ---- powered rails: the pulse steps at 1 us
  while IFS='|' read -r tag vnom rs; do
    [ -n "${tag}" ] || continue
    echo "alter Vh_${tag} pulse = [ 0 ${hbm_v} ${hbm_td} ${hbm_tr} 1 1 1 ]"
  done <<< "${powered}"
  echo "tran ${tmax} ${win} 0 ${tmax}"
  emit_runs default
  echo "option reltol=1e-6 abstol=1e-15 vntol=1e-9"
  echo "tran ${tmax} ${win} 0 ${tmax}"
  emit_runs tight
  echo "quit"
  echo ".endc"
  echo ".end"
}

# The pulse-source check: its own deck, started with `uic` as the first probe
# is, so both start from all-zero nodes. An operating-point start leaves the
# open rail's nodes wherever the DC solve puts them, which is not the first
# probe's state.
emit_srcchk_deck() { # libpath includepath-prefix
  local tag vnom rs sub
  echo "* clamp-powered-pulse-probe: pulse-source check, the step source into an open rail, tt, 27 C"
  echo ".lib $1 tt"
  echo ".temp 27"
  while IFS='|' read -r tag vnom rs; do
    [ -n "${tag}" ] || continue
    echo ".include $2/sky130_ioring_clamp_${tag}.spice"
  done <<< "${powered}"
  while IFS='|' read -r tag vnom rs; do
    [ -n "${tag}" ] || continue
    sub="$(clamp_subckt "${tag}")"
    echo "Vc_${tag} hc_${tag} 0 pulse(0 ${hbm_v} ${hbm_td} ${hbm_tr} 1 1 1)"
    echo "Rc_${tag} hc_${tag} cc_${tag} ${hbm_r}"
    echo "Cc_${tag} cc_${tag} vc_${tag} ${hbm_c}"
    echo "Xc${tag} vc_${tag} 0 ${sub}"
  done <<< "${powered}"
  echo ".control"
  echo "set noaskquit"
  local sv="save all"
  while IFS='|' read -r tag vnom rs; do
    [ -n "${tag}" ] || continue
    sv+=" @m.xc${tag}.xmcl.m$(clamp_model "${tag}")[id]"
  done <<< "${powered}"
  echo "${sv}"
  echo "tran ${chk_tmax} ${chk_win} 0 ${chk_tmax} uic"
  emit_srcchk
  echo "quit"
  echo ".endc"
  echo ".end"
}

# The step source into an open rail: the peaks to compare with the first probe.
emit_srcchk() {
  local tag vnom rs nm
  while IFS='|' read -r tag vnom rs; do
    [ -n "${tag}" ] || continue
    nm="$(clamp_model "${tag}")"
    echo "let idcpk_${tag} = maximum(@m.xc${tag}.xmcl.m${nm}[id])"
    echo "let vcpk_${tag} = maximum(v(vc_${tag}))"
    echo "let ipcpk_${tag} = maximum((v(hc_${tag}) - v(cc_${tag})) / ${hbm_r})"
    echo "meas tran vcend_${tag} find v(vc_${tag}) at=${chk_win}"
    echo "echo \"RESULT srcchk_${tag} vhbm_V=${hbm_v} c_F=${hbm_c} r_ohm=${hbm_r} window_s=${chk_win} tmax_s=${chk_tmax} start=uic vp_pk_V=\$&vcpk_${tag} id_xmcl_pk_A=\$&idcpk_${tag} ipulse_pk_A=\$&ipcpk_${tag} vp_end_V=\$&vcend_${tag}\""
    emit_validity "xc${tag}" "srcchk_${tag}" "${tag}" "vc_${tag}"
  done <<< "${powered}"
}

# Both powered rails after one transient. The peak instant is the first upward
# crossing of 0.999 x the recorded peak clamp current (ngspice has no
# index-of-maximum); it precedes the maximum by at most a few ns on a 150 ns
# decay.
emit_runs() { # tol
  local tol="$1" tag vnom rs nm
  while IFS='|' read -r tag vnom rs; do
    [ -n "${tag}" ] || continue
    nm="$(clamp_model "${tag}")"
    echo "let idpk_${tag} = maximum(@m.xp${tag}.xmcl.m${nm}[id])"
    echo "let vgpk_${tag} = maximum(v(xp${tag}.gate))"
    echo "let vppk_${tag} = maximum(v(vp_${tag}))"
    echo "let irspk_${tag} = maximum(abs(-i(Vp_${tag})))"
    echo "let irs0_${tag} = -i(Vp_${tag})[0]"
    echo "let iphpk_${tag} = maximum((v(hp_${tag}) - v(ch_${tag})) / ${hbm_r})"
    echo "meas tran tpk_${tag} when @m.xp${tag}.xmcl.m${nm}[id] = {\$&idpk_${tag} * 0.999} RISE=1"
    echo "meas tran irspraw_${tag} find i(Vp_${tag}) at=0.9u"
    echo "meas tran irs10raw_${tag} find i(Vp_${tag}) at={\$&tpk_${tag} + 10u}"
    echo "let irspr_${tag} = -irspraw_${tag}"
    echo "let irs10_${tag} = -irs10raw_${tag}"
    echo "meas tran vg10_${tag} find v(xp${tag}.gate) at={\$&tpk_${tag} + 10u}"
    echo "meas tran vp10_${tag} find v(vp_${tag}) at={\$&tpk_${tag} + 10u}"
    echo "let d10_${tag} = irs10_${tag} - irs0_${tag}"
    echo "echo \"RESULT pulse_${tag}_${tol} vp_nom_V=${vnom} rs_ohm=${rs} vhbm_V=${hbm_v} c_F=${hbm_c} r_ohm=${hbm_r} window_s=${win} tmax_s=${tmax} tol=${tol} id_xmcl_pk_A=\$&idpk_${tag} gate_pk_V=\$&vgpk_${tag} vp_pk_V=\$&vppk_${tag} i_rs_pk_A=\$&irspk_${tag} ipulse_pk_A=\$&iphpk_${tag} t_pk_s=\$&tpk_${tag} i_rs_t0_A=\$&irs0_${tag} i_rs_0p9us_A=\$&irspr_${tag} i_rs_10us_A=\$&irs10_${tag} i_rs_delta_10us_A=\$&d10_${tag} gate_10us_V=\$&vg10_${tag} vp_10us_V=\$&vp10_${tag}\""
    emit_validity "xp${tag}" "pulse_${tag}_${tol}" "${tag}" "vp_${tag}"
  done <<< "${powered}"
}

emit_header "${SKY130_MODEL_LIB}" "${nl}" > "${work}/probe.sp"
emit_srcchk_deck "${SKY130_MODEL_LIB}" "${nl}" > "${work}/srcchk.sp"
# Snapshots: no absolute paths.
emit_header '$PDK_ROOT/sky130A/libs.tech/ngspice/sky130.lib.spice' '.' > "${out}/netlists/probe.sp"
emit_srcchk_deck '$PDK_ROOT/sky130A/libs.tech/ngspice/sky130.lib.spice' '.' > "${out}/netlists/srcchk.sp"
emit_body | tee -a "${work}/probe.sp" "${out}/netlists/probe.sp" >/dev/null

run_common_ngspice "${work}/probe.sp" "${work}/probe.log"
run_common_scrub < "${work}/probe.log" > "${out}/logs/probe.log"
run_common_ngspice "${work}/srcchk.sp" "${work}/srcchk.log"
run_common_scrub < "${work}/srcchk.log" > "${out}/logs/srcchk.log"

meta="$(printf '{"kind":"probe","probe":"G6 closing probe: HBM pulse into each rail powered at nominal through the R2-P series resistance (ESD.4, ESD.5)","pdk_revision":"%s","pdk_variant":"%s","corner":"tt","temp_c":27,"tools":%s,"note":"Single-corner G6 closing probe required by the operator ruling on 2AMLogic/sky130-io-ring#301 (2026-12-23), not item-5 evidence; says nothing about ESD rating. The criterion read is R2-P of spec/decisions/0004-esd-network-topology.md: the current the source delivers through R_S (33 ohm io, 18 ohm core), less its pre-pulse value, within 1 us, 10 us after the clamp NMOS peak drain current, scored only if that peak is at least half the pulse peak. The pulse source is the Thevenin form of the first probe charged capacitor (a 0 to 2 kV step over 1 ps at 1 us, 1.5 kohm, an uncharged 100 pF), so the powered transients start from the settled operating point; the srcchk run puts the same source into an open rail, started with uic in its own 1.5 us transient at the first probe 0.2 ns step, for comparison with sim/clamp-probe. The source current is read as the current of the ideal source behind R_S, which is the current through R_S. t_pk_s is the first upward crossing of 0.999 times the peak clamp current, which precedes the peak by a few ns at most. The tight run uses reltol=1e-6, abstol=1e-15, vntol=1e-9. Core clamp: peak VDS and VGS magnitudes are compared with the 1.95 V nfet_01v8/pfet_01v8 model range (spec/decisions/0003-pvt-corner-set.md); signs and VBS are not checked, so a within label there is not an ESD.7 pass."}' \
  "${PDK_REVISION}" "${PDK}" "$(run_common_tools_json ngspice ciel xschem)")"
run_common_record "${meta}" --log "probe=logs/probe.log" --log "srcchk=logs/srcchk.log"
