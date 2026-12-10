# Change log

Newest first. Each entry says what changed, what was verified and what was not.

## 2026-12-08 — Code walkthrough in Portuguese

### Added

* `documentacao/`: technical documentation of the code in Portuguese (LaTeX
  source and PDF, 99 pages). Every file of `lib/`, `test/`, `pubspec.yaml` and
  `analysis_options.yaml` is explained excerpt by excerpt (26 files, 3,078
  lines, 226 excerpts), with a short summary of `docs/animation_preview.html`.
  The excerpts are read at compile time from a snapshot of the code in
  `documentacao/codigo/`; `documentacao/gerador/` rebuilds the LaTeX source
  and checks that every line of every file appears exactly once.

### Verified

* The LaTeX source compiles with pdfLaTeX from a clean folder (two passes, no
  errors, no undefined references, no overfull lines).
* The snapshot in `documentacao/codigo/` is identical to the project files.

### Not verified

* The IFS logo for the cover is not in the repository; the cover leaves its
  place empty until `documentacao/figuras/logo-ifs.jpg` is added.
* Nothing new was compiled or run in Flutter; the state of the code is
  unchanged.

## 2026-12-08 — Documentation set and presentation

### Added

* `README.md` rewritten: status, content rule, layout table, quick start,
  documentation index.
* `docs/`: project overview, requirements (FR, CT, NFR with status),
  architecture, database design (ER and relational models, 20 tables plus
  `app_meta`, proposed festivity and ingredient tables), navigation, business
  rules, gamification (rules as data, open questions), design system, content
  sources (register and workflow), privacy, installation (Windows), running and
  testing, testing strategy and status, limitations, roadmap, audit checklist,
  references.
* LaTeX (Beamer) slides presenting the app for a 10-minute class presentation,
  in `presentation/`.

### Verified

* The ten starting references of the brief: the seven DOIs resolve to the
  intended articles and Crossref shows no retraction or correction notice for
  them; the three references without DOI were confirmed on their journal
  pages. Authors, volumes, issues and pages were taken from those records.

### Not verified

* Full texts of the references were not read.
* Nothing new was compiled or run; the state of the code is unchanged.

## 2026-12-08 — Increment 1: five-star animation language

### Added

* Five-star symbol geometry, six choreographies (Reunir, Ciranda, Pulso,
  Carimbar, Celebrar, Constelação) as pure functions, one `CustomPainter`.
* Seeded mosaic generator and painter.
* Widgets: `FiveStarsSymbol`, `AnimatedFiveStars`, `FiveStarsPlayer` (cues,
  trigger, reduced motion), `SergiporteLoader`, `SergiporteWordmark`,
  `MosaicPattern`.
* Animated splash that waits for `initialiseApp()`, compresses or loops its
  introduction, honours reduced motion, and hands the symbol over as a `Hero`.
* Animation gallery standing in for the home screen.
* Provisional theme: palette from the author's concept study, Lexend Exa
  (display, provisional) and Plus Jakarta Sans (text), variable fonts with the
  `wght` axis, OFL licences bundled.
* Native splash configuration (red; transparent Android 12 icon).
* SVG symbol in red, cream and mono.
* 39 test declarations (unit and widget).
* `docs/animation_language.md`, `docs/typography.md`, interactive preview.

### Decisions

* The native splash shows only red, so the symbol is never seen whole before
  the stars gather.
* No artificial delay: a fast start compresses the intro to at most 260 ms.
* Casa Baru typeface: not found among 997 Google Fonts families; Lexend Exa
  chosen as the closest free stand-in.

### Verified

* Dart syntax (tree-sitter grammar); choreography and mosaic maths mirrored in
  JavaScript; the preview inspected frame by frame in a headless browser.

### Not verified

* `flutter analyze`, `flutter test`, `flutter build` and device runs: the
  Flutter SDK could not be downloaded in the working environment.
