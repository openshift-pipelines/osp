# Sample ocp-build-data config (proof of concept, not wired to ART)

These files are hand-written/generated samples, not submitted to
`openshift-eng/ocp-build-data`. They are schema-checked: PyPI's
`rh-ocp-build-data-validator` package is unusable as-is — its metadata
hard-pins ~35 exact 2020-era dependency versions (`cffi==1.14.0`,
`pygit2==1.6.*`, `cryptography==2.9.2`, ...) that fail to build from source
on a modern system, with no available wheels. Pulled the real
`image_config.schema.json` and its supporting schemas straight from
`art-tools/ocp-build-data-validator/validator/json_schemas/` and
re-implemented its `validate()` check (schema validation,
`delivery.delivery_repo_names` requirement, `url_pull` rejection,
`from.member`/`dependents` resolution) with a current `jsonschema` install.
All 40 files here pass, 0 errors.

They exist to answer one question from
[../../docs/art-integration-proposal.md](../../docs/art-integration-proposal.md):
does doozer's image-config schema fit this repository's layout, across every
component, not just the simplest one?

Modeled directly on two real ART group branches in
`openshift-eng/ocp-build-data`:
- `rhosdt-0.163` (Red Hat build of OpenTelemetry operator) for `group.yml`
  and `streams.yml` shape.
- `openshift-4.19` (core OCP) for `images/ptp-operator-must-gather.yml`,
  the precedent for building from a subdirectory of a shared repo.

Generated against every `components/<name>/.konflux/dockerfiles/*.Dockerfile`
on `release-v1.25.x` of this repository.

## Files

- `group.yml` — minimal group config for an illustrative `pipelines-1.25` ART
  group. Real field names, placeholder values where this repository has no
  existing convention to copy (`csv_namespace`, `product`, `mr_approvers`).
- `streams.yml` — every distinct builder/runtime base image found across all
  Dockerfiles, as named doozer streams.
- `images/*.yml` — 40 image configs, one per Dockerfile (one file per
  component when it has a single Dockerfile, `<component>-<image>.yml` when
  it has several):

  ```
  console-plugin.yml                           manual-approval-gate-{controller,webhook}.yml
  console-plugin-pf5.yml                       multicluster-proxy-aae.yml
  opc.yml                                      pipelines-multikueue-plugin.yml
  serve-tkn-cli.yml                            syncer-service.yml
  tekton-caches.yml                            tekton-kueue.yml
  tektoncd-chains.yml                          tektoncd-cli.yml
  tektoncd-git-clone.yml
  operator-{operator,webhook,proxy,bundle,index-4.14}.yml
  pipelines-as-code-{cli,controller,watcher,webhook}.yml
  tektoncd-pipeline-{controller,entrypoint,events,nop,resolvers,sidecarlogresults,webhook,workingdirinit}.yml
  tektoncd-pruner-{controller,webhook}.yml
  tektoncd-results-{api,retention-policy-agent,watcher}.yml
  tektoncd-triggers-{controller,core-interceptors,eventlistenersink,webhook}.yml
  ```

  The operator ships 8 near-identical `index-4.X`/`index-5.0` Dockerfiles,
  each pinned to a different `ose-operator-registry` base image for that OCP
  version. Only `operator-index-4.14.yml` is included as a representative —
  the other 7 would be the same shape with a different `from.image` pullspec
  and distgit name, which is boilerplate a real migration would most likely
  template rather than hand-write 8 times.

## Resolved

**Build context.** Every image config here uses `content.source.path:
components/<name>` to scope the build to that component's subdirectory —
required because every Dockerfile does `COPY upstream .` (or similar)
relative to its own directory, not the repository root. This is a real,
existing doozer field, with a real production precedent:
`openshift-eng/ocp-build-data` branch `openshift-4.19`,
`images/ptp-operator-must-gather.yml`, builds from `must-gather/` inside the
same repo as `images/ptp-operator.yml`. Confirmed in doozer source
(`doozerlib/source_resolver.py`): `content.source.path`, when set, is
joined onto the resolved checkout directory before the Dockerfile build
context is set up.

## Still open

**Bundled sources.** `tektoncd-cli` (bundles `tkn-pac` via `sources/pac`)
and `serve-tkn-cli` (bundles `sources/cli`, `sources/opc`, `sources/pac`)
pull in more than one extra submodule beyond `upstream/`. Both sample
configs set `content.source.pkg_managers: [git-submodule]` — a real,
documented doozer/Cachi2 package manager that should fetch all of a repo's
submodules during prefetch — but no production `ocp-build-data` image using
`git-submodule` as a pkg_manager was found while checking the `openshift-4.19`
and `rhosdt-0.163` groups. Treat this as a plausible, unverified answer, not
a confirmed one. Not an osp-specific problem, though: the real production
repos `openshift-pipelines/serve-tkn-cli` and `openshift-pipelines/tektoncd-cli`
already carry the identical submodules today, independent of osp — this risk
is the same regardless of which repository architecture ART ends up pointed
at.

**Everything else about running this.** No `doozer images:rebase`, no build,
no distgit, no Brew/Konflux execution. Doing that requires Red Hat internal
Kerberos auth and a real PR into `openshift-eng/ocp-build-data`, reviewed by
the ART team — out of scope for a sample in this repository.
