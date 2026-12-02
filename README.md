# Infrastructure Reliability Kit — Linux-first demo

A reproducible monitoring stack for Linux hosts, with a portable core that also runs under Docker Desktop on Windows and macOS.

## Included

- Prometheus: metrics collection, 15-day local retention and alert rules.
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
3. Validate and start the full Linux monitoring stack:

   ```sh
   docker compose config --quiet
   docker compose --profile linux-host-metrics up -d
   docker compose ps
   ```

4. Wait for health checks and open:
   - Demo: http://localhost:8080
   - Prometheus: http://localhost:9090
   - Grafana: http://localhost:3000
   - Uptime Kuma: http://localhost:3001

Grafana login uses `GRAFANA_USER` and `GRAFANA_PASSWORD` from `.env`. The two dashboards are provisioned automatically:
- **Linux Host Overview** — CPU, memory, filesystem usage and network throughput.
- **Service Health** — target availability, probe success and probe duration.

In Prometheus, check Status → Targets. Both `blackbox-demo-web` and `linux-node` should become UP. Useful queries: `probe_success`, `probe_duration_seconds`, `node_memory_MemAvailable_bytes`.

## Optional container metrics

On a compatible Linux Docker Engine only:

```sh
docker compose --profile linux-host-metrics --profile container-metrics up -d
```

cAdvisor requires privileged host access and is deliberately not enabled by default. Do not enable it on shared or untrusted hosts without reviewing its access requirements.

## Windows and macOS

The portable core works with Docker Desktop:

```powershell
Copy-Item .env.example .env
# Edit .env and set GRAFANA_PASSWORD
docker compose config --quiet
docker compose up -d
```

On macOS use `cp .env.example .env` instead. Do not enable `linux-host-metrics` or `container-metrics` on Docker Desktop: node_exporter/cAdvisor would report the Docker-managed Linux VM rather than the native Windows/macOS host. The core service-health dashboard remains useful.

## Health checks and operations

Health checks are configured for demo-web, Prometheus, Grafana and Uptime Kuma. Grafana waits for Prometheus to become healthy before starting.

```sh
docker compose ps
docker compose logs -f
docker compose restart
docker compose down
```

`docker compose down` preserves named volumes. To permanently delete monitoring data, `docker compose down -v` is destructive.

## Safe defaults

- Published ports bind to 127.0.0.1 only.
- No router changes, public ingress, cloud accounts, customer data, or external alert destinations.
- `.env` is ignored by Git; never commit credentials.
- The stack does not modify the host filesystem beyond its project directory and Docker-managed volumes. node_exporter mounts host paths read-only.

## Scope and limitations

This is the monitoring-demo increment (MAIN-807), not a production monitoring service. Prometheus loads alert rules, but no Alertmanager or notification channel is configured yet. Add notifications only after choosing a destination and storing credentials outside Git.

The backup/restore workflow is a separate increment (MAIN-808). Docker named volumes are not backups.

## Troubleshooting

- If a port is busy, change its value in `.env`.
- If Grafana cannot connect, inspect `docker compose ps` and `docker compose logs prometheus grafana`.
- If the Blackbox target is DOWN, inspect `docker compose logs blackbox demo-web` and verify http://localhost:8080.
- If `linux-node` is DOWN, confirm the `linux-host-metrics` profile is enabled and Docker Engine permits read-only host mounts plus host PID namespace.
- If Grafana fails immediately, verify that `.env` exists and `GRAFANA_PASSWORD` is set.
