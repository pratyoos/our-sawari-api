# our-sawari-api

Backend for **Our Sawari**: rides, shared rides, food and parcels in one app. Built with Go and PostgreSQL, using plain SQL and no ORM.

> **Status:** 🚧 In development. Unchecked items in the roadmap are planned, not built.

## Features

- Private and shared rides
- Food ordering with a restaurant dashboard API
- Parcel delivery with a receiver code and photo proof
- Automatic matching with nearby couriers
- Live tracking and chat
- Phone calls through `tel:` links
- Cash and mock wallet payments, plus ratings

## Tech stack

| Area | Choice |
|---|---|
| Language | Go 1.27, standard `net/http` |
| Database | PostgreSQL 18 + PostGIS |
| Data access | `pgx` with hand-written SQL |
| Migrations | goose |
| Scheduled jobs | River |
| Events | RabbitMQ |
| Cache and live locations | Valkey |
| Images | Cloudinary |
| Real-time | WebSocket |

## Architecture

```mermaid
flowchart LR
  C[Clients] --> G[gateway]
  G --> I[identity]
  G --> D[dispatch]
  G --> F[food]
  G --> M[comms]
  F <-->|events| MQ[RabbitMQ]
  D <-->|events| MQ
  MQ --> M
```

Microservices in a single repository. Each service is its own program and container.

| Service | Owns |
|---|---|
| `gateway` | Single entry point, routing, token checks, rate limits |
| `identity` | Users, login, tokens |
| `dispatch` | Couriers, jobs, matching, rides, parcels, payments, ratings |
| `food` | Restaurants, menus, orders |
| `comms` | Chat, WebSocket connections, notifications |

**Service rules**
- Each service has its own PostgreSQL schema and database user. No service reads another's tables, and there are no foreign keys across services.
- Use HTTP when an answer is needed now, and RabbitMQ events for everything else. For example, `order.accepted` from `food` makes `dispatch` create a delivery job.
- Each publisher has its own outbox, and each consumer ignores duplicates.
- Each service checks permissions on its own data.

## Project structure

```text
services/
  gateway/
  identity/
    cmd/  internal/  migrations/  Dockerfile
  dispatch/
  food/
  comms/
pkg/                 shared plumbing only: config, logging, auth, rabbit
test/                end-to-end tests
docker-compose.yml
Makefile
go.mod
```

Keep business logic out of `pkg/`, or the services become tightly coupled.

## Getting started

**Requirements:** Go 1.27, Docker, goose, the River CLI and a Cloudinary account.

```bash
git clone https://github.com/<your-username>/our-sawari-api.git
cd our-sawari-api
cp .env.example .env        # fill in your values
make migrate                # migrates every service's schema
docker compose up -d --build
```

The API is reached only through the gateway.

## Configuration

| Variable | Purpose |
|---|---|
| `<SERVICE>_DATABASE_URL` | One database connection per service |
| `VALKEY_ADDR` | Valkey address |
| `RABBITMQ_URL` | RabbitMQ connection |
| `JWT_SECRET` | Signs access tokens (32+ random bytes) |
| `CLOUDINARY_URL` | Image uploads |

Never commit `.env`.

## API overview

Base path: `/api/v1`

| Area | Main routes |
|---|---|
| Auth | `/auth/register`, `/auth/login`, `/auth/refresh` |
| Couriers | `/couriers/me`, `/couriers/me/location` |
| Jobs | `/jobs`, `/jobs/:id/accept`, `/jobs/:id/complete` |
| Rides | `/rides`, `/shared-rides` |
| Food | `/restaurants`, `/food-orders`, `/merchant/orders` |
| Parcels | `/parcels`, `/track/:token` |
| Chat | `/jobs/:id/messages` |
| Admin | `/admin/couriers`, `/admin/stats` |

## Design decisions

- **One job model:** all services share the same matching engine.
- **No double assignment:** row locks and unique indexes stop two couriers taking one job.
- **Safe retries:** idempotency keys prevent duplicate orders.
- **No lost events:** events are saved in an outbox table with the data, then published.
- **Cache is never the authority:** money and assignments are read from PostgreSQL.

## Testing

```bash
go test -race ./...
```

Integration tests need Docker.

## Roadmap

- [ ] Gateway and identity
- [ ] Dispatch: private rides and matching
- [ ] Parcels and first deployment
- [ ] RabbitMQ events and food service
- [ ] Comms: live tracking and chat
- [ ] Caching and load tests
- [ ] Shared rides
- [ ] Monitoring and request tracing

## Known limitations

- `tel:` links show real phone numbers to the other person.
- Payments are simulated.
- No mobile app; this repo is the backend only.
