#!/usr/bin/env bash
# Sync components from upstream: one commit per component whose upstream branch moved,
# all on one branch (actions/sync/<release-branch>) and one pull request.
#
# usage: hack/sync-sources.sh <release-branch>
#   BASE=<ref>   branch to start from (default: origin/<release-branch>)
#   PUSH=false   only create the local branch, do not push or open a pull request
#   SIGN=true    GPG-sign the commits
set -euo pipefail

BR=${1:?usage: hack/sync-sources.sh <release-branch>}
SYNC=actions/sync/$BR
PUSH=${PUSH:-true}
if [ -z "${BASE:-}" ]; then
  git fetch -q origin "$BR"
  BASE=origin/$BR
fi
SIGN_FLAG=""
[ "${SIGN:-false}" = true ] && SIGN_FLAG="-S"

git checkout -q -B "$SYNC" "$BASE"
git submodule update -q --init

if [ "$(yq '.code-freeze // false' release.yaml)" = true ]; then
  echo "code freeze: nothing synced"
  exit 0
fi

for name in $(yq '.components | keys | .[]' release.yaml); do
  c=".components.\"$name\""
  if [ "$(yq "$c.hold // false" release.yaml)" = true ]; then
    echo "hold: $name"
    continue
  fi
  up=$(yq "$c.upstream" release.yaml)
  ubr=$(yq "$c.branch" release.yaml)
  sub=components/$name/upstream

  old=$(git rev-parse "HEAD:$sub")
  git -C "$sub" fetch -q origin "$ubr"
  new=$(git -C "$sub" rev-parse FETCH_HEAD)
  if [ "$old" = "$new" ]; then
    echo "up to date: $name ($up $ubr @ ${old:0:8})"
    continue
  fi

  git -C "$sub" checkout -q "$new"
  echo "$new" > "components/$name/head"
  # Component-specific steps, for example an RPM lock refresh or the operator payload.
  if [ -x "components/$name/hooks/post-sync" ]; then
    (cd "components/$name" && ./hooks/post-sync)
  fi
  # Hooks must not leave changes inside the submodule.
  git -C "$sub" reset -q --hard
  git -C "$sub" clean -qfd

  git add "$sub" "components/$name"
  git commit -q $SIGN_FLAG -F - <<EOF
$name: update to $up@${new:0:8} ($ubr)

$(git -C "$sub" log --oneline --no-decorate "$old..$new" | head -30)

Upstream-Compare: https://github.com/$up/compare/${old:0:12}...${new:0:12}
EOF
  echo "synced: $name ${old:0:8} -> ${new:0:8}"
done

count=$(git rev-list --count "$BASE..HEAD")
if [ "$count" -eq 0 ]; then
  echo "nothing to sync"
  exit 0
fi

title="[bot:$BR] Sync upstream: $(git log --reverse --format=%s "$BASE..HEAD" | cut -d: -f1 | paste -sd, - | sed 's/,/, /g')"
body=$(
  echo "One commit per component. Merge with **rebase** so each component keeps its own commit."
  echo
  echo "| Component | Update | Upstream changes |"
  echo "|---|---|---|"
  git log --reverse --format='%s%x09%(trailers:key=Upstream-Compare,valueonly,separator=)' "$BASE..HEAD" \
    | while IFS=$'\t' read -r subject compare; do
        echo "| ${subject%%:*} | ${subject#*: } | ${compare} |"
      done
)

if [ "$PUSH" != true ]; then
  echo "== $count commit(s) on local branch $SYNC (not pushed)"
  echo "== PR title: $title"
  echo "$body"
  exit 0
fi

git push -f -q origin "$SYNC"
num=$(gh pr list --base "$BR" --head "$SYNC" --state open --json number --jq '.[0].number // empty')
if [ -n "$num" ]; then
  gh pr edit "$num" --title "$title" --body "$body"
else
  gh pr create --base "$BR" --head "$SYNC" --title "$title" --body "$body" --label automated
fi
