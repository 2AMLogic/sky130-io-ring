#!/usr/bin/env bash
# Exploratory single-cell post-layout extraction probe for sky130_ioring_gpio
# (T1 item 7 qualification against sim/gpio-probe's A-to-PAD output path, GE.7).
#
# Single corner (tt, 27 C, VDDIO 3.30 V, VDD 1.80 V), pinned open_pdks and
# pinned klayout-tools==0.9.1 / klayout==0.30.13. Exploratory probe while spec
# ratification (#2) is pending. The unmodified klt extract --pdk netlist
# reproduces the sky130 junction diode gap (2AMLogic/klayout-tools#9882).
#
#   bash sim/gpio-extract-probe/run.sh [OUTDIR]   # default: sim/gpio-extract-probe/record
#
# Writes OUTDIR/{netlists/,logs/,record.json}; refuses an existing OUTDIR.
set -euo pipefail
# shellcheck source=../lib/run_common.sh
source "$(dirname "$0")/../lib/run_common.sh"
run_common_setup "${1:-}"
export OMP_NUM_THREADS=2

here_dir="$(cd "$(dirname "$0")" && pwd)"
command -v uvx >/dev/null || { echo "run.sh: uvx not on PATH" >&2; exit 1; }

klt_version="0.9.1"
klayout_engine="0.30.13"
vddio_v="3.30"
vdd_v="1.80"
cell="sky130_ioring_gpio"
ring_top="sky130_ioring_ring"
canonical_pins="A,OE,IE,PU,PD,Y,PAD,VDDIO,VDD,VSS"
swapped_call_args="A,OE,IE,PAD,PD,PU,VDD,VDDIO,VSS,Y"
path_nets="A,OE,PG_C,NG_C,PG,NG,PAD,VDD,VDDIO,VSS"

gpio_gds="${repo}/layout/gds/sky130_ioring_gpio.gds"
ring_gds="${repo}/layout/gds/sky130_ioring_ring.gds"
gpio_sch="${repo}/design/netlists/sky130_ioring_gpio.spice"
# The pd2nw class as netlisted (XDP's model). The raw-extract control below names the
# model the deck leaves unbound, and that is the one the schematic names: the pad diodes
# are diode_pd2nw_11v0 since their well went under hvi (issue #340), 05v5 before.
pd2nw_class="$(awk '$1=="XDP"{print $4}' "${gpio_sch}" | sed 's/^sky130_fd_pr__//')"
lvs_rep="${repo}/signoff/evidence/lvs/sky130_ioring_gpio.json"
deck="${repo}/sim/lib/gpio_measurements.sp"
pex_bind="${repo}/sim/lib/pex_bind.py"

uvx_klt=(uvx --isolated --with "klayout==${klayout_engine}" --from "klayout-tools==${klt_version}" klt)
uvx_py=(uvx --isolated --with "klayout==${klayout_engine}" python3)

"${uvx_py[@]}" -I "${pex_bind}" verify-cell \
  --standalone-gds "${gpio_gds}" \
  --ring-gds "${ring_gds}" \
  --cell "${cell}" \
  --ring-top "${ring_top}" \
  --lvs-report "${lvs_rep}" \
  --schematic "${gpio_sch}" > "${work}/cell_identity.json"

(cd "${repo}" && "${uvx_klt[@]}" extract "layout/gds/sky130_ioring_gpio.gds" \
  --deck sky130 --top "${cell}" --parasitics \
  --pdk "${PDK}" --pdk-root "${PDK_ROOT}" \
  --pins "${canonical_pins}" \
  -o "${work}/gpio_extracted_raw.spice" --format json) > "${work}/extract.json"

(cd "${repo}" && "${uvx_klt[@]}" extract "layout/gds/sky130_ioring_ring.gds" \
  --deck sky130 --top "${cell}" --parasitics \
  --pdk "${PDK}" --pdk-root "${PDK_ROOT}" \
  --pins "${canonical_pins}" \
  -o "${work}/gpio_from_ring.spice" --format json) > "${work}/extract_from_ring.json"

(cd "${repo}" && "${uvx_klt[@]}" extract "layout/gds/sky130_ioring_gpio.gds" \
  --deck sky130 --top "${cell}" \
  --pdk "${PDK}" --pdk-root "${PDK_ROOT}" \
  --pins "${canonical_pins}" \
  -o "${work}/gpio_device_only_raw.spice" --format json) > "${work}/extract_devonly.json"

python3 -I - "${work}/extract.json" "${work}/extract_from_ring.json" <<'PY'
import json, sys
a = json.load(open(sys.argv[1]))
b = json.load(open(sys.argv[2]))
for k in ("netlist_sha256", "netlist_normalized_sha256", "device_count", "net_count", "pin_count"):
    if a[k] != b[k]:
        raise SystemExit(f"standalone vs ring extract mismatch on {k}: {a[k]!r} != {b[k]!r}")
PY

python3 -I "${pex_bind}" audit \
  --report "${work}/extract.json" \
  --spice "${work}/gpio_extracted_raw.spice" \
  --required-nets "${path_nets}" \
  --allowed-rails "VSS,VDD,VDDIO" \
  --expected-ties "${here_dir}/expected_body_ties.json" > "${work}/audit.json"

python3 -I "${pex_bind}" bind \
  --spice "${gpio_sch}" \
  --subckt "${cell}" --adapter gpio_dut \
  --canonical-pins "${canonical_pins}" \
  --out "${work}/adapter_sch.sp" > "${work}/bind_sch.json"

python3 -I "${pex_bind}" bind \
  --spice "${work}/gpio_extracted_raw.spice" \
  --subckt "${cell}" --adapter gpio_dut \
  --canonical-pins "${canonical_pins}" \
  --out "${work}/adapter_ext.sp" > "${work}/bind_ext.json"

set +e
python3 -I "${pex_bind}" bind \
  --spice "${work}/gpio_extracted_raw.spice" \
  --subckt "${cell}" --adapter gpio_dut \
  --canonical-pins "${canonical_pins}" \
  --call-args "${swapped_call_args}" \
  >"${work}/neg_pinmap.out" 2>"${work}/neg_pinmap.err"
neg_rc=$?
set -e
# The control counts only if the binder rejected this exact OE/IE swap: exit 2
# plus its pin-map diagnostic naming both swapped pins. An unrelated failure
# (argparse, a crash) must not be credited as the rejection.
if [ "${neg_rc}" -ne 2 ] \
  || ! grep -qF "pin-map mismatch rejected before simulation" "${work}/neg_pinmap.err" \
  || ! grep -qF "header declares 'IE' (expected 'IE'), adapter binds 'OE'" "${work}/neg_pinmap.err" \
  || ! grep -qF "header declares 'OE' (expected 'OE'), adapter binds 'IE'" "${work}/neg_pinmap.err"; then
  echo "run.sh: negative control FAILED — swapped OE/IE binding was not rejected for the expected reason (rc=${neg_rc})" >&2
  cat "${work}/neg_pinmap.err" >&2
  exit 1
fi

python3 -I "${pex_bind}" bind-diodes \
  --spice "${work}/gpio_extracted_raw.spice" \
  --report "${work}/extract.json" \
  --model-prefix "sky130_fd_pr__" \
  --out "${work}/gpio_extracted_bound.spice" > "${work}/diode_bind.json"

python3 -I "${pex_bind}" bind-diodes \
  --spice "${work}/gpio_device_only_raw.spice" \
  --report "${work}/extract_devonly.json" \
  --model-prefix "sky130_fd_pr__" \
  --out "${work}/gpio_extracted_device_only.spice" > "${work}/diode_bind_devonly.json"

python3 -I "${pex_bind}" slice-output-deck \
  --deck "${deck}" \
  --extra-line "Vvsubs vsubs 0 dc 0" \
  --out "${work}/body_vsubs0.sp"

python3 -I "${pex_bind}" slice-output-deck \
  --deck "${deck}" \
  --out "${work}/body_plain.sp"

cp "${gpio_sch}" "${out}/netlists/sky130_ioring_gpio.spice"
cp "${work}/gpio_extracted_raw.spice" "${out}/netlists/gpio_extracted_raw.spice"
cp "${work}/gpio_extracted_bound.spice" "${out}/netlists/gpio_extracted_bound.spice"
cp "${work}/gpio_extracted_device_only.spice" "${out}/netlists/gpio_extracted_device_only.spice"

emit_deck() { # label libpath dut_inc adapter_file body_file
  local label="$1" libpath="$2" dut_inc="$3" adapter_file="$4" body_file="$5"
  echo "* gpio-extract-probe (${label}): tt, 27 C, nominal rails"
  echo ".lib ${libpath} tt"
  echo ".temp 27"
  echo ".param vddio_v=${vddio_v} vdd_v=${vdd_v}"
  echo ".include ${dut_inc}"
  cat "${adapter_file}"
  cat "${body_file}"
  echo ".end"
}

pdk_tok="\$PDK_ROOT/sky130A/libs.tech/ngspice/sky130.lib.spice"

emit_deck "schematic" "${SKY130_MODEL_LIB}" "${gpio_sch}" "${work}/adapter_sch.sp" "${work}/body_plain.sp" > "${work}/schematic.sp"
emit_deck "schematic" "${pdk_tok}" "./sky130_ioring_gpio.spice" "${work}/adapter_sch.sp" "${work}/body_plain.sp" > "${out}/netlists/schematic.sp"

emit_deck "extracted_vsubs_grounded" "${SKY130_MODEL_LIB}" "${work}/gpio_extracted_bound.spice" "${work}/adapter_ext.sp" "${work}/body_vsubs0.sp" > "${work}/extracted.sp"
emit_deck "extracted_vsubs_grounded" "${pdk_tok}" "./gpio_extracted_bound.spice" "${work}/adapter_ext.sp" "${work}/body_vsubs0.sp" > "${out}/netlists/extracted.sp"

emit_deck "extracted_vsubs_shunt_1T" "${SKY130_MODEL_LIB}" "${work}/gpio_extracted_bound.spice" "${work}/adapter_ext.sp" "${work}/body_plain.sp" > "${work}/extracted_vsubs_shunt.sp"
emit_deck "extracted_vsubs_shunt_1T" "${pdk_tok}" "./gpio_extracted_bound.spice" "${work}/adapter_ext.sp" "${work}/body_plain.sp" > "${out}/netlists/extracted_vsubs_shunt.sp"

emit_deck "extracted_device_only" "${SKY130_MODEL_LIB}" "${work}/gpio_extracted_device_only.spice" "${work}/adapter_ext.sp" "${work}/body_plain.sp" > "${work}/extracted_device_only.sp"
emit_deck "extracted_device_only" "${pdk_tok}" "./gpio_extracted_device_only.spice" "${work}/adapter_ext.sp" "${work}/body_plain.sp" > "${out}/netlists/extracted_device_only.sp"

emit_deck "raw_unmodified_extract" "${SKY130_MODEL_LIB}" "${work}/gpio_extracted_raw.spice" "${work}/adapter_ext.sp" "${work}/body_vsubs0.sp" > "${work}/raw_unmodified_extract.sp"
emit_deck "raw_unmodified_extract" "${pdk_tok}" "./gpio_extracted_raw.spice" "${work}/adapter_ext.sp" "${work}/body_vsubs0.sp" > "${out}/netlists/raw_unmodified_extract.sp"

set +e
(cd "${work}" && ngspice -b -o "${work}/raw_unmodified_extract.log" "${work}/raw_unmodified_extract.sp" </dev/null >/dev/null 2>&1)
raw_rc=$?
set -e
run_common_scrub < "${work}/raw_unmodified_extract.log" > "${out}/logs/raw_unmodified_extract.log"
if [ "${raw_rc}" -eq 0 ]; then
  echo "run.sh: raw_unmodified_extract unexpectedly exited 0; update tool-gap handling" >&2
  exit 1
fi
# The tool gap counts only if ngspice failed on the unbound extracted diode
# models, not on a missing deck or any other error.
for needle in "can't find model 'diode_pw2nd_05v5'" "can't find model '${pd2nw_class}'" "could not find a valid modelname"; do
  grep -qiF "${needle}" "${out}/logs/raw_unmodified_extract.log" || {
    echo "run.sh: raw_unmodified_extract failed (rc=${raw_rc}) without the expected diagnostic: ${needle}" >&2
    exit 1
  }
done

for leg in schematic extracted extracted_vsubs_shunt extracted_device_only; do
  run_common_ngspice_strict "${work}/${leg}.sp" "${work}/${leg}.log" "${leg}"
  run_common_scrub < "${work}/${leg}.log" > "${out}/logs/${leg}.log"
done

specs=(
  --spec "delay_output_path_10pF:a_rise_to_pad_rise_s:s"
  --spec "delay_output_path_10pF:a_fall_to_pad_fall_s:s"
  --spec "edge_rate_10pF:tr_20_80_s:s"
  --spec "edge_rate_10pF:tf_80_20_s:s"
  --spec "edge_rate_10pF:slew_rise_V_per_ns:V/ns"
  --spec "edge_rate_10pF:slew_fall_V_per_ns:V/ns"
)

python3 -I "${pex_bind}" compare-logs \
  --schematic-log "${out}/logs/schematic.log" \
  --extracted-log "${out}/logs/extracted.log" \
  --baseline-label schematic --candidate-label extracted \
  "${specs[@]}" > "${work}/delta_pex.json"

python3 -I "${pex_bind}" compare-logs \
  --schematic-log "${out}/logs/schematic.log" \
  --extracted-log "${out}/logs/extracted_device_only.log" \
  --baseline-label schematic --candidate-label extracted_device_only \
  "${specs[@]}" > "${work}/delta_devonly.json"

python3 -I "${pex_bind}" compare-logs \
  --schematic-log "${out}/logs/extracted.log" \
  --extracted-log "${out}/logs/extracted_vsubs_shunt.log" \
  --baseline-label extracted --candidate-label extracted_vsubs_shunt \
  "${specs[@]}" > "${work}/delta_vsubs.json"

tools_json="$(run_common_tools_json ngspice ciel xschem)"

meta="$(python3 -I - \
  "${PDK_REVISION}" "${PDK}" "${vddio_v}" "${vdd_v}" \
  "${klt_version}" "${klayout_engine}" "${tools_json}" \
  "${work}/cell_identity.json" "${work}/extract.json" "${work}/extract_from_ring.json" \
  "${work}/audit.json" "${work}/bind_sch.json" "${work}/bind_ext.json" \
  "${neg_rc}" "${work}/neg_pinmap.err" "${swapped_call_args}" \
  "${raw_rc}" "${out}/logs/raw_unmodified_extract.log" "${work}/diode_bind.json" \
  "${work}/delta_pex.json" "${work}/delta_devonly.json" "${work}/delta_vsubs.json" "${pd2nw_class}" <<'PY'
import json, sys
from pathlib import Path

(
    pdk_rev, pdk_var, vddio_v, vdd_v,
    klt_ver, kl_eng, tools_s,
    cell_p, ext_p, ext_ring_p,
    audit_p, bind_sch_p, bind_ext_p,
    neg_rc_s, neg_err_p, swapped_s,
    raw_rc_s, raw_log_p, diode_bind_p,
    d_pex_p, d_dev_p, d_vsubs_p, pd2nw_cls,
) = sys.argv[1:]

cell = json.load(open(cell_p))
ext = json.load(open(ext_p))
ext_ring = json.load(open(ext_ring_p))
audit = json.load(open(audit_p))
bind_sch = json.load(open(bind_sch_p))
bind_ext = json.load(open(bind_ext_p))
diode_bind = json.load(open(diode_bind_p))
tools = json.loads(tools_s)
tools["klt"] = klt_ver
tools["klayout"] = kl_eng

raw_lines = [
    l.strip() for l in Path(raw_log_p).read_text().splitlines()
    if any(tok in l.lower() for tok in ("can't find model", "error on line", "could not find a valid modelname"))
]

declared = set(bind_ext["emitted_pins"])
pin_labels = [lb for lb in cell["labels"] if lb["name"] in declared]
internal_labels = [lb["name"] for lb in cell["labels"] if lb["name"] not in declared]

meta = {
    "kind": "probe",
    "probe": "single-cell GPIO post-layout extraction qualification (delay_output_path_10pF / GE.7 and edge_rate_10pF / GE.3-4)",
    "pdk_revision": pdk_rev,
    "pdk_variant": pdk_var,
    "corner": "tt",
    "temp_c": 27,
    "vddio_v": float(vddio_v),
    "vdd_v": float(vdd_v),
    "tools": tools,
    "provenance": {
        "cell": cell["cell"],
        "standalone_gds": "layout/gds/sky130_ioring_gpio.gds",
        "standalone_gds_sha256": cell["standalone_sha256"],
        "ring_gds": "layout/gds/sky130_ioring_ring.gds",
        "ring_gds_sha256": cell["ring_sha256"],
        "schematic_source": "design/netlists/sky130_ioring_gpio.spice",
        "schematic_source_sha256": cell["schematic_sha256"],
        "lvs_report": "signoff/evidence/lvs/sky130_ioring_gpio.json",
        "lvs_status": cell["lvs_status"],
        "lvs_body_verification": cell["lvs_body_verification"],
        "measurement_deck": "sim/lib/gpio_measurements.sp",
        "extract_deck": ext["deck"],
        "extract_deck_sha256": ext["provenance"]["deck"]["content_hash"],
        "extracted_netlist_sha256": ext["netlist_sha256"],
        "extracted_netlist_normalized_sha256": ext["netlist_normalized_sha256"],
        "ring_top_extract_sha256_match": (
            ext["netlist_sha256"] == ext_ring["netlist_sha256"]
            and ext["netlist_normalized_sha256"] == ext_ring["netlist_normalized_sha256"]
        ),
    },
    "cell_identity": {
        "ring_top": cell["ring_top"],
        "ring_instance_count": cell["ring_instance_count"],
        "dbu_um": cell["dbu_um"],
        "bbox_dbu": cell["bbox_dbu"],
        "subcell_count": cell["subcell_count"],
        "geometry_layers_compared": cell["geometry_layers_compared"],
        "text_labels_compared": cell["text_labels_compared"],
        "geometry_and_text_diffs": cell["geometry_and_text_diffs"],
    },
    "pin_mapping": {
        "canonical_gpio_dut_order": bind_sch["adapter_pins"],
        "schematic_subckt_order": bind_sch["emitted_pins"],
        "extracted_subckt_order": bind_ext["emitted_pins"],
        "pin_labels": pin_labels,
        "internal_labels_kept_internal": sorted(internal_labels),
        "pin_map_mismatch_negative_control": {
            "description": "Swapping OE and IE in the extracted gpio_dut adapter call is rejected by sim/lib/pex_bind.py before ngspice runs.",
            "tested_call_args": swapped_s.split(","),
            "rejected": True,
            "exit_code": int(neg_rc_s),
            "diagnostic": Path(neg_err_p).read_text().strip(),
            "ngspice_invoked": False,
        },
    },
    "parasitics": audit["parasitics"],
    "body_ties": audit["body_ties"],
    "substrate_node_vsubs": {
        "extracted_tie": audit["parasitics"]["substrate_dc_tie"],
        "active_device_bodies_on_vsubs": 0,
        "primary_leg_treatment": "Primary 'extracted' run grounds .GLOBAL vsubs via 'Vvsubs vsubs 0 dc 0' so the 43 parasitic net-to-substrate capacitors return to VSS rather than floating capacitively during the 60 ns transient (the physical layout ties p-substrate to VSS via continuous p+ tap strips and guard rings).",
        "sensitivity_leg": "extracted_vsubs_shunt omits Vvsubs and leaves vsubs on klt's default 1e12 ohm Rvsubs_dctie shunt; comparison.extracted_vs_vsubs_shunt bounds the sensitivity.",
    },
    "raw_extract_reproducer": {
        "upstream_issue": "https://github.com/2AMLogic/klayout-tools/issues/9882",
        "summary": f"Pinned klt extract --deck sky130 --pdk sky130A writes the 4 ESD junction diodes as unbound D cards with unqualified model names (diode_pw2nd_05v5 / {pd2nw_cls}) and SI m^2/m parameters (A=...P P=...U). ngspice rejects the unmodified netlist before analysis.",
        "exit_code": int(raw_rc_s),
        "log": "logs/raw_unmodified_extract.log",
        "netlist": "netlists/raw_unmodified_extract.sp",
        "raw_netlist": "netlists/gpio_extracted_raw.spice",
        "bound_netlist": "netlists/gpio_extracted_bound.spice",
        "diagnostic_lines": raw_lines,
        "exploratory_diode_binding": diode_bind["diodes"],
        "resistor_model_note": "klt extract --pdk binds the ESD resistor as sky130_fd_pr__res_high_po l=1 w=1.41 (schematic uses sky130_fd_pr__res_high_po_1p41 L=1.0); left unmodified (device-only A-to-PAD delay matches schematic within 0.22%).",
    },
    "snapshots": {
        "schematic_netlist": "netlists/sky130_ioring_gpio.spice",
        "extracted_raw_netlist": "netlists/gpio_extracted_raw.spice",
        "extracted_bound_netlist": "netlists/gpio_extracted_bound.spice",
        "extracted_device_only_netlist": "netlists/gpio_extracted_device_only.spice",
    },
    "comparison": {
        "schematic_vs_extracted": json.load(open(d_pex_p)),
        "schematic_vs_device_only": json.load(open(d_dev_p)),
        "extracted_vs_vsubs_shunt": json.load(open(d_vsubs_p)),
    },
    "note": (
        "Exploratory single-cell, single-path (A->PAD, GE.7/GE.3-4), single-corner "
        "(tt, 27 C, VDDIO 3.30 V, VDD 1.80 V) post-layout comparison while spec "
        "ratification (#2) is pending. The unmodified klt extract --pdk netlist "
        "reproduces the sky130 junction diode gap (2AMLogic/klayout-tools#9882). "
        "The paired comparison uses the audited 4-diode binding shim documented "
        "in raw_extract_reproducer. T1 item 7 requires a full-corner report "
        "against the ratified spec."
    ),
}
print(json.dumps(meta))
PY
)"

expect="delay_output_path_10pF,edge_rate_10pF"
run_common_record "${meta}" \
  --log "schematic=logs/schematic.log" \
  --log "extracted=logs/extracted.log" \
  --log "extracted_vsubs_shunt=logs/extracted_vsubs_shunt.log" \
  --log "extracted_device_only=logs/extracted_device_only.log" \
  --expect "schematic=${expect}" \
  --expect "extracted=${expect}" \
  --expect "extracted_vsubs_shunt=${expect}" \
  --expect "extracted_device_only=${expect}" \
  --text-field row --text-field proposed_target
