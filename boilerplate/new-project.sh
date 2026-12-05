#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -ne 3 ]; then
  echo "Usage: $0 <language>/<framework> <target-path> <project-name>" >&2
  echo "Example: $0 node/express ~/claude/client-xyz-api client-xyz-api" >&2
  exit 1
fi

SOURCE_KEY="$1"
TARGET_PATH="$2"
PROJECT_NAME="$3"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_PATH="$SCRIPT_DIR/$SOURCE_KEY"

if [ ! -d "$SOURCE_PATH" ]; then
  echo "Error: no boilerplate found at $SOURCE_PATH" >&2
  exit 1
fi

if [ -e "$TARGET_PATH" ]; then
  echo "Error: target path $TARGET_PATH already exists" >&2
  exit 1
fi

mkdir -p "$TARGET_PATH"

rsync -a \
  --exclude 'node_modules' \
  --exclude 'vendor' \
  --exclude '.git' \
  --exclude '__pycache__' \
  --exclude '.venv' \
  --exclude '.next' \
  --exclude 'dist' \
  --exclude 'build' \
  --exclude 'bin' \
  --exclude 'obj' \
  --exclude 'target' \
  --exclude 'coverage' \
  --exclude '.pytest_cache' \
  --exclude '.ruff_cache' \
  --exclude '.php-cs-fixer.cache' \
  "$SOURCE_PATH/" "$TARGET_PATH/"

# CI: ci.sh comes with the boilerplate; the shared lib and the GitLab/GitHub configs are
# the same for every boilerplate, so they live once under ci/ and are copied in here.
mkdir -p "$TARGET_PATH/.ci" "$TARGET_PATH/.github/workflows"
cp "$SCRIPT_DIR/ci/lib.sh" "$TARGET_PATH/.ci/lib.sh"
cp "$SCRIPT_DIR/ci/templates/gitlab-ci.yml" "$TARGET_PATH/.gitlab-ci.yml"
cp "$SCRIPT_DIR/ci/templates/github-ci.yml" "$TARGET_PATH/.github/workflows/ci.yml"

grep -rl '__PROJECT_NAME__' "$TARGET_PATH" 2>/dev/null | while IFS= read -r file; do
  sed -i "s|__PROJECT_NAME__|$PROJECT_NAME|g" "$file"
done || true

if [[ "$SOURCE_KEY" == go/* ]]; then
  OLD_MODULE="$(head -1 "$TARGET_PATH/go.mod" | awk '{print $2}')"
  (cd "$TARGET_PATH" && go mod edit -module "$PROJECT_NAME")
  grep -rl "\"$OLD_MODULE/" --include='*.go' "$TARGET_PATH" 2>/dev/null | while IFS= read -r file; do
    sed -i "s|\"$OLD_MODULE/|\"$PROJECT_NAME/|g" "$file"
  done || true
fi

(cd "$TARGET_PATH" && git init -q)

echo ""
echo "Created $PROJECT_NAME at $TARGET_PATH from $SOURCE_KEY"
echo "Next steps:"
echo "  cd $TARGET_PATH"
echo "  cp .env.example .env"
echo "  See README.md for install & run instructions."
