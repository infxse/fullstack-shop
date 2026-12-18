# Fullstack Shop

A small online shop, built twice over: as a **portfolio project** and as a **blueprint for learning new web stacks**.

The first implementation is an **ASP.NET Core** Web API with an **Astro + Vue** frontend.
All backends implement the same [API contract](docs/api-contract.md), so the frontend stays the same and the backend can be swapped.

> 🚧 Work in progress. Progress is tracked in [issues](../../issues) and [milestones](../../milestones), one milestone per phase.

## Features (planned)

- Product catalogue with categories, search, filters and pagination
- Cart and checkout (fake payment, no real money)
- Customer accounts (register / login with JWT)
- Admin area: manage products, stock and orders
- Security basics: server-side price calculation, role-based authorization, input validation, rate-limited login, CORS locked to the frontend

## Architecture

```
┌────────────────────┐                     ┌──────────────────────────┐
│ web/  Astro + Vue  │   JSON over HTTP    │ api/  ASP.NET Core        │
│ SSR pages +        │ ──────────────────▶ │ Controllers · EF Core     │
│ Vue islands (cart) │ ◀────────────────── │ JWT auth · ProblemDetails │
└────────────────────┘   docs/api-contract └────────────┬─────────────┘
        │ API_URL picks the backend                     │
        ▼                                        ┌──────▼──────┐
  api-django/, api-astro/, … (planned)           │ PostgreSQL  │
                                                 └─────────────┘
```

## Stacks

| Folder | Stack | Status |
|---|---|---|
| `web/` | Astro, Vue 3 islands, TypeScript | in progress |
| `api/` | C#, ASP.NET Core (.NET 11), EF Core, xUnit | in progress |
| `api-django/` | Python, Django, Django REST Framework | planned |
| `api-astro/` | Astro API endpoints (TypeScript backend) | planned |

Shared: PostgreSQL in Docker, Docker Compose, GitHub Actions.

## Getting started

**Prerequisites:** [.NET SDK](https://dotnet.microsoft.com/download), [Node.js](https://nodejs.org) (LTS), [Docker Desktop](https://www.docker.com/products/docker-desktop/), [just](https://github.com/casey/just) (optional).

```bash
cp .env.example .env     # database credentials for Docker Compose
just install             # dotnet restore + npm install
just dev                 # PostgreSQL + API (:5106) + Astro (:4321)
```

Then open http://localhost:4321. Run `just` to see every command (`stop`, `db-reset`, `db-shell`, `health`, …).

<details>
<summary>Without just</summary>

```bash
docker compose up -d db
cd api && dotnet watch run             # http://localhost:5106
cd web && npm install && npm run dev   # http://localhost:4321
```
</details>

## How this repo is used for learning

Every feature is a **GitHub issue**, grouped into one **milestone per phase** (see [`docs/GUIDE.md`](docs/GUIDE.md) for the roadmap). Each issue has:

- **Story + acceptance criteria**: what to build. Stack-neutral.
- **Learning goals, hints, docs**: how to learn it in this stack. No solutions.
- **"Kennst du aus Symfony/Django"**: maps new concepts to ones I already know.

Workflow per issue, same as at work: branch → small atomic commits → pull request with `Closes #N` → review → merge.

Labels: area (`api`, `web`, `infra`), stack (`dotnet`, `astro`, …), `learning` for crash courses.

## Using this repo as a blueprint for another stack

1. **Pick a folder and port** from the table in [`docs/api-contract.md`](docs/api-contract.md#ports-pro-backend), e.g. `api-django/` on 8000.
2. **Create a stack label** (e.g. `django`) and a crash-course issue like [#1](../../issues/1) for the language basics.
3. **Copy the API issues** of each phase: keep story + acceptance criteria, rewrite learning goals and hints for the new stack.
4. **Implement the contract** phase by phase. The existing `.http` requests and the frontend are your test suite.
5. **Point the frontend at it:** `API_URL=http://localhost:8000 npm run dev` in `web/`.
6. **Add `just` recipes** for the new backend and a row to the stacks table above.

The database schema is owned by each backend (its own migrations), so use a separate database name per backend.

## Docs

| File | Content |
|---|---|
| [`docs/api-contract.md`](docs/api-contract.md) | Endpoints, JSON shapes, status codes: the contract every backend implements |
| [`docs/GUIDE.md`](docs/GUIDE.md) | Roadmap: phases, goals, "done when" |
| [`docs/phase-0.md`](docs/phase-0.md) | Phase 0 notes: how Astro and .NET talk, with exercises |

## Design decisions

_Filled in as I go. This is the section interviewers ask about._

| Decision | Why |
|---|---|
| Contract first (`docs/api-contract.md`) | Frontend and backends stay independent; a second backend can be added without touching the frontend |
| Controllers instead of Minimal APIs | Familiar structure from Symfony; attribute routing, filters and conventions in one place |
| Astro fetches in the frontmatter (server-side) | The browser never talks to the API for catalogue pages: no CORS needed, API URL stays private |
| Price as `decimal`, never `double` | |
| JWT in memory + refresh token in HttpOnly cookie | |

## Learned from

- .NET Web API Zero to Hero (codewithmukesh): https://codewithmukesh.com/courses/dotnet-webapi-zero-to-hero/
- ASP.NET Core docs: https://learn.microsoft.com/aspnet/core/
- Astro tutorial: https://docs.astro.build/en/tutorial/0-introduction/
- OWASP Top 10: https://owasp.org/www-project-top-ten/
