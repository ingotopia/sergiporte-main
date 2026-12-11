# Architecture

Simplified MVVM after the Flutter architecture guide
(<https://docs.flutter.dev/app-architecture/guide>), with `Provider` and
`ChangeNotifier`, and the offline-first pattern
(<https://docs.flutter.dev/app-architecture/design-patterns/offline-first>).
Everything the user needs is stored on the device; the network is only used for
map tiles and for opening external references.

> **Status.** Increment 1 implements `app/`, `core/theme/`, `core/animations/`
> and the animation widgets. The data, domain and view-model layers below are
> the design for the next increments.

## Layers

```mermaid
flowchart TB
  subgraph UI["ui/"]
    S["screens/ (Views)"]
    W["widgets/"]
    VM["viewmodels/ (ChangeNotifier)"]
  end
  subgraph DOMAIN["domain/"]
    G["gamification/ (pure Dart rules)"]
    SR["search normalisation"]
  end
  subgraph DATA["data/"]
    R["repositories/"]
    M["models/"]
    SV["services/"]
  end
  subgraph PLATFORM["device"]
    DB[("SQLite (sqflite)")]
    FS[["app documents folder (photos)"]]
    GPS(["GPS (geolocator), on demand"])
    CAM(["camera and gallery (image_picker)"])
    PREF[["shared_preferences"]]
    ASSETS[["assets/data/*.json, *.geojson"]]
  end
  S --> VM
  S --> W
  VM --> R
  VM --> G
  R --> SV
  R --> G
  R --> M
  SV --> DB
  SV --> FS
  SV --> GPS
  SV --> CAM
  SV --> PREF
  SV --> ASSETS
```

| Layer | Responsibility | Examples (planned names) |
|---|---|---|
| Views (`ui/screens`, `ui/widgets`) | Layout and interaction only; no business rule | `HomeScreen`, `DishDetailScreen`, `PassportStamp`, `SergiporteLoader` |
| ViewModels (`ui/viewmodels`) | Screen state, commands, loading, empty, error and offline states | `ExploreViewModel`, `ExperienceFormViewModel`, `PassportViewModel` |
| Repositories (`data/repositories`) | Single source of truth per data type; transactions | `CatalogueRepository`, `MunicipalityRepository`, `ExperienceRepository`, `PassportRepository`, `FavouritesRepository`, `ProfileRepository`, `ReferenceRepository` |
| Services (`data/services`) | Access to SQLite, files, camera, location, preferences, sharing and URLs | `DatabaseService`, `SeedImporter`, `PhotoStorageService`, `LocationService`, `PreferencesService`, `ShareService`, `ExternalLinkService` |
| Models (`data/models`) | Immutable entities with `fromMap`/`toMap` | `Dish`, `Municipality`, `Experience`, `RewardEvent` |
| Domain (`domain/`) | Rules that must be isolated and unit-tested | `RewardEngine`, `AchievementCriterion`, `LevelTable`, `CheckInValidator`, `normaliseForSearch` |

Rules of thumb:

* Widgets never call a repository or a service directly.
* Domain classes are pure Dart: no Flutter import, no I/O, so they are tested
  with plain unit tests.
* Repositories expose `Future`s and, where a screen must react to changes,
  notify through their view models; there is no global mutable state.
* `Provider` wires the object graph once in `SergiporteApp`; screens obtain
  their view model with `context.read`/`context.watch`.

## Directory structure

Current structure (Increment 1) on the left of each line, planned additions
marked with `+`:

```text
lib/
├── main.dart
├── app/                     app.dart, routes.dart          + shell (bottom navigation)
├── core/
│   ├── animations/          five_stars/, mosaic/, motion_tokens.dart
│   ├── theme/               app_colours.dart, app_typography.dart, app_theme.dart
│   ├── constants/           +
│   └── utils/               +
├── data/                    + models/, repositories/, services/
├── domain/                  + gamification/
└── ui/
    ├── screens/             splash/                        + home/, explore/, dish/, ...
    ├── viewmodels/          +
    └── widgets/             five_stars_symbol, sergiporte_loader, sergiporte_wordmark,
                             mosaic_pattern                 + the components of the brief, section 15
assets/
├── branding/  fonts/                                       + icons/, illustrations/, images/,
│                                                             stamps/, achievements/, data/
test/  (unit and widget)                                    + integration_test/
```

## Start-up

```mermaid
sequenceDiagram
  participant N as Native splash (red)
  participant A as main()
  participant S as AnimatedSplashScreen
  participant I as initialiseApp()
  participant H as First screen
  N->>A: engine ready
  A->>S: runApp, start the five-star introduction
  A->>I: open database, run migrations,<br/>import catalogue JSON if its version changed
  I-->>S: Future completes (or fails)
  S->>S: compress the rest of the intro (≤ 260 ms)<br/>or loop until ready
  S->>H: cross-fade; the symbol flies as a Hero
```

`initialiseApp()` in `lib/main.dart` is the single place where start-up work
runs. The splash waits for that `Future`, never for the animation; an error is
passed to `onFinished` so the first screen can show an error state instead of
hanging. On first run the first screen is the onboarding, then the shell.

## Recording an experience

The flow that touches most layers, and the one that must be atomic:

```mermaid
sequenceDiagram
  participant V as ExperienceFormScreen
  participant VM as ExperienceFormViewModel
  participant P as PhotoStorageService
  participant R as ExperienceRepository
  participant E as RewardEngine (domain)
  participant DB as SQLite
  V->>VM: save()
  VM->>P: copy picked photo to app storage (if any)
  P-->>VM: persistent path
  VM->>R: save(experience)
  R->>DB: BEGIN
  R->>DB: insert or update experience
  R->>DB: read progress snapshot
  R->>E: evaluate(snapshot, experience)
  E-->>R: reward events (rule, subject key, XP)
  R->>DB: insert events, ignoring ones already granted
  R->>DB: insert unlocked stamps, medals, challenge progress
  R->>DB: COMMIT
  R-->>VM: newly unlocked rewards
  VM-->>V: show the stamp or medal animation
```

Idempotency is enforced twice: by the engine, which only proposes rewards not
yet in the snapshot, and by the database, through `UNIQUE (rule, subject_key)`
on `reward_event` ([database_design.md](database_design.md),
[gamification.md](gamification.md)). If the photo copy succeeds and the
transaction fails, the copied file is deleted.

## Offline behaviour

| Feature | Offline | Notes |
|---|---|---|
| Catalogue, municipality pages, search, filters, references list | Yes | SQLite, seeded from bundled JSON |
| Favourites, profile, diary, photos, passport, rewards, challenges | Yes | SQLite and app documents folder |
| Municipal progress map | Yes | Bundled GeoJSON polygons drawn without tiles |
| Exploration map tiles | No | OpenStreetMap tiles, standard caching only, no bulk prefetch |
| Opening a reference's DOI or URL | No | `url_launcher`; the reference text itself is offline |
| Geographic check-in | Yes, if GPS has a fix | GPS needs no network, but the fix may be slow |

The UI shows distinct states for loading, empty, error and offline
(`EmptyState`, `ErrorState`, `OfflineBanner`). Data already stored is shown
at once instead of blocking the screen.

## Dependencies

Declared today: `flutter_native_splash` (dev). Planned, from the brief
(section 11.1), each to be checked on pub.dev for maintenance, licence and
compatibility with the Flutter version installed before it is added:
`provider`, `sqflite`, `path`, `path_provider`, `flutter_map`, `latlong2`,
`geolocator`, `image_picker`, `flutter_svg`, `shared_preferences`, `intl`,
`url_launcher`, `share_plus`, `flutter_launcher_icons`. No other library is
added without a recorded reason; animations stay on Flutter's own API.
