# Log

What shipped and how it was checked, newest first. The `finish-task` skill adds an entry per change; say which tag
was cut and which consumer plan was read.

Releases before this log: `v0.6.0`, `v0.5.0`, `v0.4.0`, `v0.3.0`, `v0.2.0`.

## 2026-12-23: v0.7.0, namespaces handed to Argo CD

- **Shipped:** the `namespaces` and `namespace_pod_security` inputs are gone; `kubernetes_namespace_v1.app` is
  dropped from the state by a `removed` block with `destroy = false`, so the namespaces stay in the cluster. App
  namespaces are now created by the apps' own Applications (`CreateNamespace=true`), allowed by `Namespace` in the
  app-* AppProjects: an accepted risk, `.github` ADR 0002. Tag `v0.7.0`.
- **Checked:** `tofu fmt -check -recursive`, `tofu validate`; consumer plan in iac.homelab-live-infra
  (`cluster/argocd`) read before its apply.

## 2026-12-22: AI-native repo layout

- **Shipped:** `AGENTS.md`, `CLAUDE.md` pointer, `.github/copilot-instructions.md`, shared skills,
  `.agents/protected-paths.txt`, `CODEOWNERS`, `ci.yml` (fmt + validate), `agent-guard`, PRODUCT, ADR 0001, this
  log, `specs/`, `evals/`. No module change, so no new tag.
- **Checked:** `tofu fmt -check -recursive`, `tofu init -backend=false && tofu validate` and the `agent_guard.py
  layout` check, all locally.
