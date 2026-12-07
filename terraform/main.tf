module "namespace" {
  for_each = var.environments

  source = "./modules/namespace"

  project_name   = var.project_name
  environment    = each.value.environment
  namespace_name = each.value.namespace_name
  cpu_request    = each.value.cpu_request
  memory_request = each.value.memory_request
  pod_limit      = each.value.pod_limit
}

# Preserve existing development infrastructure.
moved {
  from = module.namespace.kubernetes_namespace_v1.platform
  to   = module.namespace["development"].kubernetes_namespace_v1.platform
}

moved {
  from = module.namespace.kubernetes_resource_quota_v1.platform_quota
  to   = module.namespace["development"].kubernetes_resource_quota_v1.platform_quota
}

moved {
  from = module.namespace.kubernetes_limit_range_v1.platform_limits
  to   = module.namespace["development"].kubernetes_limit_range_v1.platform_limits
}
