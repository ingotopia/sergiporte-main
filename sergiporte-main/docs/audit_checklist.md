# Audit checklist

Tick each item and write who checked it and when. An item fails if the result
differs from the expected value; record the failure in
[change_log.md](change_log.md). Sections A to E apply to Increment 1; F to I
apply as the features arrive.

## A. Environment and build

- [ ] `flutter --version` shows a stable channel, 3.24 or newer. Version: ______
- [ ] `flutter doctor` has no error for Android toolchain and Android Studio.
- [ ] `flutter create --project-name sergiporte --org br.edu.ifs.lagarto --platforms android,ios .` added `android/` and `ios/` without changing `lib/`, `test/` or `pubspec.yaml`.
- [ ] `flutter pub get` succeeds.
- [ ] `dart run flutter_native_splash:create` succeeds.
- [ ] `dart format --output=none --set-exit-if-changed .` exits with 0.
- [ ] `flutter analyze` reports **No issues found**.
- [ ] `flutter test` reports all tests passed (39 declared). Count: ______
- [ ] `flutter build apk --debug` produces `build/app/outputs/flutter-apk/app-debug.apk`.

## B. Splash and animation (on a real phone)

- [ ] Cold start shows a plain red native splash, then the stars gathering; the
      symbol is never shown whole before it gathers.
- [ ] The four corner stars arrive before the centre star; "Sergi" then
      "porte." rise; the tagline *SEU PASSAPORTE DE SABORES* fades in.
- [ ] The splash closes by itself and the symbol flies to the gallery's app bar.
- [ ] Gallery › Abertura, choose *4 s* and tap *Ver abertura*: the stars keep
      circling until the 4 s simulated load ends, then settle quickly.
- [ ] Gallery › Abertura, choose *Imediato* and tap *Ver abertura*: the
      introduction is compressed (no long wait).
- [ ] With "Remove animations" on in Android's accessibility settings: no
      movement anywhere; the splash shows its final frame; the loader only
      fades.
- [ ] Each gallery movement plays as described in
      [animation_language.md](animation_language.md); *Carimbar* vibrates at
      the impact on a phone with haptics.

## C. Typography and colour

- [ ] Headlines render in Lexend Exa, body in Plus Jakarta Sans, offline
      (airplane mode).
- [ ] Bold and italic are real weights, not synthesised (compare "Sergiporte" in
      600 and 800).
- [ ] Accented letters and cedilla render: *ção, ê, á, ç, Glória, São Cristóvão*.
- [ ] Text on red is warm white or cream only.

## D. Accessibility (Increment 1)

- [ ] TalkBack reads the loader as "Carregando".
- [ ] TalkBack reads the wordmark as one word, "Sergiporte".
- [ ] Decorative stars and the mosaic are skipped by TalkBack.

## E. Documentation and references

- [ ] Every link in `README.md` and `docs/` opens the intended file.
- [ ] The seven DOIs in [references.md](references.md) resolve to the listed
      articles.
- [ ] No document claims that a test passed unless it was run (search for
      "passed", "aprovado").

## F. Content (from Increment 3)

- [ ] Every published dish and municipality has at least one row in
      [content_sources.md](content_sources.md) with a locator.
- [ ] No dish is called typical of Sergipe without a source saying so.
- [ ] Every photo shows author and licence.
- [ ] Demo data, if any, appears only in debug builds and is labelled *fictício*.

## G. Diary, passport and rewards (from Increments 4 and 5)

- [ ] Search finds "Pirão" from "pirao" and "PIRÃO".
- [ ] Recording the same dish twice grants the dish stamp and 10 XP once.
- [ ] Deleting and re-adding a record grants nothing new.
- [ ] Level changes exactly at 100, 250, 500 and 1000 XP.
- [ ] Records and photos survive closing and reopening the app.
- [ ] "Apagar meus dados" removes the diary, photos and passport, not the
      catalogue.

## H. Check-in and maps (priority 2)

- [ ] Within 150 m with good accuracy: validated check-in.
- [ ] Permission denied: the app offers a free record; nothing is saved as
      validated.
- [ ] Airplane mode: the progress map draws all 75 municipalities; the
      exploration map shows the offline state.
- [ ] The OpenStreetMap attribution is visible on the map.

## I. Privacy

- [ ] The app requests no permission until the user starts a feature that
      needs it.
- [ ] `AndroidManifest.xml` has no background location permission.
- [ ] The privacy screen states what is stored, where, and the tile requests.
