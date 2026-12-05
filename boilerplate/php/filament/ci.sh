#!/usr/bin/env bash
# CI steps for this project, called by .gitlab-ci.yml and .github/workflows/ci.yml.
# Run locally the same way: ./ci.sh check build
set -euo pipefail
cd "$(dirname "$0")"

# The Dockerfile already installs composer dev deps, so lint/test run inside the app image.
CHECK_IN_APP=1
CI_IMAGE=""
CI_SETUP='php artisan key:generate --force'
CI_LINT='./vendor/bin/pint --test'
CI_TEST='php artisan test'

# .ci/lib.sh in scaffolded projects; ../../ci/lib.sh inside the boilerplate library
for lib in .ci/lib.sh ../../ci/lib.sh; do
  [ -f "$lib" ] && break
done
# shellcheck source=../../ci/lib.sh
. "$lib"
ci_main "$@"
