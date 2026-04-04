# quickstart

The quickest way to get [TaktX](https://taktx.io) running. Within 5 minutes you have a
BPMN process deployed, a worker handling service tasks, and live process instances visible
in the TaktX Community Console.

## Prerequisites

| Tool | Minimum version | Notes |
|------|----------------|-------|
| Docker | 24+ | with Docker Compose v2 (`docker compose`) |
| curl | any | used by `start-process.sh` |

No JDK or other tools required on the host — everything runs inside Docker.

## 5-minute quickstart

```bash
# 1. Clone this repository
git clone https://github.com/taktx-io/quickstart.git
cd quickstart

# 2. Start the TaktX engine and community console
docker compose up -d

# 3. Build and start the example worker
#    (downloads ~500 MB of dependencies on first run — subsequent runs use Docker cache)
./deploy-worker.sh

# 4. Start 5 process instances
./start-process.sh

# 5. Open the TaktX Community Console to see the instances
open http://localhost:3002   # macOS
# xdg-open http://localhost:3002   # Linux
```

## What happens

| Step | What runs |
|------|-----------|
| `docker compose up -d` | Kafka, TaktX engine (port 8079), platform service, ingester, console frontend, and nginx reverse proxy (port 3002) |
| `./deploy-worker.sh` | Builds the quickstart worker image (Java 21 / Quarkus) and starts it. The worker automatically deploys the `quickstart` BPMN process definition to the engine on startup. |
| `./start-process.sh` | Sends process-start commands to the engine via the worker's REST endpoint. Each instance flows through the **Say Hello** service task, which the worker handles by returning a `greeting` variable. |

### The quickstart BPMN process

```
Start ──▶ Say Hello (service task) ──▶ End
```

The **Say Hello** task is handled by the worker. It reads an optional `name` input variable
(default: `"World"`) and produces a `greeting` output variable (e.g. `"Hello, World!"`).

## Scripts

### `deploy-worker.sh`

Builds the worker Docker image and starts it (Docker Compose `worker` profile).

```bash
./deploy-worker.sh
```

### `start-process.sh [count] [name]`

Starts one or more process instances.

```bash
./start-process.sh          # start 5 instances (default)
./start-process.sh 20       # start 20 instances
./start-process.sh 3 Alice  # start 3 instances with name="Alice" → greeting="Hello, Alice!"
```

## Service URLs

| Service | URL |
|---------|-----|
| TaktX Community Console | http://localhost:3002 ← **start here** |
| TaktX Engine (REST / Swagger UI) | http://localhost:8079/q/swagger-ui/ |
| TaktX Engine health | http://localhost:8079/q/health/ready |
| Worker (REST / health) | http://localhost:8081/q/health/ready |
| Platform Service | http://localhost:8080 |
| Ingester | http://localhost:8084 |

## Optional: observability stack

Start Kafka UI, Prometheus, and Grafana alongside the base services:

```bash
COMPOSE_PROFILES=engine,console,observability docker compose up -d
```

| Service | URL |
|---------|-----|
| Kafka UI | http://localhost:8085 |
| Prometheus | http://localhost:9090 |
| Grafana (pre-configured) | http://localhost:3000 |

## Stopping

```bash
docker compose down          # stops all containers
docker compose down -v       # also removes Kafka data volumes
```

## Next steps

- Explore more examples in the [taktx-examples](https://github.com/taktx-io/taktx-examples) repository
- Browse the TaktX engine REST API at http://localhost:8079/q/swagger-ui/
- Modify `worker/src/main/resources/bpmn/quickstart.bpmn` to add more BPMN elements
- Add your own `@JobWorker` methods to `worker/src/main/java/io/taktx/quickstart/QuickstartWorker.java`
- Rebuild and restart the worker after changes: `./deploy-worker.sh`

## Repository structure

```
quickstart/
├── docker-compose.yaml          # Engine, console, and worker services
├── .env                         # Default COMPOSE_PROFILES
├── nginx.conf                   # Reverse proxy configuration
├── prometheus.yml               # Metrics scrape config (observability profile)
├── grafana/                     # Grafana dashboard provisioning
├── worker/                      # Quickstart worker application
│   ├── Dockerfile               # Multi-stage build (Maven + JRE 21)
│   ├── pom.xml                  # Maven build descriptor
│   └── src/main/
│       ├── java/io/taktx/quickstart/
│       │   ├── Main.java                # Quarkus entry point + BPMN deployment
│       │   ├── QuickstartWorker.java    # @JobWorker handler for "say-hello"
│       │   └── QuickstartResource.java  # REST endpoint to start process instances
│       └── resources/
│           ├── application.properties   # Kafka + TaktX configuration
│           └── bpmn/quickstart.bpmn     # BPMN 2.0 process definition
├── deploy-worker.sh             # Build and start the worker
└── start-process.sh             # Trigger process instances
```

## License

Apache 2.0
