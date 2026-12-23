#!/usr/bin/env bash
set -euo pipefail
VERSION="${1:?Usage: deploy.sh VERSION (local Docker only)}"
docker image inspect "greengrid:$VERSION" >/dev/null
if docker container inspect greengrid-app >/dev/null 2>&1; then docker rm -f greengrid-app; fi
docker run -d --name greengrid-app -p 127.0.0.1:5000:5000 -e APP_VERSION="$VERSION" "greengrid:$VERSION"
sleep 3
./scripts/health-check.sh
