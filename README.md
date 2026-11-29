# osp — OpenShift Pipelines downstream monorepo (pilot)

One repository for all OpenShift Pipelines downstream components, with **one
branch per release** (`release-v1.25.x`, …) instead of one repository and one
release branch per component.

> **Status: pilot.** Official releases are still built from the
> per-component repositories (`openshift-pipelines/tektoncd-pipeline`,
> `openshift-pipelines/operator`, …). Nothing in this repository is released.
> Why we are trying this: [docs/problems.md](docs/problems.md).

## What is in a release branch

```
release.yaml                      # upstream repository and branch for every component
components/<name>/
  upstream/                       # git submodule, pinned to the upstream commit
  sources/<x>/                    # extra submodules, for components that bundle other projects
  head                            # pinned upstream commit, used by the Dockerfiles
  .konflux/dockerfiles/           # same Dockerfiles as the per-component repository
  .konflux/patches/               # downstream patches, applied at build time
  .konflux/rpms/                  # RPM lock files
  .dockerignore                   # excludes **/.git (no Go VCS stamping)
  …                               # anything else the component's build needs
                                  # (for example the operator's bundle, catalogs and scripts)
hack/sync-sources.sh              # upstream sync: one PR, one commit per component
docs/                             # background and design notes
```

Each `components/<name>/` directory is a copy of the corresponding
per-component repository **without** the copied upstream source (replaced by a
submodule) and without its `.github/` and `.tekton/` (managed centrally here).
Because each component directory is the build context, the Dockerfiles are
unchanged (`COPY upstream .`, `COPY head HEAD`, `COPY .konflux/patches patches/`).

`<name>` is the existing Konflux component prefix (for example
`tektoncd-pipeline` in `tektoncd-pipeline-1-25-controller`), so component and
image names keep their current pattern.

## Components (release-v1.25.x)

| Component | Was built from | Sources (upstream, branch) | Images |
|---|---|---|---|
| `console-plugin` | p12n-console-plugin | openshift-pipelines/console-plugin `release-v1.25.x` | console-plugin |
| `console-plugin-pf5` | p12n-console-plugin-pf5 | openshift-pipelines/console-plugin `release-v1.22.x` | console-plugin |
| `manual-approval-gate` | p12n-manual-approval-gate | openshift-pipelines/manual-approval-gate `release-v0.9.3` | controller, webhook |
| `multicluster-proxy-aae` | p12n-multicluster-proxy-aae | openshift-pipelines/multicluster-proxy-aae `release-v0.1.x` | multicluster-proxy-aae |
| `opc` | p12n-opc | openshift-pipelines/opc `release-v1.25.x` | opc |
| `operator` | operator | tektoncd/operator `release-v0.82.x` | operator, webhook, proxy, bundle, index-4.14 … index-5.0 |
| `pipelines-as-code` | pac-downstream | tektoncd/pipelines-as-code `release-v0.54.x` | controller, webhook, watcher, cli |
| `pipelines-multikueue-plugin` | p12n-pipelines-multikueue-plugin | openshift-pipelines/pipelines-multikueue-plugin `release-v0.1.x` | multikueue-plugin |
| `serve-tkn-cli` | serve-tkn-cli | `sources/cli` tektoncd/cli `release-v0.47.x`, `sources/opc` openshift-pipelines/opc `release-v1.25.x`, `sources/pac` tektoncd/pipelines-as-code `release-v0.54.x` | serve-tkn-cli |
| `syncer-service` | p12n-syncer-service | openshift-pipelines/syncer-service `release-v0.1.x` | syncer-service |
| `tekton-caches` | p12n-tekton-caches | openshift-pipelines/tekton-caches `release-v0.4.x` | cache |
| `tekton-kueue` | tekton-kueue | tektoncd/tekton-kueue `release-v0.4.x` | kueue |
| `tektoncd-chains` | tektoncd-chains | tektoncd/chains `release-v0.30.x` | controller |
| `tektoncd-cli` | tektoncd-cli | tektoncd/cli `release-v0.47.x`, `sources/pac` openshift-pipelines/pipelines-as-code `release-v0.54.x` | tkn |
| `tektoncd-git-clone` | tektoncd-git-clone | tektoncd-catalog/git-clone `main` | git-init |
| `tektoncd-pipeline` | tektoncd-pipeline | tektoncd/pipeline `release-v1.18.x` | controller, entrypoint, events, nop, resolvers, sidecarlogresults, webhook, workingdirinit |
| `tektoncd-pruner` | tektoncd-pruner | tektoncd/pruner `release-v0.4.x` | controller, webhook |
| `tektoncd-results` | tektoncd-results | tektoncd/results `release-v0.21.x` | api, watcher, retention-policy-agent |
| `tektoncd-triggers` | tektoncd-triggers | tektoncd/triggers `release-v0.38.x` | controller, webhook, core-interceptors, eventlistenersink |

`release.yaml` is the source of truth for the upstream branches. The pinned
commits are the submodule pointers (and `components/<name>/head`), so every
component's history is `git log -- components/<name>`.

## Working with the repository

Clone a release branch with all sources:

```
git clone --recurse-submodules -b release-v1.25.x git@github.com:openshift-pipelines/osp.git
```

Build one image locally (the component directory is the build context):

```
podman build -f components/tekton-caches/.konflux/dockerfiles/cache.Dockerfile components/tekton-caches
```

Some images need a login to `registry.redhat.io` for their base images.

## Syncing from upstream

`hack/sync-sources.sh <release-branch>` creates **one pull request** per
release branch, with **one commit per component** whose upstream moved:

- Each commit changes only `components/<name>/`: the submodule pointers,
  `head`, and anything a component hook regenerates.
- The commit message lists the upstream commits it brings in, with a compare
  link (`Upstream-Compare:` trailer).
- Merge with **rebase**, so each component keeps its own commit and can be
  reverted on its own.
- A component that blocks the pull request can be held with `hold: true` in
  `release.yaml`. Nothing is synced while `code-freeze: true`.

Preview locally without pushing:

```
BASE=release-v1.25.x PUSH=false hack/sync-sources.sh release-v1.25.x
```

Component-specific steps run from `components/<name>/hooks/post-sync`, if it
exists (for example an RPM lock refresh, or the operator's payload and CSV
generation). They must not leave changes inside the submodules.

## Konflux (pilot)

The pilot builds use a separate Konflux application, `osp-mono-1-25`, in
`tekton-ecosystem-tenant`, with their own component names
(`<name>-mono-1-25-<image>`), their own image repositories and **no nudges**,
so they never touch the official 1.25 operator, bundle or index.

The repository must be added to the **Red Hat Konflux kflux-prd-rh02** GitHub
App (not "Konflux Internal p02") before Konflux can build from it.

## Status

- [x] 3 components (`syncer-service`, `tekton-caches`, `tektoncd-git-clone`)
      built locally from this layout with unchanged Dockerfiles
- [x] Single sync pull request, one commit per component (local preview)
- [ ] All 1.25 components imported
- [ ] Konflux GitHub App access for this repository
- [ ] Pilot Konflux builds (`.tekton/`), compared with the official 1.25 images
- [ ] Sync workflow (`.github/workflows/`)
- [ ] Operator hooks (payload, CSV, catalogs) and digest updates
