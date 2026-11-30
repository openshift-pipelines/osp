# Sample ocp-build-data config (proof of concept, not wired to ART)

These files are hand-written samples, not generated, not validated by
`ocp-build-data-validator`, and not submitted to `openshift-eng/ocp-build-data`.
They exist to answer one question from
[../../docs/art-integration-proposal.md](../../docs/art-integration-proposal.md):
does doozer's image-config schema fit this repository's layout, for the
simplest (non-bundled, single upstream) component?

Modeled directly on a real ART group branch
(`openshift-eng/ocp-build-data`, branch `rhosdt-0.163`, used by the Red Hat
build of OpenTelemetry operator), field for field, against
[`components/tekton-caches`](../../components/tekton-caches) on
`release-v1.25.x` of this repository.

## Files

- `group.yml` — minimal group config for an illustrative `pipelines-1.25` ART
  group. Real field names, placeholder values where this repository has no
  existing convention to copy (`csv_namespace`, `product`, `mr_approvers`).
- `streams.yml` — the two builder/runtime images `cache.Dockerfile` already
  pins by digest (`ubi9/go-toolset`, `ubi9/ubi-minimal-pqc`), as named
  streams.
- `images/tekton-caches.yml` — the image config itself.

## What this does NOT resolve

**Build context.** `cache.Dockerfile` does `COPY upstream .`, meaning the
build context is `components/tekton-caches/`, not the repository root. Every
real `ocp-build-data` image config this was modeled on (e.g.
`opentelemetry-collector.yml`) assumes the whole source repository **is**
the build context — there is one component per repository. This repository
puts many components in one repository, each needing its own subdirectory as
context. `content.source.git` below points at this repository with
`dockerfile` as a path relative to the repo root (a real, existing doozer
field), but doozer building `COPY upstream .` correctly from a path *other
than* the repo root is not demonstrated here and needs confirming with ART —
it is the one open technical question this sample could not resolve by
inspection alone.

**Everything else about running this.** No `doozer images:rebase`, no build,
no distgit, no Brew/Konflux execution. Doing that requires Red Hat internal
Kerberos auth and a real PR into `openshift-eng/ocp-build-data`, reviewed by
the ART team — out of scope for a sample in this repository.
