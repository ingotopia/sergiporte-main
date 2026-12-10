import 'package:flutter/animation.dart';

/// Durations and timelines shared by every Sergiporte animation.
///
/// Keep these values in sync with docs/animation_language.md and with the
/// interactive preview, which uses the same numbers.
abstract final class SergiporteMotion {
  /// Gather: the five stars form the symbol.
  static const Duration gather = Duration(milliseconds: 1100);

  /// Orbit ("ciranda"): one loop of the loading animation.
  static const Duration orbitCycle = Duration(milliseconds: 1600);

  /// Pulse: one loop of the sequential light-up.
  static const Duration pulseCycle = Duration(milliseconds: 1400);

  /// Pulse used when the platform asks for reduced motion (slower, calmer).
  static const Duration pulseCycleReduced = Duration(milliseconds: 2200);

  /// Stamp: a passport stamp lands.
  static const Duration stamp = Duration(milliseconds: 900);

  /// Celebrate: an achievement is unlocked.
  static const Duration celebrate = Duration(milliseconds: 1100);

  /// Level up: the newest star of the constellation lights up.
  static const Duration levelUp = Duration(milliseconds: 650);

  /// Full splash introduction (stars, wordmark, tagline).
  static const Duration splashIntro = Duration(milliseconds: 1700);

  /// Longest time used to finish the introduction once the app is ready.
  /// The remaining part is compressed, never padded: no artificial delays.
  static const Duration fastForward = Duration(milliseconds: 260);

  /// Longest time used to bring a running orbit back to rest.
  static const Duration settleLoop = Duration(milliseconds: 220);

  /// Cross-fade between routes.
  static const Duration routeFade = Duration(milliseconds: 420);

  // Splash timeline, as fractions of [splashIntro].
  static const Interval splashStars = Interval(0.0, 0.62);
  static const Interval splashMosaic = Interval(0.0, 0.75);
  static const Interval splashFirstLine =
      Interval(0.50, 0.80, curve: Curves.easeOutCubic);
  static const Interval splashSecondLine =
      Interval(0.58, 0.88, curve: Curves.easeOutCubic);
  static const Interval splashTagline =
      Interval(0.78, 1.0, curve: Curves.easeOut);
}
