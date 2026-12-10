import 'package:flutter/widgets.dart';

import 'choreographies.dart';
import 'star_geometry.dart';
import 'star_pose.dart';

/// Paints the five stars of a [StarChoreography] at the current value of
/// [progress].
///
/// The painter listens to [progress] directly, so an animation repaints the
/// canvas without rebuilding any widget. The symbol fills the shortest side
/// of the canvas and is centred on it; stars in flight may be drawn outside
/// the canvas, which is intended.
class FiveStarsPainter extends CustomPainter {
  FiveStarsPainter({
    required this.choreography,
    required this.progress,
    required this.colours,
    this.outlineWidth = 0.022,
  })  : assert(colours.isNotEmpty),
        super(repaint: progress);

  final StarChoreography choreography;
  final Animation<double> progress;

  /// One colour per star in [FiveStarsLayout] order, or fewer (cycled).
  /// Colours are treated as opaque; pose opacity sets the alpha.
  final List<Color> colours;

  /// Outline width for unlit stars, in symbol units.
  final double outlineWidth;

  static final Path _unitStar = buildUnitStarPath();

  @override
  void paint(Canvas canvas, Size size) {
    final double side = size.shortestSide;
    if (side <= 0) {
      return;
    }
    final Offset centre = size.center(Offset.zero);
    final List<StarPose> poses = choreography.posesAt(progress.value);
    final Paint fillPaint = Paint()
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    final Paint strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.miter
      ..isAntiAlias = true;

    for (int i = 0; i < poses.length; i++) {
      final StarPose pose = poses[i];
      final double radius = FiveStarsLayout.radiusOf(i) * side * pose.scale;
      if (pose.opacity <= 0.0 || radius <= 0.0) {
        continue;
      }
      final Color colour = colours[i % colours.length];
      canvas.save();
      canvas.translate(
        centre.dx + pose.position.dx * side,
        centre.dy + pose.position.dy * side,
      );
      canvas.rotate(pose.rotation);
      canvas.scale(radius);
      if (pose.fill > 0.0) {
        fillPaint.color = _withOpacity(colour, pose.opacity * pose.fill);
        canvas.drawPath(_unitStar, fillPaint);
      }
      if (pose.fill < 1.0) {
        strokePaint
          ..color = _withOpacity(colour, pose.opacity * (1.0 - pose.fill))
          ..strokeWidth = outlineWidth * side / radius;
        canvas.drawPath(_unitStar, strokePaint);
      }
      canvas.restore();
    }
  }

  static Color _withOpacity(Color colour, double opacity) {
    final double clamped = opacity < 0.0 ? 0.0 : (opacity > 1.0 ? 1.0 : opacity);
    return colour.withAlpha((255 * clamped).round());
  }

  @override
  bool shouldRepaint(FiveStarsPainter oldDelegate) {
    return oldDelegate.choreography != choreography ||
        oldDelegate.progress != progress ||
        oldDelegate.outlineWidth != outlineWidth ||
        !_sameColours(oldDelegate.colours, colours);
  }

  static bool _sameColours(List<Color> a, List<Color> b) {
    if (a.length != b.length) {
      return false;
    }
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) {
        return false;
      }
    }
    return true;
  }
}
