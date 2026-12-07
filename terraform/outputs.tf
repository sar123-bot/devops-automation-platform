output "namespace_names" {
  description = "Kubernetes namespaces managed by Terraform"

  value = {
    for environment, namespace in module.namespace :
    environment => namespace.namespace_name
  }
}

output "resource_quota_names" {
  description = "Resource quotas for each environment"

  value = {
    for environment, namespace in module.namespace :
    environment => namespace.resource_quota_name
  }
}

output "limit_range_names" {
  description = "LimitRanges for each environment"

  value = {
    for environment, namespace in module.namespace :
    environment => namespace.limit_range_name
  }
}

output "service_account_names" {
  description = "RBAC ServiceAccounts for each environment"

  value = {
    for environment, namespace in module.namespace :
    environment => namespace.service_account_name
  }
}

output "role_names" {
  description = "Kubernetes Roles for each environment"

  value = {
    for environment, namespace in module.namespace :
    environment => namespace.role_name
  }
}

output "role_binding_names" {
  description = "Kubernetes RoleBindings for each environment"

  value = {
    for environment, namespace in module.namespace :
    environment => namespace.role_binding_name
  }
}
