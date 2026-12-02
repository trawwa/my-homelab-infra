# Infrastructure Reliability Kit — Linux-first demo

A reproducible monitoring stack for Linux hosts, with a portable core that also runs under Docker Desktop on Windows and macOS.

## Included

- Prometheus: metrics collection, 15-day local retention and alert rules.
- Alertmanager: grouping, repeat suppression and Telegram delivery.
- Blackbox Exporter: HTTP availability probe for the demo endpoint.
- Grafana: provisioned Prometheus datasource and two provisioned dashboards.
- Uptime Kuma: UI for simple uptime checks.
- Nginx demo endpoint: harmless target for monitoring.
- node_exporter: native Linux host metrics (CPU, memory, filesystem, network), enabled with the `linux-host-metrics` profile.
- cAdvisor: optional container metrics on a compatible Linux Docker Engine, enabled separately with `container-metrics`.

## Requirements

- Linux host with Docker Engine and Docker Compose v2 for the full host-metrics demo.
- At least 4 GB RAM available to Docker; 6 GB is more comfortable.
- Internet access on first start to pull images.
- A unique Grafana admin password in `.env`.

## Quick start — Linux (recommended)

1. Clone the repository and enter its directory.
2. Copy `.env.example` to `.env` and set a unique long random `GRAFANA_PASSWORD`.
3. Prepare the local-only Alertmanager config and token file (required for the stack; token can remain empty if you are not enabling Telegram yet):

   ```sh
   mkdir -p alertmanager secrets
   cp alertmanager/alertmanager.example.yml alertmanager/alertmanager.yml
   : > secrets/telegram_bot_token
   ```

4. To enable Telegram, create a bot with BotFather, obtain the bot token, start a chat with the bot, and obtain your numeric chat ID. Put only the raw token in `secrets/telegram_bot_token` (one line), then edit `alertmanager/alertmanager.yml` and replace `chat_id: 0` with your numeric chat ID. Do not commit either local file.
5. Validate and start the full Linux monitoring stack:

   ```sh
   docker compose config --quiet
   docker compose --profile linux-host-metrics up -d
   docker compose ps
   ```

6. Wait for health checks and open:
   - Demo: http://localhost:8080
   - Prometheus: http://localhost:9090
   - Alertmanager: http://localhost:9093
   - Grafana: http://localhost:3000
   - Uptime Kuma: http://localhost:3001

Grafana login uses `GRAFANA_USER` and `GRAFANA_PASSWORD` from `.env`. The two dashboards are provisioned automatically:
- **Linux Host Overview** — CPU, memory, filesystem usage and network throughput.
- **Service Health** — target availability, probe success and probe duration.

In Prometheus, check Status → Targets. Both `blackbox-demo-web` and `linux-node` should become UP. Useful queries: `probe_success`, `probe_duration_seconds`, `node_memory_MemAvailable_bytes`.

## Alert rules and notification behavior

- `DemoWebProbeFailed`: demo HTTP probe fails for 1 minute (critical).
- `PrometheusTargetMissing`: a non-Prometheus scrape target is down for 2 minutes (warning).
- `LinuxHostHighCPU`: CPU usage exceeds 90% for 5 minutes (warning).
- `LinuxHostLowMemory`: memory usage exceeds 90% for 5 minutes (warning).
- `LinuxHostLowDiskSpace`: filesystem usage exceeds 90% for 5 minutes (critical).

CPU/RAM/disk rules require the `linux-host-metrics` profile. They remain inactive on Docker Desktop because its node_exporter would describe the Docker-managed Linux VM, not the native Windows/macOS host.

Alertmanager groups alerts by alert name and instance, waits 30 seconds before the first notification, groups subsequent changes every 5 minutes, and repeats still-firing alerts every 4 hours. Resolved alerts are also sent. Without a valid Telegram token and chat ID, the monitoring stack and alert evaluation still work, but Telegram delivery will fail; check `docker compose logs alertmanager`.

The token file and local Alertmanager config are excluded by `.gitignore`. Never paste bot tokens into Git, issue comments, screenshots, or chat messages. Rotate the token with BotFather if it is exposed.

## Optional container metrics

On a compatible Linux Docker Engine only:

```sh
docker compose --profile linux-host-metrics --profile container-metrics up -d
```

cAdvisor requires privileged host access and is deliberately not enabled by default. Do not enable it on shared or untrusted hosts without reviewing its access requirements.

## Windows and macOS

The portable core works with Docker Desktop. Prepare the local alerting files first:

```powershell
Copy-Item .env.example .env
New-Item -ItemType Directory -Force alertmanager, secrets | Out-Null
Copy-Item alertmanager/alertmanager.example.yml alertmanager/alertmanager.yml
New-Item -ItemType File -Force secrets/telegram_bot_token | Out-Null
# Edit .env and set GRAFANA_PASSWORD
# For Telegram, put the bot token in secrets/telegram_bot_token and edit chat_id in alertmanager/alertmanager.yml
docker compose config --quiet
docker compose up -d
```

On macOS use `cp .env.example .env`, `mkdir -p alertmanager secrets`, `cp alertmanager/alertmanager.example.yml alertmanager/alertmanager.yml`, and `: > secrets/telegram_bot_token`. Do not enable `linux-host-metrics` or `container-metrics` on Docker Desktop: node_exporter/cAdvisor would report the Docker-managed Linux VM rather than the native Windows/macOS host. The core service-health dashboard and HTTP alert remain useful.

## Health checks and operations

Health checks are configured for demo-web, Prometheus, Alertmanager, Grafana and Uptime Kuma. Grafana waits for Prometheus to become healthy before starting.

```sh
docker compose ps
docker compose logs -f
docker compose logs -f alertmanager
docker compose restart
docker compose down
```

`docker compose down` preserves named volumes. To permanently delete monitoring data, `docker compose down -v` is destructive.

## Safe defaults

- Published ports bind to 127.0.0.1 only.
- No router changes, public ingress, cloud accounts, customer data, or external alert destinations.
- `.env`, `alertmanager/alertmanager.yml`, and `secrets/telegram_bot_token` are ignored by Git; never commit credentials.
- The stack does not modify the host filesystem beyond its project directory and Docker-managed volumes. node_exporter mounts host paths read-only.

## Scope and limitations

This is a monitoring-demo increment (MAIN-807/MAIN-843), not a production monitoring service. It has no high availability, external persistence, or 24/7 operational guarantee. Telegram delivery requires user-supplied local credentials and must be tested in the target environment.

The backup/restore workflow is a separate increment (MAIN-808). Docker named volumes are not backups.

## Troubleshooting

- If a port is busy, change its value in `.env`.
- If Grafana cannot connect, inspect `docker compose ps` and `docker compose logs prometheus grafana`.
- If Telegram notifications fail, check that the token file contains the raw bot token, `chat_id` is numeric, and the bot has been started in the target chat; then inspect `docker compose logs alertmanager`.
- If the Blackbox target is DOWN, inspect `docker compose logs blackbox demo-web` and verify http://localhost:8080.
- If `linux-node` is DOWN, confirm the `linux-host-metrics` profile is enabled and Docker Engine permits read-only host mounts plus host PID namespace.
- If Grafana fails immediately, verify that `.env` exists and `GRAFANA_PASSWORD` is set.
