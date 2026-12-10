import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:sergiporte/core/animations/five_stars/choreographies.dart';
import 'package:sergiporte/core/animations/five_stars/star_geometry.dart';
import 'package:sergiporte/core/animations/five_stars/star_pose.dart';

const double _epsilon = 1e-6;

/// Rotation folded into (-36, 36] degrees, since a star looks the same after
/// every fifth of a turn.
double _visibleRotation(double rotation) {
  double folded = rotation % kFifthTurn;
  if (folded > kFifthTurn / 2) {
    folded -= kFifthTurn;
  }
  return folded;
}

/// Whether two sets of poses draw the same picture: the centre stars match
/// and every corner star of [a] has a matching corner star in [b], wherever
/// it is.
bool _samePicture(List<StarPose> a, List<StarPose> b) {
  bool same(StarPose p, StarPose q) {
    return (p.position - q.position).distance < _epsilon &&
        (p.scale - q.scale).abs() < _epsilon &&
        (_visibleRotation(p.rotation) - _visibleRotation(q.rotation)).abs() < _epsilon &&
        (p.opacity - q.opacity).abs() < _epsilon &&
        (p.fill - q.fill).abs() < _epsilon;
  }

  const int centre = FiveStarsLayout.centreIndex;
  if (!same(a[centre], b[centre])) {
    return false;
  }
  final List<StarPose> unmatched = <StarPose>[for (int i = 0; i < 4; i++) b[i]];
  for (int i = 0; i < 4; i++) {
    final int match = unmatched.indexWhere((StarPose other) => same(a[i], other));
    if (match < 0) {
      return false;
    }
    unmatched.removeAt(match);
  }
  return true;
}

void _expectAtRest(List<StarPose> poses) {
  expect(poses, hasLength(FiveStarsLayout.starCount));
  for (int i = 0; i < poses.length; i++) {
    final StarPose pose = poses[i];
    final Offset target = FiveStarsLayout.restPositions[i];
    expect((pose.position - target).distance, lessThan(_epsilon), reason: 'star $i position');
    expect(pose.scale, closeTo(1.0, _epsilon), reason: 'star $i scale');
    expect(_visibleRotation(pose.rotation), closeTo(0.0, _epsilon), reason: 'star $i rotation');
    expect(pose.opacity, closeTo(1.0, _epsilon), reason: 'star $i opacity');
    expect(pose.fill, closeTo(1.0, _epsilon), reason: 'star $i fill');
  }
}

void main() {
  final Map<String, StarChoreography> all = <String, StarChoreography>{
    'rest': const RestChoreography(),
    'gather': const GatherChoreography(),
    'gather (short spread)': const GatherChoreography(spread: 0.5),
    'orbit': const OrbitChoreography(),
    'pulse': const PulseChoreography(),
    'pulse (opacity only)': const PulseChoreography.opacityOnly(),
    'stamp': const StampChoreography(),
    'celebrate': const CelebrateChoreography(),
    for (int level = 0; level <= 5; level++)
      'constellation $level': ConstellationChoreography(litStars: level),
  };

  group('every choreography', () {
    for (final MapEntry<String, StarChoreography> entry in all.entries) {
      test('${entry.key} returns five valid poses over the whole timeline', () {
        for (int step = 0; step <= 100; step++) {
          final List<StarPose> poses = entry.value.posesAt(step / 100);
          expect(poses, hasLength(FiveStarsLayout.starCount));
          for (final StarPose pose in poses) {
            expect(pose.opacity, inInclusiveRange(0.0, 1.0));
            expect(pose.fill, inInclusiveRange(0.0, 1.0));
            expect(pose.scale, greaterThanOrEqualTo(0.0));
            expect(pose.position.dx.isFinite && pose.position.dy.isFinite, isTrue);
          }
        }
      });
    }

    test('clamps progress outside 0..1', () {
      for (final StarChoreography choreography in all.values) {
        expect(choreography.posesAt(-0.5), choreography.posesAt(0.0));
        expect(choreography.posesAt(1.5), choreography.posesAt(1.0));
      }
    });
  });

  group('GatherChoreography', () {
    const GatherChoreography gather = GatherChoreography();

    test('starts with every star hidden', () {
      for (final StarPose pose in gather.posesAt(0.0)) {
        expect(pose.opacity, 0.0);
      }
    });

    test('ends with the symbol at rest', () {
      _expectAtRest(gather.posesAt(1.0));
    });

    test('brings the four corner stars before the centre star', () {
      final List<StarPose> midway = gather.posesAt(0.5);
      for (int i = 0; i < 4; i++) {
        expect(midway[i].opacity, closeTo(1.0, _epsilon), reason: 'corner star $i');
      }
      expect(midway[FiveStarsLayout.centreIndex].opacity, 0.0);
    });

    test('moves each corner star along its own path', () {
      final List<StarPose> early = gather.posesAt(0.3);
      final Set<String> directions = <String>{
        for (int i = 0; i < 4; i++)
          (early[i].position - FiveStarsLayout.restPositions[i]).direction.toStringAsFixed(2),
      };
      expect(directions, hasLength(4));
    });

    test('a smaller spread keeps the stars closer to the symbol', () {
      const GatherChoreography close = GatherChoreography(spread: 0.5);
      final double far = (gather.posesAt(0.1)[0].position).distance;
      final double near = (close.posesAt(0.1)[0].position).distance;
      expect(near, lessThan(far));
    });
  });

  group('loops', () {
    test('orbit ends where it starts, so the loop has no seam', () {
      const OrbitChoreography orbit = OrbitChoreography();
      expect(orbit.isLoop, isTrue);
      expect(_samePicture(orbit.posesAt(0.0), orbit.posesAt(1.0)), isTrue);
      _expectAtRest(orbit.posesAt(0.0));
    });

    test('orbit keeps the corner stars on a circle around the centre', () {
      const OrbitChoreography orbit = OrbitChoreography();
      for (int step = 0; step <= 20; step++) {
        final List<StarPose> poses = orbit.posesAt(step / 20);
        for (int i = 0; i < 4; i++) {
          expect(
            poses[i].position.distance,
            inInclusiveRange(FiveStarsLayout.ringRadius * 0.87, FiveStarsLayout.ringRadius + _epsilon),
          );
        }
      }
    });

    test('pulse is periodic', () {
      const PulseChoreography pulse = PulseChoreography();
      expect(_samePicture(pulse.posesAt(0.0), pulse.posesAt(1.0)), isTrue);
    });

    test('the opacity-only pulse never moves or resizes a star', () {
      const PulseChoreography calm = PulseChoreography.opacityOnly();
      for (int step = 0; step <= 50; step++) {
        final List<StarPose> poses = calm.posesAt(step / 50);
        for (int i = 0; i < poses.length; i++) {
          expect(poses[i].position, FiveStarsLayout.restPositions[i]);
          expect(poses[i].scale, 1.0);
          expect(poses[i].rotation, 0.0);
        }
      }
    });
  });

  group('one-shot choreographies end at rest', () {
    test('stamp', () => _expectAtRest(const StampChoreography().posesAt(1.0)));
    test('celebrate', () => _expectAtRest(const CelebrateChoreography().posesAt(1.0)));
    test('celebrate also starts at rest', () {
      _expectAtRest(const CelebrateChoreography().posesAt(0.0));
    });

    test('stamp is invisible before it drops and lands at the impact time', () {
      const StampChoreography stamp = StampChoreography();
      expect(stamp.posesAt(0.0).every((StarPose p) => p.opacity == 0.0), isTrue);
      final List<StarPose> landing = stamp.posesAt(stamp.impact);
      expect(landing[FiveStarsLayout.centreIndex].scale, closeTo(1.0, _epsilon));
    });
  });

  group('ConstellationChoreography', () {
    List<double> fills(int lit) => <double>[
          for (final StarPose pose in ConstellationChoreography(litStars: lit).posesAt(1.0))
            pose.fill,
        ];

    test('lights the corner stars first and the centre star last', () {
      expect(fills(0), <double>[0, 0, 0, 0, 0]);
      expect(fills(1), <double>[1, 0, 0, 0, 0]);
      expect(fills(3), <double>[1, 1, 1, 0, 0]);
      expect(fills(4), <double>[1, 1, 1, 1, 0]);
      expect(fills(5), <double>[1, 1, 1, 1, 1]);
    });

    test('ignores impossible levels', () {
      expect(fills(-2), fills(0));
      expect(fills(9), fills(5));
    });

    test('reveals the newest star as the animation runs', () {
      const ConstellationChoreography level = ConstellationChoreography(litStars: 2);
      expect(level.posesAt(0.0)[1].fill, 0.0);
      expect(level.posesAt(1.0)[1].fill, 1.0);
      expect(level.posesAt(0.0)[0].fill, 1.0);
    });

    test('compares by value', () {
      expect(
        const ConstellationChoreography(litStars: 3),
        ConstellationChoreography(litStars: math.min(3, 4)),
      );
    });
  });

  group('geometry', () {
    test('the unit star has ten vertices on two circles', () {
      final List<Offset> vertices = unitStarVertices();
      expect(vertices, hasLength(10));
      for (int k = 0; k < vertices.length; k++) {
        final double expected = k.isEven ? 1.0 : FiveStarsLayout.innerRadiusRatio;
        expect(vertices[k].distance, closeTo(expected, _epsilon));
      }
      expect(vertices.first.dx, closeTo(0.0, _epsilon));
      expect(vertices.first.dy, closeTo(-1.0, _epsilon));
    });

    test('the symbol fits inside its unit box at rest', () {
      for (int i = 0; i < FiveStarsLayout.starCount; i++) {
        final Offset centre = FiveStarsLayout.restPositions[i];
        final double radius = FiveStarsLayout.radiusOf(i);
        expect(centre.dx.abs() + radius, lessThanOrEqualTo(0.5 + _epsilon));
        expect(centre.dy.abs() + radius, lessThanOrEqualTo(0.5 + _epsilon));
      }
    });
  });
}
