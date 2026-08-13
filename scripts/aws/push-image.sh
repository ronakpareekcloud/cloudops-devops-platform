#!/usr/bin/env bash
set -euo pipefail

image_tag="${1:?Usage: push-image.sh <image-tag>}"
aws_region="${AWS_REGION:-ap-south-1}"
repo_url="$(terraform -chdir=infrastructure output -raw ecr_repository_url)"
aws ecr get-login-password --region "$aws_region" | docker login --username AWS --password-stdin "${repo_url%%/*}"
docker build --platform linux/amd64 -t "${repo_url}:${image_tag}" .
docker push "${repo_url}:${image_tag}"
echo "Published ${repo_url}:${image_tag}"
