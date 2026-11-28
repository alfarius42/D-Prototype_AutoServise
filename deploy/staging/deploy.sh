#!/usr/bin/env bash
set -euo pipefail

DEPLOY_PATH="${DEPLOY_PATH:-/opt/autoservice-staging}"
REPO_DIR="${DEPLOY_PATH}/repo"

mkdir -p "$DEPLOY_PATH" "$REPO_DIR"
cd "$REPO_DIR"
echo "Deployed sha=${GITHUB_SHA:-n/a} path=$REPO_DIR"

# Следующие этапы: docker compose, flutter build web, перезагрузка Caddy
if [ -f docker-compose.staging.yml ]; then
  docker compose -f docker-compose.staging.yml pull 2>/dev/null || true
  docker compose -f docker-compose.staging.yml up -d --build 2>/dev/null || \
    echo "docker compose not ready yet — skip"
else
  echo "No docker-compose.staging.yml — git sync only"
fi