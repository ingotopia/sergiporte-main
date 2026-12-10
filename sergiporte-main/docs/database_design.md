# Database design

SQLite through `sqflite`, local to the device. This is the design required by
the master brief (section 12) before any persistence code is written; nothing
here is implemented yet.

## Principles

* **IBGE code as the municipality key.** The seven-digit official code is the
  primary key of `municipality` and the reference for the GeoJSON polygons.
* **Many-to-many where the world is many-to-many.** A dish appears in many
  municipalities and categories; an establishment serves many dishes.
* **Every association with a source.** A dish–municipality link carries the
  reference that supports it; unsupported links are not imported.
* **Idempotent rewards.** `reward_event` is an append-only ledger with
  `UNIQUE (rule, subject_key)`; XP is the sum of the ledger, never a counter.
* **Files, not BLOBs.** Photos live in the app documents folder; the database
  stores relative paths.
* **Search without accents.** SQLite's `lower()` does not fold accents, so each
  searchable name has a `*_search` column filled by `normaliseForSearch()` in
  Dart (lower case, accents and cedilla removed).
* **Versioned seed.** The catalogue comes from `assets/data/*.json`; a
  `catalogue_version` in `app_meta` decides whether to re-import. Imports are
  upserts keyed by stable identifiers, so they never duplicate rows and never
  touch user data.
* **Migrations.** `PRAGMA user_version` holds the schema version; `onUpgrade`
  runs numbered migrations in order. `PRAGMA foreign_keys = ON` at every open.

## Entity-relationship model

```mermaid
erDiagram
  MUNICIPALITY ||--o{ DISH_MUNICIPALITY : has
  DISH ||--o{ DISH_MUNICIPALITY : "is found in"
  DISH ||--o{ DISH_CATEGORY : "belongs to"
  CATEGORY ||--o{ DISH_CATEGORY : groups
  MUNICIPALITY ||--o{ ESTABLISHMENT : hosts
  ESTABLISHMENT ||--o{ ESTABLISHMENT_DISH : serves
  DISH ||--o{ ESTABLISHMENT_DISH : "served at"
  DISH ||--o{ EXPERIENCE : "recorded in"
  MUNICIPALITY ||--o{ EXPERIENCE : "recorded in"
  ESTABLISHMENT ||--o{ EXPERIENCE : "recorded at"
  STAMP ||--o| UNLOCKED_STAMP : "unlocked as"
  EXPERIENCE ||--o{ UNLOCKED_STAMP : earned
  ACHIEVEMENT ||--o| UNLOCKED_ACHIEVEMENT : "unlocked as"
  CHALLENGE ||--o| CHALLENGE_PROGRESS : tracks
  EXPERIENCE ||--o{ REWARD_EVENT : triggers
  BIBLIOGRAPHIC_REFERENCE ||--o{ DISH_REFERENCE : supports
  DISH ||--o{ DISH_REFERENCE : cites
  BIBLIOGRAPHIC_REFERENCE ||--o{ MUNICIPALITY_REFERENCE : supports
  MUNICIPALITY ||--o{ MUNICIPALITY_REFERENCE : cites
  BIBLIOGRAPHIC_REFERENCE ||--o{ DISH_MUNICIPALITY : "evidences"

  USER_PROFILE {
    int id PK
    text nickname
  }
  FAVOURITE {
    text entity_type PK
    text entity_id PK
  }
  MUNICIPALITY {
    int ibge_code PK
    text name
    text content_status
  }
  DISH {
    text id PK
    text name
    text regional_scope
    text content_status
  }
  EXPERIENCE {
    int id PK
    text dish_id FK
    int municipality_code FK
    text establishment_id FK
    text kind
    text occurred_at
  }
  REWARD_EVENT {
    int id PK
    text rule
    text subject_key
    int xp
  }
```

The twenty entities of the brief map to twenty tables; `app_meta` is an extra
technical table for versions.

## Relational model

Types are SQLite affinities. Dates are ISO 8601 text in local time; booleans
are `INTEGER` 0/1 with a `CHECK`. Identifiers of catalogue rows are stable
slugs (`pirao-de-pitu`), so seeds and rewards can refer to them across
versions.

### Catalogue (read-only for the user, seeded from JSON)

| Table | Columns | Keys and constraints |
|---|---|---|
| `municipality` | `ibge_code INTEGER`, `name TEXT NOT NULL`, `name_search TEXT NOT NULL`, `latitude REAL`, `longitude REAL`, `territory TEXT`, `summary TEXT`, `history TEXT`, `culture TEXT`, `gastronomy TEXT`, `image_path TEXT`, `image_credit TEXT`, `content_status TEXT NOT NULL DEFAULT 'pending'` | PK `ibge_code`; `UNIQUE (name)`; `CHECK (ibge_code BETWEEN 2800000 AND 2899999)`; `CHECK (content_status IN ('pending','published'))` |
| `dish` | `id TEXT`, `name TEXT NOT NULL`, `name_search TEXT NOT NULL`, `summary TEXT NOT NULL`, `history TEXT`, `ingredients TEXT`, `preparation TEXT`, `allergen_note TEXT`, `regional_scope TEXT NOT NULL`, `image_path TEXT`, `image_credit TEXT`, `image_licence TEXT`, `content_status TEXT NOT NULL` | PK `id`; `CHECK (regional_scope IN ('characteristic','shared','unknown'))`; index on `name_search` |
| `category` | `id TEXT`, `name TEXT NOT NULL`, `description TEXT`, `sort_order INTEGER NOT NULL` | PK `id`; `UNIQUE (name)` |
| `dish_category` | `dish_id TEXT`, `category_id TEXT` | PK (`dish_id`, `category_id`); FKs `ON DELETE CASCADE`; index on `category_id` |
| `dish_municipality` | `dish_id TEXT`, `municipality_code INTEGER`, `relation_note TEXT`, `reference_id TEXT NOT NULL` | PK (`dish_id`, `municipality_code`); FKs to `dish`, `municipality`, `bibliographic_reference`; index on `municipality_code` |
| `establishment` | `id TEXT`, `name TEXT NOT NULL`, `name_search TEXT NOT NULL`, `municipality_code INTEGER NOT NULL`, `kind TEXT NOT NULL`, `address TEXT`, `latitude REAL`, `longitude REAL`, `verified_on TEXT`, `verification_note TEXT`, `is_demo INTEGER NOT NULL DEFAULT 0` | PK `id`; FK `municipality_code`; `CHECK (kind IN ('restaurant','market','street_market','traditional','producer','other'))`; `CHECK (is_demo IN (0,1))`; index on `municipality_code` |
| `establishment_dish` | `establishment_id TEXT`, `dish_id TEXT`, `verified_on TEXT NOT NULL` | PK (`establishment_id`, `dish_id`); FKs `ON DELETE CASCADE` |
| `bibliographic_reference` | `id TEXT`, `authors TEXT NOT NULL`, `title TEXT NOT NULL`, `year INTEGER`, `venue TEXT`, `doi TEXT`, `url TEXT`, `source_type TEXT NOT NULL`, `accessed_on TEXT`, `note TEXT` | PK `id`; `UNIQUE (doi)` (SQLite allows several NULLs); `CHECK (source_type IN ('peer_reviewed_article','institutional_document','book','academic_work','other'))` |
| `dish_reference` | `dish_id TEXT`, `reference_id TEXT`, `locator TEXT` (pages or section) | PK (`dish_id`, `reference_id`) |
| `municipality_reference` | `municipality_code INTEGER`, `reference_id TEXT`, `locator TEXT` | PK (`municipality_code`, `reference_id`) |
| `stamp` | `id TEXT`, `kind TEXT NOT NULL`, `subject_id TEXT NOT NULL`, `title TEXT NOT NULL`, `artwork TEXT` | PK `id`; `UNIQUE (kind, subject_id)`; `CHECK (kind IN ('dish','municipality','geo'))`; generated at import, one per dish, municipality and verified establishment |
| `achievement` | `id TEXT`, `name TEXT NOT NULL`, `description TEXT NOT NULL`, `criterion TEXT NOT NULL` (JSON), `artwork TEXT`, `sort_order INTEGER` | PK `id` |
| `challenge` | `id TEXT`, `title TEXT NOT NULL`, `description TEXT NOT NULL`, `criterion TEXT NOT NULL` (JSON), `reward_xp INTEGER NOT NULL DEFAULT 50`, `available_from TEXT`, `available_until TEXT`, `sort_order INTEGER` | PK `id`; `CHECK (reward_xp >= 0)` |

### User data (never touched by a catalogue import)

| Table | Columns | Keys and constraints |
|---|---|---|
| `user_profile` | `id INTEGER`, `nickname TEXT NOT NULL`, `photo_path TEXT`, `created_at TEXT NOT NULL`, `updated_at TEXT NOT NULL` | PK `id`; `CHECK (id = 1)` (one local profile) |
| `experience` | `id INTEGER`, `dish_id TEXT`, `municipality_code INTEGER`, `establishment_id TEXT`, `occurred_at TEXT NOT NULL`, `photo_path TEXT`, `rating INTEGER`, `note TEXT`, `kind TEXT NOT NULL`, `checkin_distance_m REAL`, `checkin_accuracy_m REAL`, `checkin_at TEXT`, `created_at TEXT NOT NULL`, `updated_at TEXT NOT NULL` | PK `id` (autoincrement); FKs `ON DELETE RESTRICT`; `CHECK (dish_id IS NOT NULL OR municipality_code IS NOT NULL)`; `CHECK (rating BETWEEN 1 AND 5)`; `CHECK (kind IN ('free','geo_checkin'))`; `CHECK (kind = 'free' OR (establishment_id IS NOT NULL AND checkin_distance_m IS NOT NULL))`; indexes on `dish_id`, `municipality_code`, `occurred_at` |
| `favourite` | `entity_type TEXT`, `entity_id TEXT`, `created_at TEXT NOT NULL` | PK (`entity_type`, `entity_id`); `CHECK (entity_type IN ('dish','municipality','establishment'))` |
| `unlocked_stamp` | `stamp_id TEXT`, `unlocked_at TEXT NOT NULL`, `experience_id INTEGER` | PK `stamp_id`; FK `experience_id ON DELETE SET NULL` |
| `unlocked_achievement` | `achievement_id TEXT`, `unlocked_at TEXT NOT NULL` | PK `achievement_id` |
| `challenge_progress` | `challenge_id TEXT`, `progress INTEGER NOT NULL`, `target INTEGER NOT NULL`, `completed_at TEXT` | PK `challenge_id`; `CHECK (progress BETWEEN 0 AND target)` |
| `reward_event` | `id INTEGER`, `rule TEXT NOT NULL`, `subject_key TEXT NOT NULL`, `xp INTEGER NOT NULL`, `experience_id INTEGER`, `created_at TEXT NOT NULL` | PK `id`; **`UNIQUE (rule, subject_key)`**; `CHECK (xp >= 0)`; FK `experience_id ON DELETE SET NULL` |

### Technical

| Table | Columns | Purpose |
|---|---|---|
| `app_meta` | `key TEXT PRIMARY KEY`, `value TEXT NOT NULL` | `catalogue_version`, date of the last import |

Primary keys make `unlocked_stamp`, `unlocked_achievement` and
`challenge_progress` unique by construction: a stamp, a medal or a challenge
can be unlocked once. Catalogue foreign keys from user tables use
`ON DELETE RESTRICT`, so a future seed cannot silently orphan a diary entry; a
dish withdrawn from the catalogue is marked unpublished instead of deleted.

`user_profile` and `favourite` have no foreign key to each other: there is
one local profile, so every favourite belongs to it.

## Proposed additions (need the author's approval)

The entity list of the brief has no place for two things that other sections
require: festivities (dish page "festividades relacionadas", the Explore
section *Tradições e festividades*, the June-festivals challenge) and
ingredients as filterable values (Explore filters by ingredient; the
*Mangabeiro* medal and the cassava challenge). Five small tables would cover
them:

| Table | Columns | Keys |
|---|---|---|
| `festivity` | `id TEXT`, `name TEXT NOT NULL`, `name_search TEXT NOT NULL`, `description TEXT`, `period TEXT`, `content_status TEXT NOT NULL` | PK `id` |
| `festivity_municipality` | `festivity_id TEXT`, `municipality_code INTEGER` | PK (both) |
| `dish_festivity` | `dish_id TEXT`, `festivity_id TEXT`, `reference_id TEXT NOT NULL` | PK (`dish_id`, `festivity_id`) |
| `festivity_reference` | `festivity_id TEXT`, `reference_id TEXT`, `locator TEXT` | PK (`festivity_id`, `reference_id`) |
| `dish_ingredient` | `dish_id TEXT`, `ingredient TEXT NOT NULL`, `ingredient_search TEXT NOT NULL` | PK (`dish_id`, `ingredient_search`); index on `ingredient_search` |

Without them, festivities would be free text inside `dish.history` and the
ingredient filter would be a text search, which cannot drive a medal reliably.

## Seed files

| File | Content | Source rule |
|---|---|---|
| `assets/data/municipalities.json` | 75 rows: IBGE code, name, seat coordinates | IBGE ([content_sources.md](content_sources.md)) |
| `assets/data/municipalities.geojson` | 75 polygons in WGS84, simplified for the phone | IBGE municipal mesh, converted and simplified with the conversion recorded |
| `assets/data/dishes.json` | dishes with categories, municipalities and reference ids | every field traceable |
| `assets/data/establishments.json` | verified establishments only | verification date and method per row |
| `assets/data/achievements.json`, `challenges.json` | rules as data ([gamification.md](gamification.md)) | |
| `assets/data/references.json` | bibliographic references | [references.md](references.md) |

Demonstration data, if needed for screenshots or tests, lives in
`test/fixtures/` or a separate `assets/demo/` folder loaded only in a debug
build, and every demo row has `is_demo = 1` and a visible "fictício" label.

## Transactions

* Saving, editing or deleting an experience and updating rewards run in one
  `db.transaction`.
* A catalogue import runs in one transaction and only commits with a new
  `catalogue_version`.
* "Apagar meus dados" (privacy) deletes all user tables in one transaction and
  then the photo files.
