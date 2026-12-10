import 'package:flutter/material.dart';

import '../../core/animations/mosaic/mosaic_layout.dart';
import '../../core/animations/mosaic/mosaic_painter.dart';
import '../../core/theme/app_colours.dart';

/// Decorative cluster of irregular tiles, anchored at the top-right corner of
/// its box, after the mosaics of the visual references. The tiles assemble
/// as [progress] goes from 0 to 1; without an animation the mosaic is shown
/// complete. It is hidden from screen readers.
class MosaicPattern extends StatefulWidget {
  const MosaicPattern({
    super.key,
    this.progress = kAlwaysCompleteAnimation,
    this.palette = onRedPalette,
    this.seed = 7,
    this.columns = 6,
    this.rows = 6,
  });

  /// For the red brand background (the splash).
  static const List<Color> onRedPalette = <Color>[
    AppColours.terracotta,
    AppColours.darkRed,
    AppColours.yellow,
    AppColours.ink,
  ];

  /// For cream or warm-white backgrounds.
  static const List<Color> onCreamPalette = <Color>[
    AppColours.red,
    AppColours.terracotta,
    AppColours.yellow,
    AppColours.ink,
  ];

  final Animation<double> progress;

  /// Four colours, from the most to the least frequent.
  final List<Color> palette;
  final int seed;
  final int columns;
  final int rows;

  @override
  State<MosaicPattern> createState() => _MosaicPatternState();
}

class _MosaicPatternState extends State<MosaicPattern> {
  late List<MosaicTile> _tiles = _build();

  List<MosaicTile> _build() => buildMosaicTiles(
        seed: widget.seed,
        columns: widget.columns,
        rows: widget.rows,
      );

  @override
  void didUpdateWidget(MosaicPattern oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.seed != widget.seed ||
        oldWidget.columns != widget.columns ||
        oldWidget.rows != widget.rows) {
      _tiles = _build();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: ClipRect(
        child: RepaintBoundary(
          child: CustomPaint(
            painter: MosaicPainter(
              tiles: _tiles,
              progress: widget.progress,
              palette: widget.palette,
              columns: widget.columns,
            ),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}
