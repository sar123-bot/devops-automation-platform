# 🚀 DevOps Automation Platform

A hands-on DevOps and Cloud Engineering project focused on building, containerizing, deploying, securing, and scaling a production-style application using modern DevOps tools and Kubernetes.

The project demonstrates practical implementation of container orchestration, infrastructure automation concepts, application reliability, resource management, and CI/CD practices.

---

## 🏗️ Architecture

```text
                  Developer
                      |
                      v
                Flask REST API
                      |
                      v
                Docker Image
                      |
                      v
              Kubernetes Cluster
                   (Minikube)
                      |
          +-----------+-----------+
          |           |           |
          v           v           v
       Ingress     Deployment   ConfigMap
          |           |         & Secret
          |           v
          |        ReplicaSet
          |           |
          |           v
          |       Application Pods
          |           |
          v           v
       Service    Health Probes
          |
          v
       Application

    Horizontal Pod Autoscaler
              |
              v
        Metrics Server

       Pod Disruption Budget
```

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
| Monitoring Metrics | Metrics Server |
| Version Control | Git, GitHub |
| CI/CD | GitHub Actions (planned) |
| Infrastructure Automation | Terraform (planned) |
| Configuration Management | Ansible (planned) |

---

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
│   │
│   ├── deployment/
│   │   └── app-deployment.yaml
│   │
│   ├── services/
│   │   ├── app-service.yaml
│   │   └── app-ingress.yaml
│   │
│   ├── config/
│   │   └── app-config.yaml
│   │
│   ├── security/
│   │   └── app-pdb.yaml
│   │
│   └── autoscaling/
│       └── app-hpa.yaml
│
├── ansible/
├── terraform/
├── monitoring/
├── .github/
│   └── workflows/
│
├── .gitignore
└── README.md
```

---

## ⚙️ Application Features

The project uses a Flask-based REST API with the following endpoints:

| Endpoint | Description |
|---|---|
| `/` | Returns application information |
| `/health/live` | Kubernetes liveness health check |
| `/health/ready` | Kubernetes readiness health check |
| `/api/v1/info` | Returns application version, environment, and uptime |

Application configuration is controlled through environment variables.

---

## 🐳 Docker Implementation

The Flask application is containerized using Docker.

Key implementation details:

- Python 3.12 slim base image.
- Dependencies installed through requirements.txt.
- Gunicorn used as the production WSGI server.
- Non-root user execution.
- Exposed application port: 8080.
- Optimized image using a minimal base image.

### Build the Docker Image

```bash
docker build -t devops-api:v1.0.0 ./application
```

For Minikube:

```bash
minikube image build -t devops-api:v1.0.0 ./application
```

---

## ☸️ Kubernetes Implementation

The application is deployed inside a dedicated Kubernetes namespace:

`devops-platform`

### 1. Deployment and ReplicaSet

- Kubernetes Deployment manages application Pods.
- ReplicaSet maintains the desired number of replicas.
- RollingUpdate strategy enables controlled application updates.
- Automatic Pod recovery was tested by deleting a Pod and observing its replacement.

### 2. Kubernetes Service

A ClusterIP service exposes the application internally within the cluster.

- Service name: `devops-api-service`
- Service port: `80`
- Container target port: `8080`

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

Kubernetes Secrets provide database credential injection through environment variables.

### 6. Health Probes

The application implements:

- Liveness Probe
- Readiness Probe
- Startup Probe

These help Kubernetes monitor application health and readiness.

### 7. Pod Disruption Budget

A Pod Disruption Budget is configured with:

`minAvailable: 1`

This helps maintain application availability during supported voluntary disruptions.

### 8. Container Security

The Kubernetes Deployment applies several security controls:

- Runs as a non-root user.
- Disables privilege escalation.
- Uses a read-only root filesystem.
- Drops all Linux capabilities.
- Defines CPU and memory requests and limits.
- Uses an emptyDir volume for temporary writable storage.

---

## 🚀 Deployment Instructions

### Prerequisites

Install the following tools:

- Docker
- kubectl
- Minikube
- Git

### Step 1: Start Minikube

```bash
minikube start --driver=docker
```

### Step 2: Build the Application Image

```bash
minikube image build -t devops-api:v1.0.0 ./application
```

### Step 3: Apply Kubernetes Manifests

```bash
kubectl apply -f kubernetes/namespaces/devops-platform.yaml

kubectl apply -f kubernetes/config/app-config.yaml

kubectl apply -f kubernetes/deployment/app-deployment.yaml

kubectl apply -f kubernetes/services/app-service.yaml

kubectl apply -f kubernetes/services/app-ingress.yaml

kubectl apply -f kubernetes/autoscaling/app-hpa.yaml

kubectl apply -f kubernetes/security/app-pdb.yaml
```

**Note:** Create the `devops-api-secret` Kubernetes Secret separately before deploying the application. Do not commit real credentials or secret values to GitHub.

### Step 4: Verify Resources

```bash
kubectl get pods -n devops-platform

kubectl get deployments -n devops-platform

kubectl get services -n devops-platform

kubectl get hpa -n devops-platform

kubectl get ingress -n devops-platform

kubectl get pdb -n devops-platform
```

---

## 🧪 Testing and Validation

The following practical scenarios have been tested:

- Application API endpoint verification.
- Container image build and execution.
- Kubernetes Deployment creation.
- Pod self-healing after Pod deletion.
- Service connectivity.
- Ingress-based HTTP routing.
- CPU-based horizontal autoscaling.
- ConfigMap environment variable injection.
- Kubernetes Secret reference validation.
- Liveness and readiness probe configuration.
- Pod Disruption Budget validation.

---

## 📈 Future Enhancements

The project will be extended with additional DevOps and SRE capabilities:

- [ ] GitHub Actions CI/CD pipeline.
- [ ] Automated Python application testing.
- [ ] Terraform infrastructure provisioning.
- [ ] Ansible configuration management.
- [ ] Prometheus and Grafana monitoring.
- [ ] Centralized logging.
- [ ] Container vulnerability scanning.
- [ ] Automated deployment pipeline.

---

## 🎯 Project Objective

The objective is to develop practical DevOps engineering skills by implementing an end-to-end application deployment workflow and understanding how modern infrastructure handles application deployment, scaling, configuration, networking, and reliability.

---

**Status:** In Progress

**Project:** DevOps Automation Platform

**Focus Areas:** DevOps | Cloud Engineering | Kubernetes | Docker | Infrastructure Automation | SRE
