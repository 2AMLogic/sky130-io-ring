#!/usr/bin/env bash
# G6 closing probe (operator ruling on 2AMLogic/sky130-io-ring#301, 2026-12-23):
# the first probe's unpowered HBM pulse deck (sim/clamp-probe: 2 kV, 100 pF,
# 1.5 kohm, `uic`) with a longer window, to read the io clamp's recovery (R2-U
# of decision 0004: GATE above 0.5 V for at most 10 us in total). Windows: the
# first probe's 10 us at its 0.2 ns step (to compare with its rows), 100 us at
# 2 ns at default and at tightened solver tolerances, and 1 ms at 20 ns. tt /
# 27 C only. A probe, not item-5 evidence: it reads the drawn clamps against an
# adopted criterion, changes no netlist, trigger constant or spec row, and says
# nothing about ESD rating.
#
#   bash sim/clamp-pulse-window-probe/run.sh [OUTDIR]  # default OUTDIR: sim/clamp-pulse-window-probe/record
#
# Writes OUTDIR/{netlists/,logs/,record.json}; refuses to overwrite an existing
# OUTDIR (records are append-only). ONE ngspice process runs the four windows one
# after another: loading the sky130 library is paid once, and this is a
# single-corner run, not a grid (no corners, no Monte Carlo, no parallel jobs).
set -euo pipefail
# shellcheck source=../lib/run_common.sh
source "$(dirname "$0")/../lib/run_common.sh"
# shellcheck source=../lib/clamp_common.sh
source "$(dirname "$0")/../lib/clamp_common.sh"
run_common_setup "${1:-}"

nl="${repo}/design/netlists"
clamp_snapshot "${nl}"

hbm_v=2000; hbm_c=100p; hbm_r=1500
# window|tmax|tol|sample times: the first probe's window and step, the ruling's
# 100 us (decision 0004, gap 7) at default and tightened tolerances (gap 13),
# and 1 ms.
runs='
10u|0.2n|default|1u 2u 5u 9.9u
100u|2n|default|1u 2u 5u 9.9u 10u 10.5u 11u 12u 15u 20u 30u 50u 99.9u
100u|2n|tight|1u 2u 5u 9.9u 10u 10.5u 11u 12u 15u 20u 30u 50u 99.9u
1m|20n|default|1u 2u 5u 9.9u 10u 10.5u 11u 12u 15u 20u 30u 50u 100u 200u 500u 999u
'
pname() { printf '%s' "$1" | sed 's/\./p/g'; }

emit_header() { # libpath includepath-prefix
  echo "* clamp-pulse-window-probe: G6 closing probe, unpowered HBM pulse with 10 us, 100 us and 1 ms windows, tt, 27 C"
  echo ".lib $1 tt"
  echo ".temp 27"
  echo ".include $2/sky130_ioring_clamp_io.spice"
  echo ".include $2/sky130_ioring_clamp_core.spice"
}

emit_body() {
  local tag sub vnom nm mult win step tol samples rname
  while IFS='|' read -r tag sub vnom nm mult; do
    [ -n "${tag}" ] || continue
    # HBM circuit of the first probe: C charged to hbm_v discharges through R into VP (VSS = 0)
    echo "Ch_${tag} ch_${tag} 0 ${hbm_c} ic=${hbm_v}"
    echo "Rh_${tag} ch_${tag} vh_${tag} ${hbm_r}"
    echo "Xh${tag} vh_${tag} 0 ${sub}"
    echo ".ic v(ch_${tag})=${hbm_v} v(vh_${tag})=0"
    # 0/1 indicator that GATE is above a probe threshold (0.5 V, 1.0 V), integrated for time-above
    echo "Bi05_${tag} ia05_${tag} 0 V = v(xh${tag}.gate) > 0.5 ? 1 : 0"
    echo "Bi10_${tag} ia10_${tag} 0 V = v(xh${tag}.gate) > 1.0 ? 1 : 0"
  done <<< "${clamps}"
  echo ".control"
  echo "set noaskquit"
  local sv="save all"
  while IFS='|' read -r tag sub vnom nm mult; do
    [ -n "${tag}" ] || continue
    sv+=" @m.xh${tag}.xmcl.m${nm}[id]"
  done <<< "${clamps}"
  echo "${sv}"
  while IFS='|' read -r win step tol samples; do
    [ -n "${win}" ] || continue
    rname="w${win}_s$(pname "${step}")_${tol}"
    echo "tran ${step} ${win} 0 ${step} uic"
    while IFS='|' read -r tag sub vnom nm mult; do
      [ -n "${tag}" ] || continue
      echo "let vpk_${tag} = maximum(v(vh_${tag}))"
      echo "let idpk_${tag} = maximum(@m.xh${tag}.xmcl.m${nm}[id])"
      echo "let ipk_${tag} = maximum(abs(v(ch_${tag}) - v(vh_${tag}))) / ${hbm_r}"
      echo "let vgpk_${tag} = maximum(v(xh${tag}.gate))"
      echo "let nn_${tag} = length(time)"
      echo "let tl_${tag} = time[nn_${tag}-1]"
      echo "let vpe_${tag} = v(vh_${tag})[nn_${tag}-1]"
      echo "meas tran tab05_${tag} integ v(ia05_${tag})"
      echo "meas tran tab10_${tag} integ v(ia10_${tag})"
      # The fall through 0.5 V is measured only when GATE has been above 0.5 V
      # and is below it before the window ends; a measure with no crossing
      # would print an error. -1 means: still above at the end of the window.
      echo "let lim_${tag} = tl_${tag} * 0.99"
      echo "if ( tab05_${tag} > 0 & tab05_${tag} < lim_${tag} )"
      echo "  meas tran tf05_${tag} when v(xh${tag}.gate) = 0.5 FALL=1"
      echo "else"
      echo "  let tf05_${tag} = -1"
      echo "end"
      echo "echo \"RESULT pulse_${tag}_${rname} window_s=${win} tmax_s=${step} tol=${tol} vhbm_V=${hbm_v} c_F=${hbm_c} r_ohm=${hbm_r} vp_pk_V=\$&vpk_${tag} id_xmcl_pk_A=\$&idpk_${tag} ipulse_pk_A=\$&ipk_${tag} gate_pk_V=\$&vgpk_${tag} gate_above_0p5V_s=\$&tab05_${tag} gate_above_1p0V_s=\$&tab10_${tag} gate_first_below_0p5V_s=\$&tf05_${tag} vp_end_V=\$&vpe_${tag}\""
      emit_validity "xh${tag}" "pulse_${tag}_${rname}" "${tag}" "vh_${tag}"
      local t
      for t in ${samples}; do
        local tn
        tn="$(pname "${t}")"
        echo "meas tran ga_${tag}_${tn} find v(xh${tag}.gate) at=${t}"
        echo "meas tran g1_${tag}_${tn} find v(xh${tag}.g1) at=${t}"
        echo "meas tran g2_${tag}_${tn} find v(xh${tag}.g2) at=${t}"
        echo "meas tran tt_${tag}_${tn} find v(xh${tag}.t) at=${t}"
        echo "meas tran t1_${tag}_${tn} find v(xh${tag}.t1) at=${t}"
        echo "meas tran vh_${tag}_${tn} find v(vh_${tag}) at=${t}"
        echo "echo \"RESULT sample_${tag}_${rname}_t${tn} t_s=${t} gate_V=\$&ga_${tag}_${tn} g1_V=\$&g1_${tag}_${tn} g2_V=\$&g2_${tag}_${tn} t_V=\$&tt_${tag}_${tn} t1_V=\$&t1_${tag}_${tn} vp_V=\$&vh_${tag}_${tn}\""
      done
    done <<< "${clamps}"
    if [ "${tol}" = "tight" ]; then
      echo "option reltol=1e-3 abstol=1e-12 vntol=1e-6"
    elif [ "${win}" = "100u" ]; then
      echo "option reltol=1e-6 abstol=1e-15 vntol=1e-9"
    fi
  done <<< "${runs}"
  echo "quit"
  echo ".endc"
  echo ".end"
}

emit_header "${SKY130_MODEL_LIB}" "${nl}" > "${work}/probe.sp"
# Snapshot: no absolute paths.
emit_header '$PDK_ROOT/sky130A/libs.tech/ngspice/sky130.lib.spice' '.' > "${out}/netlists/probe.sp"
emit_body | tee -a "${work}/probe.sp" "${out}/netlists/probe.sp" >/dev/null

run_common_ngspice "${work}/probe.sp" "${work}/probe.log"
run_common_scrub < "${work}/probe.log" > "${out}/logs/probe.log"

meta="$(printf '{"kind":"probe","probe":"G6 closing probe: unpowered HBM pulse with 10 us, 100 us and 1 ms windows, for the io clamp recovery (ESD.4, ESD.5)","pdk_revision":"%s","pdk_variant":"%s","corner":"tt","temp_c":27,"tools":%s,"note":"Single-corner G6 closing probe required by the operator ruling on 2AMLogic/sky130-io-ring#301 (2026-12-23), not item-5 evidence; says nothing about ESD rating. The criterion read is R2-U of spec/decisions/0004-esd-network-topology.md: GATE above 0.5 V for at most 10 us in total, scored only if the clamp carries at least half the pulse peak. The circuit is the first probe (sim/clamp-probe) unchanged; only the window, the maximum timestep and the solver tolerances differ between runs. gate_first_below_0p5V_s is the first downward crossing of 0.5 V, or -1 when GATE is still above 0.5 V at the end of the window; gate_above_0p5V_s is the integral of the 0/1 indicator over the window, so larger than 10 us means the limit is exceeded. The 0.5 V and 1.0 V thresholds are round probe values, not extracted device thresholds. The tight run uses reltol=1e-6, abstol=1e-15, vntol=1e-9. Core clamp: peak VDS and VGS magnitudes are compared with the 1.95 V nfet_01v8/pfet_01v8 model range (spec/decisions/0003-pvt-corner-set.md); signs and VBS are not checked, so a within label there is not an ESD.7 pass."}' \
  "${PDK_REVISION}" "${PDK}" "$(run_common_tools_json ngspice ciel xschem)")"
run_common_record "${meta}" --log "probe=logs/probe.log"
