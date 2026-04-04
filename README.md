# quickstart

The quickest way to get [TaktX](https://taktx.io) running. Within 5 minutes you have a
BPMN process deployed, a worker handling service tasks, and live process instances visible
in the TaktX Community Console.

## Prerequisites

| Tool | Minimum version | Notes |
|------|----------------|-------|
| Docker | 24+ | with Docker Compose v2 (`docker compose`) |
| Java | 21+ | required to run the local worker jar |
| curl | any | used by `start-process.sh` |

The worker runs locally as a prebuilt uber-jar. You only need Maven if you want to rebuild it; the repository includes a Maven Wrapper for that.

## 5-minute quickstart

```bash
# 1. Clone this repository
git clone https://github.com/taktx-io/quickstart.git
cd quickstart

# 2. Start the TaktX engine and community console
docker compose up -d

# 3. Start the example worker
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
| `docker compose up -d` | Kafka, TaktX engine (port 8079), platform service, ingester, console frontend, nginx reverse proxy (port 3002), and Kafka UI |
| `./deploy-worker.sh` | Starts the committed `worker/dist/quickstart-worker.jar` locally. If the jar is missing, the script rebuilds it with `worker/mvnw`. The worker automatically deploys the `quickstart` BPMN process definition to the engine on startup. |
| `./start-process.sh` | Sends process-start commands to the engine via the worker's REST endpoint. Each instance flows through the **Say Hello** service task, which the worker handles by returning a `greeting` variable. |

### The quickstart BPMN process

```
Start ──▶ Say Hello (service task) ──▶ End
```

The **Say Hello** task is handled by the worker. It reads an optional `name` input variable
(default: `"World"`) and produces a `greeting` output variable (e.g. `"Hello, World!"`).

## Scripts

### `deploy-worker.sh`

Starts the local worker uber-jar in the background, waits for Quarkus readiness at `/q/health/ready`, and writes logs to `worker/run/worker.log`.

If `worker/dist/quickstart-worker.jar` is missing, the script rebuilds it with the Maven Wrapper.

```bash
./deploy-worker.sh
```

### `stop-worker.sh`

Stops the locally running worker jar.

```bash
./stop-worker.sh
```

### Rebuild the worker jar

```bash
cd worker
./mvnw -DskipTests package
```

This refreshes the committed uber-jar at `worker/dist/quickstart-worker.jar`.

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
| Kafka UI | http://localhost:8085 |

## Stopping

```bash
./stop-worker.sh           # stops the local worker jar
docker compose down          # stops all containers
docker compose down -v       # also removes Kafka data volumes
```

## Next steps

- Explore more examples in the [taktx-examples](https://github.com/taktx-io/taktx-examples) repository
- Browse the TaktX engine REST API at http://localhost:8079/q/swagger-ui/
- Modify `worker/src/main/resources/bpmn/quickstart.bpmn` to add more BPMN elements
- Add your own `@JobWorker` methods to `worker/src/main/java/io/taktx/quickstart/QuickstartWorker.java`
- Rebuild the jar after changes: `cd worker && ./mvnw -DskipTests package`
- Restart the local worker: `./deploy-worker.sh`

## Repository structure

```
quickstart/
├── docker-compose.yaml          # Engine, console, and Kafka UI services
├── .env                         # Optional image override variables
├── nginx.conf                   # Reverse proxy configuration
├── deploy-worker.sh             # Start the local worker jar
├── stop-worker.sh               # Stop the local worker jar
├── start-process.sh             # Trigger process instances
├── worker/                      # Quickstart worker application
│   ├── mvnw                     # Maven Wrapper launcher (Unix)
│   ├── mvnw.cmd                 # Maven Wrapper launcher (Windows)
│   ├── .mvn/wrapper/            # Maven Wrapper support files
│   ├── pom.xml                  # Maven build descriptor
│   ├── dist/quickstart-worker.jar      # Committed uber-jar used by deploy-worker.sh
│   └── src/main/
│       ├── java/io/taktx/quickstart/
│       │   ├── Main.java                # Quarkus entry point + BPMN deployment
│       │   ├── QuickstartWorker.java    # @JobWorker handler for "say-hello"
│       │   └── QuickstartResource.java  # REST endpoint to start process instances
│       └── resources/
│           ├── application.properties   # Kafka + TaktX configuration
│           └── bpmn/quickstart.bpmn     # BPMN 2.0 process definition
```

## License

Apache 2.0
