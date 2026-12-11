# Limitations

What is known to be missing, unverified or provisional, so nobody mistakes the
current state for a finished one.

## Environment

* **Analysed and tested, not hand-tested.** `flutter analyze` is clean and the
  94 automated tests pass locally (Flutter 3.50.2) and on GitHub Actions
  ([testing.md](testing.md)). The simplified version has not been run by hand
  on a phone yet; [roteiro_de_teste.md](roteiro_de_teste.md) is the script.
* **No device testing.** Performance on modest Android phones, TalkBack and
  font scaling have not been checked on hardware.
* **Platform folders absent.** `android/` and `ios/` are generated with
  `flutter create .` (the CI does it for Android); Android and iOS settings
  (permissions, backup) are therefore not in the repository yet.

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

* **Small catalogue by choice.** 36 dishes, 3 festivities and 11
  municipalities: the ten most populous of Sergipe in the 2022 census plus
  Indiaroba, which the mangaba content depends on. Five municipalities have
  sourced text; the other six show the "content in preparation" notice. No
  establishment is registered ([content_sources.md](content_sources.md)).
* **Six references read, four not.** References [1] to [6] were read in full
  and support every claim of the catalogue; [7] to [10] were checked for
  existence and metadata only ([references.md](references.md)).
* **IBGE mesh not obtained.** Names, codes and population come from IBGE; the
  municipal mesh for maps was not downloaded, since maps are out of this
  version.
* **No user evaluation.** Nothing is known about usability, engagement or
  learning; no study has been run and none is claimed.

## Design decisions awaiting approval

* Festivity and ingredient tables beyond the brief's entity list
  ([database_design.md](database_design.md)).
* Check-in accuracy limit (proposed 100 m) next to the 150 m radius.
* What happens to rewards when a record is deleted; the name clash of
  *Explorador sergipano* ([gamification.md](gamification.md)).
* Android automatic backup ([privacy.md](privacy.md)).

## Out of this version (simplified for the presentation)

* All 75 municipalities: only the ten largest cities and Indiaroba.
* The Estabelecimentos tab of Explorar, the developer animation gallery, and
  the medals "Raízes da terra" and "Cinco estrelas".
* Maps, location check-in and dish photos.

## By design

* Map tiles need a connection; bulk download of OpenStreetMap tiles is
  forbidden by its policy, so the exploration map is online only. The
  municipal progress map works offline.
* A check-in shows proximity, not that a dish was eaten.
* The animation preview in `docs/` mirrors the Dart maths in JavaScript; it is
  not a Flutter rendering.
