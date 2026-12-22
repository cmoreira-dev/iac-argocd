# iac-argocd: Argo CD as a Helm release, with its ApplicationSets, AppProjects and admission guard

Reusable OpenTofu/Terraform module that installs and owns Argo CD as one `helm_release`, plus the root ApplicationSets (the app-of-apps), the AppProjects that limit what each Application may deploy, the namespaces of restricted apps, and `project_guard`, a ValidatingAdmissionPolicy that ties an Application to the project of its parent.

This repo is PUBLIC: no IPs, hostnames, domains, account or client ids, node names, secret paths or private repo
names in code, docs or commits. Environment values live in the consumer's Terragrunt inputs, never here.

## Map

| Path | What |
|---|---|
| `module/` | the module (inputs in `variables.tf`) |
| `docs/` | module docs (Backstage TechDocs, `mkdocs.yml`), product, decisions, log |
| `.github/workflows/ci.yml` | the gates below on every pull request |
| `renovate.json` | provider bumps |

Providers: `hashicorp/helm` (declared in the module: a Terragrunt account generates a single provider), Kubernetes manifests; OpenTofu `>= 1.10.0`.

## Gates

```bash
tofu fmt -check -recursive
(cd module && tofu init -backend=false -input=false && tofu validate)
```

CI runs the same in `.github/workflows/ci.yml`. Do not commit `.terraform/`; a `.terraform.lock.hcl` changed only
by a local `init` is not part of the change.

## Conventions

- Consumers pin a semver tag (`?ref=vX.Y.Z`), never `main`. Release: merge to `main` through a pull request, then tag
  the merge commit (`git tag vX.Y.Z && git push origin vX.Y.Z`): patch for fixes and docs, minor for new inputs or
  resources, major for breaking input changes or anything that destroys. Renovate opens the bump in the consumer,
  and merging that bump applies it, so its plan is the real review.
- Every input documented in [docs/index.md](docs/index.md) when it is added or changed.
- Code, comments, docs and commit messages in English.

## Guardrails

- Own the Argo CD release, the ApplicationSets and the AppProjects; nothing else may manage them (an Argo Application managing them would be circular, and a project an Application can edit does not restrict it).
- The namespace must already exist (`create_namespace = false`).
- Keep secrets out of `values`: reference a Kubernetes Secret instead.
- Namespaces carry `prevent_destroy`: never remove it to make a plan pass.
- Adopting an existing release, ApplicationSet or AppProject: import, then prove the first change is a no-op (`helm template` equals the installed manifest; `kubectl diff --server-side` for manifests) before any apply. See [docs/index.md](docs/index.md).
- Paths in `.agents/protected-paths.txt` need a human sign-off: the module itself (a consumer applies it), CI and
  the agent files. `agent-guard` fails on them and ai-review sends the pull request to a human.

## Docs and memory

- [docs/index.md](docs/index.md): inputs, rules, adoption. [docs/PRODUCT.md](docs/PRODUCT.md): what it is for.
- [docs/adr/](docs/adr/): decisions. [docs/LOG.md](docs/LOG.md): what shipped and how it was checked.
- [specs/](specs/README.md) for features; [evals/](evals/README.md).
- Skills: `.agents/skills/` (`write-spec`, `start-task`, `finish-task`).
