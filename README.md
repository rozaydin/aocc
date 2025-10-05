# Pi5 ETL & Monitoring Stack

This repository contains a lean **infrastructure-as-code setup** for running an **ETL and data lake + monitoring stack** on a **Raspberry Pi 5 (ARM64)** using **Docker Compose**.

## Components

- **NATS (with JetStream)**  
  Lightweight message broker for ingesting streaming events. Includes monitoring on port 8222.

- **Bento (WarpStream)**  
  Stream processing / ETL engine.

  - Subscribes to `ingest.events` from NATS.
  - Enriches with timestamps/partitions.
  - Fans out to:
    - **PostgreSQL** → curated analytics.
    - **MinIO (S3)** → raw/curated JSONL data lake.

- **PostgreSQL (16-alpine)**  
  Primary analytics store.

  - Table: `events`
  - View: `v_event_counts` (for Grafana dashboards).

- **postgres_exporter**  
  Exposes PostgreSQL metrics to Prometheus.

- **MinIO**  
  S3-compatible object storage for the data lake.

  - Bucket: `datalake` (create manually after first run).
  - Accessible at `:9000` (S3 API) and `:9001` (console).

- **Prometheus**  
  Time-series database for scraping metrics.

  - Scrapes: Prometheus itself, cAdvisor, postgres_exporter.
  - Alert rules: TargetDown, HighContainerCPU, HighContainerMemoryRSS, PostgresExporterDown.
  - Retention tuned for Raspberry Pi constraints.

- **Alertmanager**  
  Handles alerts from Prometheus.

  - Routes to email or webhook (configure in `alertmanager.yml`).

- **cAdvisor**  
  Container-level CPU, memory, filesystem, and network metrics.

- **Grafana**  
  Visualization layer with pre-provisioned datasources & dashboards.
  - Datasources: Prometheus (infra), PostgreSQL (business).
  - Dashboard panels:
    - Events per minute (from Postgres view).
    - Container CPU usage (Prometheus + cAdvisor).
    - Container memory usage (Prometheus + cAdvisor).

## File Layout

- `docker-compose.yml` – Orchestration of all services.
- `.env` – Environment variables (Postgres, MinIO, Grafana credentials).
- `bento/config.yaml` – Bento pipeline configuration.
- `db/init.sql` – Initializes schema for `events` and `v_event_counts`.
- `prometheus/prometheus.yml` – Prometheus config.
- `prometheus/alerts/core.yml` – Core alert rules.
- `alertmanager/alertmanager.yml` – Alertmanager config.
- `grafana/provisioning/...` – Datasources & dashboards.
  - `ds.yml` – Adds Prometheus & Postgres.
  - `default.yml` – Dashboard provider.
  - `pi_overview.json` – Starter dashboard.

## How It Works (Data Flow)

1. Producers publish events to **NATS (ingest.events)**.
2. **Bento** subscribes, enriches, and routes events:
   - Inserts curated records into **PostgreSQL**.
   - Stores raw/curated JSONL into **MinIO** (partitioned by time).
3. **Grafana** queries Postgres for business metrics (events per minute).
4. **Prometheus** scrapes infra metrics from cAdvisor and postgres_exporter.
5. **Alertmanager** sends notifications if alerts fire.
6. **Grafana** displays both business and infra dashboards.

## Goals

- **Lightweight**: fits on a Raspberry Pi 5.
- **Composable**: all services in Docker Compose with named volumes.
- **Observability-first**: metrics, alerts, dashboards included.
- **Extensible**: start with JSONL, expand to Parquet + query engines later.

---
