#!/usr/bin/env bash
# G6 convergence probe (2AMLogic/sky130-io-ring#301, 2026-12-24; decision 0004,
# item 16): the pulse window probe's unpowered HBM pulse deck (2 kV, 100 pF,
# 1.5 kohm, `uic`) for the io clamp alone, at the tightened solver tolerances
# (reltol 1e-6, abstol 1e-15, vntol 1e-9), at maximum timesteps of 2, 1, 0.5,
# 0.25, 0.125 and 0.0625 ns, to read whether the io clamp's unpowered recovery (R2-U:
# GATE above 0.5 V for at most 10 us in total) stops moving as the step is
# halved. One 100 us window per step, each in its own ngspice process, so no
# solver option or state carries from one step to the next and a run that does
# not complete leaves the others intact. tt / 27 C only. A probe, not item-5
# evidence: it changes no netlist, trigger constant or spec row, and says
# nothing about ESD rating.
#
#   bash sim/clamp-pulse-convergence-probe/run.sh [OUTDIR [STEPS...]]
#   default OUTDIR: sim/clamp-pulse-convergence-probe/record; default STEPS:
#   every step of the table. A named subset times one step before the whole
#   set (the 2 ns step first: finer steps take longer).
#
# Writes OUTDIR/{netlists/,logs/,record.json}; refuses to overwrite an existing
# OUTDIR (records are append-only). The steps run one after another: a
# single-corner run, not a grid (no corners, no Monte Carlo, no parallel jobs).
set -euo pipefail
# shellcheck source=../lib/run_common.sh
source "$(dirname "$0")/../lib/run_common.sh"
# shellcheck source=../lib/clamp_common.sh
source "$(dirname "$0")/../lib/clamp_common.sh"
out_arg="${1:-}"
[ $# -eq 0 ] || shift
run_common_setup "${out_arg}"

nl="${repo}/design/netlists"
io_sub="$(clamp_subckt io)"
io_nm="$(clamp_model io)"
# The deck includes the io clamp only; a copy keeps the record self-contained.
cp "${nl}/sky130_ioring_clamp_io.spice" "${out}/netlists/"

hbm_v=2000; hbm_c=100p; hbm_r=1500
win=100u
reltol=1e-6; abstol=1e-15; vntol=1e-9
all_steps='2n 1n 0.5n 0.25n 0.125n 0.0625n'
samples='1u 2u 3u 4u 5u 6u 8u 9.9u 10u 20u 50u 99.9u'
steps="${*:-${all_steps}}"
for s in ${steps}; do
  case " ${all_steps} " in
    *" ${s} "*) ;;
    *) echo "run.sh: unknown step '${s}' (choose from: ${all_steps})" >&2; exit 1 ;;
  esac
done
pname() { printf '%s' "$1" | sed 's/\./p/g'; }

emit_header() { # libpath includepath-prefix
  echo "* clamp-pulse-convergence-probe: G6 convergence probe, unpowered HBM pulse into the io clamp, 100 us window, tightened tolerances, maximum step ${step}, tt, 27 C"
  echo ".lib $1 tt"
  echo ".temp 27"
  echo ".include $2/sky130_ioring_clamp_io.spice"
}

emit_body() {
  local rname t tn
  rname="s$(pname "${step}")_tight"
  # HBM circuit of the first probe: C charged to hbm_v discharges through R into VP (VSS = 0)
  echo "Ch_io ch_io 0 ${hbm_c} ic=${hbm_v}"
  echo "Rh_io ch_io vh_io ${hbm_r}"
  echo "Xhio vh_io 0 ${io_sub}"
  echo ".ic v(ch_io)=${hbm_v} v(vh_io)=0"
  # 0/1 indicator that GATE is above a probe threshold (0.5 V, 1.0 V), integrated for time-above
  echo "Bi05_io ia05_io 0 V = v(xhio.gate) > 0.5 ? 1 : 0"
  echo "Bi10_io ia10_io 0 V = v(xhio.gate) > 1.0 ? 1 : 0"
  echo ".control"
  echo "set noaskquit"
  echo "save all @m.xhio.xmcl.m${io_nm}[id]"
  # The pulse window probe's tightened run; set before the transient it applies to.
  echo "option reltol=${reltol} abstol=${abstol} vntol=${vntol}"
  echo "tran ${step} ${win} 0 ${step} uic"
  echo "let vpk_io = maximum(v(vh_io))"
  echo "let idpk_io = maximum(@m.xhio.xmcl.m${io_nm}[id])"
  echo "let ipk_io = maximum(abs(v(ch_io) - v(vh_io))) / ${hbm_r}"
  echo "let vgpk_io = maximum(v(xhio.gate))"
  echo "let nn_io = length(time)"
  echo "let tl_io = time[nn_io-1]"
  echo "let vpe_io = v(vh_io)[nn_io-1]"
  echo "let vge_io = v(xhio.gate)[nn_io-1]"
  echo "meas tran tab05_io integ v(ia05_io)"
  echo "meas tran tab10_io integ v(ia10_io)"
  # The fall through 0.5 V is measured only when GATE has been above 0.5 V
  # and is below it before the window ends; a measure with no crossing
  # would print an error. -1 means: still above at the end of the window.
  echo "let lim_io = tl_io * 0.99"
  echo "if ( tab05_io > 0 & tab05_io < lim_io )"
  echo "  meas tran tf05_io when v(xhio.gate) = 0.5 FALL=1"
  echo "else"
  echo "  let tf05_io = -1"
  echo "end"
  # R2-U's conduction precondition: the clamp NMOS's peak drain current is at
  # least half the pulse's peak current.
  echo "let ratio_io = idpk_io / ipk_io"
  echo "if ( idpk_io >= 0.5 * ipk_io )"
  echo "  set precond_io = met"
  echo "else"
  echo "  set precond_io = not_met"
  echo "end"
  echo "echo \"RESULT pulse_io_${rname} window_s=${win} tmax_s=${step} tol=tight reltol=${reltol} abstol=${abstol} vntol=${vntol} vhbm_V=${hbm_v} c_F=${hbm_c} r_ohm=${hbm_r} vp_pk_V=\$&vpk_io id_xmcl_pk_A=\$&idpk_io ipulse_pk_A=\$&ipk_io id_over_ipulse=\$&ratio_io precond=\$precond_io gate_pk_V=\$&vgpk_io gate_above_0p5V_s=\$&tab05_io gate_above_1p0V_s=\$&tab10_io gate_first_below_0p5V_s=\$&tf05_io gate_end_V=\$&vge_io vp_end_V=\$&vpe_io n_points=\$&nn_io t_end_s=\$&tl_io\""
  emit_validity "xhio" "pulse_io_${rname}" io "vh_io"
  for t in ${samples}; do
    tn="$(pname "${t}")"
    echo "meas tran ga_io_${tn} find v(xhio.gate) at=${t}"
    echo "meas tran g1_io_${tn} find v(xhio.g1) at=${t}"
    echo "meas tran g2_io_${tn} find v(xhio.g2) at=${t}"
    echo "meas tran tt_io_${tn} find v(xhio.t) at=${t}"
    echo "meas tran t1_io_${tn} find v(xhio.t1) at=${t}"
    echo "meas tran vh_io_${tn} find v(vh_io) at=${t}"
    echo "echo \"RESULT sample_io_${rname}_t${tn} t_s=${t} gate_V=\$&ga_io_${tn} g1_V=\$&g1_io_${tn} g2_V=\$&g2_io_${tn} t_V=\$&tt_io_${tn} t1_V=\$&t1_io_${tn} vp_V=\$&vh_io_${tn}\""
  done
  echo "quit"
  echo ".endc"
  echo ".end"
}

logs=()
list=""
for step in ${steps}; do
  rname="s$(pname "${step}")_tight"
  emit_header "${SKY130_MODEL_LIB}" "${nl}" > "${work}/probe_${rname}.sp"
  # Snapshot: no absolute paths.
  emit_header '$PDK_ROOT/sky130A/libs.tech/ngspice/sky130.lib.spice' '.' > "${out}/netlists/probe_${rname}.sp"
  emit_body | tee -a "${work}/probe_${rname}.sp" "${out}/netlists/probe_${rname}.sp" >/dev/null
  run_common_ngspice "${work}/probe_${rname}.sp" "${work}/probe_${rname}.log"
  run_common_scrub < "${work}/probe_${rname}.log" > "${out}/logs/probe_${rname}.log"
  # ngspice prints its last line on reaching `quit`; without it the step's log
  # is partial, and the word makes the record read the step as not converged.
  if ! tail -n 1 "${out}/logs/probe_${rname}.log" | grep -q ' done$'; then
    echo "run.sh: step ${step}: ngspice did not reach quit; the log is partial (aborted)" | tee -a "${out}/logs/probe_${rname}.log" >&2
  fi
  logs+=(--log "${rname}=logs/probe_${rname}.log")
  list+="${list:+ }${step}"
done

meta="$(printf '{"kind":"probe","probe":"G6 convergence probe: unpowered HBM pulse into the io clamp, 100 us window at the tightened solver tolerances, maximum timestep halved from 2 ns to 0.0625 ns (ESD.4)","pdk_revision":"%s","pdk_variant":"%s","corner":"tt","temp_c":27,"tools":%s,"steps":"%s","note":"Single-corner G6 probe for item 16 of spec/decisions/0004-esd-network-topology.md (2AMLogic/sky130-io-ring#301, 2026-12-24), not item-5 evidence; says nothing about ESD rating. The criterion read is R2-U: GATE above 0.5 V for at most 10 us in total, scored only if the clamp NMOS peak drain current is at least half the pulse peak (precond). The circuit is the first probe (sim/clamp-probe) for the io clamp alone; the runs differ only in the maximum timestep tmax_s, each half the one before, at one window (100 us) and one tolerance setting (reltol 1e-6, abstol 1e-15, vntol 1e-9, the pulse window probe tightened run), each in its own ngspice process. gate_above_0p5V_s is the integral of the 0/1 indicator over the window, so larger than 10 us means the limit is exceeded; gate_first_below_0p5V_s is the first downward crossing of 0.5 V, or -1 when GATE is still above 0.5 V at the end of the window. The 0.5 V and 1.0 V thresholds are round probe values, not extracted device thresholds. Agreement, fixed before the runs: two consecutive steps agree when their gate_above_0p5V_s readings differ by at most 1 %% of the finer step reading and both show GATE falling below 0.5 V within the window, or both show that it does not. The reading stops moving at the coarsest step from which every finer step agrees with the one before it. n_points is the number of saved time points and t_end_s the last, so a run that did not reach the end of the window can be told from one that did. The ESD.7 rows compare each transistor peak |VDS| and |VGS| with the io model range (11.0 V / 5.5 V); signs and VBS are not checked."}' \
  "${PDK_REVISION}" "${PDK}" "$(run_common_tools_json ngspice ciel xschem)" "${list}")"
run_common_record "${meta}" "${logs[@]}"
