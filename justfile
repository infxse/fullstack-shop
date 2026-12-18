# Fullstack Shop: lokale Entwicklung. `just` ohne Argument listet alle Befehle.

# Liest .env (POSTGRES_USER, …) für db-shell; fehlt die Datei, passiert nichts.
set dotenv-load

# Windows hat kein `sh`: dort laufen die Rezepte in PowerShell 7
set windows-shell := ["pwsh", "-NoLogo", "-NoProfile", "-Command"]

api_url := "http://localhost:5106"

# Alle Befehle anzeigen
default:
    @just --list --unsorted

# --- Starten -----------------------------------------------------------

# DB + API + Astro zusammen starten (Ctrl+C beendet API und Astro)
[parallel]
dev: db api web

# Nur PostgreSQL starten (läuft im Hintergrund weiter)
db:
    docker compose up -d db

# Nur die API starten, mit Neustart bei Code-Änderungen
api:
    cd api && dotnet watch run --launch-profile http

# Nur Astro starten
web:
    cd web && npm run dev

# --- Stoppen & Zurücksetzen -------------------------------------------

# Datenbank-Container stoppen (Daten bleiben erhalten)
stop:
    docker compose stop

# ACHTUNG: löscht alle DB-Daten (Volume) und startet eine leere DB
db-reset:
    docker compose down -v
    docker compose up -d db

# --- Nützliches --------------------------------------------------------

# Abhängigkeiten installieren (nach clone oder pull)
install:
    cd api && dotnet restore
    cd web && npm install

# Beides bauen: findet Compile-Fehler ohne zu starten
build:
    cd api && dotnet build
    cd web && npm run build

# Health-Check der laufenden API abfragen
health:
    @curl -s {{api_url}}/api/health && echo || echo "API nicht erreichbar. Läuft 'just api'?"

# Logs der Datenbank live anzeigen
db-logs:
    docker compose logs -f db

# psql-Konsole in der Datenbank öffnen (braucht .env, siehe Issue #2)
db-shell:
    docker exec -it fullstack-shop-db psql -U {{env('POSTGRES_USER')}} -d {{env('POSTGRES_DB')}}
