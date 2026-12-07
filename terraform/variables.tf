variable "project_name" {
  description = "Name of the DevOps platform"
  type        = string
  default     = "devops-automation-platform"
}

variable "environments" {
  description = "Environment-specific Kubernetes namespace configuration"

  type = map(object({
    environment    = string
    namespace_name = string
    cpu_request    = string
    memory_request = string
    pod_limit      = number
  }))
}
