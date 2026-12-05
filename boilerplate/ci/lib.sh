# Shared CI steps, sourced by each boilerplate's ci.sh.
#
# Every step runs inside Docker, so the CI host only needs bash, git and Docker:
# the same commands work on a GitLab shell runner, a GitHub-hosted runner, and locally.
# new-project.sh copies this file into scaffolded projects as .ci/lib.sh.
#
# ci.sh sets, before sourcing:
#   CI_IMAGE      toolchain image that runs `check` (lint + test)
#   CI_SETUP      dependency install command, run before lint and test
#   CI_LINT       lint command
#   CI_TEST       test command
#   CHECK_IN_APP  1 = run `check` inside the app image built from the Dockerfile
#                 instead of CI_IMAGE (for stacks whose Dockerfile already installs dev deps)
#
# Environment (all optional):
#   REGISTRY            registry host, default telur.enigmacode.com.my
#   REGISTRY_NAMESPACE  path under the registry, default enigma
#   REGISTRY_IMAGE      full image name, default $REGISTRY/$REGISTRY_NAMESPACE/<dir name>
#   REGISTRY_USER / REGISTRY_PASSWORD  credentials for `push`; push is skipped when unset

APP_NAME="$(basename "$PWD")"
REGISTRY="${REGISTRY:-telur.enigmacode.com.my}"
REGISTRY_NAMESPACE="${REGISTRY_NAMESPACE:-enigma}"
REGISTRY_IMAGE="${REGISTRY_IMAGE:-$REGISTRY/$REGISTRY_NAMESPACE/$APP_NAME}"
COMMIT_SHA="${CI_COMMIT_SHORT_SHA:-$(git rev-parse --short HEAD 2>/dev/null || echo local)}"
APP_IMAGE="ci-$APP_NAME:$COMMIT_SHA"
COPY_EXCLUDES="--exclude=./.git --exclude=./node_modules --exclude=./vendor --exclude=./.venv \
--exclude=./target --exclude=./.next --exclude=./dist --exclude=./bin --exclude=./obj"

log() { printf '\n\033[1;36m==> [%s] %s\033[0m\n' "$APP_NAME" "$*"; }

ensure_env_file() {
  if [ ! -f .env ] && [ -f .env.example ]; then
    cp .env.example .env
  fi
}

# Runs a shell command in CI_IMAGE against a copy of the project. The checkout is mounted
# read-only and copied in without installed deps, so a local run never swaps your
# node_modules/vendor for container-built ones and the runner never ends up with
# root-owned files. Package caches live in the `ci-cache` volume so repeat runs on the
# same host skip re-downloading.
in_toolchain() {
  docker run --rm \
    -v "$PWD:/src:ro" \
    -v ci-cache:/ci-cache \
    -e CI=true \
    -e npm_config_cache=/ci-cache/npm \
    -e GOMODCACHE=/ci-cache/go/mod \
    -e GOCACHE=/ci-cache/go/build \
    -e PIP_CACHE_DIR=/ci-cache/pip \
    -e NUGET_PACKAGES=/ci-cache/nuget \
    -e CARGO_HOME=/ci-cache/cargo \
    -e CARGO_TARGET_DIR="/ci-cache/target/$APP_NAME" \
    "$CI_IMAGE" sh -c "
      set -e
      mkdir -p /app
      tar -C /src $COPY_EXCLUDES -cf - . | tar -C /app -xf -
      cd /app
      $1"
}

step_check() {
  ensure_env_file
  local cmd="set -e; $CI_SETUP; $CI_LINT; $CI_TEST"
  if [ "${CHECK_IN_APP:-0}" = 1 ]; then
    log "check (inside app image)"
    step_build
    docker run --rm -e CI=true "$APP_IMAGE" sh -c "$cmd"
  else
    log "check in $CI_IMAGE"
    in_toolchain "$cmd"
  fi
}

step_build() {
  if ! docker image inspect "$APP_IMAGE" >/dev/null 2>&1; then
    ensure_env_file
    log "docker build -> $APP_IMAGE"
    docker build -t "$APP_IMAGE" .
  fi
}

step_push() {
  if [ -z "${REGISTRY_USER:-}" ] || [ -z "${REGISTRY_PASSWORD:-}" ]; then
    log "push skipped: REGISTRY_USER / REGISTRY_PASSWORD not set"
    return 0
  fi
  step_build
  log "push -> $REGISTRY_IMAGE:{$COMMIT_SHA,latest}"
  echo "$REGISTRY_PASSWORD" | docker login "$REGISTRY" -u "$REGISTRY_USER" --password-stdin
  for tag in "$COMMIT_SHA" latest; do
    docker tag "$APP_IMAGE" "$REGISTRY_IMAGE:$tag"
    docker push "$REGISTRY_IMAGE:$tag"
  done
}

ci_main() {
  if [ "${CI:-}" = true ]; then
    trap 'docker image rm "$APP_IMAGE" >/dev/null 2>&1 || true' EXIT
  fi
  if [ "$#" -eq 0 ]; then
    echo "Usage: ./ci.sh <check|build|push>..." >&2
    exit 1
  fi
  for step in "$@"; do
    case "$step" in
      check | build | push) "step_$step" ;;
      *)
        echo "Unknown step: $step" >&2
        exit 1
        ;;
    esac
  done
}
