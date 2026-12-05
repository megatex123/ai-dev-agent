#!/usr/bin/env bash
# CI steps for this project, called by .gitlab-ci.yml and .github/workflows/ci.yml.
# Run locally the same way: ./ci.sh check build
set -euo pipefail
cd "$(dirname "$0")"

CI_IMAGE="mcr.microsoft.com/dotnet/sdk:8.0"
CI_SETUP='dotnet restore App.csproj && dotnet restore tests/App.Tests/App.Tests.csproj'
CI_LINT='dotnet format App.csproj --verify-no-changes --no-restore'
CI_TEST='dotnet test tests/App.Tests/App.Tests.csproj'

# .ci/lib.sh in scaffolded projects; ../../ci/lib.sh inside the boilerplate library
for lib in .ci/lib.sh ../../ci/lib.sh; do
  [ -f "$lib" ] && break
done
# shellcheck source=../../ci/lib.sh
. "$lib"
ci_main "$@"
