#!/usr/bin/env bash
set -euo pipefail

COUNT=${1:-5}
NAME=${2:-}
WORKER_URL="http://localhost:8081"
PROCESS_ID="quickstart"

echo "=========================================="
echo "  TaktX Quickstart — Start Process"
echo "=========================================="
echo ""

# Wait for the worker to be ready (it needs a moment to connect to Kafka)
echo -n "Waiting for worker to be ready..."
until curl -sf "${WORKER_URL}/q/health/ready" > /dev/null 2>&1; do
    printf '.'
    sleep 2
done
echo " ready!"
echo ""

START_URL="${WORKER_URL}/${PROCESS_ID}/start?count=${COUNT}"
if [ -n "${NAME}" ]; then
    START_URL="${START_URL}&name=${NAME}"
fi

echo "Starting ${COUNT} instance(s) of the '${PROCESS_ID}' process..."
echo ""

RESULT=$(curl -s -X POST \
    "${START_URL}" \
    -H "Content-Type: application/json")

echo "Process instance IDs:"
echo "${RESULT}" | tr ',' '\n' | tr -d '[]"' | sed 's/^/  /'
echo ""
echo "View the running instances in the TaktX Community Console:"
echo "  http://localhost:3002"
echo ""
echo "Tip: pass a count and optional name to customise:"
echo "  ./start-process.sh 3"
echo "  ./start-process.sh 3 Alice"
