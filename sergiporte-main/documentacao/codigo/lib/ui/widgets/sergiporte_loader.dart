import 'package:flutter/material.dart';

import '../../core/animations/five_stars/choreographies.dart';
import '../../core/animations/motion_tokens.dart';
import 'five_stars_symbol.dart';

/// Sergiporte's loading indicator: the five stars dance the "ciranda".
///
/// With reduced motion it switches to a calm, opacity-only pulse. Prefer
/// showing cached content straight away and use this only while nothing can
/// be shown yet (master brief, section 8.2).
class SergiporteLoader extends StatelessWidget {
  const SergiporteLoader({
    super.key,
    this.size = 48.0,
    this.colour,
    this.label = 'Carregando',
  });

  final double size;
  final Color? colour;

  /// Read by screen readers.
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: label,
      child: FiveStarsPlayer(
        choreography: const OrbitChoreography(),
        duration: SergiporteMotion.orbitCycle,
        loop: true,
        size: size,
        colour: colour,
        reducedMotionChoreography: const PulseChoreography.opacityOnly(),
        reducedMotionDuration: SergiporteMotion.pulseCycleReduced,
      ),
    );
  }
}
