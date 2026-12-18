# Fullstack Shop

A small online shop built as a portfolio project: **ASP.NET Core 10 Web API** backend, **Astro + Vue** frontend.

> 🚧 Work in progress. See the roadmap in [`docs/GUIDE.md`](docs/GUIDE.md).

## Features (planned)

- Product catalogue with categories, search, filters and pagination
- Cart and checkout (fake payment, no real money)
- Customer accounts (register / login with JWT)
- Admin area: manage products and stock, see orders
- Security basics: role-based authorization, input validation, rate-limited login, CORS locked to the frontend

## Architecture

```
┌────────────────────┐   JSON over HTTPS   ┌──────────────────────────┐
│ web/  Astro + Vue  │ ──────────────────▶ │ api/  ASP.NET Core 10     │
│ static pages +     │                     │ Controllers · EF Core 10  │
│ Vue islands (cart) │ ◀────────────────── │ JWT auth · ProblemDetails │
└────────────────────┘                     └────────────┬─────────────┘
                                                        │
                                                 ┌──────▼──────┐
                                                 │ PostgreSQL  │
                                                 └─────────────┘
```

## Tech stack

| Part | Tech |
|---|---|
| Backend | C# 14, ASP.NET Core 10 (LTS), EF Core 10, xUnit |
| Frontend | Astro, Vue 3 (islands), TypeScript |
| Database | PostgreSQL (Docker), SQLite for tests |
| Tooling | Docker Compose, GitHub Actions |

## Run locally

```bash
docker compose up -d db          # PostgreSQL
cd api && dotnet run             # http://localhost:5106
cd web && npm install && npm run dev   # http://localhost:4321
```

Or with [just](https://github.com/casey/just): `just install`, then `just dev` starts all three. `just` lists every command.

## Learned from

- .NET Web API Zero to Hero (codewithmukesh): https://codewithmukesh.com/courses/dotnet-webapi-zero-to-hero/
- Astro tutorial: https://docs.astro.build/de/tutorial/0-introduction/
- ASP.NET Core docs: https://learn.microsoft.com/aspnet/core/?view=aspnetcore-10.0
- OWASP Top 10: https://owasp.org/www-project-top-ten/

## Design decisions

_Fill in as you go. This is the section interviewers ask about._

| Decision | Why |
|---|---|
| Controllers instead of Minimal APIs | |
| Price stored as `decimal` / integer cents | |
| JWT in memory + refresh token in HttpOnly cookie | |
