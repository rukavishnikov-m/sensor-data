# LIBS Sensor Data Analysis

Data preparation pipelines for industrial LIBS (Laser-Induced Breakdown Spectroscopy) spectrometer data. Built for production use at a mining/metallurgy facility — handles real sensor output, not cleaned sample data.

## What's Here

### `DataPreparation/`

**`Tech_final.ipynb`** — Pipeline for Tech files from a LIBS spectrometer.

The spectrometer outputs proprietary multi-section CSV files with 8 structural chunks. This pipeline:
- Parses the non-standard format by detecting `***` separator rows and extracting the correct chunks
- Pulls elemental composition measurements from the main data chunk
- Extracts reference metadata — spectrometer serial numbers, session start/end timestamps — from separate chunks
- Normalizes all column names to `snake_case` for SQL compatibility, with a persistent mapping CSV for manual overrides
- Supports **incremental updates**: detects new rows by timestamp key and writes only the delta, avoiding full reprocessing of 30+ files
- Outputs two CSVs: `Tech_main.csv` (time-series measurements) and `Tech_reference.csv` (session metadata)

**`Event_log_extractor.ipynb`** — Pipeline for event log files.

- Scans log files by timestamp range to avoid processing the full archive
- Extracts structured events with source file tracking
- Output: timestamped CSV per run

**`LoggedProperties.ipynb`** — Pipeline for sensor property logs.

- Reads and merges multiple CSV files from a single directory
- Parses `DD/MM/YYYY HH:MM:SS` timestamps to ISO format
- Deduplicates by timestamp and sorts chronologically
- Output: single merged CSV (up to ~2M rows)

### `DataBases/`

SQL for a **PostgreSQL + TimescaleDB** database that receives the transformed data.

- `init/01_create_sensor.sql` — creates the `sensor_name` schema with a TimescaleDB hypertable (`logged_properties`) partitioned by time, plus placeholder tables for `tech`, `event_log`, `lab_routine`, and `lab_samples`
- `queries/select_avg_param.sql` — time-bucketed average query using Grafana variables (`$__timeGroup`, `$__interval`, `$__timeFilter`) for dashboard panels
- `queries/select_on-off_param_steps.sql` — detects ON/OFF state transitions using the `LAG()` window function; used for visualizing equipment state changes in Grafana

## Visualization

Transformed data is loaded into TimescaleDB and visualized in **Grafana** using a native PostgreSQL connector. The dashboard combines data from two tables — sensor measurements (`tech`) and equipment logs (`logged_properties`) — in a single time-aligned view.

**6-hour window** — individual measurement resolution:
![6h view](assets/sensor_data_6_hours.png)

**3-day window** — session patterns and anomalies:
![3d view](assets/sensor_data_3_days.png)

**Full dataset (~15 months)** — long-term trends:
![Full range](assets/sensor_data_15_months.png)

## Tech Stack

Python 3 · Pandas · pathlib · re · csv · datetime · PostgreSQL · TimescaleDB · Grafana

## Context

A general-purpose pipeline for LIBS sensor data across different instruments and installations. Currently implemented and tested with a USS-2 spectrometer; other sensors can be added by changing source paths and column mappings.

The transformed data is structured for loading into **PostgreSQL with [TimescaleDB](https://www.timescale.com/)** — an open-source time-series extension for PostgreSQL. Snake_case column naming and ISO timestamp formatting are chosen specifically for this target.

The pipeline was designed to handle:
- Files with encoding issues (`errors="replace"`)
- Incomplete or malformed sessions (fewer than 8 chunks → skipped with error log)
- Column sets that vary between firmware versions and sensors (mapping CSV handles this)
- Large cumulative datasets without full reprocessing on each update