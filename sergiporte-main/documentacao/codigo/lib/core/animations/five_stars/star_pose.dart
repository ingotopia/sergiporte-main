import 'package:flutter/widgets.dart';

/// State of one star at one instant of a choreography.
@immutable
class StarPose {
  const StarPose({
    this.position = Offset.zero,
    this.scale = 1.0,
    this.rotation = 0.0,
    this.opacity = 1.0,
    this.fill = 1.0,
  });

  /// Centre of the star, in symbol units relative to the symbol centre.
  final Offset position;

  /// Multiplier of the star's rest radius.
  final double scale;

  /// Rotation in radians (0 = pointing up). Stars have five-fold symmetry, so
  /// any multiple of 72 degrees looks the same as 0.
  final double rotation;

  /// Overall opacity, from 0 to 1.
  final double opacity;

  /// 1 draws a solid star, 0 only its outline; values in between cross-fade.
  final double fill;

  StarPose copyWith({
    Offset? position,
    double? scale,
    double? rotation,
    double? opacity,
    double? fill,
  }) {
    return StarPose(
      position: position ?? this.position,
      scale: scale ?? this.scale,
      rotation: rotation ?? this.rotation,
      opacity: opacity ?? this.opacity,
      fill: fill ?? this.fill,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is StarPose &&
        other.position == position &&
        other.scale == scale &&
        other.rotation == rotation &&
        other.opacity == opacity &&
        other.fill == fill;
  }

  @override
  int get hashCode => Object.hash(position, scale, rotation, opacity, fill);

  @override
  String toString() {
    return 'StarPose(position: $position, scale: ${scale.toStringAsFixed(3)}, '
        'rotation: ${rotation.toStringAsFixed(3)}, '
        'opacity: ${opacity.toStringAsFixed(3)}, fill: ${fill.toStringAsFixed(3)})';
  }
}
