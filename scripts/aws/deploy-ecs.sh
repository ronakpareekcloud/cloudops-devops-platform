#!/usr/bin/env bash
set -euo pipefail

cluster="${1:?Usage: deploy-ecs.sh <cluster> <service>}"
service="${2:?Usage: deploy-ecs.sh <cluster> <service>}"
aws ecs update-service --region "${AWS_REGION:-ap-south-1}" --cluster "$cluster" --service "$service" --force-new-deployment >/dev/null
aws ecs wait services-stable --region "${AWS_REGION:-ap-south-1}" --cluster "$cluster" --services "$service"
echo "${service} deployed successfully."
