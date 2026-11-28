variable "kubeconfig_path" {
  description = "Path to the kubeconfig used to reach the cluster. Never commit it."
  type        = string
  default     = "~/.kube/config"
}

variable "kube_context" {
  description = "Kubeconfig context of the target cluster. Null uses the kubeconfig's current context."
  type        = string
  default     = null
}

variable "release_name" {
  description = "Helm release name."
  type        = string
  default     = "argocd"
}

variable "namespace" {
  description = "Namespace of the release. It must already exist: the module never owns it."
  type        = string
  default     = "argocd"
}

variable "repository" {
  description = "Helm repository of the chart."
  type        = string
  default     = "https://argoproj.github.io/argo-helm"
}

variable "chart" {
  description = "Chart name."
  type        = string
  default     = "argo-cd"
}

variable "chart_version" {
  description = "argo-cd chart version. Bump deliberately: it is the version Argo runs."
  type        = string
}

variable "values" {
  description = "Helm values documents (YAML strings), applied in order. Keep secrets out: reference Kubernetes Secrets instead."
  type        = list(string)
  default     = []
}

variable "applicationsets" {
  description = "ApplicationSet manifests (YAML strings) keyed by metadata.name. Each is applied with server-side apply."
  type        = map(string)
  default     = {}

  validation {
    condition     = alltrue([for k, v in var.applicationsets : yamldecode(v).metadata.name == k && yamldecode(v).kind == "ApplicationSet"])
    error_message = "Each value must be an ApplicationSet whose metadata.name equals its key."
  }
}

variable "adopt_applicationsets" {
  description = "Keys of var.applicationsets that already exist in the cluster and must be imported, not created. Empty it after the first apply."
  type        = set(string)
  default     = []
}

variable "appprojects" {
  description = "AppProject manifests (YAML strings) keyed by metadata.name. Each is applied with server-side apply."
  type        = map(string)
  default     = {}

  validation {
    condition     = alltrue([for k, v in var.appprojects : yamldecode(v).metadata.name == k && yamldecode(v).kind == "AppProject"])
    error_message = "Each value must be an AppProject whose metadata.name equals its key."
  }
}

variable "adopt_appprojects" {
  description = "Keys of var.appprojects that already exist in the cluster and must be imported, not created. Empty it after the first apply."
  type        = set(string)
  default     = []
}

variable "namespaces" {
  description = "Namespaces to create for apps whose AppProject allows no cluster-scoped kind. Never destroyed by a plan."
  type        = set(string)
  default     = []
}

variable "namespace_pod_security" {
  description = "Pod Security Admission level enforced on the namespaces in var.namespaces."
  type        = string
  default     = "restricted"

  validation {
    condition     = contains(["privileged", "baseline", "restricted"], var.namespace_pod_security)
    error_message = "Must be privileged, baseline or restricted."
  }
}

variable "project_guard" {
  description = <<-EOT
    Admission policy that ties the project of an Application to the parent that rendered it: an Application whose
    Argo CD tracking id starts with "<parent_prefix><x>" must use the project "<project_prefix><x>", may not itself be
    named with parent_prefix, and may not land on a reserved project. null disables it. enforce = false only audits
    and warns.
  EOT
  type = object({
    parent_prefix  = string
    project_prefix = string
    enforce        = optional(bool, true)
    # Projects a guarded Application may never use, even when its owner's name maps to them (for example the
    # parents' own project, which allows creating Applications).
    reserved_projects = optional(list(string), [])
  })
  default = null

  validation {
    condition     = var.project_guard == null || (length(var.project_guard.parent_prefix) > 0 && length(var.project_guard.project_prefix) > 0)
    error_message = "parent_prefix and project_prefix must not be empty."
  }
}
