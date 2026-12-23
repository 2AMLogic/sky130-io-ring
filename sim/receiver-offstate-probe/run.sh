#!/usr/bin/env bash
# receiver-offstate-probe: the simulated figures behind decision 0002, "Already
# outside at a normal pad". One ngspice process runs:
#   1. the foundry sky130_fd_sc_hvl__schmittbuf_1 at 3.3 V, input swept 0 to
#      3.3 V and back: the signed VGS of the two devices that match XMN1 and
#      XMP2 of the drawn receiver;
#   2. the drawn GPIO, PAD swept 5.5 to 0 V as pad-tolerance-probe does, at the
#      default reltol and at a tighter one: the offset that XMP3 shows.
#
# The foundry netlist is included from the installed PDK, not copied here.
#
# tt / 27 C, DC only. A probe, not item-5 evidence: no corner, no temperature.
#
#   bash sim/receiver-offstate-probe/run.sh [OUTDIR]   # default OUTDIR: .../record
#
# Writes OUTDIR/{netlists/,logs/,record.json}; refuses an existing OUTDIR
# (records are append-only).
set -euo pipefail
# shellcheck source=../lib/run_common.sh
source "$(dirname "$0")/../lib/run_common.sh"
run_common_setup "${1:-}"
export OMP_NUM_THREADS=2 # shared host: keep ngspice off the other sweeps' cores

gpio="${repo}/design/netlists/sky130_ioring_gpio.spice"
hvl=libs.ref/sky130_fd_sc_hvl/spice/sky130_fd_sc_hvl.spice
vddio_v=3.3; vdd_v=1.8
step=0.05 # the sample index 84 (PAD = 1.3 V, falling) assumes this step
reltol_tight=1e-5

cp "${gpio}" "${out}/netlists/"

emit() { # libpath foundry-netlist gpio-netlist
  echo "* receiver-offstate-probe: tt, 27 C, VDDIO ${vddio_v} V, VDD ${vdd_v} V"
  echo ".lib $1 tt"
  echo ".temp 27"
  echo ".include $2"
  echo ".include $3"
  echo "* foundry Schmitt buffer, pins: A VGND VNB VPB VPWR X"
  echo "Va a 0 0"
  echo "Vh vph 0 ${vddio_v}"
  echo "Xs a 0 0 vph vph xo sky130_fd_sc_hvl__schmittbuf_1"
  echo "* drawn GPIO, pins: A OE IE PU PD Y PAD VDDIO VDD VSS"
  echo "Vpad pad 0 0"
  echo "Vie ie 0 ${vdd_v}"
  echo "Vio vio 0 ${vddio_v}"
  echo "Vdd vdd 0 ${vdd_v}"
  echo "Xd 0 0 ie 0 0 yd pad vio vdd 0 sky130_ioring_gpio"
  echo ".control"
  echo "set noaskquit"
  # x1 matches the drawn XMN1, x0 the drawn XMP2; VGS as each netlist names d g s b
  local dir from to by
  for dir in up down; do
    if [ "${dir}" = up ]; then from=0 to=${vddio_v} by=${step}; else from=${vddio_v} to=0 by=-${step}; fi
    echo "dc Va ${from} ${to} ${by}"
    echo "let v1 = v(a) - v(xs.a_217_207#)"
    echo "let v0 = v(a) - v(xs.a_231_463#)"
    echo "let lo1 = minimum(v1)"
    echo "let hi1 = maximum(v1)"
    echo "let lo0 = minimum(v0)"
    echo "let hi0 = maximum(v0)"
    echo "echo \"RESULT foundry_schmittbuf_1_${dir} x1_vgs_min_V=\$&lo1 x1_vgs_max_V=\$&hi1 x0_vgs_min_V=\$&lo0 x0_vgs_max_V=\$&hi0\""
  done
  local tag
  for tag in default "${reltol_tight}"; do
    [ "${tag}" = default ] || echo "option reltol=${tag}"
    echo "dc Vpad 5.5 0 -${step}"
    # XMP3 has gate SCHN and source p1, so SCHN - p1 is its VGS
    echo "let off = v(xd.x5.schn) - v(xd.x5.p1)"
    echo "let offx = maximum(off * (v(pad) < ${vddio_v}+1e-6))"
    echo "let pad13 = v(pad)[84]"
    echo "let schn13 = v(xd.x5.schn)[84] - ${vddio_v}"
    echo "let p113 = v(xd.x5.p1)[84] - ${vddio_v}"
    echo "echo \"RESULT drawn_down_reltol_${tag} pad_V=\$&pad13 schn_minus_vddio_V=\$&schn13 p1_minus_vddio_V=\$&p113 xmp3_vgs_above_zero_V=\$&offx\""
  done
  echo "quit"
  echo ".endc"
  echo ".end"
}

emit "${SKY130_MODEL_LIB}" "${PDK_ROOT}/${PDK}/${hvl}" "${gpio}" > "${work}/probe.sp"
emit '$PDK_ROOT/sky130A/libs.tech/ngspice/sky130.lib.spice' "\$PDK_ROOT/sky130A/${hvl}" \
  sky130_ioring_gpio.spice > "${out}/netlists/probe.sp"

run_common_ngspice_strict "${work}/probe.sp" "${work}/probe.log" probe
run_common_scrub < "${work}/probe.log" > "${out}/logs/probe.log"

expect="foundry_schmittbuf_1_up,foundry_schmittbuf_1_down"
expect+=",drawn_down_reltol_default,drawn_down_reltol_${reltol_tight}"

meta="$(printf '{"kind":"probe","probe":"receiver off-state DC probe: foundry schmittbuf_1 signed VGS, and the drawn XMP3 offset against reltol","pdk_revision":"%s","pdk_variant":"%s","corner":"tt","temp_c":27,"vddio_v":%s,"vdd_v":%s,"sweep_step_v":%s,"reltol_tight":%s,"tools":%s,"note":"Single-corner DC probe, not item-5 evidence. A foundry cell showing a signed excursion is not a stress rating and not a statement that the models are valid there."}' \
  "${PDK_REVISION}" "${PDK}" "${vddio_v}" "${vdd_v}" "${step}" "${reltol_tight}" \
  "$(run_common_tools_json ngspice ciel)")"
run_common_record "${meta}" --log "probe=logs/probe.log" --expect "probe=${expect}"
