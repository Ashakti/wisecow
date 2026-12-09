# Wisecow | End-to-End DevOps Implementation

A containerized application deployed on Kubernetes with an automated CI/CD pipeline, HTTPS configuration, and application and system health-check scripts.

## Project Overview

This project demonstrates an end-to-end DevOps workflow built around the open-source **Wisecow** application.

The objective was to take an existing application and implement the infrastructure and automation required to build, deploy, expose, and monitor it using modern DevOps tools.

The project covers Docker containerization, Kubernetes orchestration, GitHub Actions automation, automated deployment, TLS-based HTTPS access, and health-monitoring scripts.

## Architecture

```text
                 Developer
                     |
                     v
                GitHub Repo
                     |
                     v
             GitHub Actions
                     |
             Build Docker Image
                     |
                     v
                 Docker Hub
                     |
                     v
           Kubernetes Deployment
                     |
                     v
              Wisecow Pod
                     |
                     v
              Kubernetes Service
                     |
                     v
                NGINX Proxy
                     |
                HTTPS :443
                     |
                     v
              Application User


        Monitoring and Health Checks
             /             \
            v               v
     Bash System       Python Application
     Health Script     Health Checker
```

## Technology Stack

| Category | Technologies |
|---|---|
| Application | Wisecow, Bash |
| Containerization | Docker |
| Container Registry | Docker Hub |
| Orchestration | Kubernetes |
| CI/CD | GitHub Actions |
| Deployment Automation | Self-hosted GitHub Actions Runner |
| Web Proxy | NGINX |
| Security | TLS, Kubernetes Secrets |
| Monitoring | Bash, Python |
| Version Control | Git, GitHub |

## Implementation Details

### 1. Docker Containerization

- Created a custom Dockerfile using Ubuntu 24.04.
- Installed application dependencies, including `cowsay`, `fortune-mod`, and Netcat.
- Configured the application to run on port `4499`.
- Created a dedicated non-root user to run the application.
- Built and tested the Docker image locally.

### 2. Kubernetes Deployment

- Created Kubernetes Deployment and Service manifests.
- Deployed the Wisecow application inside a Kubernetes cluster.
- Configured the application to run with a Kubernetes-managed pod.
- Exposed the application through a NodePort service.
- Verified application access using Kubernetes port forwarding.

### 3. CI/CD Pipeline with GitHub Actions

Implemented an automated pipeline using GitHub Actions.

**Pipeline workflow:**

1. A code push to the `main` branch triggers the workflow.
2. GitHub Actions checks out the latest source code.
3. The Docker image is built.
4. The image is pushed to Docker Hub.
5. A unique image tag is generated using the Git commit SHA.
6. A self-hosted runner executes the Kubernetes deployment update.
7. Kubernetes rollout status is checked to verify deployment progress.

This approach ensures that new application changes can be built and deployed through an automated workflow.

### 4. HTTPS and TLS Configuration

- Generated a self-signed TLS certificate for local testing.
- Stored the certificate and private key in a Kubernetes TLS Secret.
- Configured NGINX as an HTTPS reverse proxy.
- Mounted the TLS Secret into the NGINX container.
- Forwarded HTTPS requests to the Wisecow application service.

**HTTPS endpoint for local testing:**

`https://localhost:8443`

Note: The certificate is self-signed and intended for local development and testing. It is not a publicly trusted production certificate.

### 5. System Health Monitoring Script

Created a Bash script at:

`scripts/system_health.sh`

The script checks:

- CPU utilization
- Memory utilization
- Disk utilization
- System health thresholds

It displays resource usage and generates warnings when utilization exceeds the configured threshold of 80%.

### 6. Application Health Checker

Created a Python script at:

`scripts/app_health_checker.py`

The script:

- Sends an HTTPS request to the deployed application.
- Checks the HTTP response status.
- Reports whether the application is healthy or unhealthy.
- Handles connection errors and request timeouts.
- Returns a non-zero exit status when the health check fails.

For local testing, the script uses a self-signed certificate verification bypass. This should be replaced with proper certificate verification in production.

## Project Structure

```text
wisecow/
│
├── .github/
│   └── workflows/
│       └── cicd-pipeline.yml
│
├── scripts/
│   ├── system_health.sh
│   └── app_health_checker.py
│
├── tls-certs/              # Local certificates, not committed
│
├── Dockerfile
├── deployment.yaml
├── service.yaml
├── nginx-tls.yaml
├── .gitignore
├── wisecow.sh
├── README.md
└── LICENSE
```

## Running the Project Locally

### Prerequisites

- Docker Desktop
- Kubernetes cluster
- kubectl
- Git
- GitHub account
- Docker Hub account

### Step 1: Clone the Repository

```bash
git clone https://github.com/Ashakti/wisecow.git
cd wisecow
```

### Step 2: Build the Docker Image

```bash
docker build -t wisecow:1.0 .
```

### Step 3: Run the Application

```bash
docker run -d --name wisecow-app -p 4499:4499 wisecow:1.0
```

Open `http://localhost:4499` in your browser.

### Step 4: Deploy to Kubernetes

Ensure your Kubernetes cluster is running and your Docker Hub image is available.

```bash
kubectl apply -f deployment.yaml
kubectl apply -f service.yaml
```

Check the deployment:

```bash
kubectl get deployments
kubectl get pods
kubectl get services
```

### Step 5: Access the Kubernetes Application

```bash
kubectl port-forward service/wisecow-service 8080:4499
```

Open `http://localhost:8080`.

### Step 6: Configure HTTPS

Generate a local TLS certificate and private key, then create the Kubernetes TLS Secret:

```bash
kubectl create secret tls wisecow-tls-secret --cert=tls-certs/tls.crt --key=tls-certs/tls.key
```

Apply the HTTPS proxy configuration:

```bash
kubectl apply -f nginx-tls.yaml
```

Access the HTTPS service:

```bash
kubectl port-forward service/wisecow-https-service 8443:443
```

Open `https://localhost:8443`.

## CI/CD Configuration

The GitHub Actions workflow is located at:

`.github/workflows/cicd-pipeline.yml`

Configure the following GitHub repository secrets:

| Secret | Purpose |
|---|---|
| `DOCKERHUB_USERNAME` | Docker Hub username |
| `DOCKERHUB_TOKEN` | Docker Hub access token |

The deployment job uses a self-hosted runner with access to the local Kubernetes cluster.

For automatic deployment, the self-hosted runner, Docker Desktop, and Kubernetes cluster must be available.

## Security Considerations

- Application runs as a non-root container user.
- TLS private keys and certificates are excluded from Git tracking.
- Kubernetes TLS credentials are stored using a Kubernetes Secret.
- Docker Hub credentials are stored as GitHub Actions secrets.
- Self-signed TLS is used only for local testing.

## Key Learning Outcomes

Through this implementation, I gained practical experience with:

- Building and managing Docker images.
- Deploying containerized applications on Kubernetes.
- Creating and configuring Kubernetes resources.
- Automating Docker builds and image publishing.
- Implementing automated Kubernetes deployments.
- Configuring HTTPS using NGINX and TLS Secrets.
- Writing Bash scripts for system resource monitoring.
- Developing Python-based application health checks.
- Troubleshooting container, deployment, and CI/CD failures.

## Original Application

The Wisecow application used in this project is based on the open-source repository:

https://github.com/nyrahul/wisecow

The DevOps implementation, Docker configuration, Kubernetes manifests, CI/CD workflow, TLS proxy configuration, and monitoring scripts were developed as part of this project.

---

**Project:** Wisecow End-to-End DevOps Implementation  
**Repository:** https://github.com/Ashakti/wisecow  
**Focus:** Docker | Kubernetes | CI/CD | TLS | Bash | Python

## Project Screenshots

The following screenshots demonstrate the actual implementation and testing of the project components.

### 1. Kubernetes Deployment
![Kubernetes Deployment](screenshots/kubernetes-deployment.png)

### 2. GitHub Actions CI/CD Pipeline
![GitHub Actions CI/CD](screenshots/github-actions-success.png)

### 3. Docker Hub Image
![Docker Hub Image](screenshots/dockerhub-image.png)

### 4. Running Wisecow Application
![Running Application](screenshots/application-running.png)

### 5. HTTPS and TLS Configuration
![HTTPS TLS](screenshots/https-tls.png)

### 6. Python Application Health Checker
![Python Health Checker](screenshots/app-health-checker.png)

### 7. Bash System Health Monitoring
![System Health Monitoring](screenshots/health-monitoring.png)