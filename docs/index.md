# iac-argocd

Argo CD installed and owned as a single `helm_release`.

## Inputs (`module/variables.tf`)

| Variable | Purpose |
|---|---|
| `chart_version` | argo-cd chart version (required). The only thing an upgrade changes |
| `values` | Helm values documents (YAML strings), no secret literals |
| `kubeconfig_path`, `kube_context` | How the provider reaches the cluster |
| `release_name`, `namespace`, `repository`, `chart` | Defaults match the upstream chart |
| `applicationsets` | ApplicationSet manifests (YAML) keyed by name: the root of the app-of-apps |
| `adopt_applicationsets` | Names in `applicationsets` that already exist and are imported, not created; empty it after the first apply |
| `appprojects` | AppProject manifests (YAML) keyed by name: what each Application may deploy |
| `namespaces`, `namespace_pod_security` | Namespaces created for apps whose project allows no cluster-scoped kind (PSA `restricted` by default; `prevent_destroy`) |
| `project_guard` | ValidatingAdmissionPolicy: an Application rendered by a parent named `<parent_prefix><x>` (Argo CD tracking id) must use the project `<project_prefix><x>`. Without it, a parent can name any project, including one that allows everything |
| `adopt_appprojects` | Names in `appprojects` that already exist (for example `default`) and are imported; empty it after the first apply |

## Rules

- The namespace must already exist; the module sets `create_namespace = false`.
- Nothing else may manage the release, the ApplicationSets or the AppProjects (an Argo Application managing them would be
  circular, and a project an Application can edit does not restrict it).
- Keep secrets out of `values`: reference a Kubernetes Secret (for example one an external secrets
  operator syncs).
- The `provider "helm"` block is declared in the module because a Terragrunt account generates a
  single provider.

## Adopting an existing release

Import it (`helm_release` id `<namespace>/<name>`). The first plan shows one in-place change: the
provider does not fill `repository` and `values` on import, so the first apply runs one
`helm upgrade`. Prove it is a no-op before applying (values equal the live `helm get values`, and
`helm template` equals the installed manifest).

## Adopting an existing ApplicationSet

Add its name to `adopt_applicationsets`. On import the provider shows the whole `manifest` as added,
so prove the real change with a server-side diff before applying:
`kubectl diff --server-side --field-manager=opentofu --force-conflicts -f <file>.yaml`.

## Adopting an existing AppProject

Same as an ApplicationSet: add its name to `adopt_appprojects` and prove the real change with
`kubectl diff --server-side --field-manager=opentofu --force-conflicts -f <file>.yaml` before applying.
