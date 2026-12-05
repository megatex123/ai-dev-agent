#!/usr/bin/env bash
# CI steps for this project, called by .gitlab-ci.yml and .github/workflows/ci.yml.
# Run locally the same way: ./ci.sh check build
set -euo pipefail
cd "$(dirname "$0")"

CI_IMAGE="python:3.12-slim"
CI_SETUP='pip install -q -r requirements.txt -r requirements-dev.txt'
CI_LINT='ruff check . && black --check .'
CI_TEST='PYTHONPATH=. pytest'

# .ci/lib.sh in scaffolded projects; ../../ci/lib.sh inside the boilerplate library
for lib in .ci/lib.sh ../../ci/lib.sh; do
  [ -f "$lib" ] && break
done
# shellcheck source=../../ci/lib.sh
. "$lib"
ci_main "$@"
