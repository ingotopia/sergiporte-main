import 'package:flutter/widgets.dart';

import 'mosaic_layout.dart';

/// Paints a list of [MosaicTile]s; each tile pops into place, with a little
/// spin, as [progress] goes from 0 to 1 (1 paints the finished mosaic).
class MosaicPainter extends CustomPainter {
  MosaicPainter({
    required List<MosaicTile> tiles,
    required this.progress,
    required this.palette,
    required this.columns,
  })  : _tiles = tiles,
        _paths = <Path>[
          for (final MosaicTile tile in tiles)
            Path()
              ..addPolygon(
                <Offset>[
                  for (final Offset corner in tile.corners) corner - tile.centroid,
                ],
                true,
              ),
        ],
        assert(palette.isNotEmpty),
        super(repaint: progress);

  final List<MosaicTile> _tiles;

  /// Tile outlines relative to their centroid, in cell units.
  final List<Path> _paths;

  final Animation<double> progress;
  final List<Color> palette;
  final int columns;

  /// Share of the timeline used by one tile to appear.
  static const double tileDuration = 0.32;

  @override
  void paint(Canvas canvas, Size size) {
    final double cell = size.width / columns;
    if (cell <= 0) {
      return;
    }
    final double t = progress.value;
    final Paint paint = Paint()..isAntiAlias = true;
    for (int i = 0; i < _tiles.length; i++) {
      final MosaicTile tile = _tiles[i];
      final double p = _unit(t, tile.delay, tile.delay + tileDuration);
      if (p <= 0.0) {
        continue;
      }
      final double scale = Curves.easeOutBack.transform(p) * cell;
      final double rotation =
          tile.rotation + (1.0 - Curves.easeOutCubic.transform(p)) * tile.spin;
      final double alpha = Curves.easeOut.transform(_unit(p, 0.0, 0.4));
      paint.color = palette[tile.colourIndex % palette.length]
          .withAlpha((255 * alpha).round());
      canvas.save();
      canvas.translate(tile.centroid.dx * cell, tile.centroid.dy * cell);
      canvas.rotate(rotation);
      canvas.scale(scale);
      canvas.drawPath(_paths[i], paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(MosaicPainter oldDelegate) {
    return !identical(oldDelegate._tiles, _tiles) ||
        oldDelegate.progress != progress ||
        oldDelegate.columns != columns ||
        !identical(oldDelegate.palette, palette);
  }

  static double _unit(double t, double begin, double end) {
    final double v = (t - begin) / (end - begin);
    return v < 0.0 ? 0.0 : (v > 1.0 ? 1.0 : v);
  }
}
