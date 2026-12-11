# Roadmap: what remains

What is left to complete the project as the master brief defines it. The MVP
(priority 1) comes first; nothing of priority 2 should start while the MVP is
unstable (brief, section 18).

## Where the project stands

Updated on 2026-12-10, for the presentation version.

| Stage (brief, section 19) | Status | Evidence |
|---|---|---|
| 1. Planning | done | requirements, architecture, data model, rules and navigation (`docs/`) |
| 2. Visual identity | mostly done | palette, symbol, mosaic, typefaces, animation language, splash, app icon; missing: final display face, colour roles, logo lockups |
| 3. Prototyping | done in code | 17 working screens |
| 4. Modelling and persistence | done | SQLite schema, migrations, versioned seed import ([database_design.md](database_design.md)) |
| 5. Gastronomic and cultural guide | done, small catalogue | 36 dishes, 3 festivities, 11 municipalities (ten largest cities and Indiaroba), five with text |
| 6. Food diary | done | create, edit, delete, photo |
| 7. Passport | done | XP, levels, stamps, medals |
| 8. Maps | out of this version | |
| 9. Tests and audit | partly done | 94 automated tests passing; manual audit not done |
| 10. Delivery | in progress | presentation on 11 and 18 December 2026 |

## Step 0: run what exists

Done: `flutter analyze` clean and 94 tests passing locally (Flutter 3.50.2) and
on GitHub Actions, which also builds the APK. Still to do: run the simplified
version on a real phone with [roteiro_de_teste.md](roteiro_de_teste.md).

## Increments to the MVP

Increments 2 to 5 below are implemented (in a simplified form for the
presentation, see [change_log.md](change_log.md)); the table is kept as the
original plan.

Rough sizes, for planning only: **S** about a day, **M** a few days, **L** a
week or more of focused work.

| Increment | Contents | Requirements | Size | Done when |
|---|---|---|---|---|
| 2. Foundation | colour roles and spacing tokens; app shell with the five tabs; onboarding; SQLite schema, migrations and seed importer; the 75 municipalities with IBGE codes; `references.json`; Provider wiring | FR-01, FR-04, FR-09 (list), FR-17 | L | the app opens offline into the shell; the database is created and seeded; Municípios lists 75 entries |
| 3. Guide | Explore with four sections; accent-insensitive search; filters; dish and municipality pages with references; favourites; references section; first content batch (Lagarto and 5–10 dishes, fully sourced) | FR-06 to FR-10, FR-18, CT-01, CT-05 | L | a sourced dish can be found offline with and without accents and favourited |
| 4. Diary and profile | experience form, list, detail, edit, delete; camera and gallery with copy to app storage; local profile; privacy screen with "Apagar meus dados" | FR-11 to FR-13 | M–L | records and photos survive a restart; deletion removes the files |
| 5. Passport | rewards engine with tests; stamps and medals; stamp and medal animations wired; editorial home screen. XP, levels and challenges are priority 2 but share the same engine: add them here only once the rest of the MVP is stable | FR-05, FR-14 to FR-16 (FR-23 to FR-25) | L | no reward can be earned twice; the home screen shows real progress |
| 6. Identity completion | final display face (or confirm Lexend Exa); logo lockups in SVG; app icon; stamp and medal artwork | FR-02 | M | `flutter_launcher_icons` generates the icon; all variations in `assets/branding/` |
| 7. Audit and delivery | integration tests; TalkBack and 200% text; modest-device performance; `flutter build apk`; final docs and slides | Stages 9–10 | M | acceptance criteria in [requirements.md](requirements.md) met |

Priority 2, after the MVP is stable:

| Increment | Contents | Requirements | Size |
|---|---|---|---|
| 8. Maps | municipal progress map from the IBGE mesh (offline); exploration map on OpenStreetMap; filters | FR-20, FR-21, CT-03 | L |
| 9. Check-in | location service, validator (150 m, accuracy limit), permission flows, geographic stamps | FR-22 | M |
| 10. Sharing and suggestions | share achievements; simple next-experience suggestions | FR-26, FR-27 | S–M |

Priority 3 (online accounts, cloud sync, collaborative content, moderation,
notifications, itineraries, public sharing, institutional integration, other
languages) is outside the course delivery.

## Content workstream (in parallel, and the slowest part)

1. Read the starting references in full and extract sourced facts with page
   locators ([content_sources.md](content_sources.md)).
2. Research about 20 dishes and the eight priority municipalities; decide
   *characteristic* or *shared* for each dish.
3. Collect photos with explicit licences, or take them.
4. Download the IBGE municipality list and mesh; convert, simplify and check
   the 75 polygons.
5. Verify establishments in person or with the owners before registering any.

## Decisions needed from the author

| Decision | Where it is discussed |
|---|---|
| Display typeface: identify the Casa Baru face (and its app licence) or keep Lexend Exa | [typography.md](typography.md) |
| Success, warning, border, disabled and error colours | [design_system.md](design_system.md) |
| Festivity and ingredient tables | [database_design.md](database_design.md) |
| Rewards when a record is deleted; rename one *Explorador sergipano* | [gamification.md](gamification.md) |
| Categories *mangue*, *sertão*, *tradicionais*: definitions and sources | [gamification.md](gamification.md) |
| Check-in accuracy limit | [business_rules.md](business_rules.md) |
| Android backup | [privacy.md](privacy.md) |
