# 🚀 DevOps Automation Platform

An end-to-end DevOps and Platform Engineering project demonstrating automated application delivery, infrastructure provisioning, configuration management, Kubernetes orchestration, security scanning, and monitoring.

The platform uses GitHub Actions, Docker, Kubernetes, Terraform, Ansible, Prometheus, and Grafana to automate the application lifecycle from source-code changes to deployment and operational monitoring.

## 🏗️ Architecture

```mermaid
flowchart TD
    A[Developer pushes code] --> B[Public GitHub Repository]
    B --> C[GitHub Actions CI]
    C --> D[Python Tests]
    D --> E[Docker Build]
    E --> F[Trivy Security Scan]
    F --> G[Docker Hub]
    G --> H[Immutable SHA Image]
    H --> I[Repository Dispatch]
    I --> J[Private Deployment Repository]
    J --> K[GitHub Actions CD]
    K --> L[Self-hosted WSL2 Runner]
    L --> M[Minikube Kubernetes]
    M --> N[Rolling Deployment]
    N --> O[Application Pods]
    O --> P[Health Verification]

    Q[Terraform] --> R[Kubernetes Infrastructure Resources]
    S[Ansible] --> T[Application Configuration]
    M --> U[Prometheus]
    U --> V[Grafana Dashboards]
```

### CI/CD workflow

1. A developer pushes changes to the public GitHub repository.
2. GitHub Actions installs dependencies and runs automated tests.
3. Docker builds the application image.
4. Trivy scans the image for HIGH and CRITICAL vulnerabilities.
5. The image is published to Docker Hub with commit-SHA and `latest` tags.
6. The public repository sends a `repository_dispatch` event to the private deployment repository.
7. A self-hosted GitHub Actions runner receives the deployment job.
8. The runner updates the Kubernetes Deployment using the immutable image tag.
9. Kubernetes performs a rolling update.
10. The deployment workflow verifies rollout and application health.

### Repositories

- **Source repository:** https://github.com/sar123-bot/devops-automation-platform
- **Private deployment repository:** https://github.com/sar123-bot/devops-platform-deploy
- **Docker Hub:** https://hub.docker.com/r/sarthak181020/devops-api

## 🛠️ Technology Stack

| Category | Technologies |
|---|---|
| Programming | Python |
| Backend | Flask, Gunicorn |
| Containerization | Docker |
| Orchestration | Kubernetes |
| Local Cluster | Minikube |
| Infrastructure as Code | Terraform |
| Configuration Management | Ansible |
| CI/CD | GitHub Actions |
| Image Security | Trivy |
| Container Registry | Docker Hub |
| Autoscaling | Kubernetes HPA |
| Networking | ClusterIP, NGINX Ingress |
| Monitoring | Prometheus |
| Visualization | Grafana |
| Metrics | Metrics Server, Prometheus exporters |
| Testing | Pytest, PyYAML |
| Version Control | Git, GitHub |
| Local Linux Environment | Ubuntu on WSL2 |

## 📂 Project Structure

```text
devops-automation-platform/
│
├── application/
│   ├── app.py
│   ├── requirements.txt
│   └── Dockerfile
│
├── kubernetes/
│   ├── namespaces/
│   ├── deployment/
│   ├── services/
│   ├── config/
│   ├── security/
│   └── autoscaling/
│
├── terraform/
│   ├── modules/
│   ├── backend.tf
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── providers.tf
│   └── versions.tf
│
├── ansible/
│   ├── inventories/
│   │   ├── development/
│   │   └── staging/
│   ├── playbooks/
│   ├── roles/
│   │   ├── common/
│   │   ├── application/
│   │   └── webserver/
│   ├── scripts/
│   └── ansible.cfg
│
├── monitoring/
│   └── values.yaml
│
├── tests/
│
├── .github/
│   └── workflows/
│       ├── ci.yml
│       ├── terraform-ci.yml
│       └── ansible-ci.yml
│
├── requirements-dev.txt
├── .gitignore
└── README.md
```

The private deployment repository contains the separate deployment workflow and Terraform Plan/Apply workflows.

## ⚙️ Application

The platform uses a Flask-based REST API served by Gunicorn.

### API endpoints

| Endpoint | Description |
|---|---|
| `/` | Application information |
| `/health/live` | Liveness health check |
| `/health/ready` | Readiness health check |
| `/api/v1/info` | Application version, environment and information |

Application configuration uses environment variables, including:

- `APP_NAME`
- `APP_VERSION`
- `ENVIRONMENT`
- `APP_SECRET_KEY`

## 🐳 Docker Implementation

The application is containerized using Docker.

Key implementation details:

- Python 3.12 slim base image.
- Gunicorn production WSGI server.
- Non-root application user.
- Dependencies installed from `requirements.txt`.
- Application exposed on port `8080`.
- Image published to Docker Hub.

### Build locally

```bash
docker build -t devops-api:v1.0.0 ./application
```

### Run the container

```bash
docker run -d \
  --name devops-api-test \
  -p 8080:8080 \
  devops-api:v1.0.0
```

## ☸️ Kubernetes Implementation

The application is deployed in the `devops-platform` namespace.

### Deployment and ReplicaSet

- Deployment manages application Pods.
- ReplicaSet maintains the desired replica count.
- RollingUpdate strategy supports controlled updates.
- Pod recovery was tested by deleting a Pod and observing its replacement.
- Topology spread constraints are configured.

### Kubernetes Service

An internal ClusterIP service exposes the application.

| Configuration | Value |
|---|---|
| Service | `devops-api-service` |
| Type | ClusterIP |
| Service port | 80 |
| Target port | 8080 |

### NGINX Ingress

NGINX Ingress provides HTTP routing to the application.

Configured hostname:

```text
devops.local
```

### Horizontal Pod Autoscaler

CPU-based autoscaling is configured using Kubernetes HPA.

| Configuration | Value |
|---|---|
| Minimum replicas | 2 |
| Maximum replicas | 5 |
| CPU utilization target | 60% |
| API version | autoscaling/v2 |

Autoscaling was tested by generating CPU load and observing replica-count changes.

### ConfigMaps and Secrets

- ConfigMaps manage non-sensitive application configuration.
- Kubernetes Secrets provide sensitive configuration.
- The lab Secret is created directly in the cluster and is not committed to Git.

### Health Probes

The application supports:

- Liveness Probe
- Readiness Probe
- Startup Probe

These allow Kubernetes to monitor application health and readiness.

### Pod Disruption Budget

A Pod Disruption Budget is configured with:

```yaml
minAvailable: 1
```

This helps maintain availability during supported voluntary disruptions. The current Minikube environment is single-node and does not provide node-level high availability.

### Container Security

The Kubernetes Deployment applies:

- Non-root container execution.
- Disabled privilege escalation.
- Read-only root filesystem.
- All Linux capabilities dropped.
- CPU and memory requests and limits.
- Temporary writable storage through an `emptyDir` volume.

## 🧪 Automated Testing

Pytest validates application behavior and Kubernetes manifests.

Test coverage includes:

- Application home endpoint.
- Liveness endpoint.
- Readiness endpoint.
- Application information endpoint.
- Kubernetes YAML structure validation.

Run tests locally:

```bash
python -m pip install -r requirements-dev.txt
python -m pytest -v
```

**Verified result:** 5 tests passed.

## 🔄 Continuous Integration

The public repository uses GitHub Actions.

The application CI workflow performs:

1. Repository checkout.
2. Python 3.12 setup.
3. Dependency installation.
4. Python compilation checks.
5. Automated Pytest execution.
6. Docker image build.
7. Trivy vulnerability scanning.
8. Docker Hub authentication.
9. Image tagging and publishing.
10. Private deployment event dispatch.

### Docker image tags

Images are published using:

```text
sarthak181020/devops-api:latest
sarthak181020/devops-api:sha-<commit-sha>
```

Commit-SHA tags provide immutable version references for deployments.

Trivy currently reports HIGH and CRITICAL findings without failing the pipeline. A successful scan does not necessarily mean the image is vulnerability-free.

### Terraform CI

The Terraform CI workflow validates infrastructure code by performing:

- Terraform formatting checks.
- Terraform initialization.
- Terraform validation.

### Ansible CI

The Ansible CI workflow validates:

- Development inventory.
- Staging inventory.
- Vault file accessibility.
- Playbook syntax.
- Ansible lint rules.

The Vault password is supplied through a GitHub Actions repository secret rather than stored in the workflow.

## 🚀 Continuous Deployment

The deployment workflow runs in the private repository:

`devops-platform-deploy`

It uses a self-hosted GitHub Actions runner configured on Ubuntu WSL2.

### Deployment process

1. Receive a repository dispatch event.
2. Validate the deployment payload.
3. Verify Minikube connectivity.
4. Update the Kubernetes Deployment using the immutable Docker image tag.
5. Wait for rollout completion.
6. Verify application health.

The runner connects to the local Kubernetes cluster without exposing the Kubernetes API publicly.

**Operational requirement:** The self-hosted runner must be online and Minikube must be running for automated deployment to succeed.

## 🏗️ Terraform — Infrastructure as Code

Terraform manages Kubernetes infrastructure resources.

Implemented capabilities include:

- Development and staging namespaces.
- Namespace resource quotas.
- Limit ranges.
- Service accounts.
- Roles and role bindings.
- Variables and outputs.
- Reusable Terraform modules.
- Local state management.

### Common Terraform commands

```bash
cd terraform

terraform init
terraform fmt -check -recursive
terraform validate
terraform plan
```

### Plan → Apply workflow

A separate private GitHub repository implements a manually controlled Terraform workflow:

1. Trigger Terraform Plan.
2. Review the generated plan.
3. Download and preserve the plan artifact.
4. Provide the required manual confirmation.
5. Trigger Terraform Apply using the saved plan.
6. Verify the resulting infrastructure state.

The workflow separates planning from applying infrastructure changes.

## ⚙️ Ansible — Configuration Management

Ansible automates application-server configuration using inventories, playbooks and reusable roles.

### Implemented structure

| Role | Responsibility |
|---|---|
| `common` | Installs common packages and prepares directories |
| `application` | Creates application user, virtual environment and deploys application files |
| `webserver` | Configures and manages Supervisor application services |

### Environments

Two inventory configurations are maintained:

- Development
- Staging

Each environment has separate variables and encrypted Ansible Vault configuration.

### Ansible features demonstrated

- Inventory management.
- Variables and templates.
- Reusable roles.
- Ansible Vault.
- Handlers.
- Service management.
- Idempotent playbook execution.
- Syntax validation.
- Ansible Lint.

### Run the playbook

From the `ansible/` directory:

```bash
ansible-playbook -i inventories/development/hosts.ini \
  playbooks/site.yml --ask-vault-pass
```

For staging:

```bash
ansible-playbook -i inventories/staging/hosts.ini \
  playbooks/site.yml --ask-vault-pass
```

**Environment limitation:** Development and staging use separate configurations and application paths, but currently target the same managed Docker host. They are not separate physical or virtual staging infrastructure.

## 📊 Monitoring — Prometheus and Grafana

The Kubernetes environment is monitored using the kube-prometheus-stack Helm chart.

### Monitoring components

- Prometheus collects and stores metrics.
- Grafana visualizes metrics through dashboards.
- Prometheus Operator manages monitoring resources.
- Kubernetes metrics provide cluster and workload visibility.

### Monitoring capabilities

- Cluster CPU and memory usage.
- Namespace resource utilization.
- Kubernetes workload metrics.
- Application deployment availability.
- Replica availability monitoring.

A custom alert rule monitors unavailable application replicas.

### Access Grafana locally

```bash
kubectl port-forward -n monitoring \
  service/monitoring-grafana 3000:80
```

Open:

```text
http://localhost:3000
```

Grafana credentials are maintained locally and are not committed to the repository.

## 📋 Deployment Verification

Useful commands for checking the running application:

### Check deployment

```bash
kubectl get deployment devops-api -n devops-platform
```

### Check Pods

```bash
kubectl get pods -n devops-platform -o wide
```

### Check rollout

```bash
kubectl rollout status deployment/devops-api \
  -n devops-platform
```

### Check deployed image

```bash
kubectl get deployment devops-api -n devops-platform \
  -o jsonpath='{.spec.template.spec.containers[0].image}{"\n"}'
```

### Test application health

```bash
kubectl port-forward -n devops-platform \
  svc/devops-api-service 8080:80
```

In another terminal:

```bash
curl http://localhost:8080/health/live
curl http://localhost:8080/health/ready
```

Verified responses:

```json
{"status":"alive"}
```

```json
{"status":"ready"}
```

## 🔐 Security Considerations

- Docker images run as a non-root user.
- Kubernetes containers use restricted security settings.
- Sensitive configuration is not committed in plaintext.
- Ansible Vault encrypts sensitive inventory variables.
- GitHub Actions secrets store pipeline credentials.
- The deployment repository is private.
- The self-hosted runner is attached to the private deployment repository.
- Deployments use immutable commit-SHA image tags.
- The Kubernetes API is not exposed publicly.
- Trivy scans container images for vulnerabilities.

## 📸 Screenshots

Screenshots can be added here to demonstrate the actual working implementation.

Suggested evidence:

| Screenshot | What it demonstrates |
|---|---|
| GitHub Actions CI | Tests, Docker build and Trivy scan |
| Deployment workflow | Successful private deployment |
| Kubernetes Pods | Running application replicas |
| Grafana dashboards | Cluster and workload monitoring |
| Terraform workflow | Plan and Apply execution |
| Ansible execution | Development and staging deployment |

Place images in a repository directory such as `docs/screenshots/` and link them here.

## 🎯 Project Outcomes

This project demonstrates practical implementation of:

- Application containerization.
- Automated testing and continuous integration.
- Container vulnerability scanning.
- Docker image publishing.
- Immutable image deployments.
- Kubernetes orchestration and autoscaling.
- Infrastructure as Code with Terraform.
- Configuration management with Ansible.
- Secret management using GitHub Secrets and Ansible Vault.
- Prometheus-based monitoring and Grafana visualization.
- Self-hosted GitHub Actions deployment automation.
- Rolling updates and application health verification.

## 🗺️ Future Improvements

- Cloud-based Kubernetes deployment.
- Centralized logging.
- Automated vulnerability remediation and security gating.
- Deployment rollback automation.
- Separate development and staging infrastructure.
- Additional integration and performance tests.
- Improved monitoring and alerting.

---

**Built as a practical DevOps and Platform Engineering project.**
