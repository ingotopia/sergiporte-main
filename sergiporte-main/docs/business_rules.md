# Business rules

Rules the code must enforce, with their origin in the master brief. Each rule
gets at least one automated test when it is implemented ([testing.md](testing.md)).

## Content and sources

| ID | Rule | Brief |
|---|---|---|
| BR-01 | No dish, municipality text, festivity, origin, date, tradition or heritage recognition is published without at least one traceable reference. | 2, 16 |
| BR-02 | A dish found in Sergipe is not presented as exclusively Sergipean unless a source says so; `regional_scope` is `characteristic`, `shared` or `unknown`. | 2 |
| BR-03 | A dish–municipality association is imported only with the reference that supports it. | 6.6, 12 |
| BR-04 | Establishments, coordinates, opening hours and dishes sold are imported only with a verification date and method. | 16 |
| BR-05 | Demonstration data lives apart from the real catalogue, is loaded only in debug builds and is labelled *fictício* wherever it appears. | 16 |
| BR-06 | A municipality without verified content shows an honest message that its cultural content is in preparation, never placeholder prose. | 6.6 |
| BR-07 | Allergen information appears only when sourced, with the warning that recipes vary by cook and establishment. | 6.5 |
| BR-08 | Sources are classified as peer-reviewed article, institutional document, book, academic work or other; promotional and news pages are never labelled peer-reviewed. | 16 |
| BR-09 | Photos carry author and licence; an image found through a search engine is not assumed free; AI-generated illustrations are never shown as documentary photos. | 4.7 |
| BR-10 | The app never presents itself as an official product of the Government of Sergipe or any public body. | 4.4 |

## Experiences and diary

| ID | Rule | Brief |
|---|---|---|
| BR-11 | An experience has a dish or a municipality (or both), a date and a time; establishment, photo, rating and note are optional. | 6.9 |
| BR-12 | The rating, when given, is an integer from 1 to 5. | 6.9 |
| BR-13 | A picked photo is copied into the app's documents folder before the record is saved; the record stores the relative path. Cancelling the picker leaves the form unchanged. | 6.9 |
| BR-14 | Experiences are private by default and stored only on the device. | 6.9 |
| BR-15 | Saving, editing or deleting an experience and the reward updates it causes happen in one transaction. | 12 |
| BR-16 | Deleting an experience deletes its photo file when no other record uses it. | 14.4 |

## Check-in

| ID | Rule | Brief |
|---|---|---|
| BR-17 | A free record is always possible, wherever the user is. | 9.1 |
| BR-18 | A geographic check-in compares the device position with the verified coordinates of an establishment; it is validated when the distance is at most the check-in radius (initially 150 m) and the reported accuracy is at most the accuracy limit (proposed: 100 m). Both values are settings in `core/constants`, to be tuned in field tests. | 9.2 |
| BR-19 | With permission denied, location off or accuracy above the limit, the app offers to try again or to save a free record; it never saves such a record as validated. | 9.2 |
| BR-20 | A validated check-in is shown as "registro com indicação de proximidade", never as proof that the food was eaten. | 9.2 |
| BR-21 | Location is read once, on the user's request, in the foreground; no tracking and no background location. | 9.2, 14.4 |

## Rewards

| ID | Rule | Brief |
|---|---|---|
| BR-22 | Stamps are unique per dish, municipality and establishment. | 7.1 |
| BR-23 | XP follows the table in [gamification.md](gamification.md); every grant is unique by rule and subject, so editing, deleting and re-adding records never yields XP twice. | 7.3 |
| BR-24 | The level is derived from total XP with the thresholds 100, 250, 500 and 1000. | 7.4 |
| BR-25 | Medal and challenge criteria are data, evaluated by the rewards engine, never hard-coded in widgets. | 7.2, 7.5 |
| BR-26 | No monetary rewards, betting, streaks or penalties for absence. | 7 |
| BR-27 | Everything in the guide is available without taking part in the game. | 5 |

## Profile and privacy

| ID | Rule | Brief |
|---|---|---|
| BR-28 | No account or online authentication; one local profile with a nickname and an optional photo. | 5, 6.10 |
| BR-29 | Camera and location permissions are requested only when the user starts the feature that needs them, with a short explanation of why. | 14.4 |
| BR-30 | "Apagar meus dados" deletes the profile, diary, photos, favourites and passport after a confirmation; the catalogue stays. | 14.4 |

## Search

| ID | Rule | Brief |
|---|---|---|
| BR-31 | Search ignores case and accents: "pirao", "PIRÃO" and "pirão" find the same dish; "sao cristovao" finds São Cristóvão. | 6.4 |
| BR-32 | Filters combine with AND across kinds (category, municipality, ingredient, tried, favourites) and OR within a kind. | 6.4 |
