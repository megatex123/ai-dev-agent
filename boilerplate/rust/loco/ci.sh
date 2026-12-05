#!/usr/bin/env bash
# CI steps for this project, called by .gitlab-ci.yml and .github/workflows/ci.yml.
# Run locally the same way: ./ci.sh check build
set -euo pipefail
cd "$(dirname "$0")"

CI_IMAGE="rust:1.94.0-slim"
CI_SETUP='rustup component add clippy rustfmt'
CI_LINT='cargo fmt --all -- --check && cargo clippy --all-targets -- -D warnings'
CI_TEST='cargo test'

# .ci/lib.sh in scaffolded projects; ../../ci/lib.sh inside the boilerplate library
for lib in .ci/lib.sh ../../ci/lib.sh; do
  [ -f "$lib" ] && break
done
# shellcheck source=../../ci/lib.sh
. "$lib"
ci_main "$@"
