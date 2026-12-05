#!/usr/bin/env bash
# CI steps for this project, called by .gitlab-ci.yml and .github/workflows/ci.yml.
# Run locally the same way: ./ci.sh check build
set -euo pipefail
cd "$(dirname "$0")"

CI_IMAGE="golang:1.25-alpine"
CI_SETUP='go mod download'
CI_LINT='files=$(gofmt -l .); [ -z "$files" ] || { echo "gofmt needed: $files"; exit 1; }; go vet ./...'
CI_TEST='go test ./tests/...'

# .ci/lib.sh in scaffolded projects; ../../ci/lib.sh inside the boilerplate library
for lib in .ci/lib.sh ../../ci/lib.sh; do
  [ -f "$lib" ] && break
done
# shellcheck source=../../ci/lib.sh
. "$lib"
ci_main "$@"
