# MovieRama

A movie aggregator application that retrieves and displays movie information from various public APIs.

## Project Overview

The application consists of:

- Web application for displaying movie information
- PostgreSQL master-slave setup for data persistence
- Infrastructure as Code using Terraform and Ansible
- Kubernetes deployment using Helm and Skaffold

## Infrastructure Setup

### Prerequisites

- Docker
- AWS CLI
- kubectl
- Skaffold
- Terraform
- Ansible
- SSH key creation
- AWS credentials

### Initial Setup

```bash
ssh-keygen -t rsa -b 4096 -f ~/.ssh/movierama-key -N ""
chmod 400 ~/.ssh/movierama-key

# Configure AWS credentials
aws configure --profile movierama
```

### Infrastructure Deployment

```bash
./infrastructure/scripts/provision.sh
```

This will:

- Create AWS infrastructure using Terraform
- Configure PostgreSQL master-slave using Ansible
- Update Kubernetes configuration with database credentials

### Development Setup

```bash
cd webapp
docker build -t movierama-webapp .
cd ..
skaffold dev
```

### Accessing the Application

To access the application, run the following command:

```bash
curl -X GET http://localhost:8080/health
```

### Health Check Endpoints

- `/health` - Returns 200 when pod is running
- `/ready` - Returns 200 when database is connected, 503 when not

## Project Structure

```
.
├── webapp/                # Web application code
├── infrastructure/
│   ├── ansible/           # Ansible playbooks for PostgreSQL
│   ├── scripts/           # Deployment scripts
│   └── terraform/         # AWS infrastructure code
├── kubernetes/
│   └── helm/              # Helm charts for Kubernetes deployment
└── README.md
```

## Development Workflow

1. Make changes to the application code
2. Build the Docker image locally
3. Skaffold will automatically:
   - Deploy the application to Kubernetes
   - Forward the necessary ports
   - Watch for changes and reload

## Troubleshooting

### Database Connection Issues

- Check the PostgreSQL master instance is running
- Verify the security group allows connections
- Check the database credentials in Kubernetes secrets

### Application Issues

- Check pod logs: `kubectl logs -n movierama -l app=webapp`
- Check pod status: `kubectl get pods -n movierama`
- Verify service is running: `kubectl get svc -n movierama`
- Check that the service is up and running: `curl -X GET http://localhost:8080/health`
- Check that the database is running: `curl -X GET http://localhost:8080/ready`
