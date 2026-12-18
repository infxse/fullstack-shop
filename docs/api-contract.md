# API-Vertrag

Sprachneutrale Beschreibung der Shop-API. **Jedes Backend** in diesem Repo (.NET, später Django, Astro, …)
setzt genau diesen Vertrag um. Das Frontend in `web/` kennt nur diesen Vertrag, nicht das Backend.
Backend wechseln = `API_URL` ändern.

Ändert sich der Vertrag, zuerst diese Datei anpassen, dann die Backends.

---

## Konventionen

| Thema | Regel |
|---|---|
| Basis-Pfad | `/api` |
| Format | JSON, Property-Namen in `camelCase` |
| Fehler | [ProblemDetails (RFC 9457)](https://www.rfc-editor.org/rfc/rfc9457): `application/problem+json` mit `type`, `title`, `status`, optional `detail` und `errors` (Validierung) |
| Geld | `price`, `unitPrice`, `total`: Zahl mit max. 2 Nachkommastellen, in EUR. **Nur Anzeige.** Gerechnet wird ausschließlich im Backend |
| Zeit | ISO 8601 in UTC, z. B. `"2026-12-18T14:30:00Z"` |
| IDs | Integer. Produkte sind im Frontend zusätzlich über `slug` adressierbar |
| Auth | `Authorization: Bearer <accessToken>`; Refresh Token nur als `HttpOnly`-Cookie |
| Listen | Paginierte Antworten haben immer die Form `Paged<T>` (siehe unten) |

### Gemeinsame Typen

```ts
type Paged<T> = {
  items: T[];
  page: number;        // ab 1
  pageSize: number;    // 1–50
  totalCount: number;
  totalPages: number;
};

type Category = { slug: string; name: string };

type ProductSummary = {
  id: number;
  slug: string;
  name: string;
  price: number;
  category: Category;
  inStock: boolean;          // Bestand selbst wird nicht verraten
  imageUrl: string | null;
};

type ProductDetail = ProductSummary & { description: string };

type OrderStatus = "Pending" | "Paid" | "Shipped" | "Cancelled";

type OrderItem = { productId: number; name: string; unitPrice: number; quantity: number };

type Order = {
  id: number;
  status: OrderStatus;
  createdAt: string;
  items: OrderItem[];
  total: number;
};
```

---

## Endpoints

Spalte **Phase** = in welcher Roadmap-Phase der Endpoint dazukommt.

### System

| Methode & Pfad | Auth | Antwort | Phase |
|---|---|---|---|
| `GET /api/health` | – | `200 { status: "Healthy", database: "Healthy" \| "Unhealthy" }` | 0/1 |

### Katalog

| Methode & Pfad | Auth | Antwort | Phase |
|---|---|---|---|
| `GET /api/categories` | – | `200 Category[]` | 1 |
| `GET /api/products` | – | `200 Paged<ProductSummary>`, nur aktive Produkte | 1 |
| `GET /api/products/{slug}` | – | `200 ProductDetail` · `404` wenn unbekannt oder inaktiv | 1 |

Query-Parameter für `GET /api/products`:

| Parameter | Typ | Default | Regel |
|---|---|---|---|
| `page` | int | 1 | ≥ 1, sonst `400` |
| `pageSize` | int | 12 | 1–50, sonst `400` |
| `category` | slug | – | unbekannt → leere Liste |
| `search` | string | – | Teilstring im Namen, ohne Groß-/Kleinschreibung |
| `sort` | `name` \| `price_asc` \| `price_desc` | `name` | anderer Wert → `400` |

### Auth

| Methode & Pfad | Auth | Body | Antwort | Phase |
|---|---|---|---|---|
| `POST /api/auth/register` | – | `{ email, password }` | `201` · `400` Validierung · `409` E-Mail vergeben | 4 |
| `POST /api/auth/login` | – | `{ email, password }` | `200 { accessToken, expiresIn }` + Refresh-Cookie · `401` · `429` zu viele Versuche | 4 |
| `POST /api/auth/refresh` | Cookie | – | `200 { accessToken, expiresIn }` · `401` | 4 |
| `POST /api/auth/logout` | Cookie | – | `204`, Cookie gelöscht | 4 |
| `GET /api/auth/me` | Bearer | – | `200 { email, roles: string[] }` · `401` | 4 |

Passwort-Regel: mindestens 10 Zeichen. `expiresIn` in Sekunden.

### Bestellungen (Rolle `Customer`)

| Methode & Pfad | Body / Header | Antwort | Phase |
|---|---|---|---|
| `POST /api/orders` | `{ items: [{ productId, quantity }] }`, Header `Idempotency-Key: <uuid>` | `201 Order` · `400` · `409` nicht genug Bestand · gleicher Key nochmal → dieselbe Bestellung | 5 |
| `GET /api/orders` | – | `200 Paged<Order>`, nur eigene | 5 |
| `GET /api/orders/{id}` | – | `200 Order` · `404` auch wenn sie einem anderen Kunden gehört | 5 |
| `POST /api/orders/{id}/pay` | `{ cardNumber }` (Fake: endet auf `0000` = abgelehnt) | `200 Order` (Status `Paid`) · `402` abgelehnt · `409` nicht `Pending` | 5 |

**Der Client schickt nie Preise.** Summe und `unitPrice` setzt das Backend aus der Datenbank.

### Admin (Rolle `Admin`)

| Methode & Pfad | Body | Antwort | Phase |
|---|---|---|---|
| `GET /api/admin/products` | – | `200 Paged<ProductSummary & { stock, isActive }>`, auch inaktive | 6 |
| `POST /api/admin/products` | `{ name, slug, description, price, stock, categorySlug }` | `201` · `400` · `409` Slug vergeben | 6 |
| `PUT /api/admin/products/{id}` | wie POST + `isActive` | `200` · `404` | 6 |
| `POST /api/admin/products/{id}/image` | `multipart/form-data`, Feld `file` | `200 { imageUrl }` · `400` Typ/Größe · `413` | 6 |
| `GET /api/admin/orders?status=` | – | `200 Paged<Order & { customerEmail }>` | 6 |
| `PATCH /api/admin/orders/{id}` | `{ status }` | `200` · `409` unerlaubter Statuswechsel | 6 |

Erlaubte Statuswechsel: `Pending → Paid | Cancelled`, `Paid → Shipped | Cancelled`.

Ohne Token → `401`, mit Token aber falscher Rolle → `403`.

---

## Ports pro Backend

| Backend | Ordner | Port |
|---|---|---|
| ASP.NET Core | `api/` | 5106 |
| Django (geplant) | `api-django/` | 8000 |
| Astro-Endpoints (geplant) | `api-astro/` | 4322 |

Frontend: `web/` auf 4321, liest `API_URL`.
