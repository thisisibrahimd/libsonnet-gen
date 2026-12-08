#!/usr/bin/env bash
# Fails when the current branch adds no change note (.changes/unreleased/*.yaml)
# compared with BASE (default origin/main). Branches that only touch docs,
# tests, CI, specs or the generated libraries in libs/ need none.
set -euo pipefail

base=${1:-origin/main}
changed=$(git diff --name-only "$base"...HEAD)

if [[ -z "$changed" ]]; then
	exit 0
fi
if grep -qE '^\.changes/unreleased/[^/]+\.yaml$' <<<"$changed"; then
	exit 0
fi
if ! grep -qvE '^(docs/|openspec/|libs/|\.github/|.*_test\.go$|.*/testdata/|.*\.md$)' <<<"$changed"; then
	echo "no user-facing changes; no change note needed"
	exit 0
fi

echo "::error::this pull request has no change note: add one with 'make changelog/new' (or label it skip-changelog)" >&2
exit 1
