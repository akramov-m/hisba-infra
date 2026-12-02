# hisba-infra

One `docker compose` for all Hisba services. Clone the service repos next to this folder:

```
hisba-infra/      <- run compose from here
hisba-main/       Spring Boot backend      :8080
hisba-crawler/    crawler (Python)         :8081
hisba-ai/         promotion checks         :8082
hisba-erp/        frontend (optional)      :6001
```

## Start

```bash
cp .env.example .env      # edit ports, keys, etc. Never commit .env
docker compose up -d --build
```

This starts both Postgres databases, Kafka (+ Kafka UI on :8090), runs the crawler's
alembic migrations, then starts hisba-crawler, hisba-main and hisba-ai.

The frontend is behind the `erp` profile, because it needs the `../hisba-erp` checkout:

```bash
docker compose --profile erp up -d --build
```

## Useful commands

```bash
docker compose ps                       # status / health
docker compose logs -f hisba-main       # follow one service
docker compose up -d --build hisba-ai   # rebuild one service after a code change
docker compose down                     # stop (data volumes are kept)
```

`docker compose down -v` also **deletes the database and Kafka volumes**.

## Port clashes

If a host port is already used (a local Postgres on 5432, another Kafka on 9092, ...),
change it in `.env` (`MAIN_DB_PORT`, `CRAWLER_DB_PORT`, `KAFKA_PORT`, ...). Only the
port on the host changes; containers keep talking to each other on the internal network.

## API keys

`GEMINI_API_KEY` / `ANTHROPIC_API_KEY` go in `.env` only. Without a key hisba-ai still
runs; QR and manual checks work, photo checks don't.
