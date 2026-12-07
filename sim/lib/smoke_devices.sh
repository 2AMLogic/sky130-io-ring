#!/usr/bin/env bash
# sky130 half of the harness: the shared smoke device table and the bias
# circuits emitted from it. Source it; do not execute. Identical in
# sim/pdk-smoke and sim/corner-skew-probe so their tt currents are directly
# comparable: the table and the circuit emitter that reads it live here
# together, so neither half can drift in one probe. Smoke values, not design
# values.
#
#   smoke_devices         name|model|type|vsup|W|L for the four smoke devices,
#                         model names as shipped in the pinned sky130 library;
#                         W, L in um (the library sets .option scale=1.0u)
#   emit_smoke_circuits   the four bias circuits, one per table row, on stdout

smoke_devices='
nfet_01v8|sky130_fd_pr__nfet_01v8|n|1.8|1.0|0.15
pfet_01v8|sky130_fd_pr__pfet_01v8|p|1.8|1.0|0.15
nfet_g5v0d10v5|sky130_fd_pr__nfet_g5v0d10v5|n|5.0|1.0|0.5
pfet_g5v0d10v5|sky130_fd_pr__pfet_g5v0d10v5|p|5.0|1.0|0.5
'

emit_smoke_circuits() { # the four bias circuits of the smoke table, on stdout
  local name model type vsup w l
  while IFS='|' read -r name model type vsup w l; do
    [ -n "${name}" ] || continue
    if [ "${type}" = n ]; then
      echo "Vd_${name} d_${name} 0 ${vsup}"
      echo "Vg_${name} g_${name} 0 ${vsup}"
      echo "XM_${name} d_${name} g_${name} 0 0 ${model} w=${w} l=${l}"
    else # source/bulk on the rail; gate at 0 = full |Vgs|
      echo "Vs_${name} s_${name} 0 ${vsup}"
      echo "Vd_${name} d_${name} 0 0"
      echo "Vg_${name} g_${name} 0 0"
      echo "XM_${name} d_${name} g_${name} s_${name} s_${name} ${model} w=${w} l=${l}"
    fi
  done <<< "${smoke_devices}"
}
