# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a lean ETL and monitoring stack designed for Raspberry Pi 5 (ARM64) using Docker Compose. It implements a complete data pipeline from event ingestion through processing to storage and visualization.

## Common Development Commands

### Starting the Stack
```bash
docker compose up -d
```

### Stopping Services
```bash
docker compose down
```

### Viewing Logs
```bash
# All services
docker compose logs -f

# Specific service (e.g., bento)
docker compose logs -f bento
```

### Restarting Individual Services
```bash
docker compose restart <service_name>
```

### Create MinIO Data Lake Bucket
After first run, create the bucket manually:
```bash
# Using MinIO client (if installed)
mc alias set local http://localhost:9000 minio minio12345
mc mb local/datalake

# Or via MinIO Console at http://localhost:9001
```

### Publishing Test Events to NATS
```bash
# Using NATS CLI (if installed)
nats pub ingest.events '{"id":"test1","type":"order","amount":100}'

# Or using Docker
docker exec -it aocc-nats-1 nats pub ingest.events '{"id":"test1","type":"order","amount":100}'
```

### Database Access
```bash
# Connect to PostgreSQL
docker exec -it aocc-postgres-1 psql -U etl -d etl
```

## Architecture

### Data Flow Pipeline
1. **NATS** (port 4222): Message ingestion on `ingest.events` subject
2. **Bento**: ETL processor that subscribes to NATS and routes data to:
   - PostgreSQL: Curated analytics in `events` table
   - MinIO S3: Raw JSONL data lake with time-based partitioning
3. **Grafana** (port 3000): Queries both Prometheus and PostgreSQL for dashboards

### Monitoring Stack
- **Prometheus** (port 9090): Metrics collection with 15-day retention
- **Alertmanager** (port 9093): Alert routing
- **cAdvisor** (port 8080): Container metrics
- **postgres_exporter** (port 9187): PostgreSQL metrics

### Key Configuration Files
- `compose.yaml`: Service orchestration with resource limits tuned for Pi5
- `.env`: Credentials for all services
- `bento/config.yaml`: ETL pipeline configuration (NATS → Postgres + MinIO)
- `db/init.sql`: PostgreSQL schema with `events` table and `v_event_counts` view
- `prometheus/prometheus.yml`: Scrape configs for all metrics endpoints
- `prometheus/alerts/core.yml`: Alert rules for service health and resource usage
- `grafana/provisioning/`: Pre-configured datasources and dashboards

## Service Ports
- NATS Client: 4222
- NATS Monitoring: 8222
- PostgreSQL: 5432
- MinIO S3 API: 9000
- MinIO Console: 9001
- Prometheus: 9090
- Alertmanager: 9093
- Grafana: 3000
- cAdvisor: 8080
- Postgres Exporter: 9187

## Resource Considerations
All services have CPU and memory limits configured for Raspberry Pi 5 constraints. The stack uses Docker named volumes for persistence. Prometheus is configured with 15-day retention to manage storage on Pi.

## Credentials (from .env)
- PostgreSQL: `etl` / `etlpass`
- MinIO Root: `minio` / `minio12345`
- Grafana Admin: `admin` / `grafana`