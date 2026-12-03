# Containers and repos — release-v1.25.x

Reference list backing [art-integration-proposal.md](./art-integration-proposal.md)
and [`experiments/ocp-build-data/`](../experiments/ocp-build-data/). One row
per component as shipped in this repository; "Repo" is the value
`config/downstream/repos/<name>.yaml` in `openshift-pipelines/hack` calls
`upstream`, confirmed against each component's real `.gitmodules`/source.

| Component | Container image(s) | Repo | Notes |
|---|---|---|---|
| `console-plugin` | console-plugin | `openshift-pipelines/console-plugin` | self-owned |
| `console-plugin-pf5` | console-plugin | `openshift-pipelines/console-plugin` (`release-v1.22.x`) | self-owned, older major pinned |
| `manual-approval-gate` | controller, webhook | `openshift-pipelines/manual-approval-gate` | self-owned |
| `multicluster-proxy-aae` | multicluster-proxy-aae | `openshift-pipelines/multicluster-proxy-aae` | self-owned |
| `opc` | opc | `openshift-pipelines/opc` | self-owned |
| `pipelines-multikueue-plugin` | multikueue-plugin | `openshift-pipelines/pipelines-multikueue-plugin` | self-owned |
| `syncer-service` | syncer-service | `openshift-pipelines/syncer-service` | self-owned |
| `tekton-caches` | cache | `openshift-pipelines/tekton-caches` | self-owned |
| `operator` | operator, webhook, proxy, bundle, index-4.14 … index-5.0 (9 index variants) | `tektoncd/operator` | external upstream |
| `pipelines-as-code` | cli, controller, watcher, webhook | `tektoncd/pipelines-as-code` | external upstream |
| `tektoncd-chains` | controller | `tektoncd/chains` | external upstream |
| `tektoncd-pipeline` | controller, entrypoint, events, nop, resolvers, sidecarlogresults, webhook, workingdirinit | `tektoncd/pipeline` | external upstream |
| `tektoncd-pruner` | controller, webhook | `tektoncd/pruner` | external upstream |
| `tektoncd-results` | api, retention-policy-agent, watcher | `tektoncd/results` | external upstream |
| `tektoncd-triggers` | controller, core-interceptors, eventlistenersink, webhook | `tektoncd/triggers` | external upstream |
| `tekton-kueue` | kueue | `tektoncd/tekton-kueue` | external upstream |
| `tektoncd-git-clone` | git-init | `tektoncd-catalog/git-clone` (`main` branch) | external upstream |
| `tektoncd-cli` | tkn | `tektoncd/cli` + submodule `sources/pac` → `openshift-pipelines/pipelines-as-code` | external upstream, bundled source |
| `serve-tkn-cli` | serve-tkn-cli | no single upstream — submodules `sources/cli` → `tektoncd/cli`, `sources/opc` → `openshift-pipelines/opc`, `sources/pac` → `tektoncd/pipelines-as-code` | bundled source, no primary upstream |

19 components, 48 container images total (counting all 9 `operator` index
variants; the `experiments/ocp-build-data/` sample generated 40 — one
representative index variant instead of all 9, noted there as a templating
concern rather than something hand-written 9 times).

## Exact build names

Per image, pulled from the real `LABEL com.redhat.component=` / `name=` in
each `.konflux/dockerfiles/*.Dockerfile` on `release-v1.25.x` (spot-checked
3 directly against the Dockerfile source, not just the generated sample).
`name` is the delivery/Quay repo; `com.redhat.component` is the distgit
container name.

| Image | `name` (delivery repo) | `com.redhat.component` |
|---|---|---|
| console-plugin | `openshift-pipelines/pipelines-console-plugin-rhel9` | `openshift-pipelines-console-plugin-rhel9-container` |
| console-plugin-pf5 | `openshift-pipelines/pipelines-console-plugin-pf5-rhel9` | `openshift-pipelines-console-plugin-pf5-rhel9-container` |
| manual-approval-gate controller | `openshift-pipelines/pipelines-manual-approval-gate-controller-rhel9` | `openshift-pipelines-manual-approval-gate-controller-rhel9-container` |
| manual-approval-gate webhook | `openshift-pipelines/pipelines-manual-approval-gate-webhook-rhel9` | `openshift-pipelines-manual-approval-gate-webhook-rhel9-container` |
| multicluster-proxy-aae | `openshift-pipelines/pipelines-multicluster-proxy-aae-rhel9` | `openshift-pipelines-multicluster-proxy-aae-rhel9-container` |
| opc | `openshift-pipelines/pipelines-opc-rhel9` | `openshift-pipelines-opc-rhel9-container` |
| operator | `openshift-pipelines/pipelines-rhel9-operator` | `openshift-pipelines-rhel9-operator-container` |
| operator webhook | `openshift-pipelines/pipelines-operator-webhook-rhel9` | `openshift-pipelines-operator-webhook-rhel9-container` |
| operator proxy | `openshift-pipelines/pipelines-operator-proxy-rhel9` | `openshift-pipelines-operator-proxy-rhel9-container` |
| operator bundle | `openshift-pipelines/pipelines-operator-bundle` | `openshift-pipelines-operator-bundle-container` |
| operator index-4.14 | `openshift-pipelines/pipelines-index-4.14` | `openshift-pipelines-index-4.14-container` |
| pipelines-as-code cli | `openshift-pipelines/pipelines-pipelines-as-code-cli-rhel9` | `openshift-pipelines-pipelines-as-code-cli-rhel9-container` |
| pipelines-as-code controller | `openshift-pipelines/pipelines-pipelines-as-code-controller-rhel9` | `openshift-pipelines-pipelines-as-code-controller-rhel9-container` |
| pipelines-as-code watcher | `openshift-pipelines/pipelines-pipelines-as-code-watcher-rhel9` | `openshift-pipelines-pipelines-as-code-watcher-rhel9-container` |
| pipelines-as-code webhook | `openshift-pipelines/pipelines-pipelines-as-code-webhook-rhel9` | `openshift-pipelines-pipelines-as-code-webhook-rhel9-container` |
| pipelines-multikueue-plugin | `openshift-pipelines/pipelines-multikueue-plugin-rhel9` | `openshift-pipelines-multikueue-plugin-rhel9-container` |
| serve-tkn-cli | `openshift-pipelines/pipelines-serve-tkn-cli-rhel9` | `openshift-pipelines-serve-tkn-cli-rhel9-container` |
| syncer-service | `openshift-pipelines/pipelines-syncer-service-rhel9` | `openshift-pipelines-syncer-service-rhel9-container` |
| tekton-caches | `openshift-pipelines/pipelines-cache-rhel9` | `openshift-pipelines-cache-rhel9-container` |
| tektoncd-chains | `openshift-pipelines/pipelines-chains-controller-rhel9` | `openshift-pipelines-chains-controller-rhel9-container` |
| tektoncd-cli | `openshift-pipelines/pipelines-cli-tkn-rhel9` | `openshift-pipelines-cli-tkn-rhel9-container` |
| tektoncd-git-clone | `openshift-pipelines/pipelines-git-init-rhel9` | `openshift-pipelines-git-init-rhel9-container` |
| tektoncd-pipeline controller | `openshift-pipelines/pipelines-controller-rhel9` | `openshift-pipelines-controller-rhel9-container` |
| tektoncd-pipeline entrypoint | `openshift-pipelines/pipelines-entrypoint-rhel9` | `openshift-pipelines-entrypoint-rhel9-container` |
| tektoncd-pipeline events | `openshift-pipelines/pipelines-events-rhel9` | `openshift-pipelines-events-rhel9-container` |
| tektoncd-pipeline nop | `openshift-pipelines/pipelines-nop-rhel9` | `openshift-pipelines-nop-rhel9-container` |
| tektoncd-pipeline resolvers | `openshift-pipelines/pipelines-resolvers-rhel9` | `openshift-pipelines-resolvers-rhel9-container` |
| tektoncd-pipeline sidecarlogresults | `openshift-pipelines/pipelines-sidecarlogresults-rhel9` | `openshift-pipelines-sidecarlogresults-rhel9-container` |
| tektoncd-pipeline webhook | `openshift-pipelines/pipelines-webhook-rhel9` | `openshift-pipelines-webhook-rhel9-container` |
| tektoncd-pipeline workingdirinit | `openshift-pipelines/pipelines-workingdirinit-rhel9` | `openshift-pipelines-workingdirinit-rhel9-container` |
| tektoncd-pruner controller | `openshift-pipelines/pipelines-pruner-controller-rhel9` | `openshift-pipelines-pruner-controller-rhel9-container` |
| tektoncd-pruner webhook | `openshift-pipelines/pipelines-pruner-webhook-rhel9` | `openshift-pipelines-pruner-webhook-rhel9-container` |
| tektoncd-results api | `openshift-pipelines/pipelines-results-api-rhel9` | `openshift-pipelines-results-api-rhel9-container` |
| tektoncd-results retention-policy-agent | `openshift-pipelines/pipelines-results-retention-policy-agent-rhel9` | `openshift-pipelines-results-retention-policy-agent-rhel9-container` |
| tektoncd-results watcher | `openshift-pipelines/pipelines-results-watcher-rhel9` | `openshift-pipelines-results-watcher-rhel9-container` |
| tektoncd-triggers controller | `openshift-pipelines/pipelines-triggers-controller-rhel9` | `openshift-pipelines-triggers-controller-rhel9-container` |
| tektoncd-triggers core-interceptors | `openshift-pipelines/pipelines-triggers-core-interceptors-rhel9` | `openshift-pipelines-triggers-core-interceptors-rhel9-container` |
| tektoncd-triggers eventlistenersink | `openshift-pipelines/pipelines-triggers-eventlistenersink-rhel9` | `openshift-pipelines-triggers-eventlistenersink-rhel9-container` |
| tektoncd-triggers webhook | `openshift-pipelines/pipelines-triggers-webhook-rhel9` | `openshift-pipelines-triggers-webhook-rhel9-container` |
| tekton-kueue | `openshift-pipelines/pipelines-kueue-rhel9` | `openshift-pipelines-kueue-rhel9-container` |

`operator`'s other 8 index variants (index-4.16 … index-5.0) follow the same
pattern as index-4.14, one OCP version per name — not enumerated here, same
reason as `experiments/ocp-build-data/`: 9 near-identical rows add nothing
new to verify.

## Self-owned vs external upstream

- **Self-owned** (8): `console-plugin`, `console-plugin-pf5`,
  `manual-approval-gate`, `multicluster-proxy-aae`, `opc`,
  `pipelines-multikueue-plugin`, `syncer-service`, `tekton-caches`. Repo
  field under `upstream:` in `hack` is another `openshift-pipelines/*` repo —
  there is no independently governed upstream project to track.
- **External upstream** (9): `operator`, `pipelines-as-code`,
  `tektoncd-chains`, `tektoncd-pipeline`, `tektoncd-pruner`,
  `tektoncd-results`, `tektoncd-triggers`, `tekton-kueue`,
  `tektoncd-git-clone`. Real CNCF Tekton (or `tektoncd-catalog`) project,
  vendored via `upstream/` submodule + `head` pointer + `.konflux/patches/`.
- **Bundled, no single upstream** (2): `tektoncd-cli`, `serve-tkn-cli`. Each
  pulls more than one submodule into one image.

## `tkn-pac` ships in three separate images, not one

`tektoncd-cli` bundles `tkn-pac` from `sources/pac` →
`openshift-pipelines/pipelines-as-code` (the downstream fork, pinned to
`release-v0.54.x`). `serve-tkn-cli` also bundles `tkn-pac`, but from
`sources/pac` → `tektoncd/pipelines-as-code` (the upstream project itself,
same `release-v0.54.x` tag). Confirmed this is real, not a copy-paste error,
by checking both repos' `.gitmodules` and Dockerfiles directly:
`tkn.Dockerfile` (`tektoncd-cli`) does `COPY sources/pac $REMOTE_SOURCE/pac`;
`serve-tkn-cli.Dockerfile` builds `sources/pac` alongside `sources/cli` and
`sources/opc` and packages the binaries as tarballs/zips, not a CLI image
itself. `pipelines-as-code` also ships `tkn-pac` standalone as its own `cli`
image, independent of either.

Verified all three are genuinely separate, published images — not just from
`openshift-pipelines/hack`'s generated Konflux `ImageRepository` resources
(`.konflux/openshift-pipelines/1-24/openshift-pipelines-core/{pipelines-as-code,tektoncd-cli,serve-tkn-cli}/image-*.yaml`),
but against the real Red Hat container catalog
(`catalog.redhat.com`/`registry.redhat.io`):

| Konflux component | Quay-style image name | `registry.redhat.io/openshift-pipelines/...` | Catalog status |
|---|---|---|---|
| `pipelines-as-code-1-24-cli` | `pipelines-pipelines-as-code-cli-rhel9` | `pipelines-pipelines-as-code-cli-rhel9` | published |
| `tektoncd-cli-1-24-tkn` | `pipelines-cli-tkn-rhel9` | `pipelines-cli-tkn-rhel9` | published |
| `serve-tkn-cli-1-24` | `pipelines-serve-tkn-cli-rhel9` | `pipelines-serve-tkn-cli-rhel9` | published |

**Correction:** these images are also public on `quay.io` — confirmed by
`podman pull`. The org is `quay.io/openshift-pipeline` (**singular**, no
trailing `s`), not `openshift-pipelines` — the earlier claim that no public
org existed was checking the wrong name. Verified via the Quay API that all
five images from the table above are public there:

```
quay.io/openshift-pipeline/pipelines-cli-tkn-rhel9
quay.io/openshift-pipeline/pipelines-cache-rhel9
quay.io/openshift-pipeline/pipelines-rhel9-operator
quay.io/openshift-pipeline/pipelines-pipelines-as-code-cli-rhel9
quay.io/openshift-pipeline/pipelines-serve-tkn-cli-rhel9
```

Konflux also keeps its own pre-release build-output copy, under a different,
real public org: `quay.io/redhat-user-workloads/tekton-ecosystem-tenant/...`
(e.g. `tekton-caches-cache-rhel9`). So there are at least two real quay.io
locations per image — Konflux's own build output
(`redhat-user-workloads/tekton-ecosystem-tenant`) and the released copy
(`openshift-pipeline`) — plus `registry.redhat.io/openshift-pipelines/...`
(plural, confirmed earlier via the Red Hat container catalog) as the
customer-facing, supported pull path.
