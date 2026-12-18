# Lokale Umgebung auf macOS

## 1. Tools installieren

Mit [Homebrew](https://brew.sh):

```bash
brew install --cask docker      # Docker Desktop, danach einmal starten
brew install --cask dotnet-sdk
brew install node just
dotnet --list-sdks              # muss eine 11.x zeigen
```

Die API braucht das **.NET 11 SDK** (`net11.0` in der `.csproj`). Installiert Homebrew eine ältere
Version, das SDK von [dotnet.microsoft.com](https://dotnet.microsoft.com/download) holen, sonst
schlägt `dotnet restore` fehl.

## 2. `.env` anlegen

`docker-compose.yml` liest die DB-Zugangsdaten aus `.env` im Repo-Ordner. Ohne Passwort beendet sich
der Postgres-Container sofort.

```bash
cat > .env <<'EOF'
POSTGRES_USER=shop
POSTGRES_PASSWORD=shop
POSTGRES_DB=shop
EOF
```

Die Werte sind nur Beispiele für lokal. `.env` steht in `.gitignore` und wird nicht committet.

## 3. Installieren und starten

```bash
just install
just dev        # DB + API + Astro
```

Ohne `just` (API und Astro je in einem eigenen Terminal):

```bash
docker compose up -d db
cd api && dotnet watch run --launch-profile http
cd web && npm install && npm run dev
```

## 4. URLs

| Was | URL |
|---|---|
| Shop (Astro) | http://localhost:4321 |
| API Health-Check | http://localhost:5106/api/health |
| OpenAPI-Beschreibung (nur Development) | http://localhost:5106/openapi/v1.json |
| API über HTTPS (Profil `https`) | https://localhost:7086 |
| PostgreSQL (z. B. für DBeaver, TablePlus) | `localhost:5432`, Zugang aus `.env` |

## TODO: lokale Domains und Zertifikate

Statt `localhost:<port>` lokale Domainnamen benutzen, z. B. `shop.test` (Astro) und `api.shop.test`
(API), ggf. mit HTTPS über lokal vertrauenswürdige Zertifikate. Dann laufen CORS, Cookies
(`HttpOnly`, `Secure`) und Redirects lokal wie in Produktion.

## Probleme

- **`Another astro dev server is already running`**: Es läuft schon ein Server, einfach die angezeigte
  URL öffnen. Neu starten mit `npx astro dev stop` oder `npm run dev -- --force`.
- **Seite lädt nicht unter `127.0.0.1:4321`**: Astro lauscht nur auf `localhost` (IPv6 `::1`).
  `localhost` benutzen oder mit `npm run dev -- --host` starten.
