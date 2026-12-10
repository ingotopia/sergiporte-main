# Limitations

What is known to be missing, unverified or provisional, so nobody mistakes the
current state for a finished one.

## Environment

* **No Flutter run yet.** The Flutter SDK, pub.dev and GitHub downloads were
  blocked where Increment 1 was written. The code has not been compiled,
  analysed, tested or run on a device. Type errors, lints and runtime
  behaviour are unverified ([testing.md](testing.md)).
* **No device testing.** Performance on modest Android phones, TalkBack and
  font scaling have not been checked on hardware.
* **Platform folders absent.** `android/` and `ios/` are generated on the
  developer's machine with `flutter create .`; Android and iOS settings
  (permissions, backup, icons) are therefore not in the repository yet.

## Identity

* **Display typeface unidentified.** The Casa Baru poster face is not in Google
  Fonts and was not identified; Lexend Exa stands in. Logo lockups wait for
  this decision ([typography.md](typography.md)).
* **Colour roles incomplete.** Success, warning, border, disabled and a
  distinct error colour are not defined.
* **Logo variations and app icon missing** ([design_system.md](design_system.md)).
* **Reference images not usable.** The images in `PPDM.zip` have no licence
  information; they guide the style but none is shipped.

## Content and research

* **No catalogue content.** No dish, municipality text, festivity or
  establishment is registered ([content_sources.md](content_sources.md)).
* **References checked, not read.** The ten starting references exist and their
  metadata were confirmed; their full texts were not read, so they do not yet
  support any specific claim. Three of them have no DOI and show conflicting
  dates on their journal pages ([references.md](references.md)).
* **IBGE data not obtained.** Municipality list, codes and the municipal mesh
  still have to be downloaded and converted.
* **No user evaluation.** Nothing is known about usability, engagement or
  learning; no study has been run and none is claimed.

## Design decisions awaiting approval

* Festivity and ingredient tables beyond the brief's entity list
  ([database_design.md](database_design.md)).
* Check-in accuracy limit (proposed 100 m) next to the 150 m radius.
* What happens to rewards when a record is deleted; the name clash of
  *Explorador sergipano* ([gamification.md](gamification.md)).
* Android automatic backup ([privacy.md](privacy.md)).

## By design

* Map tiles need a connection; bulk download of OpenStreetMap tiles is
  forbidden by its policy, so the exploration map is online only. The
  municipal progress map works offline.
* A check-in shows proximity, not that a dish was eaten.
* The animation preview in `docs/` mirrors the Dart maths in JavaScript; it is
  not a Flutter rendering.
