# Installation (Windows)

Step by step, from a clean Windows 10 or 11 machine to the app running on an
Android phone. Commands are for PowerShell. Follow the official pages linked in
each step when a version or screen differs from what is described here.

## 1. Git

Install Git for Windows from <https://git-scm.com/download/win> with the
default options, then check:

```powershell
git --version
```

## 2. Flutter SDK (stable channel)

1. Follow <https://docs.flutter.dev/get-started/install/windows> ("Android"
   as the target platform).
2. Unzip or clone Flutter to a path **without spaces or accents**, for example
   `C:\dev\flutter`. Avoid `C:\Program Files`.
3. Add `C:\dev\flutter\bin` to the user `Path` (Start › "Editar as variáveis de
   ambiente para sua conta" › Path › Novo).
4. Open a **new** PowerShell and check:

```powershell
flutter --version
```

The project needs Flutter 3.24 or newer (Dart 3.5 or newer).

## 3. Android Studio and the Android SDK

1. Install Android Studio from <https://developer.android.com/studio>.
2. In the first-run wizard keep the standard setup (Android SDK, platform tools,
   emulator).
3. In *SDK Manager › SDK Tools*, tick **Android SDK Command-line Tools**.
4. Accept the licences and check the toolchain:

```powershell
flutter doctor --android-licenses
flutter doctor
```

`flutter doctor` must show no error for "Android toolchain". A warning about
Visual Studio only matters for Windows desktop apps and can be ignored.

Optional editor: Visual Studio Code with the *Flutter* extension.

## 4. A device to run on

* **Real phone (recommended, required for camera, GPS and performance
  checks):** enable *Opções do desenvolvedor* (tap *Número da versão* seven
  times in *Sobre o telefone*), turn on *Depuração USB*, connect the cable and
  accept the prompt on the phone.
* **Emulator:** Android Studio › *Device Manager* › *Create device*, a recent
  Pixel image.

```powershell
flutter devices
```

## 5. The project

Unzip `sergiporte` to a path without spaces, for example `C:\dev\sergiporte`,
then generate the platform folders. This only adds `android/` and `ios/` and
other missing files; existing files are kept.

```powershell
cd C:\dev\sergiporte
flutter create --project-name sergiporte --org br.edu.ifs.lagarto --platforms android,ios .
flutter pub get
dart run flutter_native_splash:create
```

The Android application id becomes `br.edu.ifs.lagarto.sergiporte`.

## 6. Run

```powershell
flutter run
```

With several devices connected, pick one: `flutter run -d <id>` (ids from
`flutter devices`). See [running_and_testing.md](running_and_testing.md) for
what to look at.

## 7. Build an APK

```powershell
flutter build apk --debug
```

The file is `build\app\outputs\flutter-apk\app-debug.apk`; copy it to a phone
to install it (the phone must allow installing from that source). A release
APK (`flutter build apk --release`) needs a signing key; follow
<https://docs.flutter.dev/deployment/android> and never commit the key or its
passwords.

## Troubleshooting

| Symptom | Fix |
|---|---|
| `flutter` is not recognised | the `Path` change needs a new PowerShell window; check the path ends in `\flutter\bin` |
| `Android license status unknown` | `flutter doctor --android-licenses`, answer `y` |
| Phone not listed by `flutter devices` | another cable (data, not charge-only); accept the USB debugging prompt; install the phone maker's USB driver |
| Build fails on a path with spaces or accents | move the project and Flutter to `C:\dev\...` |
| Gradle download is slow on first build | expected once; later builds are faster |
| Fonts look like Roboto | run `flutter pub get` again and do a full restart (not hot reload) after changing fonts |
