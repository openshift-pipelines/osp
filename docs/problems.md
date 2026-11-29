# Problems this repository tries to solve

OpenShift Pipelines is built downstream from about 19 repositories, one per
upstream project, each with its own release branch per OpenShift Pipelines
release. The 1.25 release cycle showed how much of the release work is caused
by that split rather than by the components themselves. The examples below are
from 1.25.

## 1. Every question means looking at 19 repositories and branches

Each downstream repository has its own `release-v1.25.x`, mapped to a different
upstream branch in `openshift-pipelines/hack`:

| Downstream repository | Upstream branch for 1.25 |
|---|---|
| tektoncd-pipeline | tektoncd/pipeline `release-v1.18.x` |
| pac-downstream | tektoncd/pipelines-as-code `release-v0.54.x` |
| operator | tektoncd/operator `release-v0.82.x` |
| … 16 more | … |

"Is every component on the right upstream commit, and did it build?" needs a
loop over all repositories: the `head` file, the upstream tip, open sync pull
requests and push builds. The names do not line up either: `pac-downstream`
builds Konflux components called `pipelines-as-code-*`, and `p12n-*`
repositories build components without that prefix.

## 2. One upstream sync becomes many pull requests

A sync opens one pull request per repository, and each one is merged on its
own. One sync round on 26 Nov 2026 produced 5 pull requests in 5 repositories
(tekton-caches, tektoncd-pipeline, tektoncd-pruner, tektoncd-results, operator).
Each repository's auto-merge job runs on its own schedule, so it is easy to
miss what went in: `p12n-syncer-service` #462 was merged automatically while
we thought it was on hold.

## 3. One build round becomes dozens of digest pull requests

Every image build opens its own image-update pull request against the
operator's `project.yaml` (15 to 40 per round), and a snapshot bot edits the
same file. In 1.25 this produced:

- duplicate pull requests for the same image, one of them pointing at a
  single-architecture manifest instead of the multi-arch image index
  (operator #37707);
- two competing CSV pull requests for the same change (#37718 and #37722);
- long merge loops before the bundle and index could be rebuilt.

## 4. Changes that apply to every component need one pull request per repository

The Go builder image pin, the RPM prefetch rollout and build-trigger changes
all had to be applied repository by repository, through generated
configuration pull requests in each of them.

## 5. Bundled sources are not synced

`tektoncd-cli` bundles `tkn-pac` from a `sources/pac` submodule, and
`serve-tkn-cli` bundles `tkn`, `opc` and `tkn-pac` from `sources/*` submodules.
The upstream sync does not update submodules, so they need manual pull
requests (for example tektoncd-cli #1818 to move `tkn-pac` to 0.54).

## 6. Build triggers drift between repositories

Each repository has its own build-trigger filters. In 1.25 the operator image
did not rebuild when its bundled payload (`kodata`) changed, so fixes in the
payload did not reach the image until something else triggered a build
(review comment on operator #37558).

## 7. Fixes get lost at branch cuts

A release is cut by creating a new branch in every repository, mostly from
`next`. Fixes that lived only on older release branches did not carry over:

- the fix for `devel` version placeholders existed on 1.23 and 1.24 but not on
  1.25, so QE saw the operator report `devel` instead of `0.82` (#37558);
- `next`'s nightly bundle (`5.0.5-*`) was inherited by 1.24 and 1.25 and
  became the head of the `latest` channel until it was removed by hand.

## 8. "What is in this build?" has no single answer

Versions are spread over `head` files in each repository, submodule pointers,
the operator's `project.yaml` and hack's release configuration. Comparing two
builds or two releases means collecting all of them.

## 9. Flaky infrastructure costs more with more pull requests

Konflux sometimes fails to start a build (the "pipelinerun start failure" / 404
problem, which leaves the clone step waiting for a deleted secret). Every extra
pull request and build is another chance to hit it, and another place to check.
A monorepo does not fix this, but it reduces the number of pull requests and
places to watch.

# What the monorepo changes

| Today | Monorepo |
|---|---|
| ~19 repositories, ~19 release branches per release | 1 repository, 1 branch per release |
| One sync pull request per repository | 1 sync pull request per release branch, 1 commit per component |
| Upstream source copied into each repository | Upstream source as a pinned submodule; sync is a pointer change |
| Bundled sources (`sources/*`) synced by hand | Synced like any other source |
| Versions spread over many files and repositories | `release.yaml` and the submodule pointers in one branch |
| Cross-cutting changes in every repository | One change |
| Release branch cut in every repository | One branch cut |

## What stays the same

- Upstream projects are not changed; downstream changes stay in
  `.konflux/patches/` and are applied at build time.
- Konflux component and image names keep their pattern, and the images keep
  their Quay repositories, so the CSV, the release plans and QE are not
  affected.
- The Konflux build pipelines are the same; only the build context
  (`path-context`) and the trigger paths change.
- Running releases (1.24, 1.25) stay on the per-component repositories. A new
  version is the natural point to switch, because Konflux components are
  created per version anyway.

## Open questions for the pilot

- Konflux GitHub App access is per repository; the new repository has to be
  added to the **Red Hat Konflux kflux-prd-rh02** app.
- Enterprise Contract and provenance with submodule sources.
- Hermeto prefetch (`gomod`, `yarn`, `npm`) for sources inside submodules.
- Clone time with ~20 submodules.
- Whether Pipelines-as-Code evaluates `pathChanged()` over the whole push when
  a pull request with several commits is merged.
- Build concurrency when one merge changes many components.
- Ownership: CODEOWNERS per `components/<name>/`.
