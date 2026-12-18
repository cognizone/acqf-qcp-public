#!/usr/bin/env bash
set -euo pipefail

site="$PWD/build/site"
for path in model/exchange-model.ttl model/contexts/import.json model/import-frame.json; do
  test -s "$site/$path" || { echo "Missing $path" >&2; exit 1; }
done

# Stage just the downloaded artifact, including deletions, without switching branches.
temp=$(mktemp -d)
export GIT_INDEX_FILE="$temp/index"
trap 'rm -f "$GIT_INDEX_FILE"; rmdir "$temp"' EXIT
git read-tree --empty
git --work-tree="$site" add --force --all
tree=$(git write-tree)

target=refs/heads/dev-published
parent=()
published=$(git ls-remote origin "$target")
if [[ -n $published ]]; then
  git fetch --no-tags origin "$target"
  parent=(-p "$(git rev-parse FETCH_HEAD)")
fi

# Ignore superseded builds. A normal push also rejects a concurrent update.
latest=$(git ls-remote --exit-code origin refs/heads/dev | cut -f1)
if [[ $latest != "${GITHUB_SHA:?}" ]]; then
  echo "Skipping publication because dev has moved"
  exit 0
fi
commit=$(git -c user.name='github-actions[bot]' \
  -c user.email='41898282+github-actions[bot]@users.noreply.github.com' \
  commit-tree "$tree" "${parent[@]}" -m "Publish validated DEV site from $GITHUB_SHA")
git push origin "$commit:$target"
