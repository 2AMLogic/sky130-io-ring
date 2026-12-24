#!/usr/bin/env bash
# G6 closing probe (operator ruling on 2AMLogic/sky130-io-ring#301, 2026-12-23):
# rise-time sweep of the core clamp sky130_ioring_clamp_core (ESD.5) at the
# SUP.2 voltages 1.62, 1.8 and 1.98 V, read against the adopted supply rise
# limit R1 of decision 0004 (0.2 V/us). tt / 27 C only. A probe, not item-5
# evidence: it reads the drawn clamp against an adopted limit, changes no
# netlist, trigger constant or spec row, and says nothing about ESD rating.
#
#   bash sim/clamp-core-sup-ramp-probe/run.sh [OUTDIR]  # default OUTDIR: sim/clamp-core-sup-ramp-probe/record
#
# Writes OUTDIR/{netlists/,logs/,record.json}; refuses to overwrite an existing
# OUTDIR (records are append-only). ONE ngspice process runs every ramp one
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

tag=core
volts='1.62 1.8 1.98'
slope=0.2 # V/us, the adopted limit (decision 0004, R1)
# Rise times common to every voltage: the two earlier probes' 1 us and 10 us
# endpoints and integer steps, 0.25 us refinement from 3 us to 10 us (the 1.8 V
# transition is at (5.75, 6] us), and three longer rises. Per voltage the limit
# point L = V / slope joins them, with L - 0.25 us (steeper than the limit) and
# L + 0.5 us on either side. The 1.8 V rows also compare with the follow-up
# probe's record (sim/clamp-trigger-probe), which sweeps that voltage.
rises='1 2 3 3.25 3.5 3.75 4 4.25 4.5 4.75 5 5.25 5.5 5.75 6 6.25 6.5 6.75 7 7.25 7.5 7.75 8 8.25 8.5 8.75 9 9.25 9.5 9.75 10 12 15 20 50'

pname() { printf '%s' "$1" | sed 's/\./p/g'; }

rises_for_volt() { # volt -> rise times in us, ascending, each once
  awk -v v="$1" -v s="${slope}" -v common="${rises}" 'BEGIN{
    n = split(common, c, " "); l = v / s;
    printf "%.4g\n", l - 0.25; printf "%.4g\n", l; printf "%.4g\n", l + 0.5;
    for (i = 1; i <= n; i++) print c[i];
  }' | sort -g | awk '$1 != p {printf "%.4g\n", $1; p = $1}'
}

emit_header() { # libpath includepath-prefix
  echo "* clamp-core-sup-ramp-probe: G6 closing probe, core clamp rise-time sweep at the SUP.2 voltages, tt, 27 C"
  echo ".lib $1 tt"
  echo ".temp 27"
  echo ".include $2/sky130_ioring_clamp_core.spice"
}

emit_body() {
  local v tr
  echo "Vr_${tag} vr_${tag} 0 pulse(0 1.8 0 1u 1 1 1)"
  echo "Xr${tag} vr_${tag} 0 sky130_ioring_clamp_core"
  echo ".control"
  echo "set noaskquit"
  echo "save all @m.xr${tag}.xmcl.m$(clamp_model "${tag}")[id]"
  for v in ${volts}; do
    while read -r tr; do
      emit_ramp_case "${tag}" "${v}" "${tr}u" "v$(pname "${v}")_t$(pname "${tr}")u" 0
    done < <(rises_for_volt "${v}")
  done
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

meta="$(printf '{"kind":"probe","probe":"G6 closing probe: core clamp rise-time sweep at the SUP.2 voltages against the adopted rise limit (ESD.5)","pdk_revision":"%s","pdk_variant":"%s","corner":"tt","temp_c":27,"tools":%s,"note":"Single-corner G6 closing probe required by the operator ruling on 2AMLogic/sky130-io-ring#301 (2026-12-23), not item-5 evidence; says nothing about ESD rating. The limit read is the adopted 0.2 V/us slope of spec/decisions/0004-esd-network-topology.md (R1); this record reads the drawn clamp against it and changes no netlist, trigger constant or row. The GATE threshold 0.5 V and the clamp-current threshold 1 mA behind state are round probe values, not extracted device thresholds: state=off when peak GATE is below 0.5 V and peak Id(XMCL) below 1 mA. Core clamp: peak VDS and VGS magnitudes are compared with the 1.95 V nfet_01v8/pfet_01v8 model range (spec/decisions/0003-pvt-corner-set.md); signs and VBS are not checked, so a within label there is not an ESD.7 pass."}' \
  "${PDK_REVISION}" "${PDK}" "$(run_common_tools_json ngspice ciel xschem)")"
run_common_record "${meta}" --log "probe=logs/probe.log"
