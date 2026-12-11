# Gamification

The passport rewards **discovery**: a new dish, a new municipality, a first
visit, a completed theme. It never rewards repetition, never uses money,
betting, streaks or penalties for not opening the app, and the guide works for
anyone who ignores the game (master brief, section 7).

Five mechanics: stamps, medals, experience points (XP), levels and challenges.

> **Status (2026-12-10).** Implemented in `lib/domain/gamification/` as pure
> Dart with unit tests. For the presentation, two medals were removed:
> "Raízes da terra" (no *tradicionais* category) and "Cinco estrelas" (no
> check-in).

## Stamps

| Kind | Unlocked by | Unique per |
|---|---|---|
| Dish stamp (*carimbo gastronômico*) | first experience with that dish | dish |
| Municipality stamp (*carimbo municipal*) | first experience in that municipality | municipality |
| Geographic stamp (*carimbo geográfico*) | first validated check-in near that establishment | establishment |

A stamp is unlocked once; repeated records never duplicate it (primary key of
`unlocked_stamp`). Each kind has its own artwork family so the collection
reads by shape, not only by colour. When a stamp is earned the *Carimbar*
movement plays (drop, impact at 42% with optional haptic feedback, settle)
with the message **"Mais um sabor na sua história!"**.

## Experience points

Every grant is a row in the `reward_event` ledger, identified by a rule and a
subject key. The pair is unique, so the same reward can never be granted
twice, whatever the user edits, deletes or re-adds.

| Action (brief, section 7.3) | Rule | Subject key | XP |
|---|---|---|---:|
| Try a dish for the first time | `first_taste` | `dish:<id>` | 10 |
| First check-in at an establishment | `first_checkin` | `establishment:<id>` | 15 |
| First experience with a photo of a given dish | `first_photo` | `dish:<id>` | 5 |
| First record in a municipality | `first_in_municipality` | `municipality:<ibge>` | 25 |
| Complete a category | `category_complete` | `category:<id>` | 50 |
| Complete a challenge | `challenge_complete` | `challenge:<id>` | 50 |

Total XP is `SUM(xp)` over the ledger. It is never stored as a counter that
could drift.

## Levels

| Level | XP | Stars lit (Constelação) |
|---|---:|---:|
| Aprendiz de sabores | 0–99 | 1 |
| Aventureiro gastronômico | 100–249 | 2 |
| Explorador sergipano | 250–499 | 3 |
| Mestre dos sabores | 500–999 | 4 |
| Embaixador de Sergipe | 1000 or more | 5 |

Corner stars light first and the centre star completes the symbol at the last
level. Unlit stars are drawn as outlines, so the level does not depend on colour
alone. This mapping is a Sergiporte design decision, not an interpretation of
the flag of Sergipe.

## Medals

Criteria are data (`assets/data/achievements.json`), evaluated by one small
interpreter, so they are configurable and each can be unit-tested.

| Medal | Criterion (brief, section 7.2) | Criterion as data | Depends on |
|---|---|---|---|
| Primeira garfada | Record the first dish | `{"type": "distinct_dishes", "count": 1}` | — |
| Sabores do mangue | Three distinct dishes of the category | `{"type": "distinct_dishes_in_category", "category": "mangue", "count": 3}` | a sourced *mangue* category |
| Doce Sergipe | Three distinct regional sweets | `{"type": "distinct_dishes_in_category", "category": "doces", "count": 3}` | *doces* category |
| Raízes da terra | Five distinct traditional foods | `{"type": "distinct_dishes_in_category", "category": "tradicionais", "count": 5}` | a sourced definition of "traditional" |
| Pé na estrada | Experiences in five municipalities | `{"type": "distinct_municipalities", "count": 5}` | — |
| Explorador sergipano | Ten distinct dishes | `{"type": "distinct_dishes", "count": 10}` | — |
| Guardião dos sabores | Complete a food category | `{"type": "any_category_complete"}` | — |
| Mangabeiro | An experience related to mangaba | `{"type": "dish_with_ingredient", "ingredient": "mangaba", "count": 1}` | ingredient data |
| Sabores do sertão | Three dishes of the *sertanejo* repertoire | `{"type": "distinct_dishes_in_category", "category": "sertao", "count": 3}` | a sourced *sertão* category |
| Sergipano de carteirinha | Every dish of the initial collection | `{"type": "collection_complete", "collection": "colecao-inicial"}` | a frozen list of the initial dishes |
| Cinco estrelas | Geographic check-ins in five distinct municipalities | `{"type": "distinct_checkin_municipalities", "count": 5}` | check-in (P2) |

The unlock shows the medal, its name and the criterion met, using the
*Celebrar* movement, and updates the progress in place. Several unlocks at once
are queued into one summary instead of a chain of modal dialogs.

## Challenges

Local, with a clear goal, visible progress and a reward of 50 XP; no server.
The brief's examples, as data:

| Challenge | Criterion |
|---|---|
| Descubra três doces sergipanos | `distinct_dishes_in_category` *doces* ≥ 3 |
| Explore a gastronomia de São Cristóvão | `distinct_dishes_in_municipality` São Cristóvão ≥ 3 |
| Conheça cinco municípios | `distinct_municipalities` ≥ 5 |
| Explore os sabores do sertão | `distinct_dishes_in_category` *sertao* ≥ 3 |
| Descubra alimentos associados aos manguezais | `distinct_dishes_in_category` *mangue* ≥ 3 |
| Experimente diferentes preparações à base de mandioca | `dish_with_ingredient` *mandioca*, distinct dishes ≥ 3 |
| Conheça tradições gastronômicas das festas juninas | `distinct_dishes_in_festivity` *festas juninas* ≥ 3 (needs the festivity tables) |

Targets of 3 are proposals; each needs at least that many published dishes in
the catalogue before the challenge is offered. Optional `available_from` and
`available_until` dates allow seasonal challenges without a server.

## Evaluation

`RewardEngine.evaluate(snapshot, change)` is a pure function:

1. The repository loads a snapshot inside the save transaction: distinct
   dishes, municipalities, check-in municipalities, categories, ingredients
   and festivities reached, and rewards already granted.
2. The engine returns the new reward events, stamps, medals and challenge
   progress implied by the change, and nothing already granted.
3. The repository inserts them with `INSERT OR IGNORE` (the unique keys are the
   second safeguard) and commits.

Unit tests cover every rule, the level boundaries (99/100, 249/250, 499/500,
999/1000), repeated records, edit and delete sequences, and the order of
unlocks.

## Open questions for the author

1. **Name clash.** *Explorador sergipano* is both a medal (ten dishes) and
   level 3. One of them should be renamed so the passport is not ambiguous.
2. **Deleting a record.** Proposal: earned stamps, medals and XP stay when the
   experience that earned them is deleted (a stamp is a memory; revoking it
   would also invite delete-and-re-add loops). Only "Apagar meus dados" resets
   the passport. The alternative is to recompute rewards from the remaining
   records.
3. **Categories that drive medals.** *Mangue*, *sertão* and *tradicionais* must
   be defined with sources before their medals and challenges are switched on.
4. **Completing a category when the catalogue grows.** Proposal: a medal or a
   category reward, once earned, is kept; progress bars show the new total.
   *Sergipano de carteirinha* refers to a frozen list, so it stays reachable.
