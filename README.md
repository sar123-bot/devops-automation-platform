# 🚀 DevOps Automation Platform

A hands-on DevOps and Cloud Engineering project demonstrating how to build, containerize, test, scan, publish, deploy, and scale an application using modern DevOps tools and Kubernetes.

The project implements an automated CI/CD pipeline using GitHub Actions, Docker Hub, a private deployment repository, a self-hosted runner on WSL2, and a local Minikube Kubernetes cluster.

## 🏗️ Architecture

```mermaid
flowchart TD
    A[Developer pushes code] --> B[Public GitHub Repository]
    B --> C[GitHub Actions CI]
    C --> D[Python Tests]
    D --> E[Docker Image Build]
    E --> F[Trivy Security Scan]
    F --> G[Docker Hub]
    G --> H[Immutable SHA Image Tag]
    H --> I[Repository Dispatch Event]
    I --> J[Private Deployment Repository]
    J --> K[GitHub Actions CD]
    K --> L[Self-hosted WSL2 Runner]
    L --> M[Minikube Kubernetes Cluster]
    M --> N[Deployment Rollout]
    N --> O[Application Pods]
    O --> P[Health Verification]
```

### CI/CD workflow

1. Developer pushes code to the public GitHub repository.
2. GitHub Actions installs dependencies and runs automated tests.
3. Docker builds the application image.
4. Trivy scans the image for HIGH and CRITICAL vulnerabilities.
5. The image is published to Docker Hub using `latest` and immutable commit-SHA tags.
6. The public repository triggers a private deployment repository using GitHub `repository_dispatch`.
7. A self-hosted GitHub Actions runner running in WSL2 receives the deployment job.
8. The runner updates the existing Minikube Kubernetes Deployment.
9. Kubernetes performs a rolling update and verifies application readiness.

**Repositories:**
- Public source repository: https://github.com/sar123-bot/devops-automation-platform
- Private deployment repository: https://github.com/sar123-bot/devops-platform-deploy
- Docker Hub: https://hub.docker.com/r/sarthak181020/devops-api

## 🛠️ Technology Stack

| Category | Technologies |
|---|---|
| Programming | Python |
| Backend | Flask, Gunicorn |
| Containerization | Docker |
| Orchestration | Kubernetes |
| Local Cluster | Minikube |
| Networking | ClusterIP, NGINX Ingress |
| Autoscaling | Horizontal Pod Autoscaler |
| Configuration | ConfigMaps, Secrets |
| Metrics | Metrics Server |
| CI/CD | GitHub Actions |
| Image Security | Trivy |
| Image Registry | Docker Hub |
| Deployment Automation | GitHub Repository Dispatch |
| Deployment Runner | Self-hosted Linux runner on WSL2 |
| Version Control | Git, GitHub |
| Testing | Pytest, PyYAML |
| Planned | Terraform, Ansible, Prometheus |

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
│   │   └── devops-platform.yaml
│   ├── deployment/
│   │   └── app-deployment.yaml
│   ├── services/
│   │   ├── app-service.yaml
│   │   └── app-ingress.yaml
│   ├── config/
│   │   └── app-config.yaml
│   ├── security/
│   │   └── app-pdb.yaml
│   └── autoscaling/
│       └── app-hpa.yaml
│
├── ansible/
│   ├── inventory/
│   ├── playbooks/
│   └── roles/
│
├── terraform/
├── monitoring/
│
├── tests/
│   ├── test_app.py
│   └── test_kubernetes_manifests.py
│
├── .github/
│   └── workflows/
│       └── ci.yml
│
├── requirements-dev.txt
├── .gitignore
└── README.md
```

The private deployment repository contains its own `.github/workflows/deploy.yml` workflow.

## ⚙️ Application Features

The project uses a Flask-based REST API.

| Endpoint | Description |
|---|---|
| `/` | Returns application information |
| `/health/live` | Liveness health check |
| `/health/ready` | Readiness health check |
| `/api/v1/info` | Returns version, environment, and uptime |

Application configuration is controlled through environment variables:

- `APP_NAME`
- `APP_VERSION`
- `ENVIRONMENT`

## 🐳 Docker Implementation

The Flask application is containerized using Docker.

Key implementation details:

- Python 3.12 slim base image.
- Gunicorn production WSGI server.
- Non-root application user.
- Dependencies installed from `requirements.txt`.
- Port 8080 exposed.
- Reduced image size using a slim base image.

### Build locally

```bash
docker build -t devops-api:v1.0.0 ./application
```

### Build inside Minikube

```bash
minikube image build -t devops-api:v1.0.0 ./application
```

### Run the container

```bash
docker run -d \
  --name devops-api-test \
  -p 8080:8080 \
  devops-api:v1.0.0
```

## ☸️ Kubernetes Implementation

The application runs inside a dedicated namespace:

`devops-platform`

### 1. Deployment and ReplicaSet

- Deployment manages application Pods.
- ReplicaSet maintains the desired replica count.
- RollingUpdate strategy supports controlled updates.
- Automatic Pod recovery was tested by deleting a Pod and observing its replacement.
- Topology spread constraints are configured.

### 2. Kubernetes Service

An internal ClusterIP service exposes the application.

| Configuration | Value |
|---|---|
| Service | `devops-api-service` |
| Type | ClusterIP |
| Service port | 80 |
| Target port | 8080 |

### 3. NGINX Ingress

NGINX Ingress provides HTTP routing to the application.

Configured hostname:

`devops.local`

### 4. Horizontal Pod Autoscaler

CPU-based autoscaling is configured using Kubernetes HPA.

| Configuration | Value |
|---|---|
| Minimum replicas | 2 |
| Maximum replicas | 5 |
| CPU utilization target | 60% |
| API version | autoscaling/v2 |

Autoscaling was tested by generating CPU load and observing replica count changes.

### 5. ConfigMaps and Secrets

ConfigMaps manage non-sensitive application configuration:

- APP_NAME
- APP_VERSION
- ENVIRONMENT

Kubernetes Secrets inject database credentials through environment variables.

The lab Secret is created directly in the cluster and is not committed to Git.

### 6. Health Probes

The application implements:

- Liveness Probe
- Readiness Probe
- Startup Probe

These allow Kubernetes to monitor application health and readiness.

### 7. Pod Disruption Budget

A Pod Disruption Budget is configured with:

`minAvailable: 1`

This helps maintain application availability during supported voluntary disruptions. The current Minikube cluster is single-node, so this does not provide node-level high availability.

### 8. Container Security

The Kubernetes Deployment applies:

- Non-root container execution.
- Disabled privilege escalation.
- Read-only root filesystem.
- All Linux capabilities dropped.
- CPU and memory requests and limits.
- Temporary writable storage through an emptyDir volume.

## 🧪 Automated Testing

Pytest is used to validate application behavior and Kubernetes manifests.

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

The CI workflow performs:

1. Repository checkout.
2. Python 3.12 setup.
3. Dependency installation.
4. Python compilation checks.
5. Automated Pytest execution.
6. Docker image build.
7. Trivy vulnerability scanning.
8. Docker Hub authentication on pushes to `main`.
9. Image tagging and publishing.
10. Private deployment event dispatch.

### Docker image tags

Images are published using:

```text
sarthak181020/devops-api:latest
sarthak181020/devops-api:sha-<commit-sha>
```

Commit-SHA tags provide immutable version references for deployments.

Trivy currently reports HIGH and CRITICAL findings without failing the pipeline. A successful scan step does not necessarily mean the image is vulnerability-free.

## 🚀 Continuous Deployment

The deployment workflow runs in the private repository:

`devops-platform-deploy`

It uses a self-hosted GitHub Actions runner configured on Ubuntu WSL2.

### Deployment process

1. Receive a repository dispatch event.
2. Validate the image name and commit SHA.
3. Verify Minikube connectivity.
4. Update the Kubernetes Deployment with the immutable Docker image tag.
5. Wait for the Kubernetes rollout.
6. Verify application health.

The runner connects to the local Kubernetes cluster without exposing the Kubernetes API publicly.

The runner must be online and Minikube must be running for automated deployment to succeed.

## 📊 Deployment Verification

The following commands were used to verify the live deployment:

```bash
kubectl get deployment devops-api -n devops-platform
```

```bash
kubectl get pods -n devops-platform -o wide
```

```bash
kubectl rollout status deployment/devops-api -n devops-platform
```

Verify application readiness:

```bash
kubectl exec deployment/devops-api \
  -n devops-platform -- \
  python -c "import urllib.request; print(urllib.request.urlopen('http://127.0.0.1:8080/health/ready').read().decode())"
```

Verified health response:

```json
{
  "status": "ready"
}
```

The first automated deployment was successfully completed using image:

```text
sarthak181020/devops-api:sha-0f35d2a89fc75de60909a02a5c94026598b47e63
```

The rollout completed successfully with two running application Pods.

## 💻 Local Environment

Development environment:

| Component | Configuration |
|---|---|
| Operating System | Windows 11 |
| Linux Environment | Ubuntu 22.04 on WSL2 |
| CPU | Intel Core i7-1165G7 |
| RAM | 16 GB |
| Docker | Docker Engine inside WSL2 |
| Kubernetes | Minikube |
| Deployment | Local self-hosted runner |

## 🔐 Security Considerations

- Docker images run as a non-root user.
- Kubernetes containers use restricted security settings.
- Secrets are not committed to the repository.
- The deployment repository is private.
- The self-hosted runner is attached to the private deployment repository, not the public source repository.
- Deployment uses immutable commit-SHA image tags.
- The Kubernetes API is not exposed publicly.

## 🗺️ Future Improvements

- Terraform infrastructure provisioning.
- Ansible configuration management.
- Prometheus and Grafana monitoring.
- Centralized logging.
- Automated vulnerability remediation and security gating.
- Production-grade cloud Kubernetes deployment.
- Deployment rollback automation.
- Additional integration and performance tests.

## 🎯 Project Objectives

This project demonstrates practical experience with:

- Linux and Git.
- Docker and containerization.
- Kubernetes orchestration.
- Kubernetes networking and storage concepts.
- Resource management and autoscaling.
- Application health monitoring.
- Container and Kubernetes security.
- CI/CD pipeline automation.
- Docker image registries.
- Self-hosted GitHub Actions runners.
- Automated deployment and rollout verification.

---

**Built as a practical DevOps and Platform Engineering learning project.**

