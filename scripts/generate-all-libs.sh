#!/usr/bin/env bash
# Generates every library below LIBS_DIR in parallel and reports failures.
# usage: generate-all-libs.sh <binary> <libs-dir> [parallelism]
set -uo pipefail

BINARY=$1
LIBS_DIR=$2
PARALLEL=${3:-4}
LOG_DIR=$(mktemp -d)
FAILED="${LOG_DIR}/failed"
: > "${FAILED}"

for config in "${LIBS_DIR}"/*/*.libsonnet-gen.json; do
  lib=$(basename "$(dirname "${config}")")
  while [ "$(jobs -rp | wc -l)" -ge "${PARALLEL}" ]; do wait -n; done
  (
    if ! "${BINARY}" generate --config "${config}" > "${LOG_DIR}/${lib}.log" 2>&1; then
      echo "${lib}" >> "${FAILED}"
    fi
  ) &
done
wait

if [ -s "${FAILED}" ]; then
  echo "failed libraries (logs in ${LOG_DIR}):"
  sort "${FAILED}"
  exit 1
fi
echo "all libraries generated"
rm -rf "${LOG_DIR}"
