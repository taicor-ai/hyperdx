#!/bin/bash

export FRONTEND_URL="${FRONTEND_URL:-${HYPERDX_APP_URL:-http://localhost}:${HYPERDX_APP_PORT:-8080}}"
export OPAMP_PORT=${HYPERDX_OPAMP_PORT:-4320}
export HYPERDX_IMAGE="hyperdx"

# Set to "REQUIRED_AUTH" to enforce API authentication.
# ⚠️ Do not change this value !!!!
export IS_LOCAL_APP_MODE="REQUIRED_AUTH"

echo ""
echo "Visit the HyperDX UI at $FRONTEND_URL"
echo ""

node /etc/local/refresh-env.js

NAMES="API,APP"
set -- \
  "PORT=${HYPERDX_API_PORT:-8000} HYPERDX_APP_PORT=${HYPERDX_APP_PORT:-8080} ./packages/api/bin/hyperdx api" \
  "cd ./packages/app/packages/app && HOSTNAME='${HYPERDX_APP_LISTEN_HOSTNAME:-0.0.0.0}' HYPERDX_API_PORT=${HYPERDX_API_PORT:-8000} PORT=${HYPERDX_APP_PORT:-8080} node server.js"

# When an external scheduler runs check-alerts, the in-app task would only
# evaluate every alert once more at each container start, so leave it out.
if [ "$RUN_SCHEDULED_TASKS_EXTERNALLY" != "true" ]; then
  NAMES="${NAMES},ALERT-TASK"
  set -- "$@" "./packages/api/bin/hyperdx task check-alerts"
fi

# Optionally include the dashboard provisioner task
if [ -n "$DASHBOARD_PROVISIONER_DIR" ]; then
  NAMES="${NAMES},DASH-PROVISION"
  set -- "$@" "./packages/api/bin/hyperdx task provision-dashboards"
fi

# Use concurrently to run all services
./node_modules/.bin/concurrently \
  "--kill-others-on-fail" \
  "--names=${NAMES}" \
  "$@"
