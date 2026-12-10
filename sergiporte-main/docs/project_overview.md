# Project overview

## Purpose

Sergiporte helps people discover the gastronomy of Sergipe as an expression of
identity, collective memory, traditional knowledge and local economy, and not
only as products to consume. It encourages visiting different municipalities,
learning the stories behind dishes and festivities, and keeping a personal
record of what was tasted, where and when.

The state has 75 municipalities and Aracaju as its capital. The app must show
that diversity: the coast, the mangroves, the *agreste*, the *sertão*, the
centre-south and the municipalities along the São Francisco river, not only the
beaches, the capital or the best-known festivities.

## Two complementary parts

| Part | What it offers | Works without the other? |
|---|---|---|
| Gastronomic and cultural guide | Dishes, municipalities, establishments and festivities, each with history, context and references | Yes: nothing requires taking part in the game |
| Digital passport | A private diary of experiences, stamps, medals, experience points (XP), levels and challenges | Uses the guide's catalogue |

## Usage cycle

**Descobrir → Conhecer → Experimentar → Registrar → Conquistar → Continuar
explorando** (discover, learn, taste, record, earn, keep exploring).

## Audience

Residents of Sergipe, Brazilian tourists, students, people interested in food
and history, families visiting municipalities, people interested in cultural
manifestations, and visitors planning food experiences. The language is warm,
clear, accessible and culturally respectful; regional expressions are used
sparingly, never as caricature.

## Scope and non-goals

In scope: guide, passport, diary, maps with optional geographic check-in,
offline operation, accessibility, privacy by default, traceable references.

Out of scope (non-goals): delivery, bookings, orders or sales; accounts,
servers or cloud synchronisation in the first version; generative AI features
(not without the author's approval); presenting the app as an official product
of any government body.

Anti-goals, which would make the project a failure even if it worked:

* invented references, dates, origins, traditions or heritage recognitions;
* a generic tourism app that merely received the name and colours of Sergipe;
* gamification that rewards accumulation instead of discovery, or that uses
  manipulative mechanics, money, betting or penalties for not using the app.

## Guiding principles

1. **Scientific grounding.** Peer-reviewed articles first, complemented by IBGE,
   IPHAN, the state government, municipal governments, Embrapa and research
   institutions. Dishes present in Sergipe are not presented as exclusively
   Sergipean without a source.
2. **Offline-first.** Catalogue, municipality pages, search, favourites,
   profile, diary, photos, passport, rewards, local challenges and the
   simplified municipality map work without a connection.
3. **Privacy by default.** Local profile, private diary, permissions asked only
   when needed, no background location (see [privacy.md](privacy.md)).
4. **Accessibility.** WCAG 2.2 as a complementary reference, Flutter's
   accessibility guidance, reduced motion honoured everywhere.
5. **Authorial identity.** Red-dominant palette, the five stars, geometric and
   editorial layouts, mosaics, original animations
   ([design_system.md](design_system.md)).
6. **Architectural simplicity.** Simplified MVVM with Provider, suited to an
   academic project ([architecture.md](architecture.md)).

## Success criteria for the course delivery

* The minimum viable product (MVP, priority 1 in
  [requirements.md](requirements.md)) runs on a real Android device, offline.
* Every implemented button performs its action.
* `flutter analyze` and `flutter test` pass; the APK builds.
* Every catalogue entry shows its references.
* The documentation describes what was implemented, tested and left out.

## Possible scientific follow-up

The project may later become an experience report or article, for example
*Sergiporte: uma aplicação móvel gamificada para valorização do patrimônio
gastronômico sergipano*. Usability, engagement, learning about Sergipean
culture, intention to visit municipalities, perceived contribution of the
gamification, accessibility and offline operation could be investigated. No
evaluation, participant or result exists yet; any study with people must follow
the applicable ethical and institutional requirements.
