#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
docker build --tag iac-validation-web:local web
