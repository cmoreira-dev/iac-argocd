# Namespaces of the apps whose AppProject allows no cluster-scoped kind: the app cannot create its own
# namespace (CreateNamespace needs Namespace in the project's whitelist, which would let it edit any namespace),
# so the namespace is created here, next to its project.
resource "kubernetes_namespace_v1" "app" {
  for_each = var.namespaces

  metadata {
    name = each.key
    labels = {
      "pod-security.kubernetes.io/enforce" = var.namespace_pod_security
    }
  }

  lifecycle {
    # Deleting a namespace deletes everything in it: removing an entry must be a deliberate, separate change.
    prevent_destroy = true
  }
}
