#!/usr/bin/env bash
set -euo pipefail
PREVIOUS="${1:?Usage: rollback.sh PREVIOUS_VERSION}"
./scripts/deploy.sh "$PREVIOUS"
