#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
WORKER_DIR="${SCRIPT_DIR}/worker"
JAR_PATH="${WORKER_DIR}/dist/quickstart-worker.jar"
RUN_DIR="${WORKER_DIR}/run"
PID_FILE="${RUN_DIR}/worker.pid"
LOG_FILE="${RUN_DIR}/worker.log"
WORKER_URL="http://localhost:8081/q/health/ready"

mkdir -p "${RUN_DIR}"

stop_existing_worker() {
  if [ ! -f "${PID_FILE}" ]; then
	return
  fi

  local pid
  pid="$(cat "${PID_FILE}")"

  if [ -n "${pid}" ] && kill -0 "${pid}" 2>/dev/null; then
	echo "Stopping existing worker process (${pid})..."
	kill "${pid}" 2>/dev/null || true

	for _ in {1..15}; do
	  if ! kill -0 "${pid}" 2>/dev/null; then
		break
	  fi
	  sleep 1
	done

	if kill -0 "${pid}" 2>/dev/null; then
	  echo "Worker did not stop in time; forcing shutdown..."
	  kill -9 "${pid}" 2>/dev/null || true
	fi
  fi

  rm -f "${PID_FILE}"
}

ensure_worker_jar() {
  if [ -f "${JAR_PATH}" ]; then
	return
  fi

  echo "Prebuilt worker jar not found. Building it with Maven Wrapper..."
  (
	cd "${WORKER_DIR}"
	./mvnw -DskipTests package
  )
}

echo "=========================================="
echo "  TaktX Quickstart — Deploy Worker"
echo "=========================================="
echo ""
echo "Starting the local quickstart worker jar..."
echo ""

if ! command -v java >/dev/null 2>&1; then
  echo "Java is required to run the worker jar. Install Java 21+ and try again." >&2
  exit 1
fi

ensure_worker_jar
stop_existing_worker

echo "Writing worker logs to ${LOG_FILE}"
nohup java -jar "${JAR_PATH}" > "${LOG_FILE}" 2>&1 &
echo $! > "${PID_FILE}"

echo -n "Waiting for worker to be ready"
for _ in {1..60}; do
  if curl -sf "${WORKER_URL}" > /dev/null 2>&1; then
	echo "... ready!"
	break
  fi

  if ! kill -0 "$(cat "${PID_FILE}")" 2>/dev/null; then
	echo ""
	echo "Worker process exited unexpectedly. Recent log output:" >&2
	tail -n 40 "${LOG_FILE}" >&2 || true
	exit 1
  fi

  printf '.'
  sleep 2
done

if ! curl -sf "${WORKER_URL}" > /dev/null 2>&1; then
  echo ""
  echo "Worker did not become ready in time. Recent log output:" >&2
  tail -n 40 "${LOG_FILE}" >&2 || true
  exit 1
fi

echo ""
echo "Worker is running and the 'quickstart' process has been deployed."
echo ""
echo "Worker log: ${LOG_FILE}"
echo "Worker PID: $(cat "${PID_FILE}")"
echo ""
echo "Next step:"
echo "  ./start-process.sh        # start 5 process instances"
echo "  ./start-process.sh 20     # start 20 process instances"
echo ""
echo "Then view results at: http://localhost:3002"
