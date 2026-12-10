# Sergiporte

*Cada sabor, uma história. Cada cidade, uma descoberta.*

Sergiporte (from *Sergipe* + *passaporte*) is a Flutter app for discovering the
food and culture of the state of Sergipe, Brazil. It combines two ideas: a
**gastronomic and cultural guide** to dishes, municipalities, establishments and
festivities, each backed by traceable sources, and a **digital gastronomic
passport** in which the user records personal experiences and collects stamps,
medals and levels. It is not a delivery, booking or ordering app.

Final project of *Programação para Dispositivos Móveis* (Bachelor in Information
Systems, Instituto Federal de Sergipe, Campus Lagarto).

> **Project status.** Increment 1 is complete: the five-star animation language,
> the animated splash, the provisional theme and the bundled typefaces, with
> tests and documentation. The screens of the guide and of the passport, the
> database, the maps and the catalogue content are designed in `docs/` but **not
> implemented yet**; [docs/roadmap.md](docs/roadmap.md) lists what remains.
> The Flutter code has **not yet been compiled or tested with the Flutter SDK**
> (see [docs/testing.md](docs/testing.md)).

> **Content rule.** No dish, origin, date, tradition, establishment or
> coordinate enters the catalogue without a traceable source
> ([docs/content_sources.md](docs/content_sources.md)). Demonstration data, if
> ever needed, lives apart and is flagged as fictitious.

All project-authored code, comments and documentation use British English
(en-GB). Everything shown to the user of the app is in Brazilian Portuguese.

## What is where

| Path | Content |
|---|---|
| `lib/main.dart` | Entry point; `initialiseApp()` is where start-up work (database, catalogue import) will run |
| `lib/app/` | `SergiporteApp` (MaterialApp, splash, first route) and the cross-fade route |
| `lib/core/theme/` | Palette (`AppColours`), typography (`AppTypography`), provisional Material 3 theme |
| `lib/core/animations/` | Motion tokens; five-star choreographies (pure functions), painter and geometry; mosaic generator and painter |
| `lib/ui/widgets/` | `FiveStarsSymbol`, `AnimatedFiveStars`, `FiveStarsPlayer`, `SergiporteLoader`, `SergiporteWordmark`, `MosaicPattern` |
| `lib/ui/screens/splash/` | Animated splash that waits for the app, never for the animation |
| `lib/ui/screens/dev/` | Animation gallery (stands in for the home screen until it exists) |
| `test/` | Unit tests of the choreographies and the mosaic; widget tests of the player, loader, splash and app start |
| `assets/fonts/` | Lexend Exa (display, provisional) and Plus Jakarta Sans (text), variable, with their SIL OFL 1.1 licences |
| `assets/branding/` | Symbol in SVG (red, cream, mono) and the transparent Android 12 splash image |
| `docs/` | Overview, requirements, architecture, database, navigation, business rules, gamification, design system, animation, typography, content sources, privacy, testing, limitations, roadmap, change log, audit checklist, references |
| `presentation/` | LaTeX (Beamer) slides presenting the app: source, fonts, figures and the compiled PDF |
| `documentacao/` | Code documentation in Portuguese (LaTeX and PDF): every source, test and configuration file explained excerpt by excerpt, with the generator that rebuilds it |

## Technologies

Dart and Flutter (stable channel, 3.24 or newer), Material 3, `CustomPainter`
animations. Planned for the next increments, as specified in the master brief:
`provider`, `sqflite`, `path`, `path_provider`, `flutter_map`, `latlong2`,
`geolocator`, `image_picker`, `flutter_svg`, `shared_preferences`, `intl`,
`url_launcher`, `share_plus`, `flutter_launcher_icons`. Only
`flutter_native_splash` (development) is declared today.

## Quick start (Windows, PowerShell)

```powershell
cd sergiporte
flutter create --project-name sergiporte --org br.edu.ifs.lagarto --platforms android,ios .
flutter pub get
dart run flutter_native_splash:create
flutter analyze
flutter test
flutter run
```

`flutter create .` only adds the missing platform folders; it keeps every
existing file. Full setup, emulator and device notes:
[docs/installation.md](docs/installation.md). Running, the gallery, simulated
loading times and reduced motion: [docs/running_and_testing.md](docs/running_and_testing.md).

## Main decisions so far

* Five-star symbol after the flag of Sergipe: four smaller stars around a
  larger centre star; geometry measured on the author's concept study.
* One animation language: each movement is a pure function from progress to
  the poses of the five stars, painted by a single `CustomPainter`; six
  movements (gather, orbit, pulse, stamp, celebrate, constellation).
* The splash compresses its introduction when the app is ready early and
  loops while it is not; it never adds artificial waiting.
* Display typeface: the Casa Baru poster face is not in Google Fonts and could
  not be identified yet; Lexend Exa (OFL) stands in.
* Offline-first: catalogue, passport and municipality polygons stored on the
  device; no account and no server in the first version.

## Documentation

* [Project overview](docs/project_overview.md)
* [Requirements](docs/requirements.md)
* [Architecture](docs/architecture.md)
* [Database design](docs/database_design.md)
* [Navigation](docs/navigation.md)
* [Business rules](docs/business_rules.md)
* [Gamification](docs/gamification.md)
* [Design system](docs/design_system.md)
* [Five-star animation language](docs/animation_language.md) and its
  [interactive preview](docs/animation_preview.html)
* [Typography and the Casa Baru typeface](docs/typography.md)
* [Content sources and editorial workflow](docs/content_sources.md)
* [Privacy (LGPD)](docs/privacy.md)
* [Installation (Windows)](docs/installation.md)
* [Running and testing](docs/running_and_testing.md)
* [Testing strategy and status](docs/testing.md)
* [Limitations](docs/limitations.md)
* [Roadmap: what remains](docs/roadmap.md)
* [Change log](docs/change_log.md)
* [Audit checklist](docs/audit_checklist.md)
* [References](docs/references.md)
* [Code walkthrough, in Portuguese](documentacao/documentacao_sergiporte.pdf)
  ([how to compile it](documentacao/LEIA-ME.txt))

## Licence and credits

Academic software; all rights reserved by the author. Fonts: Lexend Exa
(Copyright 2018 The Lexend Project Authors, reserved font name "RevReading
Lexend") and Plus Jakarta Sans (Copyright 2020 The Plus Jakarta Sans Project
Authors), both under the SIL Open Font License 1.1 (`assets/fonts/*/OFL.txt`).
Sergiporte is not an official product of the Government of Sergipe or of any
public body.
