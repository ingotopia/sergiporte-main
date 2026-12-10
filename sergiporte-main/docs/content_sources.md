# Content sources

The register required by the master brief (section 16): which source supports
each piece of content in the app. **A row here is the condition for
publishing**; content without a row stays out of the catalogue.

> **Status on 2026-12-08.** No dish, municipality text, festivity or
> establishment has been registered yet. The ten starting references were
> checked for existence and metadata only ([references.md](references.md));
> none has been read in full, so none supports a specific claim yet.

## Editorial workflow

1. **Pick** a candidate from the list below or from the priority
   municipalities.
2. **Find sources**, peer-reviewed first, then institutional (IBGE, IPHAN,
   Government of Sergipe, municipal governments, Embrapa, research
   institutions). News and promotional pages may point to sources but are not
   sources of record and are never classified as peer-reviewed.
3. **Read the full text** and note, for every claim, the reference and the
   page or section (`locator`).
4. **Write** in Brazilian Portuguese, plainly, without claiming more than the
   sources say. A dish found in Sergipe is not called "tipicamente sergipano"
   unless a source says so (`regional_scope`).
5. **Review**: a second person checks every claim against its locator.
6. **Photo**: own photo or one with an explicit licence; author and licence
   recorded.
7. **Publish**: set `content_status` to `published` in the seed JSON and add
   the row to the register below.

## Register

| Content (seed id) | Field | Reference | Locator | Reviewed by | Date |
|---|---|---|---|---|---|
| — | — | — | — | — | — |

## Candidate dishes (brief, section 10)

A preliminary list, **not** a catalogue of confirmed origins or heritage
recognitions. Spellings, names and associations with municipalities are to be
researched. The third column lists the starting references whose subject
suggests they are worth reading first for that candidate; whether they mention
it is unknown until they are read.

| Candidate | Possible categories | Read first | Status |
|---|---|---|---|
| Amendoim verde cozido | salgados, quitutes | [5] | candidate |
| Queijada | doces | [2], [3] | candidate |
| Mangaba | frutas | [6] | candidate |
| Sorvete ou preparações com mangaba | doces, frutas | [6] | candidate |
| Beiju molhado | quitutes | [5] | candidate |
| Beiju de tapioca | quitutes | [5] | candidate |
| Malcasado | doces, quitutes | [2], [3] | candidate |
| Bolachinha de goma | doces, quitutes | [2], [3] | candidate |
| Pé de moleque de massa puba | doces, festivos | [2], [3] | candidate |
| Caranguejo | frutos do mar | — | candidate |
| Moqueca de aratu | frutos do mar | — | candidate |
| Pirão de pitu | frutos do mar | — | candidate |
| Carne de sol com pirão de leite | sertão | [4] | candidate |
| Cuscuz | sertão, quitutes | [4], [5] | candidate |
| Pamonha | festivos | [4] | candidate |
| Canjica | festivos | [4] | candidate |
| Mungunzá | festivos | [4] | candidate |

The catalogue should reach about 20 items; the remaining ones should come from
what the sources document for Lagarto and the other priority municipalities.

## Priority municipalities (brief, section 6.6)

| Municipality | Focus in the brief | Starting references |
|---|---|---|
| Lagarto | food culture of the centre-south, street market, items identified by local research | [5] (its abstract places the study in Lagarto; the foods it identifies must be taken from the full text) |
| Aracaju | markets, urban gastronomy, coastal dishes | [1] |
| São Cristóvão | traditional sweets, the knowledge of the *doceiras*, heritage, religious festivities | [2], [3] |
| Nossa Senhora da Glória | culinary knowledge of the *sertão*, rural communities | [4] (semi-arid Sergipe; check which communities it covers) |
| Estância | food traditions, festivities, production and gathering communities | [6] (mangaba gatherers in Sergipe; check where) |
| Laranjeiras | cultural manifestations, heritage, food traditions | to be researched (IPHAN first) |
| Itabaiana | street markets, regional trade, *agreste* | to be researched |
| Canindé de São Francisco | food, tourism and the São Francisco river | to be researched |

## Institutional and technical data

| Data | Source | Notes |
|---|---|---|
| Names and IBGE codes of the 75 municipalities | IBGE (territorial division tables) | key of `municipality` |
| Municipal boundaries | IBGE municipal mesh (*malhas territoriais*) | distributed as shapefile in SIRGAS 2000; convert to GeoJSON in WGS84 (the difference is negligible at this map scale), simplify for the phone, record the tool and tolerance used |
| Municipality history and context | IBGE Cidades, municipal governments, peer-reviewed work | institutional text is labelled as such |
| Heritage recognitions | IPHAN and official acts only | never inferred from tourism material |
| History of the flag of Sergipe | Senado Federal page listed in the brief; state legislation | present divergent interpretations when they exist |
| Map tiles (exploration mode) | OpenStreetMap | attribution on the map; tile usage policy followed |
| Fonts | Google Fonts repositories of Lexend and Plus Jakarta Sans | SIL OFL 1.1, licence files bundled |

## Images

| Image | Author | Licence | Where used |
|---|---|---|---|
| Five-star symbol (`assets/branding/*.svg`) | Sergiporte project | project's own | symbol, splash |

No photograph is bundled yet.
