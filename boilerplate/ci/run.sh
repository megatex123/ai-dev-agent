#!/usr/bin/env bash
# Runs one boilerplate's CI (check + build, plus push when PUSH=1) if it changed.
# Used by the monorepo pipelines; each boilerplate's own ci.sh does the actual work.
#
# Usage: ci/run.sh <key>     e.g. ci/run.sh node/express
# Env:   BASE_SHA  commit to diff against; defaults to GitLab's MR base or previous push
#        PUSH=1    also push the image to the registry
set -euo pipefail
cd "$(dirname "$0")/.."

key="$1"
base="${BASE_SHA:-${CI_MERGE_REQUEST_DIFF_BASE_SHA:-${CI_COMMIT_BEFORE_SHA:-}}}"

if ! ci/changed.sh "$base" | grep -qx "$key"; then
  echo "skip: $key unchanged since ${base:-<none>}"
  exit 0
fi

steps=(check build)
if [ "${PUSH:-0}" = 1 ]; then
  steps+=(push)
fi

export REGISTRY_NAMESPACE="${REGISTRY_NAMESPACE:-enigma/boilerplate}"
"./$key/ci.sh" "${steps[@]}"
