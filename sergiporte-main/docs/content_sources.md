# Content sources

The register required by the master brief (section 16): which source supports
each piece of content in the app. **A row here is the condition for
publishing**; content without a row stays out of the catalogue.

> **Status on 2026-12-10.** The catalogue holds 36 published dishes, 3
> festivities and 11 municipalities (the ten most populous of Sergipe in the
> 2022 census, plus Indiaroba), five of them with sourced text: Aracaju,
> Indiaroba, Lagarto, Nossa Senhora da Glória and São Cristóvão. All of it
> rests on references [1] to [6], read in full, with the page of each claim.
> No establishment is registered.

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

Generated from `assets/data/*.json` on 2026-12-10: one row per citation of
published content. The page locators are the ones stored in the JSON files.
Numbers in brackets are the references of [references.md](references.md).
A second-person review was not recorded for any row.

| Content (seed id) | Field | Reference | Locator | Reviewed by | Date |
|---|---|---|---|---|---|
| municipality `2800308` | name, code, regions | IBGE localidades | código, nome, microrregião e mesorregião | not recorded | Increment 2 |
| municipality `2800308` | population (selection) | IBGE Censo 2022 | população residente em 2022 | not recorded | Increment 2 |
| municipality `2800308` | texts | [1] | p. 157–158, 169–172 | not recorded | Increment 2 |
| municipality `2800605` | name, code, regions | IBGE localidades | código, nome, microrregião e mesorregião | not recorded | Increment 2 |
| municipality `2800605` | population (selection) | IBGE Censo 2022 | população residente em 2022 | not recorded | Increment 2 |
| municipality `2802106` | name, code, regions | IBGE localidades | código, nome, microrregião e mesorregião | not recorded | Increment 2 |
| municipality `2802106` | population (selection) | IBGE Censo 2022 | população residente em 2022 | not recorded | Increment 2 |
| municipality `2802809` | name, code, regions | IBGE localidades | código, nome, microrregião e mesorregião | not recorded | Increment 2 |
| municipality `2802809` | texts | [6] | p. 243–258 | not recorded | Increment 2 |
| municipality `2802908` | name, code, regions | IBGE localidades | código, nome, microrregião e mesorregião | not recorded | Increment 2 |
| municipality `2802908` | population (selection) | IBGE Censo 2022 | população residente em 2022 | not recorded | Increment 2 |
| municipality `2803500` | name, code, regions | IBGE localidades | código, nome, microrregião e mesorregião | not recorded | Increment 2 |
| municipality `2803500` | population (selection) | IBGE Censo 2022 | população residente em 2022 | not recorded | Increment 2 |
| municipality `2803500` | texts | [5] | p. 4, 6–7, 9–13 | not recorded | Increment 2 |
| municipality `2804508` | name, code, regions | IBGE localidades | código, nome, microrregião e mesorregião | not recorded | Increment 2 |
| municipality `2804508` | population (selection) | IBGE Censo 2022 | população residente em 2022 | not recorded | Increment 2 |
| municipality `2804508` | texts | [4] | p. 1928–1935 | not recorded | Increment 2 |
| municipality `2804805` | name, code, regions | IBGE localidades | código, nome, microrregião e mesorregião | not recorded | Increment 2 |
| municipality `2804805` | population (selection) | IBGE Censo 2022 | população residente em 2022 | not recorded | Increment 2 |
| municipality `2806701` | name, code, regions | IBGE localidades | código, nome, microrregião e mesorregião | not recorded | Increment 2 |
| municipality `2806701` | population (selection) | IBGE Censo 2022 | população residente em 2022 | not recorded | Increment 2 |
| municipality `2806701` | texts | [2] | p. 78–82 | not recorded | Increment 2 |
| municipality `2806701` | texts | [3] | p. 385, 388–394 | not recorded | Increment 2 |
| municipality `2807105` | name, code, regions | IBGE localidades | código, nome, microrregião e mesorregião | not recorded | Increment 2 |
| municipality `2807105` | population (selection) | IBGE Censo 2022 | população residente em 2022 | not recorded | Increment 2 |
| municipality `2807402` | name, code, regions | IBGE localidades | código, nome, microrregião e mesorregião | not recorded | Increment 2 |
| municipality `2807402` | population (selection) | IBGE Censo 2022 | população residente em 2022 | not recorded | Increment 2 |
| dish `mandioca` | texts | [5] | p. 6–7, 9, 12–13 | not recorded | Increment 2 |
| dish `jaca` | texts | [5] | p. 4, 9 | not recorded | Increment 2 |
| dish `manicoba` | texts | [5] | p. 10, 13 | not recorded | Increment 2 |
| dish `arroz-com-galinha` | texts | [5] | p. 10, 13 | not recorded | Increment 2 |
| dish `cuscuz` | texts | [5] | p. 10, 13 | not recorded | Increment 2 |
| dish `cuscuz` | texts | [1] | p. 169–171 | not recorded | Increment 2 |
| dish `cuscuz` | texts | [4] | p. 1932 | not recorded | Increment 2 |
| dish `doce-de-leite` | texts | [5] | p. 11 | not recorded | Increment 2 |
| dish `arroz-doce` | texts | [5] | p. 11 | not recorded | Increment 2 |
| dish `arroz-doce` | texts | [4] | p. 1933 | not recorded | Increment 2 |
| dish `cocada` | texts | [3] | p. 392 | not recorded | Increment 2 |
| dish `cocada` | texts | [2] | p. 81 | not recorded | Increment 2 |
| dish `cocada` | texts | [5] | p. 11 | not recorded | Increment 2 |
| dish `pe-de-moleque` | texts | [4] | p. 1931–1933 | not recorded | Increment 2 |
| dish `pe-de-moleque` | texts | [3] | p. 391 | not recorded | Increment 2 |
| dish `pe-de-moleque` | texts | [2] | p. 81 | not recorded | Increment 2 |
| dish `pe-de-moleque` | texts | [5] | p. 11 | not recorded | Increment 2 |
| dish `mungunza` | texts | [5] | p. 11 | not recorded | Increment 2 |
| dish `mungunza` | texts | [1] | p. 169 | not recorded | Increment 2 |
| dish `mungunza` | texts | [4] | p. 1931–1933 | not recorded | Increment 2 |
| dish `queijada` | texts | [3] | p. 391–392 | not recorded | Increment 2 |
| dish `queijada` | texts | [2] | p. 81 | not recorded | Increment 2 |
| dish `bricelete` | texts | [2] | p. 82 | not recorded | Increment 2 |
| dish `bricelete` | texts | [3] | p. 391, nota 8 | not recorded | Increment 2 |
| dish `bolachinha-de-goma` | texts | [3] | p. 392 | not recorded | Increment 2 |
| dish `bolachinha-de-goma` | texts | [2] | p. 81 | not recorded | Increment 2 |
| dish `sarolho` | texts | [3] | p. 391, nota 9 | not recorded | Increment 2 |
| dish `sarolho` | texts | [2] | p. 81 | not recorded | Increment 2 |
| dish `beiju` | texts | [3] | p. 391 | not recorded | Increment 2 |
| dish `beiju` | texts | [2] | p. 81 | not recorded | Increment 2 |
| dish `malcasado` | texts | [2] | p. 81 | not recorded | Increment 2 |
| dish `malcasado` | texts | [4] | p. 1932 | not recorded | Increment 2 |
| dish `caranguejo` | texts | [1] | p. 169–170 | not recorded | Increment 2 |
| dish `guaiamum` | texts | [1] | p. 169 | not recorded | Increment 2 |
| dish `siri` | texts | [1] | p. 169 | not recorded | Increment 2 |
| dish `moqueca` | texts | [1] | p. 169–171 | not recorded | Increment 2 |
| dish `acaraje` | texts | [1] | p. 169–171 | not recorded | Increment 2 |
| dish `pirao-de-capao` | texts | [1] | p. 169–171 | not recorded | Increment 2 |
| dish `pirao-de-capao` | texts | [4] | p. 1932–1933 | not recorded | Increment 2 |
| dish `feijoada-sergipana` | texts | [1] | p. 169–171 | not recorded | Increment 2 |
| dish `feijoada-sergipana` | texts | [4] | p. 1931–1933 | not recorded | Increment 2 |
| dish `tapioca` | texts | [1] | p. 169–172 | not recorded | Increment 2 |
| dish `carne-de-sol` | texts | [1] | p. 169–172 | not recorded | Increment 2 |
| dish `carne-de-sol` | texts | [4] | p. 1932 | not recorded | Increment 2 |
| dish `amendoim-cozido` | texts | [1] | p. 169–171 | not recorded | Increment 2 |
| dish `doce-de-batata-de-umbu` | texts | [4] | p. 1931–1933 | not recorded | Increment 2 |
| dish `doce-de-palma` | texts | [4] | p. 1931–1932 | not recorded | Increment 2 |
| dish `cozido-de-bode` | texts | [4] | p. 1931–1933 | not recorded | Increment 2 |
| dish `buchada-de-bode` | texts | [4] | p. 1930–1934 | not recorded | Increment 2 |
| dish `pudim-de-macaxeira` | texts | [4] | p. 1932–1933 | not recorded | Increment 2 |
| dish `manue` | texts | [4] | p. 1931–1934 | not recorded | Increment 2 |
| dish `umbuzada` | texts | [4] | p. 1932–1933 | not recorded | Increment 2 |
| dish `sorvete-de-umbu` | texts | [4] | p. 1932–1933 | not recorded | Increment 2 |
| dish `mudinha` | texts | [4] | p. 1932–1933 | not recorded | Increment 2 |
| dish `mangaba` | texts | [6] | p. 243–249, 254–255 | not recorded | Increment 2 |
| festivity `festa-senhor-dos-passos` | texts | [3] | p. 385, 388–392 | not recorded | Increment 2 |
| festivity `festa-nossa-senhora-da-gloria` | texts | [4] | p. 1933 | not recorded | Increment 2 |
| festivity `festas-juninas-semiarido` | texts | [4] | p. 1931–1934 | not recorded | Increment 2 |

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
| Population of the municipalities | IBGE, Censo 2022 (SIDRA table 4709) | chooses the ten most populous cities kept in the catalogue |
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
