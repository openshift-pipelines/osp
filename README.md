# osp — OpenShift Pipelines downstream monorepo (pilot)

One repository for all OpenShift Pipelines downstream components, with one
branch per release (`release-v1.25.x`, …) instead of one repository and branch
per component.

> **Status: pilot.** Official releases are still built from the per-component
> repositories. Nothing here is released.

## Layout (release branches)

```
release.yaml                    # upstream repository and branch per component
components/<name>/
  upstream/                     # git submodule, pinned to the upstream commit
  head                          # pinned upstream commit (used by the Dockerfiles)
  .konflux/dockerfiles/         # same Dockerfiles as the per-component repositories
  .konflux/patches/             # applied at build time
  .konflux/rpms/                # RPM lock files
  .dockerignore                 # excludes upstream/.git (no Go VCS stamping)
.tekton/                        # Konflux pipelines, one per image
hack/sync-sources.sh            # upstream sync
```

`<name>` matches the existing Konflux component name prefix (for example
`tektoncd-pipeline`, `syncer-service`), so component and image names keep their
current pattern.

Each component directory is the build context, so the Dockerfiles stay the same
as in the per-component repositories (`COPY upstream .`, `COPY head HEAD`,
`COPY .konflux/patches patches/`).

## Syncing from upstream

`hack/sync-sources.sh <release-branch>` creates **one** pull request per release
branch, with **one commit per component** whose upstream branch moved. Each
commit changes only `components/<name>/` and lists the upstream commits it
brings in. Merge with **rebase**, so each component keeps its own commit.

- Components marked `hold: true` in `release.yaml` are skipped.
- Nothing is synced when `code-freeze: true`.
- Preview locally without pushing:
  `BASE=release-v1.25.x PUSH=false hack/sync-sources.sh release-v1.25.x`

## Cloning

```
git clone --recurse-submodules -b release-v1.25.x git@github.com:openshift-pipelines/osp.git
```
