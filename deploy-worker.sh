#!/usr/bin/env bash
set -euo pipefail

echo "=========================================="
echo "  TaktX Quickstart — Deploy Worker"
echo "=========================================="
echo ""
echo "Building and starting the quickstart worker..."
echo "(First run downloads ~500 MB of dependencies and may take a few minutes."
echo " Subsequent runs use Docker's layer cache and start in seconds.)"
echo ""

docker compose --profile worker up -d --build

echo ""
echo "Worker is running and the 'quickstart' process has been deployed."
echo ""
echo "Next step:"
echo "  ./start-process.sh        # start 5 process instances"
echo "  ./start-process.sh 20     # start 20 process instances"
echo ""
echo "Then view results at: http://localhost:3002"
