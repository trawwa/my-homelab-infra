# Infrastructure Reliability Kit — portable demo

A local-only monitoring stack for Windows and macOS using Docker Desktop and Docker Compose v2.

## Included

- Prometheus: metrics collection, 15-day local retention and alert rules.
- Blackbox Exporter: HTTP availability probe for the demo endpoint.
- Grafana: provisioned Prometheus datasource.
- Uptime Kuma: optional UI for simple uptime checks.
- Nginx demo endpoint: harmless target for monitoring.
- cAdvisor: opt-in container metrics on a compatible Linux Docker Engine.

## Requirements

- Docker Desktop installed and running.
- Docker Compose v2.
- At least 4 GB RAM available to Docker Desktop; 6 GB is more comfortable.
- Internet access on first start to pull images.

## Quick start

1. Clone the repository and enter its directory.
2. Copy .env.example to .env:
   - PowerShell: Copy-Item .env.example .env
   - macOS: cp .env.example .env
3. Edit .env and set a unique, long Grafana password.
4. Validate and start:

   docker compose config
   docker compose up -d
   docker compose ps

5. Open:
   - Demo: http://localhost:8080
   - Prometheus: http://localhost:9090
   - Grafana: http://localhost:3000
   - Uptime Kuma: http://localhost:3001

Grafana login uses the values in .env. In Prometheus, check Status → Targets; blackbox-demo-web should become UP. Useful queries: probe_success and probe_duration_seconds.

## Safe defaults

- Published ports bind to 127.0.0.1 only.
- No router changes, public ingress, cloud accounts, customer data, or external alert destinations.
- .env is ignored by Git; never commit credentials.
- The default Grafana password is a placeholder. Change it before starting.
- The stack does not modify the host filesystem.

## Windows and macOS compatibility

The core stack is portable. Docker Desktop runs Linux containers inside its managed Linux environment on both platforms. cAdvisor therefore reports Docker/Linux VM and container metrics, not a complete native Windows/macOS host inventory.

The optional cAdvisor service is behind the linux-host-metrics profile because its Linux-specific mounts and privileged access are not portable to every Docker Desktop setup. On a compatible Linux Docker Engine, enable it with:

    docker compose --profile linux-host-metrics up -d

On Windows/macOS, leave this profile disabled. The core stack remains supported.

## Operations

    docker compose logs -f
    docker compose restart
    docker compose down

docker compose down preserves named volumes. To permanently delete monitoring data, docker compose down -v is destructive.

## Scope and limitations

This is the monitoring-demo increment (MAIN-807), not a production monitoring service. Prometheus loads alert rules, but no Alertmanager or notification channel is configured yet. Add notifications only after choosing a destination and storing credentials outside Git.

The backup/restore workflow is a separate increment (MAIN-808). Docker named volumes are not backups.

## Troubleshooting

- If a port is busy, change its value in .env.
- If Grafana cannot connect, inspect docker compose ps and docker compose logs prometheus grafana.
- If the Blackbox target is DOWN, inspect docker compose logs blackbox demo-web and verify http://localhost:8080.
- On Docker Desktop, check its memory and disk allocation.
