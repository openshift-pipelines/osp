#!/usr/bin/env bash
# Sync components from upstream: one commit per component whose sources moved,
# all on one branch (actions/sync/<release-branch>) and one pull request.
#
# usage: hack/sync-sources.sh <release-branch>
#   BASE=<ref>   branch to start from (default: origin/<release-branch>)
#   PUSH=false   only create the local branch, do not push or open a pull request
#   SIGN=true    GPG-sign the commits
#
# release.yaml:
#   components:
#     <name>:                          # single source in components/<name>/upstream
#       upstream: tektoncd/pipeline
#       branch: release-v1.18.x
#     <name>:                          # several sources
#       sources:
#         - {path: upstream, upstream: tektoncd/cli, branch: release-v0.47.x}
#         - {path: sources/pac, upstream: openshift-pipelines/pipelines-as-code, branch: release-v0.54.x}
#       hold: true                     # optional: skip this component
set -euo pipefail

BR=${1:?usage: hack/sync-sources.sh <release-branch>}
SYNC=actions/sync/$BR
PUSH=${PUSH:-true}
if [ -z "${BASE:-}" ]; then
  git fetch -q origin "$BR"
  BASE=origin/$BR
fi
SIGN_FLAG=""
if [ "${SIGN:-false}" = true ]; then SIGN_FLAG="-S"; fi

git checkout -q -B "$SYNC" "$BASE"
git submodule update -q --init

if [ "$(yq '.code-freeze // false' release.yaml)" = true ]; then
  echo "code freeze: nothing synced"
  exit 0
fi

# Prints "<path> <upstream> <branch>" for each source of a component.
sources_of() {
  yq ".components.\"$1\" | (.sources // [{\"path\": \"upstream\", \"upstream\": .upstream, \"branch\": .branch}]) | .[] | .path + \" \" + .upstream + \" \" + .branch" release.yaml
}

for name in $(yq '.components | keys | .[]' release.yaml); do
  if [ "$(yq ".components.\"$name\".hold // false" release.yaml)" = true ]; then
    echo "hold: $name"
    continue
  fi

  changes=()
  while read -r path up ubr; do
    sub=components/$name/$path
    old=$(git rev-parse "HEAD:$sub")
    git -C "$sub" fetch -q origin "$ubr" </dev/null
    new=$(git -C "$sub" rev-parse FETCH_HEAD)
    if [ "$old" = "$new" ]; then continue; fi
    git -C "$sub" checkout -q "$new" </dev/null
    if [ "$path" = upstream ]; then echo "$new" > "components/$name/head"; fi
    changes+=("$path $up $ubr $old $new")
  done < <(sources_of "$name")

  if [ ${#changes[@]} -eq 0 ]; then
    echo "up to date: $name"
    continue
  fi

  # Component-specific steps, for example an RPM lock refresh or the operator payload.
  if [ -x "components/$name/hooks/post-sync" ]; then
    (cd "components/$name" && ./hooks/post-sync)
  fi
  # Hooks must not leave changes inside the submodules.
  for ch in "${changes[@]}"; do
    read -r path _ <<<"$ch"
    git -C "components/$name/$path" reset -q --hard
    git -C "components/$name/$path" clean -qfd
  done
  git add "components/$name"

  if [ ${#changes[@]} -eq 1 ]; then
    read -r path up ubr old new <<<"${changes[0]}"
    if [ "$path" = upstream ]; then
      subject="$name: update to $up@${new:0:8} ($ubr)"
    else
      subject="$name: update $path to $up@${new:0:8} ($ubr)"
    fi
  else
    subject="$name: update $(for ch in "${changes[@]}"; do read -r p _ <<<"$ch"; echo "$p"; done | paste -sd, - | sed 's/,/, /g')"
  fi

  body=""
  trailers=""
  for ch in "${changes[@]}"; do
    read -r path up ubr old new <<<"$ch"
    body+="$path: $up $ubr ${old:0:8}..${new:0:8}"$'\n'
    body+="$(git -C "components/$name/$path" log --oneline --no-decorate "$old..$new" | head -30)"$'\n\n'
    trailers+="Upstream-Compare: https://github.com/$up/compare/${old:0:12}...${new:0:12}"$'\n'
  done

  printf '%s\n\n%s%s' "$subject" "$body" "$trailers" | git commit -q $SIGN_FLAG -F -
  echo "synced: $name (${#changes[@]} source(s))"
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
  git log --reverse --format='%s%x09%(trailers:key=Upstream-Compare,valueonly,separator=%x20)' "$BASE..HEAD" \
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
