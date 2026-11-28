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
        {
          name       = "guarded"
          expression = "variables.owner.startsWith('${local.guard.parent_prefix}')"
        },
        {
          name       = "project"
          expression = "'${local.guard.project_prefix}' + variables.owner.substring(${length(local.guard.parent_prefix)})"
        },
      ]
      validations = [
        {
          expression        = "!variables.guarded || object.spec.project == variables.project"
          messageExpression = "'Applications rendered by ' + variables.owner + ' must use the project ' + variables.project"
          reason            = "Forbidden"
        },
        {
          # A child named like a parent would own (and so choose the project of) another parent's objects.
          expression        = "!variables.guarded || !object.metadata.name.startsWith('${local.guard.parent_prefix}')"
          messageExpression = "'Applications rendered by ' + variables.owner + ' may not be named with the parent prefix ${local.guard.parent_prefix}'"
          reason            = "Forbidden"
        },
        {
          # Projects that allow creating Applications (the parents' own project) must never be reachable this way.
          expression        = "!variables.guarded || !(variables.project in ${jsonencode(local.guard.reserved_projects)})"
          messageExpression = "'The project ' + variables.project + ' is reserved and cannot be used by Applications rendered by ' + variables.owner"
          reason            = "Forbidden"
        },
      ]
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
