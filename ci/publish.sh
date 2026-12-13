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
# Set the source once after the initial creation of gh-pages.
if [[ ${#parent[@]} == 0 ]] && ! gh api "repos/$GITHUB_REPOSITORY/pages" --silent 2>/dev/null; then
  echo 'gh-pages is ready. Set Pages source to gh-pages / (root) once.'
  exit 0
fi
config="$(gh api "repos/$GITHUB_REPOSITORY/pages")"
test "$(jq -r '.source.branch + .source.path' <<< "$config")" = 'gh-pages/'
public_url="$(jq -r '.html_url' <<< "$config")"
# Some pushes already have a Pages run. Do not replace a matching native build.
build=''
for _ in {1..5}; do
  sleep 3
  build="$(gh api "repos/$GITHUB_REPOSITORY/actions/runs?branch=gh-pages&head_sha=$revision&per_page=10" \
    --jq '[.workflow_runs[] | select(.path=="dynamic/pages/pages-build-deployment" and .conclusion!="cancelled")] | .[0].html_url // empty')"
  if [[ -n "$build" ]]; then break; fi
done
if [[ -n "$build" ]]; then
  echo "Existing Pages run $build"
else
  echo 'No matching Pages run. Requesting a build.'
  gh api --method POST "repos/$GITHUB_REPOSITORY/pages/builds" --jq '.status'
fi
# A successful push alone is insufficient: read back the public data.
for _ in {1..36}; do
  if curl -fsS --max-time 6 "${public_url}version.json?rev=$GITHUB_SHA" -o "$RUNNER_TEMP/live.json" &&
      jq -e --arg sha "$GITHUB_SHA" '.commit == $sha' "$RUNNER_TEMP/live.json" >/dev/null; then
    echo "Verified $public_url $GITHUB_SHA"
    cat "$RUNNER_TEMP/live.json"
    {
      echo '### 已从公网确认版本'
      echo
      echo "[首页]($public_url) · [版本文件](${public_url}version.json) · [发布分支]($GITHUB_SERVER_URL/$GITHUB_REPOSITORY/tree/gh-pages)"
      echo
      echo '```text'
      echo "Source    $GITHUB_SHA"
      echo "gh-pages  $revision"
      jq -r '.session + " · v" + .version' "$RUNNER_TEMP/live.json"
      echo '```'
    } >> "$GITHUB_STEP_SUMMARY"
    exit 0
  fi
  sleep 4
done
echo 'The published revision did not match this push in time.' >&2
exit 1
