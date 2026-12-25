#!/usr/bin/env bash
# sky130 half of the harness: the clamp scaffolding shared by the clamp probes
# under sim/ (clamp-probe, clamp-trigger-probe and the four G6 closing probes).
# Source it; do not execute. It holds what the probes used to carry as verbatim
# copies of each other -- the clamp and device tables (sky130 subckt and model
# names), the netlist-snapshot copy, the ramp-step emitters and the ESD.7
# validity emitter -- so the model-range limits (io 11.0 V / 5.5 V, core
# 1.95 V) live in exactly one place (sim/README.md, "Layout").
# The callers keep what makes them different probes: their rise-time lists and
# final voltages, the HBM pulse, the settling study and the record meta.
#
#   # from a sim/clamp-*/run.sh, after sourcing lib/run_common.sh:
#   source "$(dirname "$0")/../lib/clamp_common.sh"
#
# Uses ${out} (record dir, set by run_common_setup) and defines:
#   clamps, devs, hold        the shared tables and the post-ramp hold
#   clamp_snapshot NL         copy the clamp subcircuits into ${out}/netlists
#   clamp_ramp_stop TR        end of one ramp case (rise + hold), ngspice number
#   clamp_model TAG           the clamp NMOS model wrapper name (clamp table)
#   clamp_subckt TAG          the clamp subcircuit name (clamp table)
#   emit_ramp_step TR TEND    one rise time, both clamps: alter + tran lines,
#                             then the per-clamp ramp RESULT lines and the
#                             ESD.7 validity rows. TEND=1 additionally emits
#                             the (unread) `let tend` line the committed
#                             clamp-probe record carries; TEND=0 matches the
#                             clamp-trigger-probe record.
#   emit_ramp_case TAG VOLT TR RNAME TEND
#                             one clamp at one final voltage, one rise time:
#                             the same scheme as emit_ramp_step for a deck
#                             that instantiates Vr_<tag> and Xr<tag> alone,
#                             with the probe criteria as a `state` field.
#   emit_validity INST RNAME TAG VPN
#                             peak |VDS|/|VGS| of every clamp transistor and
#                             the model-range comparison; VPN names the supply node
#                             (vr_/vh_/vd_<tag>) the vp terminal reads.

# tag|subckt|vnom|nmos_model|mult_xmcl (mult is informational: ngspice's [id] of the
# subcircuit device is already the total, checked against the supply current)
#   tag io:   VDDIO clamp, thick-oxide family (ESD.7 limits apply)
#   tag core: VDD clamp, thin-oxide family (1.95 V model range, decision 0003)
clamps='
io|sky130_ioring_clamp_io|5.0|sky130_fd_pr__nfet_g5v0d10v5|400
core|sky130_ioring_clamp_core|1.8|sky130_fd_pr__nfet_01v8|800
'
hold=50u # time at nominal after the ramp (50 tau of the ~1 us trigger) before reading leakage

# (device : drain gate source) of every clamp transistor, ESD.7 pairs per device
# name|d|g|s|polarity
devs='
mp1|g1|t|vp|p
mn1|g1|t|0|n
mp2|g2|g1|vp|p
mn2|g2|g1|0|n
mp3|gate|g2|vp|p
mn3|gate|g2|0|n
mcl|vp|gate|0|n
'

clamp_snapshot() { # nl-dir (design/netlists); writes into ${out}, set by run_common_setup
  # The clamp subcircuits are included unchanged. Copies in the snapshot keep the
  # record self-contained.
  local nl="$1" c
  for c in io core; do
    cp "${nl}/sky130_ioring_clamp_${c}.spice" "${out}/netlists/"
  done
}

clamp_ramp_stop() { # tr -> end of one ramp case (rise + hold) as an ngspice number
  awk -v tr="$1" -v h="${hold}" 'function s(x){u=substr(x,length(x)); v=substr(x,1,length(x)-1)+0;
    return v*(u=="u"?1e-6:u=="m"?1e-3:u=="n"?1e-9:1)} BEGIN{printf "%.6g", s(tr)+s(h)}'
}

emit_ramp_step() { # tr tend(0|1): one rise time, both clamps, ramp RESULT + ESD.7 rows
  local tr="$1" tend="$2" stop tag sub vnom nm mult
  stop="$(clamp_ramp_stop "${tr}")"
  echo "alter Vr_io pulse = [ 0 5.0 0 ${tr} 1 1 1 ]"
  echo "alter Vr_core pulse = [ 0 1.8 0 ${tr} 1 1 1 ]"
  echo "tran $(awk -v t="${stop}" 'BEGIN{printf "%.4g", t/4000}') ${stop} 0 $(awk -v t="${stop}" 'BEGIN{printf "%.4g", t/1000}')"
  if [ "${tend}" -eq 1 ]; then echo "let tend = ${stop}"; fi
  echo "let nn = length(time)"
  while IFS='|' read -r tag sub vnom nm mult; do
    [ -n "${tag}" ] || continue
    echo "let idpk = maximum(@m.xr${tag}.xmcl.m${nm}[id])"
    echo "let vgpk = maximum(v(xr${tag}.gate))"
    echo "let ilk = -i(Vr_${tag})[nn-1]"
    echo "let ipk = maximum(abs(i(Vr_${tag})))"
    echo "echo \"RESULT ramp_${tag}_${tr} vnom=${vnom} tr_s=${tr} id_xmcl_pk_A=\$&idpk gate_pk_V=\$&vgpk isup_pk_A=\$&ipk ileak_end_A=\$&ilk\""
    emit_validity "xr${tag}" "ramp_${tag}_${tr}" "${tag}" "vr_${tag}"
  done <<< "${clamps}"
}

clamp_field() { # tag column(2 subckt, 3 nominal V, 4 model wrapper, 5 mult) -> one field of the clamp table
  local tag="$1" col="$2" t f
  while IFS='|' read -r t f; do
    [ -n "${t}" ] || continue
    [ "${t}" = "${tag}" ] && { printf '%s\n' "${f}"; return 0; }
  done <<< "$(awk -F'|' -v c="${col}" 'NF{print $1 "|" $c}' <<< "${clamps}")"
  echo "clamp_field: no clamp tagged '${tag}'" >&2; return 1
}

clamp_model() { # tag -> the clamp NMOS model wrapper name from the clamp table
  clamp_field "${1}" 4
}

clamp_subckt() { # tag -> the clamp subcircuit name from the clamp table
  clamp_field "${1}" 2
}

# One clamp (Vr_<tag> / Xr<tag> are its only source and instance in the deck),
# one final voltage in volts, one rise time. Same hold and tran-step scheme as
# emit_ramp_step, so the rows compare with the two earlier probes. The RESULT
# name carries the voltage, and `state` applies the follow-up probe's criteria:
# off when peak GATE is below 0.5 V and peak Id(XMCL) below 1 mA (round probe
# values, not device parameters).
emit_ramp_case() { # tag volt tr rname tend(0|1)
  local tag="$1" volt="$2" tr="$3" rname="$4" tend="$5"
  local stop t nm
  stop="$(clamp_ramp_stop "${tr}")"
  nm="$(clamp_model "${tag}")"
  echo "alter Vr_${tag} pulse = [ 0 ${volt} 0 ${tr} 1 1 1 ]"
  echo "tran $(awk -v t="${stop}" 'BEGIN{printf "%.4g", t/4000}') ${stop} 0 $(awk -v t="${stop}" 'BEGIN{printf "%.4g", t/1000}')"
  if [ "${tend}" -eq 1 ]; then echo "let tend = ${stop}"; fi
  echo "let nn = length(time)"
  echo "let idpk = maximum(@m.xr${tag}.xmcl.m${nm}[id])"
  echo "let vgpk = maximum(v(xr${tag}.gate))"
  echo "let ilk = -i(Vr_${tag})[nn-1]"
  echo "let ipk = maximum(abs(i(Vr_${tag})))"
  echo "if ( vgpk < 0.5 & idpk < 1e-3 )"
  echo "  set st = off"
  echo "else"
  echo "  set st = on"
  echo "end"
  echo "echo \"RESULT ramp_${tag}_${rname} vp_V=${volt} tr_s=${tr} id_xmcl_pk_A=\$&idpk gate_pk_V=\$&vgpk isup_pk_A=\$&ipk ileak_end_A=\$&ilk state=\$st\""
  emit_validity "xr${tag}" "ramp_${tag}_${rname}" "${tag}" "vr_${tag}"
}

# Peak |VDS| and |VGS| of every clamp transistor and the model-range comparison.
# Limits, in magnitude:
#   io    VDS 11.0 V, VGS 5.5 V   nfet/pfet_g5v0d10v5 (ESD.7)
#   core  VDS 1.95 V, VGS 1.95 V  nfet/pfet_01v8 (spec/decisions/0003-pvt-corner-set.md,
#         "Core VDD high point against the 1.8 V model range")
# The comparison uses unsigned VDS and VGS peaks and does not check VBS. A peak
# above the limit is outside the range with either sign, but a peak below it can
# still have the wrong sign, so within_esd7_model_range is not an ESD.7 pass. On
# a core row it says only that both peaks are at or below 1.95 V.
emit_validity() { # inst resultname tag supply-node
  local inst="$1" rname="$2" tag="$3" vpn="$4" name d g s pol vds_max vgs_max
  case "${tag}" in
    io) vds_max=11.0; vgs_max=5.5 ;;
    core) vds_max=1.95; vgs_max=1.95 ;;
    *) echo "emit_validity: no model range for tag '${tag}'" >&2; return 1 ;;
  esac
  node() { case "$1" in 0) echo "0";; vp) echo "v(${vpn})";; *) echo "v(${inst}.$1)";; esac; }
  while IFS='|' read -r name d g s pol; do
    [ -n "${name}" ] || continue
    echo "let pvds = maximum(abs($(node "${d}") - $(node "${s}")))"
    echo "let pvgs = maximum(abs($(node "${g}") - $(node "${s}")))"
    echo "if ( pvds > ${vds_max} | pvgs > ${vgs_max} )"
    echo "  set lab = outside_model_validity"
    echo "else"
    echo "  set lab = within_esd7_model_range"
    echo "end"
    echo "echo \"RESULT esd7_${rname}_${name} vds_pk_V=\$&pvds vgs_pk_V=\$&pvgs validity=\$lab\""
  done <<< "${devs}"
}
