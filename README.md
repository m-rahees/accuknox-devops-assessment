# AccuKnox DevOps Trainee – Practical Assessment

A hands-on DevOps project demonstrating containerization, Kubernetes orchestration, CI/CD automation, HTTPS configuration, and infrastructure monitoring using Bash and Python.

## Project Overview

This project implements the deployment and operational management of the Wisecow application using modern DevOps tools and practices.

The application is containerized using Docker and deployed on a local Kubernetes cluster provisioned with Kind. Traefik is configured as the Ingress Controller to manage application traffic, while HTTPS is enabled using TLS certificates and Kubernetes Secrets.

A GitHub Actions workflow automates Docker image building, application smoke testing, and publishing to Docker Hub. Additionally, two custom monitoring scripts are developed: a Bash script for Linux system health monitoring and a Python script for checking web application availability.

The project demonstrates practical experience in containerization, orchestration, CI/CD, networking, application security, automation, and troubleshooting.

## Technology Stack

| Category | Technologies |
|---|---|
| Operating System | Ubuntu 24.04, WSL2 |
| Containerization | Docker |
| Container Orchestration | Kubernetes |
| Local Kubernetes Cluster | Kind |
| Package Management | Helm |
| Ingress Controller | Traefik |
| CI/CD | GitHub Actions |
| Container Registry | Docker Hub |
| Security | OpenSSL, Kubernetes TLS Secrets |
| Scripting | Bash, Python 3 |
| Version Control | Git, GitHub |

## Architecture

The application follows a Kubernetes-based deployment architecture.

```mermaid
flowchart TB
    U[User / Browser]
    T[Traefik Ingress Controller]
    TLS[HTTPS and TLS]
    S[Kubernetes Service]
    P[Wisecow Application Pod]

    U --> T
    T --> TLS
    TLS --> S
    S --> P

    G[GitHub Repository]
    A[GitHub Actions]
    B[Docker Build and Smoke Test]
    D[Docker Hub]

    G --> A
    A --> B
    B --> D

    SH[Bash System Health Monitoring]
    PH[Python Application Health Checker]
```

## 1. Docker Containerization

The Wisecow application is packaged into a Docker image with all required dependencies.

The Docker implementation includes:

- A custom Dockerfile based on Ubuntu 24.04.
- Installation of application dependencies, including Fortune and Cowsay.
- Configuration of the application working directory.
- A dedicated non-root user to improve container security.
- Application port exposure on port 4499.
- Docker image building and container testing.

### Build the Docker Image

```bash
docker build -t wisecow:1.1 -f wisecow/Dockerfile wisecow/
```

### Run the Container

```bash
docker run -d --name wisecow-container -p 4499:4499 wisecow:1.1
```

### Verify the Container

```bash
docker ps
```

### Test the Application

```bash
curl http://127.0.0.1:4499/
```

## 2. Kubernetes Deployment

The application is deployed on a local Kubernetes cluster created using Kind.

The Kubernetes configuration includes:

- Deployment resource with one application replica.
- ClusterIP Service for internal application communication.
- Ingress resource for external HTTP and HTTPS routing.
- Readiness and liveness probes.
- CPU and memory resource requests and limits.
- Container security settings to prevent unnecessary privilege escalation.

### Kubernetes Configuration Files

| File | Description |
|---|---|
| `kubernetes/deployment.yaml` | Defines the Wisecow application Deployment. |
| `kubernetes/service.yaml` | Configures internal application networking. |
| `kubernetes/ingress.yaml` | Configures Ingress routing and TLS. |

### Load the Docker Image into Kind

```bash
kind load docker-image wisecow:1.1 --name wisecow-cluster
```

### Apply the Kubernetes Deployment and Service

```bash
kubectl apply -f kubernetes/deployment.yaml
kubectl apply -f kubernetes/service.yaml
```

### Verify Kubernetes Resources

```bash
kubectl get nodes
kubectl get pods
kubectl get deployments
kubectl get services
```

## 3. Traefik Ingress and HTTPS Configuration

Traefik is deployed using Helm as the Kubernetes Ingress Controller.

It provides external access to the Wisecow application through the configured Ingress resource.

HTTPS is implemented using a self-signed TLS certificate generated with OpenSSL and stored in a Kubernetes TLS Secret.

### Implementation Details

- Installed Traefik using Helm.
- Configured the Traefik Service to use NodePort for the local Kind environment.
- Created an Ingress resource named `wisecow-ingress`.
- Configured the hostname `wisecow.local`.
- Generated a TLS certificate using OpenSSL.
- Created a Kubernetes TLS Secret named `wisecow-tls`.
- Configured HTTPS routing to the Wisecow Service.

The certificate is self-signed and intended for development and testing. Therefore, browsers may display a certificate privacy warning.

## 4. GitHub Actions CI/CD Pipeline

GitHub Actions is used to automate Docker image building, testing, and publishing.

Workflow file:

`.github/workflows/ci-cd.yaml`

### Pipeline Stages

1. **Source Checkout:** Retrieves the repository source code.
2. **Docker Build:** Builds the Wisecow Docker image.
3. **Smoke Testing:** Starts a test container and checks application availability using HTTP.
4. **Docker Hub Authentication:** Authenticates using securely configured GitHub Actions secrets.
5. **Image Publishing:** Builds and publishes Docker images to Docker Hub when changes are pushed to the `main` branch.

### Required GitHub Secrets

| Secret Name | Purpose |
|---|---|
| `DOCKERHUB_USERNAME` | Docker Hub username. |
| `DOCKERHUB_TOKEN` | Docker Hub access token. |

Credentials are stored in GitHub repository secrets and are not hardcoded in the workflow.

**Note:** The current workflow automates Docker image building, smoke testing, and publishing. Kubernetes deployment is performed separately using the provided Kubernetes manifests.

## 5. Bash System Health Monitoring

A custom Bash script monitors important Linux system resources and reports their current status.

File:

`scripts/system-health.sh`

### Features

- CPU utilization monitoring.
- Memory utilization monitoring.
- Root filesystem disk usage monitoring.
- Configurable warning thresholds.
- Identification of the top five CPU-consuming processes.
- Overall HEALTHY or WARNING status.
- Exit status suitable for automation.

### Execute the Script

```bash
./scripts/system-health.sh
```

### Test Warning Conditions

```bash
CPU_THRESHOLD=1 MEMORY_THRESHOLD=1 ./scripts/system-health.sh
```

The lower thresholds are used to demonstrate warning conditions during testing.

## 6. Python Application Health Checker

A Python script checks the availability and HTTP response of a target web application.

File:

`scripts/app-health-check.py`

### Features

- Accepts an application URL through command-line arguments.
- Checks application availability using HTTP requests.
- Reports HTTP response status.
- Measures application response time.
- Handles connection errors and timeouts.
- Reports application status as UP or DOWN.
- Returns an appropriate exit code for automation.

### Test a Running Application

```bash
python3 scripts/app-health-check.py http://127.0.0.1:4499/
```

### Test an Unavailable Application

```bash
python3 scripts/app-health-check.py http://127.0.0.1:9999/
```

### Configure a Custom Timeout

```bash
python3 scripts/app-health-check.py http://127.0.0.1:4499/ --timeout 10
```

## 7. Screenshots and Implementation Evidence

Screenshots are maintained in `docs/screenshots/` to document the implementation and testing process.

| Screenshot | Description |
|---|---|
| [01 - Environment Setup](docs/screenshots/01-environment-setup.png) | Development environment and installed tools. |
| [02 - Kubernetes Cluster](docs/screenshots/02-kubernetes-cluster.png) | Kind cluster verification. |
| [03 - Wisecow Local Test](docs/screenshots/03-wisecow-local-test.png) | Local application testing. |
| [04 - Docker Image Build](docs/screenshots/04-docker-image-build.png) | Docker image build process. |
| [05 - Docker Container Running](docs/screenshots/05-docker-container-running.png) | Running Docker container. |
| [06 - Kubernetes Deployment](docs/screenshots/06-kubernetes-deployment.png) | Kubernetes deployment verification. |
| [07 - Kubernetes Service Test](docs/screenshots/07-kubernetes-service-test.png) | Kubernetes Service testing. |
| [08 - Traefik Ingress Controller](docs/screenshots/08-traefik-ingress-controller.png) | Traefik Ingress configuration. |
| [09 - Kubernetes TLS Secret](docs/screenshots/09-kubernetes-tls-secret.png) | TLS Secret verification. |
| [10 - Wisecow HTTPS Browser](docs/screenshots/10-wisecow-https-browser.png) | HTTPS application access. |

Additional monitoring script screenshots can be added after final verification.

## 8. Repository Structure

```text
accuknox-devops-assessment/
│
├── .github/
│   └── workflows/
│       └── ci-cd.yaml
│
├── docs/
│   └── screenshots/
│
├── kubernetes/
│   ├── deployment.yaml
│   ├── service.yaml
│   └── ingress.yaml
│
├── scripts/
│   ├── system-health.sh
│   └── app-health-check.py
│
├── wisecow/
│   ├── Dockerfile
│   ├── wisecow.sh
│   ├── README.md
│   └── LICENSE
│
└── README.md
```

## 9. Security Considerations

Security practices incorporated into the project include:

- Running the Docker application as a non-root user.
- Restricting unnecessary container privileges.
- Applying Kubernetes container security settings.
- Using Kubernetes TLS Secrets for certificate storage.
- Keeping Docker Hub credentials in GitHub Actions secrets.
- Avoiding the storage of sensitive credentials and private keys in the repository.
- Using a self-signed TLS certificate only for development and testing.

## 10. Learning Outcomes

Through this assessment, I gained practical experience in:

- Building and managing Docker images and containers.
- Deploying containerized applications on Kubernetes.
- Configuring Kubernetes Deployments, Services, and Ingress resources.
- Implementing HTTPS using TLS certificates and Kubernetes Secrets.
- Configuring Traefik as an Ingress Controller.
- Automating Docker image builds and publishing through GitHub Actions.
- Writing Bash scripts for Linux system monitoring.
- Developing Python scripts for application health checks.
- Troubleshooting container, networking, and Kubernetes environments.
- Organizing technical documentation and implementation evidence.

---

**Project:** AccuKnox DevOps Trainee Practical Assessment

**Application:** Wisecow

**Focus:** Docker | Kubernetes | CI/CD | Traefik | HTTPS | Bash | Python