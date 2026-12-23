#!/usr/bin/env bash
set -euo pipefail
curl --fail --silent --show-error "${1:-http://127.0.0.1:5000}/health"
echo
