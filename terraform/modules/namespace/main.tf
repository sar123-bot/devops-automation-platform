resource "kubernetes_namespace_v1" "platform" {
  metadata {
    name = var.namespace_name

    labels = {
      project     = var.project_name
      environment = var.environment
      managed-by  = "terraform"
    }
  }
}

resource "kubernetes_resource_quota_v1" "platform_quota" {
  metadata {
    name      = "platform-resource-quota"
    namespace = kubernetes_namespace_v1.platform.metadata[0].name
  }

  spec {
    hard = {
      "requests.cpu"    = var.cpu_request
      "requests.memory" = var.memory_request
      "pods"            = tostring(var.pod_limit)
    }
  }
}

resource "kubernetes_limit_range_v1" "platform_limits" {
  metadata {
    name      = "platform-limit-range"
    namespace = kubernetes_namespace_v1.platform.metadata[0].name
  }

  spec {
    limit {
      type = "Container"

      default = {
        cpu    = "500m"
        memory = "512Mi"
      }

      default_request = {
        cpu    = "100m"
        memory = "128Mi"
      }
    }
  }
}

# Dedicated identity for read-only platform inspection.
resource "kubernetes_service_account_v1" "platform_reader" {
  metadata {
    name      = "platform-reader"
    namespace = kubernetes_namespace_v1.platform.metadata[0].name
  }
}

# Namespace-scoped read-only permissions.
resource "kubernetes_role_v1" "platform_reader" {
  metadata {
    name      = "platform-reader"
    namespace = kubernetes_namespace_v1.platform.metadata[0].name
  }

  rule {
    api_groups = [""]
    resources  = ["pods", "services", "configmaps"]
    verbs      = ["get", "list", "watch"]
  }
}

# Connect the ServiceAccount to its Role.
resource "kubernetes_role_binding_v1" "platform_reader" {
  metadata {
    name      = "platform-reader-binding"
    namespace = kubernetes_namespace_v1.platform.metadata[0].name
  }

  subject {
    kind      = "ServiceAccount"
    name      = kubernetes_service_account_v1.platform_reader.metadata[0].name
    namespace = kubernetes_namespace_v1.platform.metadata[0].name
  }

  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "Role"
    name      = kubernetes_role_v1.platform_reader.metadata[0].name
  }
}
