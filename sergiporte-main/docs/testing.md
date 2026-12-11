# Testing

> **Status on 2026-12-10.** With Flutter 3.50.2 (stable, Dart 3.14.2) on
> Linux, `flutter analyze` reported no issues and `flutter test` ran 94 test
> cases, all passing. The same checks run on GitHub Actions on every push
> (`.github/workflows/build.yml`). Not done on this date: a local release APK
> build and a manual run on a phone with the simplified catalogue.

## Strategy

| Level | Tool | Covers |
|---|---|---|
| Unit | `flutter_test` (`test/`) | pure Dart: choreographies, mosaic, rewards engine, search normaliser, check-in validator, level table, criteria interpreter |
| Widget | `flutter_test` with `WidgetTester` | widgets and screens with fake repositories: states, semantics, reduced motion, navigation |
| Integration | `integration_test/` on a device or emulator | real SQLite, photo storage, persistence across restarts, airplane mode |
| Manual | [audit_checklist.md](audit_checklist.md) | TalkBack, font scale, real GPS, real camera, modest device |

Time-dependent widgets are tested with `tester.pump(Duration)`; no test waits
on real time. Database tests use an in-memory database
(`sqflite_common_ffi` in tests is a candidate, to be checked like any other
dependency).

## What exists

81 test declarations in nine files; 94 cases run, because the first unit test
of the choreographies is generated once per choreography.

| File | Declared | What it checks |
|---|---:|---|
| `test/core/animations/choreographies_test.dart` | 21 | five valid poses over the timeline; clamping; Reunir order and paths; seamless loops; opacity-only pulse; one-shot movements end at rest; stamp impact time; level order; geometry fits its box |
| `test/core/animations/mosaic_layout_test.dart` | 4 | generator matches the reference sequence (MINSTD, seed 7); same seed, same mosaic; tiles near the grid, palette respected; cluster denser at its anchor |
| `test/ui/animated_splash_screen_test.dart` | 5 | waits for the app; no padding for a fast start; reduced motion closes at once; error still finishes; wordmark read as one word |
| `test/ui/five_stars_widgets_test.dart` | 8 | loader semantics and loop; reduced motion; completion once; trigger replays; cues fire; decorative symbol hidden from screen readers |
| `test/domain/normalise_test.dart` | 4 | search normaliser: case, accents, cedilla, hyphens, apostrophes, blank input (BR-31) |
| `test/domain/reward_engine_test.dart` | 16 | XP of a first experience; stamps; first medal; no duplicate rewards on repeat, delete and re-add (BR-22, BR-23); photo bonus; category completion; ingredient criteria; municipality-only records; medal availability (including a municipality medal larger than the catalogue); level boundaries (BR-24) |
| `test/data/catalogue_assets_test.dart` | 7 | the real JSON catalogue: version, classified references (BR-08), the exact set of 11 municipalities, sourced dishes and festivities (BR-01 to BR-03), establishments rules (BR-04, BR-05), known medal criteria (BR-25) |
| `test/data/repositories_test.dart` | 15 | real SQLite schema in memory (`sqflite_common_ffi`): import, re-import and withdrawal; removal of municipalities and medals that left the seed, keeping those the diary uses; accent-insensitive search and filters; dish and municipality pages; diary rewards once; invalid records refused; photo deleted with its record; "Apagar meus dados"; onboarding remembered |
| `test/widget_test.dart` | 1 | first run: splash, onboarding, then the home screen |

## What was verified before Flutter was available (Increment 1)

* **Syntax.** Every Dart file was parsed with the tree-sitter Dart grammar: no
  syntax errors. This does not check types, imports or lints.
* **Maths.** The choreographies and the mosaic generator were mirrored in
  JavaScript and checked numerically (end poses, loop seams, reference
  sequence).
* **Look.** The HTML preview (`docs/animation_preview.html`), driven by the
  same numbers, was rendered in a headless browser and inspected frame by
  frame.

## Plan (brief, section 17)

| Item | Level | Planned test | Status |
|---|---|---|---|
| Search with and without accents | unit | `normaliseForSearch` table; repository query | passing |
| Filters | unit, widget | combinations of BR-32 | each filter alone passing; combinations not written |
| Favourites | unit, widget | toggle, persistence | toggle and favourites filter passing |
| Record, edit and delete experiences | unit, integration | repository in a transaction; photo file lifecycle | repository and photo deletion passing; no integration test |
| Persistence after restart | integration | reopen the database | not written |
| XP calculation, level change | unit | ledger sums; boundaries 99/100, 249/250, 499/500, 999/1000 | passing |
| Medal and stamp unlocks | unit | one test per criterion | passing |
| No duplicate rewards | unit | repeat, edit, delete and re-add sequences | passing |
| Progress per municipality | unit | snapshot by IBGE code | not written |
| Geographic distance | unit | haversine against known pairs; radius and accuracy limits | not written |
| Location denied or unavailable | widget | fake `LocationService` | not written |
| Camera denied, picker cancelled | widget | fake `PhotoStorageService` | not written |
| Photo storage | integration | copy, path, delete | not written |
| Offline operation | integration, manual | airplane mode | not written |
| Map loading failure | widget | tile errors show the offline state; progress map still drawn | not written |
| Accessibility | widget, manual | semantics labels, `meetsGuideline` (tap targets, contrast, labels), TalkBack | partly written (animated widgets) |
| Screen sizes | widget | small phone, large phone, tablet, large text | not written |
| Splash and animation behaviour | widget | as listed above | passing |

## Commands

```bash
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter test --coverage
flutter build apk --debug
```

Record the result of each run (date, Flutter version, device, outcome) in
[change_log.md](change_log.md).
