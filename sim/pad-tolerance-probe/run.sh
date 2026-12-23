#!/usr/bin/env bash
# pad-tolerance-probe: gate G3. PAD is swept 0 to 5.5 V and back at VDDIO 3.3 V,
# VDD 1.8 V, output off, pulls off, receiver on, for two cells in one deck: the
# drawn GPIO, included unchanged, and the candidate of decision 0002, "Gate G3".
# It reports the pad and VDDIO currents, the receiver's switching points, and
# the signed VDS, VGS and VBS of every 5 V MOS and the voltage of every diode
# against the ranges adopted for gate G1 (decision 0004).
#
# tt / 27 C, DC only. A probe, not item-5 evidence: no corner, no temperature,
# no transient, no ESD pulse, and "within" means within model validity, not
# 5.5 V tolerant.
#
#   bash sim/pad-tolerance-probe/run.sh [OUTDIR]   # default OUTDIR: .../record
#
# Writes OUTDIR/{netlists/,logs/,record.json}; refuses an existing OUTDIR
# (records are append-only). ONE ngspice process runs both sweeps.
set -euo pipefail
# shellcheck source=../lib/run_common.sh
source "$(dirname "$0")/../lib/run_common.sh"
run_common_setup "${1:-}"
export OMP_NUM_THREADS=2 # shared host: keep ngspice off the other sweeps' cores

here="${repo}/sim/pad-tolerance-probe"
gpio="${repo}/design/netlists/sky130_ioring_gpio.spice"
cand="${here}/candidate_tolerant_pad.spice"
vddio_v=3.3; vdd_v=1.8
step=0.05 # emit_checks.py's sample indices assume this step

cp "${gpio}" "${cand}" "${out}/netlists/"

checks() { # deck|names up|down
  python3 -I "${here}/emit_checks.py" "$1" "$2" drawn xd sky130_ioring_gpio \
    0,0,ie,0,0,yd,padd,viod,vddd,0 "${gpio}"
  python3 -I "${here}/emit_checks.py" "$1" "$2" cand xc tolerant_pad_candidate \
    0,0,ie,0,0,yc,padc,vioc,vddc,0 "${gpio}" "${cand}"
}

emit() { # libpath gpio-netlist candidate-netlist
  echo "* pad-tolerance-probe: gate G3, tt, 27 C, VDDIO ${vddio_v} V, VDD ${vdd_v} V"
  echo ".lib $1 tt"
  echo ".temp 27"
  echo ".include $2"
  echo ".include $3"
  echo "Vpad pad 0 0"
  echo "Vie ie 0 ${vdd_v}"
  echo "* one zero-volt ammeter and one pair of supplies per cell"
  local c
  for c in d c; do
    echo "Vam${c} pad pad${c} 0"
    echo "Vio${c} vio${c} 0 ${vddio_v}"
    echo "Vdd${c} vdd${c} 0 ${vdd_v}"
  done
  echo "* pins: A OE IE PU PD Y PAD VDDIO VDD VSS"
  echo "Xd 0 0 ie 0 0 yd padd viod vddd 0 sky130_ioring_gpio"
  echo "Xc 0 0 ie 0 0 yc padc vioc vddc 0 tolerant_pad_candidate"
  echo ".control"
  echo "set noaskquit"
  echo "dc Vpad 0 5.5 ${step}"
  echo "let p0 = v(pad)[0]"
  echo "let pn = v(pad)[66]"
  echo "let ps = v(pad)[110]"
  echo "echo \"RESULT sweep_up pad_first_V=\$&p0 pad_normal_V=\$&pn pad_stretch_V=\$&ps\""
  for c in d:drawn c:cand; do
    # signs: pad current positive into the cell; VDDIO current positive out of
    # the source, so negative means the cell pushes current into the rail
    echo "let ip = i(vam${c%%:*})"
    echo "let is = -i(vio${c%%:*})"
    echo "let ipn = ip[66]"
    echo "let ips = ip[110]"
    echo "let ipx = maximum(abs(ip) * (v(pad) < 3.300001))"
    echo "let isn = is[66]"
    echo "let iss = is[110]"
    echo "let isx = maximum(is)"
    echo "meas dc prise when v(y${c%%:*})=0.9 rise=1"
    echo "echo \"RESULT ${c##*:}_current ipad_at_3p3_A=\$&ipn ipad_at_5p5_A=\$&ips ipad_abs_max_0_to_3p3_A=\$&ipx ivddio_at_3p3_A=\$&isn ivddio_at_5p5_A=\$&iss ivddio_max_A=\$&isx\""
    echo "echo \"RESULT ${c##*:}_y_rise pad_V=\$&prise\""
  done
  echo "let w1 = v(xc.w1)[110]"
  echo "let rxd = v(xd.rxg)[110]"
  echo "let rxc = v(xc.rxg)[110]"
  echo "echo \"RESULT nodes_at_5p5 drawn_rxg_V=\$&rxd cand_rxg_V=\$&rxc cand_w1_V=\$&w1\""
  checks deck up
  echo "dc Vpad 5.5 0 -${step}"
  for c in d:drawn c:cand; do
    echo "meas dc pfall when v(y${c%%:*})=0.9 fall=1"
    echo "echo \"RESULT ${c##*:}_y_fall pad_V=\$&pfall\""
  done
  checks deck down
  echo "quit"
  echo ".endc"
  echo ".end"
}

emit "${SKY130_MODEL_LIB}" "${gpio}" "${cand}" > "${work}/probe.sp"
emit '$PDK_ROOT/sky130A/libs.tech/ngspice/sky130.lib.spice' sky130_ioring_gpio.spice \
  candidate_tolerant_pad.spice > "${out}/netlists/probe.sp"

run_common_ngspice_strict "${work}/probe.sp" "${work}/probe.log" probe
run_common_scrub < "${work}/probe.log" > "${out}/logs/probe.log"

expect="sweep_up,nodes_at_5p5,drawn_current,cand_current,drawn_y_rise,cand_y_rise,drawn_y_fall,cand_y_fall"
expect+=",$( { checks names up; checks names down; } | paste -sd, -)"

meta="$(printf '{"kind":"probe","probe":"G3 pad-tolerance DC probe: drawn GPIO and one candidate, PAD 0 to 5.5 V","pdk_revision":"%s","pdk_variant":"%s","corner":"tt","temp_c":27,"vddio_v":%s,"vdd_v":%s,"pad_step_v":%s,"tools":%s,"note":"Single-corner DC probe, not item-5 evidence. within_model_validity means inside the ranges of decision 0004 at tt, 27 C, not 5.5 V tolerant, not safe over lifetime and not an ESD result. Candidate sizes are placeholders. 1.8 V devices and the series resistor are not judged."}' \
  "${PDK_REVISION}" "${PDK}" "${vddio_v}" "${vdd_v}" "${step}" "$(run_common_tools_json ngspice ciel xschem)")"
run_common_record "${meta}" --log "probe=logs/probe.log" --expect "probe=${expect}" \
  --text-field model --text-field at_3p3 --text-field at_5p5 \
  --text-field pad_0_to_3p3 --text-field pad_above_3p3
