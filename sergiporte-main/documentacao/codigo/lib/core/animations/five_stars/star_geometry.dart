import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Geometry of the Sergiporte symbol: four smaller stars around a larger
/// centre star, after the five stars of the flag of Sergipe.
///
/// Coordinates are in *symbol units*: 1.0 is the side of the square that
/// holds the whole symbol at rest, and (0, 0) is its centre. Proportions were
/// measured on the author's concept study (outer stars 59% of the centre star,
/// corner stars 0.38 from the centre along each axis).
///
/// Star order, used by every choreography: 0 top left, 1 top right,
/// 2 bottom right, 3 bottom left (clockwise), 4 centre.
abstract final class FiveStarsLayout {
  static const int starCount = 5;
  static const int centreIndex = 4;

  /// Distance of each corner star from the centre, along each axis.
  static const double cornerOffset = 0.38;

  /// Circumradius of the four corner stars.
  static const double outerStarRadius = 0.12;

  /// Circumradius of the centre star.
  static const double centreStarRadius = 0.21;

  /// Inner radius of every star as a fraction of its circumradius.
  static const double innerRadiusRatio = 0.40;

  /// Distance of the corner stars from the centre.
  static const double ringRadius = cornerOffset * math.sqrt2;

  /// Angle of each corner star around the centre (screen coordinates, so a
  /// growing angle turns clockwise).
  static const List<double> ringAngles = <double>[
    -3 * math.pi / 4,
    -math.pi / 4,
    math.pi / 4,
    3 * math.pi / 4,
  ];

  /// Rest position of each star.
  static const List<Offset> restPositions = <Offset>[
    Offset(-cornerOffset, -cornerOffset),
    Offset(cornerOffset, -cornerOffset),
    Offset(cornerOffset, cornerOffset),
    Offset(-cornerOffset, cornerOffset),
    Offset.zero,
  ];

  /// Circumradius of the star at [index].
  static double radiusOf(int index) =>
      index == centreIndex ? centreStarRadius : outerStarRadius;

  /// Unit vector pointing from the centre to the star at [index]
  /// ([Offset.zero] for the centre star).
  static Offset outwardDirection(int index) {
    final Offset position = restPositions[index];
    final double distance = position.distance;
    return distance == 0 ? Offset.zero : position / distance;
  }
}

/// Vertices of a five-pointed star with circumradius 1, centred on the
/// origin and pointing up.
List<Offset> unitStarVertices({
  double innerRadiusRatio = FiveStarsLayout.innerRadiusRatio,
}) {
  return <Offset>[
    for (int k = 0; k < 10; k++)
      Offset(
        (k.isEven ? 1.0 : innerRadiusRatio) * math.cos(-math.pi / 2 + k * math.pi / 5),
        (k.isEven ? 1.0 : innerRadiusRatio) * math.sin(-math.pi / 2 + k * math.pi / 5),
      ),
  ];
}

/// Closed path of [unitStarVertices].
Path buildUnitStarPath({
  double innerRadiusRatio = FiveStarsLayout.innerRadiusRatio,
}) {
  return Path()
    ..addPolygon(unitStarVertices(innerRadiusRatio: innerRadiusRatio), true);
}
