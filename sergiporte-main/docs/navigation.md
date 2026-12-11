# Navigation

Five sections in a bottom navigation bar (master brief, section 5):
**Início, Explorar, Mapa, Passaporte, Perfil**. Detail pages open on top of the
shell, so the deepest page is two steps from a tab. The diary is reachable from
the passport and from the profile.

> **Status (2026-12-10).** Implemented with four tabs: Início, Explorar,
> Passaporte and Perfil. The Mapa tab is out of this version, and Explorar has
> three sections (Sabores, Municípios, Tradições): Estabelecimentos was removed
> for the presentation.

## Diagram

```mermaid
flowchart TD
  NS[Native splash] --> SP[Animated splash]
  SP -->|first run| OB[Onboarding: 3 screens]
  SP -->|later runs| SH
  OB --> SH

  subgraph SH[Shell: bottom navigation]
    HO[Início]
    EX[Explorar: Sabores · Municípios · Estabelecimentos · Tradições]
    MA[Mapa: Exploração · Progresso]
    PA[Passaporte]
    PE[Perfil]
  end

  HO --> DI[Prato]
  HO --> MU[Município]
  HO --> CH[Desafios]
  HO --> EF[Registrar experiência]
  EX --> DI
  EX --> MU
  EX --> ES[Estabelecimento]
  EX --> FE[Festividade]
  MA --> ES
  MA --> MU
  DI --> EF
  DI --> MU
  DI --> ES
  MU --> DI
  ES --> CI[Check-in] --> EF
  PA --> DY[Diário] --> XP[Experiência] --> EF
  PA --> ME[Medalhas]
  PA --> CH
  PE --> DY
  PE --> FA[Favoritos]
  PE --> ST[Configurações]
  ST --> OB
  ST --> AC[Acessibilidade]
  PE --> RF[Referências]
  PE --> PR[Privacidade]
  PE --> AB[Sobre e créditos]
  AB --> LI[Licenças]
```

## Routes

| Screen | Route | Reached from | Notes |
|---|---|---|---|
| Animated splash | `/` | app start | waits for `initialiseApp()` |
| Onboarding | `/onboarding` | first run, Configurações | progress dots, *Avançar*, *Pular*, *Começar* |
| Shell | `/home` | splash, onboarding | `IndexedStack` keeps each tab's scroll and state |
| Prato | `/dish/:id` | Início, Explorar, Município, Mapa | actions: favoritar, compartilhar, registrar experiência |
| Município | `/municipality/:ibgeCode` | Início, Explorar, Prato, Mapa | user's progress in the municipality |
| Estabelecimento | `/establishment/:id` | Explorar, Prato, Mapa | check-in entry point |
| Festividade | `/festivity/:id` | Explorar, Prato | needs the proposed festivity tables |
| Registrar / editar experiência | `/experience/new`, `/experience/:id/edit` | Início, Prato, Check-in, Diário | prefilled from the page it came from |
| Check-in | dialog or sheet | Estabelecimento, form | permission rationale, result: validado, longe demais, sinal fraco, sem permissão |
| Diário | `/diary` | Passaporte, Perfil | list by date, filter by municipality |
| Experiência | `/experience/:id` | Diário | edit, delete |
| Medalhas, Desafios | `/achievements`, `/challenges` | Passaporte, Início | |
| Favoritos | `/favourites` | Perfil | |
| Configurações, Acessibilidade | `/settings`, `/settings/accessibility` | Perfil | reopen onboarding; motion and text options |
| Referências | `/references` | Perfil; lists at the end of each dish and municipality page | DOI and URL open outside the app |
| Privacidade, Sobre, Créditos | `/privacy`, `/about` | Perfil | "Apagar meus dados" lives in Privacidade |
| Licenças | Flutter's `showLicensePage` | Sobre | fonts' OFL included |

## Decisions

* **Navigator, no routing package.** Named routes with `onGenerateRoute`
  cover this depth; `go_router` is not in the brief's dependency list.
* **Details over the shell.** Detail pages are pushed on the root navigator and
  hide the bottom bar. Nested navigators per tab would keep the bar visible but
  add state and back-button complexity that this project does not need.
* **Back always goes back.** Android back and the app bar arrow pop one page;
  on a tab other than Início, back first returns to Início, then leaves.
* **Transitions.** The cross-fade of `fadeRoute` (420 ms, instant with reduced
  motion) for top-level changes; `Hero` for dish and municipality images and
  for the five-star symbol.
