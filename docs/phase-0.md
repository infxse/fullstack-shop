# Phase 0 · Was geändert wurde und warum

Ergebnis von Phase 0: Die Astro-Seite fragt die .NET-API ab und zeigt deren Status an.
Damit ist die ganze Kette einmal durchgestochen: Browser → Astro → API → zurück.

---

## Das große Bild: Wie Astro und .NET reden

Astro und .NET sind **zwei getrennte Programme**. Sie teilen keinen Code, keine Typen, keine Sprache.
Sie tauschen nur **HTTP-Requests und JSON** aus.

```
 Browser                  Astro-Server (Node, :4321)              .NET API (:5106)
    │                              │                                     │
    │ 1. GET /                     │                                     │
    │ ───────────────────────────▶ │                                     │
    │                              │ 2. führt den Frontmatter aus:       │
    │                              │    fetch("…:5106/api/health")       │
    │                              │ ──────────────────────────────────▶ │ 3. Routing: /api/health
    │                              │                                     │    → HealthController.Get()
    │                              │ 4. 200 OK  {"status":"Healthy"}     │
    │                              │ ◀────────────────────────────────── │
    │                              │ 5. res.json() → in HTML einsetzen   │
    │ 6. fertiges HTML             │                                     │
    │ ◀─────────────────────────── │                                     │
```

Merke: **Der Browser spricht in diesem Setup nie mit der API.** Nur der Astro-Server tut das.

---

## Änderung 1 · Astro-Projekt eine Ebene hochgezogen

`web/technological-tower/*` → `web/`

**Warum:** `npm create astro` hat einen Unterordner angelegt. Die README sagt aber `cd web && npm run dev`.
`npm` sucht die `package.json` im aktuellen Ordner. Lag sie eine Ebene tiefer, hat der Befehl nicht funktioniert.

**Wie:** Mit `git mv` statt einfach verschieben. Dann erkennt Git die Dateien als *umbenannt* (`R` in `git status`)
und behält ihre Historie, statt „gelöscht + neu“ zu sehen.

**Gelernt:** Den Projekt-Root definiert die `package.json` (bei .NET die `.csproj`). Befehle wie `npm run dev` oder `dotnet run`
gelten immer für den Ordner, in dem diese Datei liegt.

---

## Änderung 2 · Controller statt Minimal API

Dateien: `api/Program.cs`, `api/Controllers/HealthController.cs`, `api/api.http`

### `Program.cs` hat zwei Phasen

```csharp
var builder = WebApplication.CreateBuilder(args);

// ── Phase 1: Services registrieren (Dependency Injection) ──
builder.Services.AddOpenApi();
builder.Services.AddControllers();   // NEU: "Ich will Controller benutzen"

var app = builder.Build();           // ← ab hier ist der DI-Container fertig, keine neuen Services mehr

// ── Phase 2: Request-Pipeline (Middleware + Routen) ──
if (app.Environment.IsDevelopment())
{
    app.MapOpenApi();
}
app.MapControllers();                // NEU: "Hänge die Routen aller Controller ein"

app.Run();
```

- `AddControllers()` **registriert** die nötigen Klassen (Model Binding, JSON-Serializer, …) im DI-Container.
- `MapControllers()` **sucht** alle Klassen mit `[ApiController]` und macht deren `[Route]`s erreichbar.
- Ein Teil fehlt? Dann gibt's entweder einen Fehler beim Start (`Add` fehlt) oder einfach `404` (`Map` fehlt).

### Der Controller

```csharp
[ApiController]                      // API-Konventionen: automatisch 400 bei ungültigen Eingaben, JSON-Body-Binding
[Route("api/[controller]")]          // [controller] = Klassenname ohne "Controller" → "api/health"
public class HealthController : ControllerBase
{
    [HttpGet]                        // GET auf die Route der Klasse → GET /api/health
    public IActionResult Get()
    {
        return Ok(new { status = "Healthy" });   // 200 + JSON: {"status":"Healthy"}
    }
}
```

| Teil | Bedeutung |
|---|---|
| `public class` | C# ist case-sensitive. `Public Class` ist VB.NET und war der Compile-Fehler. |
| `ControllerBase` | Basis für APIs. `Controller` erbt davon und fügt Razor-Views hinzu, die eine JSON-API nicht braucht. |
| `IActionResult` | „Irgendeine HTTP-Antwort“. Erlaubt `Ok()`, `NotFound()`, `BadRequest()`, `StatusCode(…)`. |
| `new { status = … }` | Anonymes Objekt. Wird automatisch zu JSON serialisiert (Property-Namen in camelCase). |

**Warum JSON statt `Ok("Healthy")`?** Ein String wird als `text/plain` geschickt. Ein Objekt wird zu JSON,
und JSON kannst du später erweitern (`{"status":"Healthy","db":"ok"}`), ohne das Frontend zu brechen.

---

## Änderung 3 · Astro zeigt den API-Status

Datei: `web/src/pages/index.astro`

```astro
---
// Alles zwischen den --- läuft auf dem SERVER (Node), nie im Browser.
const apiUrl = import.meta.env.API_URL ?? 'http://localhost:5106';

let status: string;
try {
	const res = await fetch(`${apiUrl}/api/health`);
	if (!res.ok) throw new Error(`HTTP ${res.status}`);     // 4xx/5xx sind KEIN fetch-Fehler, selbst prüfen!
	const data: { status: string } = await res.json();
	status = data.status;
} catch (err) {
	status = `API unreachable (${err instanceof Error ? err.message : err})`;
}
---
<p>API health: <strong>{status}</strong></p>
```

### Die vier wichtigsten Punkte

1. **Frontmatter = Server.** Der `fetch` passiert auf dem Astro-Server. Der Browser bekommt nur fertiges HTML.
2. **Deshalb braucht es (noch) kein CORS.** CORS ist eine Regel des *Browsers*: Darf JavaScript von `localhost:4321`
   eine andere Origin (`localhost:5106`) abfragen? Server-zu-Server-Requests betrifft das nicht.
   Ab Phase 3 (Vue-Warenkorb im Browser) brauchst du es.
3. **Der Vertrag.** `{ status: string }` in TypeScript muss zu `new { status = … }` in C# passen.
   Benennst du in C# um, bricht das Frontend, und kein Compiler warnt dich. Deshalb DTOs in Phase 1.
4. **`fetch` wirft nur bei Netzwerkfehlern.** API aus → Exception. API antwortet mit `500` → **keine** Exception,
   nur `res.ok === false`. Darum die extra Prüfung.

### Dev vs. Build: wann läuft der Frontmatter?

| Befehl | Frontmatter läuft … | Folge |
|---|---|---|
| `npm run dev` | bei **jedem** Request | Status ist immer aktuell |
| `npm run build` | **einmal** beim Bauen | Status ist im HTML eingefroren |

Das ist die SSR-vs-Build-Time-Frage aus Phase 2. Für einen Shop mit wechselndem Lagerbestand wichtig!

### `import.meta.env.API_URL`

Umgebungsvariablen **ohne** `PUBLIC_`-Prefix sind in Astro nur auf dem Server sichtbar und landen nie im Browser.
Lokal greift der Fallback `http://localhost:5106`, beim Deployen setzt du `API_URL` auf die echte Adresse.

---

## Änderung 4 · README-Port korrigiert

Die API läuft laut `api/Properties/launchSettings.json` auf **5106**, die README sagte 5000.

---

## Übungen

Mach sie der Reihe nach. Jede dauert 5–15 Minuten. Lösungen sind eingeklappt, erst selbst probieren!

### Übung 1 · Den Vertrag erweitern

Die API soll zusätzlich die aktuelle Serverzeit zurückgeben: `{"status":"Healthy","time":"2026-12-18T…"}`.
Zeig die Zeit auf der Astro-Seite unter dem Status an.

*Hinweis:* `DateTime.UtcNow`. Du musst **beide** Seiten ändern. Was passiert, wenn du nur die C#-Seite änderst?

<details>
<summary>Lösung</summary>

```csharp
return Ok(new { status = "Healthy", time = DateTime.UtcNow });
```

```astro
let time = '';
// im try-Block:
const data: { status: string; time: string } = await res.json();
status = data.status;
time = data.time;   // DateTime kommt als ISO-8601-String an, nicht als Date
```

```astro
<p>Serverzeit: {time}</p>
```

Nur C# geändert: Nichts bricht, das Frontend ignoriert das neue Feld. **Felder hinzufügen ist sicher,
umbenennen oder entfernen nicht.** Das ist die Grundregel für API-Versionierung.
</details>

### Übung 2 · Zweiter Endpoint im selben Controller

Füge `GET /api/health/version` hinzu, der `{"version":"0.1.0"}` zurückgibt. Teste ihn in `api/api.http`.

*Hinweis:* `[HttpGet]` kann ein Routen-Template als Argument nehmen, das an die Klassen-Route angehängt wird.

<details>
<summary>Lösung</summary>

```csharp
[HttpGet("version")]          // "api/health" + "/" + "version"
public IActionResult GetVersion()
{
    return Ok(new { version = "0.1.0" });
}
```

```http
###
GET {{api_HostAddress}}/api/health/version
Accept: application/json
```
</details>

### Übung 3 · Den Fehlerfall provozieren

Lass `Get()` vorübergehend `503 Service Unavailable` zurückgeben. Was zeigt die Astro-Seite?
Und was würde sie zeigen, wenn die Zeile `if (!res.ok) throw …` fehlen würde?

<details>
<summary>Lösung</summary>

```csharp
return StatusCode(503, new { status = "Degraded" });
```

Mit der Prüfung: `API unreachable (HTTP 503)`.
Ohne die Prüfung: `Degraded`. `fetch` wirft bei 503 nicht, der Body wird ganz normal gelesen.
Das kann gewollt sein, ist aber ein klassischer Bug, wenn man es nicht weiß. Danach wieder auf `Ok(...)` zurücksetzen!
</details>

### Übung 4 · Dev vs. Build selbst erleben

1. API starten, dann `cd web && npm run build && npm run preview`, Seite öffnen → `Healthy`
2. API stoppen (`Ctrl+C`), Seite neu laden. Was steht da?
3. Dasselbe mit `npm run dev`. Was ist anders, und warum?

<details>
<summary>Lösung</summary>

Bei `build` + `preview` steht weiterhin `Healthy`: Der Frontmatter lief nur einmal beim Build,
`preview` liefert nur die fertige HTML-Datei aus `dist/` aus.
Bei `dev` läuft der Frontmatter bei jedem Reload → `API unreachable (fetch failed)`.

Für einen Shop heißt das: Ein statischer Build zeigt Lagerbestände vom Zeitpunkt des Builds.
Lösung kommt in Phase 2: On-demand Rendering (SSR).
</details>

### Übung 5 · Was passiert, wenn … (nur nachdenken, dann ausprobieren)

a) Du kommentierst `app.MapControllers();` aus.
b) Du kommentierst `builder.Services.AddControllers();` aus (aber `MapControllers` bleibt).
c) Du änderst `[Route("api/[controller]")]` zu `[Route("[controller]")]`.

<details>
<summary>Lösung</summary>

a) API startet, aber `GET /api/health` → `404 Not Found`. Keine Routen eingehängt.
b) API startet **nicht**: `InvalidOperationException`, die nötigen Services fehlen. `Map` braucht, was `Add` registriert.
c) Endpoint ist jetzt unter `/health` statt `/api/health`. Die Astro-Seite zeigt `API unreachable (HTTP 404)`.
</details>

### Bonus · Aufräumen

`web/src/components/Welcome.astro` und `web/src/assets/` werden nicht mehr benutzt. Löschen und prüfen, dass
`npm run build` noch durchläuft. Eigener Commit: `chore: remove astro starter template`.

---

## Verständnisfragen (Interview-Niveau)

- Was ist der Unterschied zwischen `builder.Services.Add…` und `app.Map…/app.Use…`?
- Warum braucht der Health-Check kein CORS, der Warenkorb in Phase 3 aber schon?
- Was ist ein API-Vertrag, und warum sind „Felder hinzufügen“ und „Felder umbenennen“ unterschiedlich riskant?
- Wann läuft Code im Astro-Frontmatter, und wann läuft Code in einem `<script>`-Tag?
