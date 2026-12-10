# Testing

> **The tests have not been run.** The Flutter SDK could not be installed in the
> environment where Increment 1 was written (its download hosts were blocked),
> so `flutter analyze`, `flutter test` and `flutter build` have **not** been
> executed. Running them on the developer's machine is the first item of the
> roadmap. Until then, no test in this document counts as passed.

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

## What exists (Increment 1)

39 test declarations in five files. The first unit test is generated once per
choreography, so more cases run than are declared.

| File | Declared | What it checks |
|---|---:|---|
| `test/core/animations/choreographies_test.dart` | 21 | five valid poses over the timeline; clamping; Reunir order and paths; seamless loops; opacity-only pulse; one-shot movements end at rest; stamp impact time; level order; geometry fits its box |
| `test/core/animations/mosaic_layout_test.dart` | 4 | generator matches the reference sequence (MINSTD, seed 7); same seed, same mosaic; tiles near the grid, palette respected; cluster denser at its anchor |
| `test/ui/animated_splash_screen_test.dart` | 5 | waits for the app; no padding for a fast start; reduced motion closes at once; error still finishes; wordmark read as one word |
| `test/ui/five_stars_widgets_test.dart` | 8 | loader semantics and loop; reduced motion; completion once; trigger replays; cues fire; decorative symbol hidden from screen readers |
| `test/widget_test.dart` | 1 | the app opens through the splash into the gallery |

## What was verified without Flutter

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
| Search with and without accents | unit | `normaliseForSearch` table; repository query | not written |
| Filters | unit, widget | combinations of BR-32 | not written |
| Favourites | unit, widget | toggle, persistence | not written |
| Record, edit and delete experiences | unit, integration | repository in a transaction; photo file lifecycle | not written |
| Persistence after restart | integration | reopen the database | not written |
| XP calculation, level change | unit | ledger sums; boundaries 99/100, 249/250, 499/500, 999/1000 | not written |
| Medal and stamp unlocks | unit | one test per criterion | not written |
| No duplicate rewards | unit | repeat, edit, delete and re-add sequences | not written |
| Progress per municipality | unit | snapshot by IBGE code | not written |
| Geographic distance | unit | haversine against known pairs; radius and accuracy limits | not written |
| Location denied or unavailable | widget | fake `LocationService` | not written |
| Camera denied, picker cancelled | widget | fake `PhotoStorageService` | not written |
| Photo storage | integration | copy, path, delete | not written |
| Offline operation | integration, manual | airplane mode | not written |
| Map loading failure | widget | tile errors show the offline state; progress map still drawn | not written |
| Accessibility | widget, manual | semantics labels, `meetsGuideline` (tap targets, contrast, labels), TalkBack | partly written (animated widgets) |
| Screen sizes | widget | small phone, large phone, tablet, large text | not written |
| Splash and animation behaviour | widget | as listed above | written, not run |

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
