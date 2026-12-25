#!/usr/bin/env bash
# The PDK-free CI gate list: the one place it is written. Both consumers call
# this script and neither lists the commands itself:
#   - package.json `check:ci` (`pnpm test`), the local mirror of CI
#   - .github/workflows/ci.yml, the `signoff` job's PDK-free step
# A gate that belongs here and is missing from this script is a gate a local
# `pnpm check:ci` pass cannot vouch for, so add it here, never to one consumer.
#
# Needs only python3 and bash: no PDK, klt or klayout module. The steps that
# need those (layout tests, stream reproducibility, the signoff re-grade, the
# `--check` / `--rerun` steps) and the `append-only` job stay in ci.yml.
#
# Each command is echoed before it runs, so a failure is still easy to locate
# now that CI runs the list as one step. Stops at the first failing gate and
# exits with its status.
#
# Run from anywhere: bash scripts/ci/pdk_free_gates.sh
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
cd "${here}/../.."

gates=0
run() { gates=$((gates + 1)); echo "+ $*"; "$@"; }

run python3 scripts/ci/test_checkers.py
run python3 -I scripts/ci/check_evidence_format.py .
run python3 -I spec/check_spec.py
run python3 -I scripts/ci/check_prose_citations.py .
run bash sim/lib/test_pdk_env.sh
run python3 -I sim/lib/test_pex_bind.py
run python3 -I scripts/ci/check_lvs_reports.py .
run python3 -I scripts/ci/check_drc_native_reports.py .

echo "pdk-free gates: ${gates} passed"
