# Roadmap: Fullstack Shop

Das ist **dein** Projekt: kein Kurs zum Abtippen. Jede Phase hat ein Ziel, Aufgaben, Hinweise und ein „Fertig, wenn“.
Voraussetzung: Phase 1–2 aus `dotnet-webapi-learning` und Lektion 1–4 vom Astro-Tutorial.

Regeln für dich:
1. Ein Feature = ein Branch = ein Pull Request an dich selbst (übt den Workflow aus dem Job)
2. Jede Entscheidung, die du googeln musstest, kommt als Zeile in die README-Tabelle „Design decisions“
3. Erst wenn eine Phase „fertig“ ist, kommt die nächste. Lieber 4 Phasen sauber als 8 halb

---

## Phase 0 · Setup (1 Abend)

- [ ] Monorepo-Struktur: `api/`, `web/`, `docs/`, `docker-compose.yml`
- [ ] `dotnet new webapi` in `api/`, `npm create astro@latest` in `web/`
- [ ] PostgreSQL per Docker Compose
- [ ] `.gitignore` für beide Welten (`bin/`, `obj/`, `node_modules/`, `.env`)

**Fertig, wenn:** `docker compose up` + `dotnet run` + `npm run dev` laufen und die Astro-Seite einen Health-Check-Endpoint der API anzeigt.

## Phase 1 · Produktkatalog (API)

Entities: `Product` (Name, Slug, Beschreibung, Preis, Lagerbestand, aktiv), `Category`.

- [ ] EF-Core-Modell + Migration + Seed-Daten (20 Produkte, 4 Kategorien)
- [ ] `GET /api/products?category=&search=&page=&pageSize=&sort=`
- [ ] `GET /api/products/{slug}`
- [ ] Response-DTOs. **Keine** Entities direkt zurückgeben

**Hinweise:**
- Preis: `decimal` (nie `double`). **Frage:** Warum ist `0.1 + 0.2` bei `double` nicht `0.3`?
- `pageSize` begrenzen (max. 50). Sonst fragt jemand `pageSize=1000000` ab, und schon hast du einen DoS mit einer Zeile
- N+1: Lade die Kategorie mit `Include()` und schau ins SQL-Log

**Fertig, wenn:** Filter + Suche + Pagination funktionieren und es eine `.http`-Datei gibt, mit der man alles ausprobieren kann.

## Phase 2 · Katalog im Frontend (Astro)

- [ ] Produktliste `/products` und Detailseite `/products/[slug]`
- [ ] Daten per `fetch` von der API (im Frontmatter = serverseitig)
- [ ] Layout, Header mit Kategorien, Footer
- [ ] Lade-, Leer- und Fehlerzustand (API down → freundliche Meldung statt weißer Seite)

**Hinweis:** Erst mal SSR oder Build-Time-Fetch. Was ist der Unterschied, und was passt zu einem Shop, dessen Lagerbestand sich ändert? Lies: https://docs.astro.build/en/guides/on-demand-rendering/

**Fertig, wenn:** Man kann durch Kategorien klicken, suchen und blättern, und die URL enthält die Filter (teilbar).

## Phase 3 · Warenkorb (Vue Island)

- [ ] `npx astro add vue`
- [ ] Vue-Komponente `AddToCart.vue` (`client:load`) und `CartBadge.vue` im Header
- [ ] Warenkorb-Zustand zwischen Islands teilen. Lies: https://docs.astro.build/en/recipes/sharing-state-islands/
- [ ] Warenkorb im `localStorage` (Gast), Mengen ändern, entfernen

**Security-Gedanke:** Der Preis im Warenkorb ist nur Anzeige. Beim Bestellen schickst du **nur Produkt-IDs und Mengen**, und die API rechnet den Preis neu aus. Sonst setzt jemand in den DevTools den Preis auf 0,01 €.

## Phase 4 · Accounts & Auth

- [ ] Registrierung + Login (ASP.NET Core Identity oder eigene Lösung mit `PasswordHasher`)
- [ ] JWT (kurzlebig) + Refresh Token im `HttpOnly; Secure; SameSite`-Cookie
- [ ] Rollen `Customer` und `Admin`
- [ ] Rate Limiting auf Login
- [ ] CORS: nur `http://localhost:4321` (dev) und deine Produktions-Domain

**Fragen, die du danach beantworten können solltest (typische Interviewfragen):**
- Warum das Token nicht einfach in `localStorage`? (XSS)
- Authentifizierung vs. Autorisierung?
- Was schützt CORS, und was nicht?

## Phase 5 · Checkout & Bestellungen

- [ ] `POST /api/orders`: Server berechnet Summe, prüft Lagerbestand, reduziert ihn
- [ ] Transaktion: Bestellung anlegen + Bestand reduzieren = alles oder nichts
- [ ] Concurrency: zwei Kunden kaufen gleichzeitig das letzte Stück → einer bekommt `409 Conflict`
- [ ] Fake-Payment-Schritt, Bestellbestätigung, „Meine Bestellungen“
- [ ] Idempotenz: Doppelklick auf „Bestellen“ darf keine zwei Bestellungen erzeugen (Idempotency-Key)

## Phase 6 · Admin

- [ ] Produkte anlegen/bearbeiten/deaktivieren (nur `Admin`)
- [ ] Bild-Upload. **Security:** Dateityp serverseitig prüfen, Größenlimit, eigenen Dateinamen vergeben, nicht unter `wwwroot` mit Originalnamen speichern
- [ ] Bestellübersicht mit Status

## Phase 7 · Qualität & Auslieferung

- [ ] xUnit: Preisberechnung, Lagerbestand-Logik
- [ ] Integrationstests mit `WebApplicationFactory` für Login + Bestellung
- [ ] GitHub Actions: Build + Tests bei jedem Push
- [ ] Dockerfile für die API
- [ ] Deploy (z. B. API auf einem kleinen VPS/Container-Host, Frontend auf Netlify)
- [ ] README: Screenshots, Live-Link, Design decisions ausgefüllt

---

## Für die Bewerbung

Was Recruiter und Entwickler in 2 Minuten sehen sollten:
1. README mit Screenshot + Live-Link ganz oben
2. Saubere Commit-Historie (keine „fix“, „asdf“)
3. Tests + grüner CI-Badge
4. Ausgefüllte „Design decisions“. Darüber redest du im Interview

## Später (optional, wenn du Lust hast)

- Dasselbe Frontend gegen ein **Symfony**- oder **Django**-Backend mit gleicher API laufen lassen. Zeigt, dass du API-Verträge verstehst
- Den Shop hinter deinen **C-Webserver** als Reverse Proxy hängen (dein Milestone 6) 😉
