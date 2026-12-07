variable "project_name" {
  description = "Name of the DevOps platform"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "namespace_name" {
  description = "Kubernetes namespace name"
  type        = string
}

variable "cpu_request" {
  description = "CPU request quota"
  type        = string
}

variable "memory_request" {
  description = "Memory request quota"
  type        = string
}

variable "pod_limit" {
  description = "Maximum number of pods"
  type        = number
}
