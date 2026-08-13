# CloudOps Platform

Production-style DevOps project that demonstrates Linux automation, Docker, AWS CLI, Terraform, GitHub, and GitHub Actions in one deployable system.

The sample service is a small FastAPI operational API. It ships as a Docker image to Amazon ECR and runs on ECS Fargate behind an Application Load Balancer.

## Architecture

```text
Developer -> GitHub -> GitHub Actions -> ECR -> ECS Fargate -> ALB -> FastAPI
                                      |                |
                                   Terraform       CloudWatch Logs
```

## Repository layout

```text
app/                 FastAPI application
infrastructure/      Terraform: VPC, ALB, ECR, ECS and IAM
scripts/             Linux bootstrap and AWS CLI deployment utilities
.github/workflows/   CI and deployment pipelines
```

## Prerequisites

- Linux/macOS shell (or WSL on Windows)
- Docker and Docker Compose
- AWS CLI v2 authenticated to an AWS account
- Terraform >= 1.6
- An AWS IAM principal with permissions to create the resources in `infrastructure/`

## Run locally

```bash
cp .env.example .env
docker compose up --build
curl http://localhost:8080/health
```

Run quality checks:

```bash
make test
make lint
```

## First AWS deployment

1. Authenticate and choose a region:

   ```bash
   aws configure
   export AWS_REGION=ap-south-1
   ```

2. First create only the ECR repository.

   ```bash
   cd infrastructure
   terraform init
   terraform apply -target=aws_ecr_repository.api -var='project_name=cloudops'
   ```

3. Build and publish the application image, using Terraform output for the repository URL:

   ```bash
   cd ..
   ./scripts/aws/push-image.sh $(git rev-parse --short HEAD)
   ```

4. Create the full stack using the published image:

   ```bash
   cd infrastructure
   terraform apply -var='project_name=cloudops' -var="container_image=$(terraform output -raw ecr_repository_url):$(git -C .. rev-parse --short HEAD)"
   terraform output application_url
   ```

## GitHub Actions setup

Set these repository variables:

- `AWS_REGION` — e.g. `ap-south-1`
- `AWS_ROLE_ARN` — IAM role trusted through GitHub OIDC
- `ECR_REPOSITORY` — ECR repository name, e.g. `cloudops-api`
- `ECS_CLUSTER` — e.g. `cloudops-cluster`
- `ECS_SERVICE` — e.g. `cloudops-service`
- `ECS_TASK_DEFINITION` — e.g. `cloudops-api`

The deployment workflow publishes a SHA-tagged image and forces a new ECS deployment. Prefer GitHub OIDC over long-lived AWS access keys.

## Linux bootstrap

On Ubuntu/Debian, prepare a workstation with:

```bash
chmod +x scripts/bootstrap-linux.sh
./scripts/bootstrap-linux.sh
```

The script installs Docker, AWS CLI v2, Terraform, Git, jq, and common build tools. Review it before running because it changes system packages and services.

## Important cost note

The ALB and Fargate service incur AWS charges. Destroy the environment when finished:

```bash
cd infrastructure && terraform destroy
```
