# Design system

> **Status.** Palette, typography, symbol, mosaic and motion are in code
> (`lib/core/theme/`, `lib/core/animations/`). Colour roles for states,
> spacing and shape tokens, iconography and most components are proposals
> below, marked as such.

## Where the identity comes from

1. **The author's concept study** ("Sergi porte." with the five stars, a mosaic
   and the tagline *Seu passaporte de sabores*). It is labelled as an art
   direction study, not a final logo, and it defines the palette below.
2. **The reference archive** (`PPDM.zip`, 14 images): posters and app mock-ups
   with flat warm colours, irregular geometric mosaics, star and flower shapes,
   editorial typography and generous negative space; the Casa Baru poster is
   the main reference for composition and typography; two palette cards from
   other projects are inspiration only. The archive contains no font files and
   no licence information for its images, so none of them is used in the app.
3. **The master brief** (section 4): red dominant, the five stars of the flag
   of Sergipe, original identity, no generic delivery-app look.

What was taken from the references: composition by large type blocks and
mosaic clusters; controlled asymmetry (the mosaic anchored to one corner);
flat colour without gradients, glows or 3D; geometric sans-serif display type
with tight tracking; stars as the recurring shape.

## Colour

| Token (`AppColours`) | Hex | Role |
|---|---|---|
| `red` | `#B93924` | primary: brand, navigation, stamps, priority buttons |
| `terracotta` | `#D64B2B` | decorative: mosaic, illustrations |
| `darkRed` | `#81291E` | primary dark: pressed states, secondary actions, error (provisional) |
| `cream` | `#FAEADC` | background; text on red |
| `warmWhite` | `#FFFBF5` | surfaces; text on red |
| `yellow` | `#F3B94D` | accent, highlights |
| `ink` | `#23231F` | text |

Measured contrast (WCAG 2.2 formula):

| Pair | Ratio | Use |
|---|---:|---|
| `warmWhite` on `red` | 5.54 | body text allowed |
| `cream` on `red` | 4.86 | body text allowed |
| `cream` on `darkRed` | 7.87 | any text |
| `ink` on `yellow` | 8.90 | any text |
| anything on `terracotta` | < 4.5 | decorative only, or large bold text |

Red stays on brand elements, navigation, stamps and priority actions; reading
surfaces are cream and warm white so food photos keep their colour.

**Still to define with the author** (brief, section 4.3): success, warning,
border and disabled colours, and an error colour distinct from `darkRed`.
Candidates must reach 4.5:1 against the surfaces they sit on, and states must
also carry an icon or text, never colour alone.

## Typography

| Role | Family | Weights | Notes |
|---|---|---|---|
| Logo, display, headlines | Lexend Exa (provisional) | 600–650 | tracking −0.035 em; stand-in for the Casa Baru face ([typography.md](typography.md)) |
| Titles, body, labels | Plus Jakarta Sans | 400–800, upright and italic | as specified in the brief |

Scale in `AppTypography.textTheme` (size in logical pixels / weight):

| Style | Size / weight | Family |
|---|---|---|
| displayLarge, Medium, Small | 56, 44, 36 / 650 | display |
| headlineLarge, Medium, Small | 32, 28, 24 / 600 | display |
| titleLarge | 20 / 700 | text |
| titleMedium, titleSmall | 16, 14 / 650 | text |
| bodyLarge, Medium, Small | 16, 14, 12 / 400, line height 1.45 | text |
| labelLarge, Medium, Small | 14, 12, 11 / 650 | text |

Capitals only for short editorial elements (tagline, section kickers), never
for running text. The wordmark ignores the system text scale (it is a logo);
everything else follows it.

## Symbol and logo

The symbol: four corner stars around a larger centre star (geometry in
[animation_language.md](animation_language.md)). Files in `assets/branding/`:
`five_stars_symbol.svg` (red), `_cream.svg` (on red), `_mono.svg` (single
colour). The wordmark is set in the display face as "Sergi / porte." by
`SergiporteWordmark`.

| Variation (brief, 4.5) | Status |
|---|---|
| Isolated symbol | done (SVG, three colourways) |
| Splash version | done (animated, `AnimatedSplashScreen`) |
| Monochrome version | symbol done; lockup missing |
| Main logo (symbol + wordmark) | in code only; SVG lockup missing |
| Horizontal and vertical logos | missing |
| Negative version | missing |
| App icon (adaptive Android icon, iOS icon) | missing |
| Simplified small-size version (e.g. 16–24 px) | missing |

These depend on the final display typeface: drawing the lockups in the
provisional face would mean redrawing them.

## Mosaic

Irregular quadrilateral tiles on a jittered grid, anchored to a corner,
generated from a seed (Park–Miller generator, seed 7) so the same mosaic
appears on every device and in the HTML preview. On red, tile colours are
terracotta, dark red, yellow and ink with weights 0.56/0.20/0.14/0.10. The
mosaic is decorative and hidden from screen readers.

## Shape, spacing and elevation (proposed)

* Spacing on a 4 px grid: 4, 8, 12, 16, 24, 32, 48.
* Corners mostly square; small radius (4 px) on inputs and chips; no large
  rounded cards. Stamps and medals use their own geometric outlines.
* Elevation 0 by default; separation by colour blocks and rules, not shadows.
* Touch targets at least 48 × 48 dp.

## Iconography (proposed)

Material Symbols (`Icons`, bundled with Flutter) for interface actions; own SVG
artwork (via `flutter_svg`) for stamps, medals and level marks. Emojis are
never used as icons, medals or identity elements.

## Photography and illustration

Authentic photos of dishes and places, each with author and licence shown on
its page. Illustrations (onboarding, empty states) are original vector work;
anything generated by AI is labelled as illustration, never passed off as a
photo of a real dish, community or establishment.

## Components

From the brief, section 15, all sharing the tokens above:

| Component | Status |
|---|---|
| `FiveStarsSymbol` | done |
| `SergiporteLoader` | done |
| `MosaicPattern` | done |
| `SergiporteLogo` | partial (`SergiporteWordmark`; lockup with the symbol pending) |
| `PassportStamp` | animation done (`FiveStarsPlayer` + `StampChoreography`); stamp artwork pending |
| `AchievementBadge` | animation done (`CelebrateChoreography`); badge artwork pending |
| `ProgressIndicator` | level visual done (`ConstellationChoreography`); linear progress pending |
| `PrimaryButton`, `SecondaryButton`, `DishCard`, `MunicipalityCard`, `EstablishmentCard`, `PassportCard`, `ChallengeCard`, `ExperienceCard`, `FavouriteButton`, `EmptyState`, `ErrorState`, `OfflineBanner`, `ReferenceList`, `SectionHeader` | not started |

Material 3 widgets are the functional base; their look is overridden in
`AppTheme`, not per screen.
