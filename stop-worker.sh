#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PID_FILE="${SCRIPT_DIR}/worker/run/worker.pid"

if [ ! -f "${PID_FILE}" ]; then
  echo "No worker PID file found."
  exit 0
fi

PID="$(cat "${PID_FILE}")"

if [ -z "${PID}" ] || ! kill -0 "${PID}" 2>/dev/null; then
  echo "Worker is not running."
  rm -f "${PID_FILE}"
  exit 0
fi

echo "Stopping worker process (${PID})..."
kill "${PID}" 2>/dev/null || true

for _ in {1..15}; do
  if ! kill -0 "${PID}" 2>/dev/null; then
    rm -f "${PID_FILE}"
    echo "Worker stopped."
    exit 0
  fi
  sleep 1
done

echo "Worker did not stop in time; forcing shutdown..."
kill -9 "${PID}" 2>/dev/null || true
rm -f "${PID_FILE}"
echo "Worker stopped."

