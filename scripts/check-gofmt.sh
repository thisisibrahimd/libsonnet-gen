#!/usr/bin/env bash
# Fails when any of the given paths contain Go files that are not gofmt-formatted.
set -euo pipefail

unformatted=$(gofmt -l "$@")
if [ -n "${unformatted}" ]; then
  echo "These files need formatting (run: make go/fmt):"
  echo "${unformatted}"
  exit 1
fi
