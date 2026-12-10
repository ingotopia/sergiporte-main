import 'package:flutter/material.dart';

import '../../core/theme/app_typography.dart';

/// The "Sergi / porte." wordmark set in the display typeface.
///
/// Each line can slide up from behind a mask, driven by [firstLineReveal] and
/// [secondLineReveal] (0 hidden, 1 in place). The wordmark is a logo, so it
/// ignores the system text scale; screen readers hear "Sergiporte".
class SergiporteWordmark extends StatelessWidget {
  const SergiporteWordmark({
    super.key,
    this.fontSize = 44.0,
    this.colour,
    this.periodColour,
    this.stacked = true,
    this.firstLineReveal,
    this.secondLineReveal,
  });

  final double fontSize;

  /// Defaults to the theme's `onSurface` colour.
  final Color? colour;

  /// Colour of the final full stop; defaults to [colour].
  final Color? periodColour;

  /// Two lines ("Sergi" / "porte.") or one ("Sergiporte.").
  final bool stacked;

  final Animation<double>? firstLineReveal;
  final Animation<double>? secondLineReveal;

  @override
  Widget build(BuildContext context) {
    final Color ink = colour ?? Theme.of(context).colorScheme.onSurface;
    final TextStyle style =
        AppTypography.display(fontSize, weight: 650, colour: ink, height: 1.0);
    final TextStyle periodStyle = style.copyWith(color: periodColour ?? ink);

    Widget word(String text, {bool withPeriod = false}) {
      return Text.rich(
        TextSpan(
          text: text,
          style: style,
          children: <InlineSpan>[
            if (withPeriod) TextSpan(text: '.', style: periodStyle),
          ],
        ),
        maxLines: 1,
        softWrap: false,
        textScaler: TextScaler.noScaling,
      );
    }

    final Widget content = stacked
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _MaskedLine(reveal: firstLineReveal, child: word('Sergi')),
              _MaskedLine(
                reveal: secondLineReveal,
                child: word('porte', withPeriod: true),
              ),
            ],
          )
        : _MaskedLine(
            reveal: firstLineReveal,
            child: word('Sergiporte', withPeriod: true),
          );

    return Semantics(
      label: 'Sergiporte',
      excludeSemantics: true,
      child: content,
    );
  }
}

/// Slides [child] up from behind its own bounds.
///
/// With a line height of 1.0 the descenders of "g" and "p" reach slightly
/// below the line box, so the mask is removed once the line is in place.
class _MaskedLine extends StatelessWidget {
  const _MaskedLine({required this.reveal, required this.child});

  final Animation<double>? reveal;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final Animation<double>? animation = reveal;
    if (animation == null) {
      return child;
    }
    return AnimatedBuilder(
      animation: animation,
      builder: (BuildContext context, Widget? line) {
        if (animation.value >= 1.0) {
          return line!;
        }
        return ClipRect(
          child: FractionalTranslation(
            translation: Offset(0.0, 1.0 - animation.value),
            child: line,
          ),
        );
      },
      child: child,
    );
  }
}
