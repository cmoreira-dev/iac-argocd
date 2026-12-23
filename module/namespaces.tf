# Namespaces of app.* repos are no longer created here: each app's Applications create their own namespace
# (CreateNamespace=true), allowed by `Namespace` in the app-* AppProjects (accepted risk, see
# cmoreira-dev/.github docs/adr/0002-argo-cd-creates-app-namespaces.md). Up to v0.6.0 this module created them
# with prevent_destroy; this block drops them from the state WITHOUT deleting them from the cluster.
removed {
  from = kubernetes_namespace_v1.app

  lifecycle {
    destroy = false
  }
}
