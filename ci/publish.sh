#!/usr/bin/env bash
set -euo pipefail
test "$GITHUB_REF" = refs/heads/main
test "$(git rev-parse HEAD)" = "$GITHUB_SHA"
test -s site/index.html && test -s site/version.json
export GIT_AUTHOR_NAME='github-actions[bot]'
export GIT_AUTHOR_EMAIL='41898282+github-actions[bot]@users.noreply.github.com'
export GIT_COMMITTER_NAME="$GIT_AUTHOR_NAME" GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"
parent=()
if git ls-remote --exit-code --heads origin gh-pages >/dev/null; then
  git fetch --no-tags origin gh-pages
  parent=(-p "$(git rev-parse FETCH_HEAD)")
fi
export GIT_INDEX_FILE="$RUNNER_TEMP/weekly-$GITHUB_RUN_ID.index"
git read-tree --empty
git --work-tree="$GITHUB_WORKSPACE/site" add -Af -- .
tree="$(git write-tree)"
git cat-file -e "$tree:index.html"
git cat-file -e "$tree:version.json"
revision="$(git commit-tree "$tree" "${parent[@]}" -m "Publish weekly edition from ${GITHUB_SHA:0:7}")"
git push origin "$revision:refs/heads/gh-pages"
echo "gh-pages $revision <- $GITHUB_SHA"
# A push made with the workflow token alone does not start a Pages build.
if gh api "repos/$GITHUB_REPOSITORY/pages" --jq '.source | .branch + .path' > "$RUNNER_TEMP/source" 2>/dev/null; then
  test "$(cat "$RUNNER_TEMP/source")" = 'gh-pages/'
  gh api --method POST "repos/$GITHUB_REPOSITORY/pages/builds" --jq '.status'
else
  echo 'gh-pages is ready. Set Pages source to gh-pages / (root) once.'
fi
