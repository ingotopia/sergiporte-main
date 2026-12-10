# Running and testing

Assumes the setup in [installation.md](installation.md) is done.

## What the app shows today (Increment 1)

1. The native splash: plain brand red.
2. The animated splash: the four corner stars gather, the centre star pops in,
   the mosaic assembles at the top right, "Sergi" and "porte." rise from their
   masks and the tagline *SEU PASSAPORTE DE SABORES* fades in.
3. A cross-fade into the **animation gallery** (*Linguagem das estrelas*), with
   the symbol flying into its app bar. The gallery stands in for the home
   screen until the shell exists.

The gallery has a **Reduzir movimento** switch and one section per movement:

| Section | Try |
|---|---|
| Abertura | choose a simulated loading time (*Imediato*, *1,2 s*, *4 s*) and tap *Ver abertura* |
| Reunir | *Repetir* |
| Ciranda | the loader running next to "Carregando receitas…" |
| Pulso | the stars light up in turn without moving: the discreet loader for small areas |
| Carimbar | *Carimbar*: drop, impact (vibration on phones with haptics), settle |
| Celebrar | *Celebrar* |
| Constelação | *Subir de nível* through the five level names, *Recomeçar* |
| Marca e títulos | the symbol next to the wordmark, and a display headline |

## Reduced motion

Android: *Configurações › Acessibilidade › Remover animações* (the menu name
varies by manufacturer). With it on, restart the app: the splash shows its final
frame and closes as soon as the app is ready, loaders only fade, one-shot
movements jump to their final pose. The gallery switch simulates the same
setting without leaving the app.

## Hot reload and restart

* `r` in the terminal running `flutter run`: hot reload (keeps state).
* `R`: hot restart (replays the splash).
* After changing `pubspec.yaml`, fonts or assets: stop and `flutter run` again.

## Static analysis and formatting

```powershell
dart format .
flutter analyze
```

`analysis_options.yaml` includes `package:flutter_lints/flutter.yaml`.

## Tests

```powershell
flutter test                                              # all
flutter test test/core/animations/choreographies_test.dart  # one file
flutter test --name "orbit ends where it starts"           # one test
flutter test --coverage                                   # writes coverage/lcov.info
```

Tests use simulated time (`tester.pump`), so they run in seconds and do not
depend on the machine's speed. See [testing.md](testing.md) for what each file
covers and for the status of the test plan.

## Profiling animations

```powershell
flutter run --profile
```

In DevTools (link printed in the terminal), the *Performance* view should show
the splash and the loader within the frame budget on a modest phone; the
animated stars repaint one layer and rebuild no widget.

## Previewing the animations without Flutter

Open `docs/animation_preview.html` in a browser. It mirrors the Dart maths in
JavaScript (same timings, same mosaic seed) and has a reduced-motion switch.
