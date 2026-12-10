# Privacy

Privacy by default and data minimisation (master brief, section 14.4), with the
principles of Brazil's general data protection law (LGPD, Lei nº 13.709/2018)
as the reference. This is a design document, not legal advice; the in-app
privacy policy should be reviewed before any public release.

> **Status.** Increment 1 stores nothing, requests no permission and makes no
> network request. The rules below apply from the increment that adds the
> diary.

## What the app keeps

Everything stays on the device. The project has no server and receives no data.

| Data | Where | Why | Kept until |
|---|---|---|---|
| Nickname and optional profile photo | SQLite, app documents folder | greeting and passport identity | the user edits or deletes it |
| Experiences: dish, municipality, establishment, date, time, rating, note | SQLite | the food diary | the user deletes the record |
| Experience photos | app documents folder (copied from camera or gallery) | the diary | the record is deleted |
| Check-in result: distance, accuracy, time | SQLite, inside the experience | shows that the record was made near the place | the record is deleted |
| Favourites, stamps, medals, XP, challenge progress | SQLite | the passport | "Apagar meus dados" |
| Preferences (onboarding seen, motion and text options) | `shared_preferences` | settings | app uninstalled |

What it does **not** keep: the user's position outside a check-in (no
coordinates are stored, only the distance to the establishment and the
accuracy), contacts, identifiers, analytics or crash reports.

## Permissions

| Permission | Asked when | Explanation shown first (pt-BR, draft) |
|---|---|---|
| Location, while in use, precise | the user taps *Fazer check-in* | "Usamos sua localização só agora, para ver se você está perto deste lugar. Ela não é guardada nem acompanhada." |
| Camera | the user taps *Tirar foto* | "Para fotografar sua experiência. A foto fica só no seu celular." |
| Photos (gallery) | the user taps *Escolher da galeria* | handled by the system photo picker where available, which needs no broad storage permission |

Never requested: background location, contacts, microphone, broad storage
access. If a permission is denied the feature degrades: a free record instead
of a check-in, a record without a photo. The app never asks again in a loop;
it explains how to change the permission in the system settings.

iOS needs usage descriptions (`NSLocationWhenInUseUsageDescription`,
`NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription`) in Portuguese in
`ios/Runner/Info.plist`.

## Network

| Request | When | What the server learns |
|---|---|---|
| OpenStreetMap tiles | exploration map open | the device's IP address and the map area viewed (standard for any web map) |
| DOI or URL of a reference | the user taps it | opens the browser; the site sees a normal visit |
| Sharing | the user taps *Compartilhar* | the system share sheet; nothing is sent by the app itself |

The privacy policy in the app must state the tile requests.

## Deletion and access

* Each experience can be deleted from the diary; its photo is deleted with it.
* **Apagar meus dados** (Perfil › Privacidade) deletes the profile, diary,
  photos, favourites and passport in one transaction, after a confirmation that
  says it cannot be undone. The catalogue stays.
* Uninstalling the app deletes everything.
* The user can see every stored item in the app; an export of the diary is a
  possible later feature.

## Decision needed: Android backup

Android's automatic backup can copy app data to the user's own Google account.
Options: keep it (the diary survives a phone change), limit it with backup
rules (database yes, photos no), or turn it off (`android:allowBackup="false"`).
The choice must be written into the privacy policy.

## LGPD principles applied

| Principle (art. 6) | How |
|---|---|
| Purpose, adequacy, necessity | only what the diary and passport need; no identifiers |
| Free access, transparency | everything visible in the app; plain-language policy |
| Security | data in the app sandbox; no credentials stored; no plain-text secrets |
| Prevention | no transfer to third parties; permissions only on demand |
