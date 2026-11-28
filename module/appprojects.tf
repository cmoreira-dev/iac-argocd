# AppProjects that scope what each Argo Application may deploy. Like the ApplicationSets, they live next to the
# release: a project an Application could edit would not restrict it.
resource "kubernetes_manifest" "appproject" {
  for_each = var.appprojects

  manifest = yamldecode(each.value)

  # Projects created by hand with client-side kubectl apply: take their fields over.
  field_manager {
    name            = "opentofu"
    force_conflicts = true
  }
}

# Adopt AppProjects that already exist in the cluster (for example `default`, which Argo CD creates itself).
# Leave the set empty once adopted.
import {
  for_each = var.adopt_appprojects
  to       = kubernetes_manifest.appproject[each.key]
  id       = "apiVersion=argoproj.io/v1alpha1,kind=AppProject,namespace=${var.namespace},name=${each.key}"
}
