# ApplicationSets that sit at the root of everything Argo deploys (the app-of-apps). They live next
# to the release because no Argo Application may manage them: that would be circular.
provider "kubernetes" {
  config_path    = var.kubeconfig_path
  config_context = var.kube_context
}

resource "kubernetes_manifest" "applicationset" {
  for_each = var.applicationsets

  manifest = yamldecode(each.value)

  # Objects created by hand with client-side kubectl apply: take their fields over.
  field_manager {
    name            = "opentofu"
    force_conflicts = true
  }
}

# Adopt ApplicationSets that already exist in the cluster. Leave the set empty once adopted.
import {
  for_each = var.adopt_applicationsets
  to       = kubernetes_manifest.applicationset[each.key]
  id       = "apiVersion=argoproj.io/v1alpha1,kind=ApplicationSet,namespace=${var.namespace},name=${each.key}"
}
