#!/usr/bin/env bash
set -euo pipefail

# Keep the preview isolated from any existing local Compose project.
export COMPOSE_PROJECT_NAME="fourat-preview-$$"
trap 'docker compose down' EXIT
docker compose up --build --wait --wait-timeout 60 website
test "$(docker compose exec -T website id -u)" != 0
for route in / /fr/ /about/ /fr/about/; do
  curl -fsS "http://127.0.0.1:8080$route" -o /dev/null
done
test "$(curl -sS -o /dev/null -w '%{http_code}' http://127.0.0.1:8080/missing-preview-page/)" = 404
