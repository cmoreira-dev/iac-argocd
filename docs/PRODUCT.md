# Product: iac-argocd

**What:** Reusable OpenTofu/Terraform module that installs and owns Argo CD as one `helm_release`, plus the root ApplicationSets (the app-of-apps), the AppProjects that limit what each Application may deploy, the namespaces of restricted apps, and `project_guard`, a ValidatingAdmissionPolicy that ties an Application to the project of its parent.

**For whom:** the platform owner, through the live-infra repository that applies it to the homelab cluster; indirectly every app the cluster runs, since AppProjects and the guard decide what an Application may deploy.

**What good looks like:**
- Argo CD upgrades change only `chart_version` and show a reviewed plan;
- an Application cannot escape the project its parent assigns (`project_guard`);
- adoption of existing objects is proven a no-op before the first apply.

**Out of scope:** the Applications and workloads themselves (they live in the GitOps repos Argo CD reconciles).
