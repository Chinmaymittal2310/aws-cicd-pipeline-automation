# AWS CI/CD Pipeline Automation

An automated CI/CD pipeline built using Jenkins, Docker, GitHub, Docker Hub, and Trivy. The project demonstrates automated application builds, security scanning, container testing, image publishing, local deployment, and rollback recovery.

## Project Overview

This project automates the software delivery process using Jenkins Pipeline.

Whenever code is pushed to GitHub, a webhook triggers Jenkins to:

1. Retrieve the latest source code.
2. Build a Docker image.
3. Scan the image for security vulnerabilities using Trivy.
4. Test the Docker container.
5. Push versioned images to Docker Hub.
6. Deploy the application locally.
7. Restore the previous working image if deployment fails its health check.

## Architecture

```text
Developer
    |
    v
  GitHub
    |
    | Webhook
    v
  Jenkins
    |
    v
 Docker Build
    |
    v
 Trivy Security Scan
    |
    v
 Docker Container Testing
    |
    v
 Docker Hub
    |
    v
 Local Deployment
    |
    v
 Health Check
    |
    +---- Success
    |
    +---- Failure
             |
             v
       Automated Rollback
```

## Technologies Used

| Technology | Purpose |
|---|---|
| GitHub | Source code management |
| Jenkins | CI/CD automation |
| Docker | Application containerization |
| Docker Hub | Docker image registry |
| Trivy | Container vulnerability scanning |
| Nginx | Web server |
| PowerShell | Windows command execution |
| ngrok | GitHub webhook connectivity to local Jenkins |

## Project Structure

```text
aws-cicd-pipeline-automation/
├── site/
│   └── index.html
├── docker/
│   └── nginx.conf
├── Dockerfile
├── Jenkinsfile
├── .dockerignore
└── README.md
```

## CI/CD Pipeline Stages

### 1. Checkout
Jenkins retrieves the latest source code from GitHub.

### 2. Prepare Rollback
The previously deployed Docker image is saved with a rollback tag.

### 3. Build Docker Image
Docker builds an image using the project Dockerfile.

### 4. Security Scan
Trivy scans the Docker image for HIGH and CRITICAL vulnerabilities. The pipeline stops if matching findings are detected.

### 5. Test Docker Image
Jenkins starts a temporary container and checks the application using an HTTP request.

### 6. Push to Docker Hub
The successfully tested image is pushed with:
- `latest`
- `build-<BUILD_NUMBER>`

### 7. Deploy Application
Jenkins deploys the new Docker image locally on port `8084`.

Application URL: `http://localhost:8084`

### 8. Automated Rollback
If the new deployment fails its health check, Jenkins restores the previously saved Docker image and checks its availability.

## Security Features

- Trivy vulnerability scanning.
- Pipeline failure on HIGH and CRITICAL findings.
- Jenkins credentials for Docker Hub authentication.
- Docker image package updates using Alpine package management.

## Rollback Testing

The rollback functionality was tested by intentionally making the new deployment health check fail.

Jenkins detected the failure, restored the previous Docker image, and successfully verified the restored application.

## Current Deployment Environment

**Environment:** Local Windows machine

**Container runtime:** Docker

**Web server:** Nginx

**Application port:** 8084

**Note:** AWS deployment is planned as a future enhancement. The current implementation demonstrates local CI/CD and deployment automation.

## Future Enhancements

- Deploy the application on AWS EC2.
- Automate infrastructure provisioning using Terraform.
- Add Prometheus and Grafana monitoring.
- Implement Kubernetes deployment.
- Add centralized logging.

## Author

Chinmay Mittal

GitHub: [Chinmaymittal2310](https://github.com/Chinmaymittal2310)
