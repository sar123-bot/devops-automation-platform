output "namespace_name" {
  description = "Created Kubernetes namespace"
  value       = kubernetes_namespace_v1.platform.metadata[0].name
}

output "resource_quota_name" {
  description = "Created resource quota"
  value       = kubernetes_resource_quota_v1.platform_quota.metadata[0].name
}

output "limit_range_name" {
  description = "Created LimitRange"
  value       = kubernetes_limit_range_v1.platform_limits.metadata[0].name
}

output "service_account_name" {
  description = "Created RBAC ServiceAccount"
  value       = kubernetes_service_account_v1.platform_reader.metadata[0].name
}

output "role_name" {
  description = "Created Kubernetes Role"
  value       = kubernetes_role_v1.platform_reader.metadata[0].name
}

output "role_binding_name" {
  description = "Created Kubernetes RoleBinding"
  value       = kubernetes_role_binding_v1.platform_reader.metadata[0].name
}
