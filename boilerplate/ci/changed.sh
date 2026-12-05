#!/usr/bin/env bash
# Prints the boilerplate keys (e.g. node/express) changed between BASE and HEAD, one per line.
# Prints every key when BASE is empty, all zeros (new branch), missing from a shallow
# clone, or when ci/ itself changed.
#
# Usage: ci/changed.sh [BASE_SHA]
set -euo pipefail
cd "$(dirname "$0")/.."

base="${1:-}"
all_keys="$(ls -d */*/ci.sh | xargs -n1 dirname | sort)"

if [ -z "$base" ] || [[ "$base" =~ ^0+$ ]] || ! git cat-file -e "$base^{commit}" 2>/dev/null; then
  echo "$all_keys"
  exit 0
fi

changed_files="$(git diff --name-only --relative "$base" HEAD -- .)"

if grep -q '^ci/' <<<"$changed_files"; then
  echo "$all_keys"
  exit 0
fi

for key in $all_keys; do
  if grep -q "^$key/" <<<"$changed_files"; then
    echo "$key"
  fi
done
