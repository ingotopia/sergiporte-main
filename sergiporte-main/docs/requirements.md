# Requirements

Derived from the master brief (sections 5 to 18). Priorities follow its
section 18: **P1** is the mandatory minimum viable product (MVP), **P2**
complements it, **P3** is future work. Status is the state of the code on
2026-12-08 (Increment 1):

* **Done**: implemented and covered by tests (tests written; see
  [testing.md](testing.md) for whether they have been run).
* **Partial**: part of the requirement is implemented; the rest is listed.
* **Designed**: specified in these documents, no code yet.
* **Not started**.

## Functional requirements

### P1 — minimum viable product

| ID | Requirement | Status | What is missing |
|---|---|---|---|
| FR-01 | Visual identity: palette, typography, symbol, mosaic, centralised in `ThemeData`, `ColorScheme` and constant classes | Partial | Colour roles for success, warning, border and disabled; spacing and shape tokens; final display typeface ([design_system.md](design_system.md)) |
| FR-02 | Logo and app icon: main, horizontal, vertical, symbol, monochrome, negative, app icon, splash and small-size versions, preferably SVG | Partial | Symbol in SVG (red, cream, mono) and wordmark widget exist; lockups, negative version, simplified small-size version and launcher icon (`flutter_launcher_icons`) are missing |
| FR-03 | Splash screen: native splash covering engine start-up, then a brief five-star animation while resources load, never artificially prolonged | Done | Generate the native splash (`dart run flutter_native_splash:create`) and check it on a device |
| FR-04 | Onboarding: three illustrated screens (*Descubra Sergipe*, *Experimente novos sabores*, *Carimbe sua história*) with progress indicators, next, skip and start; shown on first run and reopenable from the settings | Not started | Screens, illustrations, first-run flag |
| FR-05 | Home screen with an editorial composition: logo, greeting, passport summary, featured dish and municipality, suggestions, challenges, curiosities, shortcuts to the catalogue and to recording an experience | Not started | The animation gallery stands in for it |
| FR-06 | Explore section organised in *Sabores*, *Municípios*, *Estabelecimentos* and *Tradições e festividades* | Not started | |
| FR-07 | Text search that ignores case and accents; filters by category, municipality, ingredient, dishes tried and favourites | Designed | Normalised search columns ([database_design.md](database_design.md)) |
| FR-08 | Dish page: name, photo, categories, summary, history and cultural context, ingredients, documented preparation, municipalities, festivities, establishments, references, photo credits, discovery state; actions to favourite, share and record an experience; allergens only when sourced, with the variation warning | Not started | |
| FR-09 | The 75 municipalities with names and official IBGE codes; a page for each with verified content when available, the user's progress there, and an honest "content in preparation" message otherwise | Not started | Municipality list and codes from IBGE; content for the eight priority municipalities |
| FR-10 | Favourites for dishes, municipalities and establishments | Designed | |
| FR-11 | Local profile: nickname, optional photo, level, statistics, favourites, diary, settings, accessibility preferences, privacy policy, about, credits, references, licences; no online authentication | Not started | |
| FR-12 | Food diary: create, view, edit and delete experiences (dish, municipality, establishment, date, time, optional photo, 1 to 5 rating, personal note, record type, geographic validation when performed); private by default and stored locally; reachable from the passport and the profile | Designed | |
| FR-13 | Camera and gallery; the chosen photo is copied into the app's persistent storage | Designed | |
| FR-14 | Passport: explorer identification, dishes discovered, municipalities explored, check-ins, medals, points, level, overall progress, challenges, diary and stamp collection, with a collectable-passport look | Partial | Level visual (Constelação) exists in the gallery; the screen and its data do not |
| FR-15 | Stamps of three kinds (dish, municipality, geographic), unique per subject, with a brief stamping animation, visual feedback and optional haptics | Partial | Stamp animation with haptic cue exists; rules and storage are designed ([gamification.md](gamification.md)) |
| FR-16 | Medals: the eleven initial medals with configurable, testable criteria and an unlock animation that does not keep interrupting with modal dialogs | Partial | Celebration animation exists; criteria engine designed |
| FR-17 | SQLite persistence: entity-relationship and relational models first; keys, indexes, uniqueness, referential integrity; transactions when recording experiences and updating rewards; schema versioning and migrations; photos as files, not BLOBs; catalogue seed in versioned JSON imported without duplicates | Designed | |
| FR-18 | Traceable references for every dish and municipality; an in-app references section; sources classified (peer-reviewed article, institutional document, book, academic work, other) | Partial | The ten starting references were verified ([references.md](references.md)); in-app section not started |
| FR-19 | Essential animations: splash, content loader, stamp, achievement, screen transitions, image expansion, progress bars, favourite selection, interaction feedback; reduced motion honoured; controllers disposed | Partial | Splash, loader, stamp, celebration and levels are done; skeleton loading, Hero image expansion, progress and favourite micro-interactions wait for the screens |

### P2 — complementary features

| ID | Requirement | Status |
|---|---|---|
| FR-20 | Gastronomic map, exploration mode: verified restaurants, markets, fairs, traditional establishments and producers; filters by category, municipality, dish and proximity; OpenStreetMap tiles within the tile usage policy, no bulk downloads | Not started |
| FR-21 | Municipal progress map: the 75 municipal boundaries from the official IBGE mesh, converted to GeoJSON (WGS84) and stored locally, coloured for not explored, experiences recorded, geographic check-ins and challenges completed (with a non-colour cue too); works offline | Not started |
| FR-22 | Geographic check-in: distance from the user to the verified establishment, initial radius 150 m (configurable), device accuracy considered, retry or free record when the signal is weak or permission is denied; a free record is never shown as validated; no continuous or background tracking | Designed |
| FR-23 | Experience points (XP), awarded idempotently | Designed |
| FR-24 | Five levels from XP | Partial (visual only) |
| FR-25 | Local challenges with goal, progress and reward, no server | Designed |
| FR-26 | Share achievements | Not started |
| FR-27 | Simple recommendations of next experiences | Not started |

### P3 — future expansions (out of scope for the course delivery)

Online authentication; cloud synchronisation; collaborative registration of
establishments; content moderation; festivity notifications; personalised food
itineraries; public sharing of experiences; integration with cultural
institutions; other languages.

### Content requirements

| ID | Requirement | Status |
|---|---|---|
| CT-01 | Initial catalogue of about 20 dishes or preparations, researched from the candidates in the brief (section 10), each with references; dishes typical of Sergipe told apart from dishes shared with other regions; a dish may belong to several categories | Not started |
| CT-02 | The 75 municipalities with names and IBGE codes | Not started |
| CT-03 | Municipal boundaries (IBGE mesh) as GeoJSON in WGS84 | Not started |
| CT-04 | Establishments, coordinates, opening hours and dishes sold only after verification; otherwise demonstration data kept apart and labelled fictitious | Not started |
| CT-05 | Content first for Lagarto, then Aracaju, São Cristóvão, Nossa Senhora da Glória, Estância, Laranjeiras, Itabaiana and Canindé de São Francisco | Not started |
| CT-06 | History of the flag only from institutional sources, distinguishing divergent interpretations | Not started |

## Non-functional requirements

| ID | Area | Requirement | Status |
|---|---|---|---|
| NFR-01 | Platform | Dart and Flutter, stable channel; Android first, structure ready for iOS | Partial: platform folders are generated with `flutter create` on the developer's machine |
| NFR-02 | Offline | Catalogue, municipality pages, search, favourites, profile, diary, photos, passport, points, stamps, medals, local challenges and the simplified municipal map work without a connection; the app opens offline; no Firebase, Supabase, own API or server | Designed; Increment 1 makes no network request |
| NFR-03 | Usability | Intuitive navigation, consistency between screens, clear messages, interaction feedback, discoverable features; five-tab bottom navigation; shallow hierarchy | Designed ([navigation.md](navigation.md)) |
| NFR-04 | Accessibility | Contrast; larger font sizes; screen readers; semantic labels; touch targets of at least 48 dp; indicators not relying on colour alone; reduced motion; text alternatives for informative images; WCAG 2.2 as a complementary reference | Partial: palette contrast measured, reduced motion and semantics done for the animated widgets |
| NFR-05 | Performance | No blocking work on the UI thread; optimised images, progressive loading; few rebuilds; light animations; tested on real Android devices, including modest ones | Partial: animations repaint one layer without rebuilding widgets; no device test yet |
| NFR-06 | Privacy | Data minimisation and privacy by default; permissions only when needed, with their purpose; no background location; no online registration; the user can delete records and personal data; no sensitive data in plain text; LGPD principles | Designed ([privacy.md](privacy.md)) |
| NFR-07 | Maintainability | Modular, readable, documented and testable code; no needless duplication; centralised visual system and constants; Dart style and static analysis (`flutter_lints`) | Partial |
| NFR-08 | Language | Code, comments and technical documentation in British English; all user-facing text in Brazilian Portuguese | Done for Increment 1 |
| NFR-09 | Dependencies | Only the libraries in the brief (section 11.1), each checked for maintenance, licence and compatibility before it is added; no other animation library without a concrete reason | Done for Increment 1 (only `flutter_native_splash`) |
| NFR-10 | Integrity of information | No invented references, dates, origins, traditions or heritage recognitions; AI-generated images never shown as documentary photos; image rights respected; no generative-AI feature without the author's approval | Ongoing rule ([content_sources.md](content_sources.md)) |

## Acceptance criteria for the course delivery

1. `flutter analyze` reports no issues; `flutter test` passes; `flutter build apk`
   produces an APK.
2. On a real Android phone in airplane mode, the app opens, the catalogue can be
   searched with and without accents, a dish page shows its references, and an
   experience with a photo can be recorded, edited and deleted.
3. Recording the same dish twice, or deleting and re-adding a record, never
   grants a stamp or XP twice.
4. With TalkBack on, every interactive element is announced with a meaningful
   label; with "Remove animations" on, no movement plays.
5. Every implemented button performs its action; anything not implemented is
   not shown as a feature.
