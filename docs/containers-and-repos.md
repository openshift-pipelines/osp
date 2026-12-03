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
