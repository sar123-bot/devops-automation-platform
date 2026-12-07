project_name = "devops-automation-platform"

environments = {
  development = {
    environment    = "development"
    namespace_name = "devops-terraform"
    cpu_request    = "2"
    memory_request = "2Gi"
    pod_limit      = 10
  }

  staging = {
    environment    = "staging"
    namespace_name = "devops-staging"
    cpu_request    = "1"
    memory_request = "1Gi"
    pod_limit      = 5
  }
}
