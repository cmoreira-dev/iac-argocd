# Project guard. An app-of-apps parent may name ANY project in the Applications it renders, and a project that
# allows everything (default, a platform project) would let one app repo deploy anything. Argo CD stamps every
# object it applies with a tracking id that starts with the name of the Application that owns it, and a
# manifest cannot opt out of that. This admission policy uses it: an Application owned by a parent named
# `<parent_prefix><x>` must use the project `<project_prefix><x>`.
locals {
  guard = var.project_guard
}

resource "kubernetes_manifest" "project_guard_policy" {
  count = local.guard == null ? 0 : 1

  manifest = {
    apiVersion = "admissionregistration.k8s.io/v1"
    kind       = "ValidatingAdmissionPolicy"
    metadata = {
      name = "argocd-project-guard"
    }
    spec = {
      failurePolicy = "Fail"
      matchConstraints = {
        resourceRules = [{
          apiGroups   = ["argoproj.io"]
          apiVersions = ["*"]
          operations  = ["CREATE", "UPDATE"]
          resources   = ["applications"]
        }]
      }
      variables = [
        {
          name       = "owner"
          expression = "has(object.metadata.annotations) && 'argocd.argoproj.io/tracking-id' in object.metadata.annotations ? object.metadata.annotations['argocd.argoproj.io/tracking-id'].split(':')[0] : ''"
        },
      ]
      validations = [{
        expression        = "!variables.owner.startsWith('${local.guard.parent_prefix}') || object.spec.project == '${local.guard.project_prefix}' + variables.owner.substring(${length(local.guard.parent_prefix)})"
        messageExpression = "'Applications rendered by ' + variables.owner + ' must use the project ${local.guard.project_prefix}' + variables.owner.substring(${length(local.guard.parent_prefix)})"
        reason            = "Forbidden"
      }]
    }
  }

  field_manager {
    name            = "opentofu"
    force_conflicts = true
  }
}

resource "kubernetes_manifest" "project_guard_binding" {
  count = local.guard == null ? 0 : 1

  manifest = {
    apiVersion = "admissionregistration.k8s.io/v1"
    kind       = "ValidatingAdmissionPolicyBinding"
    metadata = {
      name = "argocd-project-guard"
    }
    spec = {
      policyName        = "argocd-project-guard"
      validationActions = local.guard.enforce ? ["Deny"] : ["Audit", "Warn"]
    }
  }

  field_manager {
    name            = "opentofu"
    force_conflicts = true
  }

  depends_on = [kubernetes_manifest.project_guard_policy]
}
