import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Park-Miller "minimal standard" generator. Chosen over [math.Random]
/// because it gives exactly the same sequence in Dart and in the HTML
/// preview, so a mosaic seed looks the same in both.
class MinimalStandardRandom {
  MinimalStandardRandom(int seed) : _state = _initialState(seed);

  int _state;

  static int _initialState(int seed) {
    int state = seed % 2147483647;
    if (state <= 0) {
      state += 2147483646;
    }
    return state;
  }

  /// Next value in [0, 1).
  double nextDouble() {
    _state = (_state * 48271) % 2147483647;
    return (_state - 1) / 2147483646;
  }
}

/// One irregular tile of the mosaic, in cell units (1.0 = one grid cell).
@immutable
class MosaicTile {
  const MosaicTile({
    required this.corners,
    required this.centroid,
    required this.rotation,
    required this.colourIndex,
    required this.delay,
    required this.spin,
  });

  final List<Offset> corners;
  final Offset centroid;

  /// Resting tilt, in radians.
  final double rotation;

  /// Index into the palette used to paint the tile.
  final int colourIndex;

  /// Moment (0 to 1) at which the tile starts to appear.
  final double delay;

  /// Extra rotation that unwinds while the tile appears.
  final double spin;
}

/// Builds the cluster of irregular tiles inspired by the mosaics of the
/// reference material. The cluster is anchored at the top-right corner of a
/// `columns` x `rows` grid and thins out towards the opposite corner. Tiles
/// closer to the anchor appear first.
List<MosaicTile> buildMosaicTiles({
  int seed = 7,
  int columns = 6,
  int rows = 6,
  List<double> colourWeights = const <double>[0.56, 0.20, 0.14, 0.10],
}) {
  final MinimalStandardRandom random = MinimalStandardRandom(seed);
  final double maxDistance = math.sqrt(columns * columns + rows * rows) * 0.62;
  final List<MosaicTile> tiles = <MosaicTile>[];
  const double gap = 0.07;
  const double jitter = 0.28;

  for (int row = 0; row < rows; row++) {
    for (int column = 0; column < columns; column++) {
      final double dx = columns - column - 0.5;
      final double dy = row + 0.5;
      final double distance = math.sqrt(dx * dx + dy * dy) / maxDistance;
      final bool keep = distance + (random.nextDouble() - 0.5) * 0.35 < 0.92;
      if (!keep) {
        continue;
      }
      final List<Offset> base = <Offset>[
        Offset(column + gap, row + gap),
        Offset(column + 1 - gap, row + gap),
        Offset(column + 1 - gap, row + 1 - gap),
        Offset(column + gap, row + 1 - gap),
      ];
      final List<Offset> corners = <Offset>[];
      for (final Offset point in base) {
        final double x = point.dx + (random.nextDouble() - 0.5) * jitter;
        final double y = point.dy + (random.nextDouble() - 0.5) * jitter;
        corners.add(Offset(x, y));
      }
      final double rotation = (random.nextDouble() - 0.5) * 0.18;
      final double colourRoll = random.nextDouble();
      final double delayRoll = random.nextDouble();
      final double spin = (random.nextDouble() - 0.5) * 0.8;

      int colourIndex = colourWeights.length - 1;
      double accumulated = 0.0;
      for (int k = 0; k < colourWeights.length; k++) {
        accumulated += colourWeights[k];
        if (colourRoll < accumulated) {
          colourIndex = k;
          break;
        }
      }

      Offset sum = Offset.zero;
      for (final Offset corner in corners) {
        sum += corner;
      }

      tiles.add(
        MosaicTile(
          corners: corners,
          centroid: sum / corners.length.toDouble(),
          rotation: rotation,
          colourIndex: colourIndex,
          // Capped so that the last tile has finished by progress 1.
          delay: math.min(0.68, distance * 0.55 + delayRoll * 0.12),
          spin: spin,
        ),
      );
    }
  }
  return tiles;
}
