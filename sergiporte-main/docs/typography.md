# Typography

| Role | Family | Licence | Status |
| --- | --- | --- | --- |
| Logo and main titles | Lexend Exa (variable, `wght` 100 to 900) | SIL OFL 1.1 | provisional stand-in for the Casa Baru typeface |
| Running text, labels, buttons | Plus Jakarta Sans (variable, `wght` 200 to 800, upright and italic) | SIL OFL 1.1 | as specified in the master brief |

Both are stored in `assets/fonts/` with their `OFL.txt`, registered in
`pubspec.yaml` and work offline. Lexend's licence reserves the name
"RevReading Lexend"; the files are bundled unmodified.

## The Casa Baru reference typeface

The author asked for the typeface of the Casa Baru poster ("PRO GRA MA ÇÃO",
"Mostra de design autoral brasileiro") to be used for the logo and the main
titles.

### What identifies it

* Wide geometric capitals with an almost circular O and a wide M with vertical
  stems.
* G closed by a horizontal bar that drops straight to the baseline.
* R with a long, straight diagonal leg.
* Cedilla drawn as a short straight stroke slanting down and left, not a hook.
* Single-storey lowercase a, single-storey g, straight-tailed j and q.
* The most distinctive trait: **S and s are slanted, as if italic, inside
  upright text** ("CA*S*A", "e*ss*a *s*emana", "MO*S*TRA", "*S*howroom"), while
  every other letter stays upright.
* Medium to semibold weight, normal letter spacing.

### What was checked

1. The letters of the poster were segmented from the image; 28 samples of 16
   characters (headline capitals and body text) were used for matching.
2. The upright fonts of 997 Google Fonts families (all sans-serif and display
   families with Latin support) were rendered at several weights and compared
   glyph by glyph with the poster (shape overlap, proportions and stroke
   density, with extra weight on G, R, M, Ç, a and s).
3. The best matches were reviewed by eye, letter by letter.

No Google Fonts family reproduces the slanted S or the straight cedilla, so the
poster typeface is almost certainly a commercial or custom face, or the slanted
S is a custom alteration made for the Casa Baru identity. Its name could not be
confirmed: font-identification services (WhatTheFont, Font Squirrel
Matcherator, WhatFontIs) need an image upload in a browser, which was not
available in this working session.

Closest free families, best first:

| Family | What matches | What differs |
| --- | --- | --- |
| Lexend Exa / Giga / Mega | single-storey a, wide round capitals, G shape | upright S, hooked cedilla, shorter R leg, wider default spacing |
| Zalando Sans SemiExpanded | wide capitals, R and M | double-storey a, grotesque feel |
| Unbounded | wide capitals, single-storey a | rounded corners, heavier, techno feel |
| Syne | wide M and R | quirky g, very wide bold weights |

Lexend Exa was chosen as the provisional display face, tightened by -0.035 em
in `AppTypography.display`.

### Next steps to settle it

1. Upload a crop of "PRO GRA MA ÇÃO" and of "é essa semana" to WhatTheFont
   (myfonts.com/pages/whatthefont) or the Font Squirrel Matcherator, or ask the
   designers of the Casa Baru identity.
2. Check the licence before adopting it: embedding a font in a mobile app
   usually needs an app or embedding licence, which desktop licences do not
   include (master brief, section 4.6).
3. To swap it, add the files under `assets/fonts/`, change the `LexendExa`
   family in `pubspec.yaml` and `AppTypography.displayFamily`. Nothing else
   references the family directly.

## Variable fonts in Flutter

Flutter does not reliably map `FontWeight` onto the `wght` axis of a variable
font, and may synthesise a fake bold when a requested weight has no matching
entry. Two measures avoid both problems:

* `pubspec.yaml` declares the same file for weights 400 to 800, so a match
  always exists and no fake bold is drawn;
* `AppTypography` sets `fontVariations: [FontVariation('wght', weight)]` on
  every style, and keeps `fontWeight` for semantics and the system bold-text
  setting.
