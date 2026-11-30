# ART integration proposal

Status: **proposal / discussion only**. Nothing here builds anything. No
`ocp-build-data` entries exist yet for any component in this repository.

## Why

[docs/problems.md](./problems.md) lists problems this monorepo pilot already
solves (repo sprawl, fragmented sync PRs, fragmented digest PRs) and ones it
does not: #8, "what is in this build has no single answer." ART's `doozer` +
`ocp-build-data` exist specifically to answer that question for every OCP
component, and already do it for a product shaped like this one: the Red Hat
build of OpenTelemetry operator ships on its own version line (`rhosdt-x.y`,
independent of the OCP y-stream), built from ART Dockerfiles on a product
branch, gated by a required pre-merge Konflux job, with `elliott` tracking
CVE/bug fixes at release time. That is the same shape as this repository:
layered operator product, own release cadence, several operand images per
release.

This document maps this repository's structures onto that model, so the gap
between "monorepo pilot" and "ART-tracked product" is visible before anyone
commits to closing it.

## Mapping

| This repository | ART equivalent | Notes |
|---|---|---|
| `release.yaml` | `ocp-build-data` group config (e.g. a `rhosdt`-style group keyed by Pipelines version, not OCP version) | Same role: declares the upstream repo/branch per component for one release line. |
| `components/<name>/` | one `images/<name>.yml` per image in `ocp-build-data` | Doozer assumes one distgit per image; most components here map 1:1. |
| `components/<name>/upstream` (submodule) | `content.source.git` + `content.source.branch` on the image config | Doozer's rebase step does the pin-forward; no `sync-sources.sh` needed. |
| `components/<name>/head` | implicit — doozer tracks the resolved upstream commit itself | No separate pointer file needed. |
| `hack/sync-sources.sh` | `doozer images:rebase` (run by ART's own pipeline, `pyartcd`) | Replaces the one-PR-per-branch sync job with ART's existing rebase automation. |
| `components/<name>/.konflux/dockerfiles/*.Dockerfile` | unchanged — doozer points at the same Dockerfile | No Dockerfile rewrite needed. |
| `components/<name>/.konflux/rpms/` | unchanged — doozer's RPM prefetch config is compatible | |
| No single "what's in build X" command | `doozer images:list`, `doozer release info` | Direct fix for problems.md #8. |
| Hand-rolled Konflux Application/Component (`osp-mono-1-25`) | doozer-generated Konflux build config | ART already builds OCP images on Konflux via doozer; same mechanism, different group. |
| No CVE/advisory tracking | `elliott` | Attaches images to errata, tracks CVE/flaw bugs — nothing in this repo does that today. |

## What does not map cleanly

- **Bundled sources.** `tektoncd-cli` (bundles `tkn-pac` via `sources/pac`)
  and `serve-tkn-cli` (bundles `sources/cli`, `sources/opc`, `sources/pac`)
  have more than one upstream feeding one image. Doozer's single-source
  model still applies if these are submodules of one content source repo
  (they are, here) and `content.source.pkg_managers: [git-submodule]`
  resolves nested submodules during prefetch — but no production
  `ocp-build-data` image was found using `git-submodule` this way, so this
  is a plausible answer, not a confirmed one. See
  `experiments/ocp-build-data/README.md`.
- **Release cadence.** This repository's branches (`release-v1.25.x`, …) are
  not OCP y-stream versions. ART supports that already (`rhosdt-x.y` is the
  existing precedent), but it means a new ART group, not reuse of an OCP
  version group.
- **Infrastructure.** `doozer`/`elliott` (`art-tools`) require Red Hat
  internal certs and Kerberos auth, and `ocp-build-data` changes go through
  ART's own review and rebase pipeline (`pyartcd`). Adopting this is an
  organizational dependency on the ART team's process and calendar, not only
  a config format change.

## First step — done, for every component

[`experiments/ocp-build-data/`](../experiments/ocp-build-data/) has a
`group.yml`, `streams.yml`, and 40 `images/*.yml` files — one per Dockerfile
across all 19 components on `release-v1.25.x` — modeled field for field on
two real ART groups (`openshift-eng/ocp-build-data` branches `rhosdt-0.163`
and `openshift-4.19`). Not submitted anywhere, not validated by
`ocp-build-data-validator`, no build run.

It fits. The build-context question (every Dockerfile here does `COPY
upstream .` relative to its own component subdirectory, not the repo root)
is resolved: `content.source.path` is a real doozer field with a real
production precedent (`images/ptp-operator-must-gather.yml` in the
`openshift-4.19` group builds from a subdirectory of a shared repo the same
way). The one remaining open item is the two bundled-source components
(`tektoncd-cli`, `serve-tkn-cli`) — `content.source.pkg_managers:
[git-submodule]` is the plausible fix but has no confirmed production
precedent. See that directory's README for the full breakdown.

## Open questions

- Who owns an `ocp-build-data` group for Pipelines, if one is created — the
  Pipelines team, or ART?
- Does this replace `release.yaml`/`sync-sources.sh` outright, or run
  alongside them while parity is checked, the same way this repository
  itself is running alongside the per-component repos during its own pilot?
- Full build ownership (doozer-driven Konflux builds) versus metadata-only
  tracking (register already-built images in `ocp-build-data` for `elliott`
  to attach to advisories) are different amounts of work — which one is the
  actual goal?
