import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'star_geometry.dart';
import 'star_pose.dart';

/// One fifth of a turn: rotating a star by this angle leaves it unchanged.
const double kFifthTurn = 2 * math.pi / 5;

/// The symbol at rest.
const List<StarPose> kRestPoses = <StarPose>[
  StarPose(
    position: Offset(-FiveStarsLayout.cornerOffset, -FiveStarsLayout.cornerOffset),
  ),
  StarPose(
    position: Offset(FiveStarsLayout.cornerOffset, -FiveStarsLayout.cornerOffset),
  ),
  StarPose(
    position: Offset(FiveStarsLayout.cornerOffset, FiveStarsLayout.cornerOffset),
  ),
  StarPose(
    position: Offset(-FiveStarsLayout.cornerOffset, FiveStarsLayout.cornerOffset),
  ),
  StarPose(),
];

/// A choreography maps a progress value `t` (0 to 1) to the pose of each of
/// the five stars. It is pure and stateless: widgets drive it with an
/// [Animation] and paint the result, so the same movement can be reused
/// anywhere (splash, loaders, passport stamps, achievements, levels).
@immutable
abstract class StarChoreography {
  const StarChoreography();

  /// Poses of the five stars, in [FiveStarsLayout] order, at progress [t].
  List<StarPose> posesAt(double t);

  /// Whether `posesAt(0)` and `posesAt(1)` show the same picture, so the
  /// choreography can repeat without a visible seam.
  bool get isLoop => false;
}

/// The symbol at rest, for static use.
class RestChoreography extends StarChoreography {
  const RestChoreography();

  @override
  List<StarPose> posesAt(double t) => kRestPoses;
}

/// Path of one corner star in a [GatherChoreography].
@immutable
class GatherFlight {
  const GatherFlight({
    required this.from,
    required this.control,
    required this.startRotation,
    required this.begin,
    required this.end,
  });

  /// Starting point, in symbol units.
  final Offset from;

  /// Control point of the quadratic curve that ends at the rest position.
  final Offset control;

  /// Rotation at the start; it unwinds to 0 on landing.
  final double startRotation;

  /// Part of the timeline (0 to 1) used by this star.
  final double begin;
  final double end;
}

/// "Reunir": the four corner stars arrive one after the other along curved
/// paths, spinning into place; then the centre star appears and the corner
/// stars give a small breath outwards as the composition settles.
class GatherChoreography extends StarChoreography {
  const GatherChoreography({
    this.flights = defaultFlights,
    this.spread = 1.0,
    this.startScale = 0.35,
    this.centreBegin = 0.52,
    this.settleBegin = 0.78,
    this.settleAmplitude = 0.035,
  });

  /// Four flights, one per corner star, in [FiveStarsLayout] order.
  static const List<GatherFlight> defaultFlights = <GatherFlight>[
    GatherFlight(
      from: Offset(-1.55, 0.45),
      control: Offset(-1.15, -0.95),
      startRotation: -0.8 * math.pi,
      begin: 0.00,
      end: 0.58,
    ),
    GatherFlight(
      from: Offset(0.35, -1.55),
      control: Offset(1.15, -1.10),
      startRotation: 0.8 * math.pi,
      begin: 0.07,
      end: 0.65,
    ),
    GatherFlight(
      from: Offset(1.60, 0.20),
      control: Offset(1.20, 1.10),
      startRotation: -0.8 * math.pi,
      begin: 0.14,
      end: 0.72,
    ),
    GatherFlight(
      from: Offset(-0.25, 1.60),
      control: Offset(-1.15, 1.15),
      startRotation: 0.8 * math.pi,
      begin: 0.21,
      end: 0.79,
    ),
  ];

  /// Must hold exactly four flights.
  final List<GatherFlight> flights;

  /// Scales the distance travelled: below 1 keeps the flight close to the
  /// symbol, which suits small sizes inside dense layouts.
  final double spread;

  /// Scale of a corner star when it appears.
  final double startScale;

  /// Moment the centre star starts to appear.
  final double centreBegin;

  /// Moment the composition starts to settle.
  final double settleBegin;

  /// How far the corner stars breathe outwards while settling.
  final double settleAmplitude;

  @override
  List<StarPose> posesAt(double t) {
    final double time = _clamp01(t);
    final double settle =
        settleAmplitude * math.sin(math.pi * _unit(time, settleBegin, 1.0));
    final List<StarPose> poses = <StarPose>[];
    for (int i = 0; i < 4; i++) {
      final GatherFlight flight = flights[i];
      final double u = _unit(time, flight.begin, flight.end);
      final double travel = Curves.easeOutCubic.transform(u);
      final Offset target = FiveStarsLayout.restPositions[i];
      final Offset from = target + (flight.from - target) * spread;
      final Offset control = target + (flight.control - target) * spread;
      poses.add(
        StarPose(
          position: _quadratic(from, control, target, travel) +
              FiveStarsLayout.outwardDirection(i) * settle,
          scale: _lerp(startScale, 1.0, Curves.easeOutBack.transform(u)),
          rotation: flight.startRotation * (1.0 - travel),
          opacity: Curves.easeOut.transform(_unit(u, 0.0, 0.25)),
        ),
      );
    }
    final double c = _unit(time, centreBegin, 1.0);
    poses.add(
      StarPose(
        scale: Curves.easeOutBack.transform(c),
        rotation: -0.4 * math.pi * (1.0 - Curves.easeOutCubic.transform(c)),
        opacity: Curves.easeOut.transform(_unit(c, 0.0, 0.3)),
      ),
    );
    return poses;
  }
}

/// "Ciranda" (loading loop): like a circle dance, each corner star moves a
/// quarter turn around the centre, one after the other, while the centre star
/// breathes. After one cycle every star stands where its neighbour was, so the
/// loop has no seam.
///
/// `3 * stagger + travel` must not exceed 1.
class OrbitChoreography extends StarChoreography {
  const OrbitChoreography({
    this.stagger = 0.12,
    this.travel = 0.64,
    this.inwardPull = 0.12,
    this.scaleSwell = 0.12,
    this.centrePulse = 0.10,
  });

  final double stagger;
  final double travel;

  /// How much a moving star leans towards the centre mid-way.
  final double inwardPull;

  /// How much a moving star grows mid-way.
  final double scaleSwell;

  /// How much the centre star shrinks at the middle of the cycle.
  final double centrePulse;

  @override
  bool get isLoop => true;

  @override
  List<StarPose> posesAt(double t) {
    final double time = _clamp01(t);
    final List<StarPose> poses = <StarPose>[];
    for (int i = 0; i < 4; i++) {
      final double begin = i * stagger;
      final double u =
          Curves.easeInOutCubic.transform(_unit(time, begin, begin + travel));
      final double bump = math.sin(math.pi * u);
      final double angle = FiveStarsLayout.ringAngles[i] + math.pi / 2 * u;
      final double radius = FiveStarsLayout.ringRadius * (1.0 - inwardPull * bump);
      poses.add(
        StarPose(
          position: Offset(radius * math.cos(angle), radius * math.sin(angle)),
          scale: 1.0 + scaleSwell * bump,
          rotation: kFifthTurn * u,
        ),
      );
    }
    final double s = math.sin(math.pi * time);
    poses.add(
      StarPose(
        scale: 1.0 - centrePulse * s * s,
        rotation: kFifthTurn * Curves.easeInOutCubic.transform(time),
      ),
    );
    return poses;
  }
}

/// "Pulso" (loading loop): the stars light up one after the other without
/// moving. [PulseChoreography.opacityOnly] changes opacity only and is the
/// loader used when the platform asks for reduced motion.
class PulseChoreography extends StarChoreography {
  const PulseChoreography({
    this.order = const <int>[0, 1, 2, 3, 4],
    this.window = 0.36,
    this.restOpacity = 0.28,
    this.scaleSwell = 0.14,
  });

  /// Opacity-only variant for reduced motion.
  const PulseChoreography.opacityOnly() : this(scaleSwell: 0.0);

  /// Order in which the stars light up.
  final List<int> order;

  /// Share of the cycle during which one star is lit.
  final double window;

  /// Opacity of a star that is not lit.
  final double restOpacity;

  /// Growth of a star at the peak of its light.
  final double scaleSwell;

  @override
  bool get isLoop => true;

  @override
  List<StarPose> posesAt(double t) {
    final double time = _clamp01(t);
    final List<StarPose> poses = List<StarPose>.of(kRestPoses);
    for (int k = 0; k < order.length; k++) {
      final int index = order[k];
      final double u = (time - k / order.length) % 1.0;
      final double s = u < window ? math.sin(math.pi * u / window) : 0.0;
      final double bump = s * s;
      poses[index] = poses[index].copyWith(
        opacity: restOpacity + (1.0 - restOpacity) * bump,
        scale: 1.0 + scaleSwell * bump,
      );
    }
    return poses;
  }
}

/// "Carimbar": the whole symbol drops from above like a rubber stamp,
/// squashes on impact and the corner stars spring outwards before settling.
/// [impact] is the progress value at which it touches the page; widgets use
/// it to trigger haptic feedback.
class StampChoreography extends StarChoreography {
  const StampChoreography({
    this.impact = 0.42,
    this.dropScale = 1.9,
    this.dropRotation = -0.21,
    this.squash = 0.07,
    this.popDistance = 0.08,
  });

  final double impact;
  final double dropScale;
  final double dropRotation;
  final double squash;
  final double popDistance;

  @override
  List<StarPose> posesAt(double t) {
    final double time = _clamp01(t);
    final double approach = Curves.easeInCubic.transform(_unit(time, 0.0, impact));
    final double after = _unit(time, impact, 1.0);
    final double groupScale = _lerp(dropScale, 1.0, approach) -
        squash * math.sin(math.pi * _unit(time, impact, impact + 0.2));
    final double groupRotation = dropRotation * (1.0 - approach);
    final double opacity = Curves.easeOut.transform(_unit(time, 0.0, impact * 0.6));
    final double pop = popDistance *
        (1.0 - after) *
        math.exp(-3.0 * after) *
        math.sin(3.0 * math.pi * after);
    return <StarPose>[
      for (int i = 0; i < FiveStarsLayout.starCount; i++)
        _groupPose(
          i,
          groupScale,
          groupRotation,
          opacity,
          i == FiveStarsLayout.centreIndex ? 0.0 : pop,
        ),
    ];
  }
}

/// "Celebrar": the corner stars burst outwards with a spin and snap back,
/// while the centre star swells. Used when a medal or challenge is unlocked.
class CelebrateChoreography extends StarChoreography {
  const CelebrateChoreography({
    this.burstEnd = 0.38,
    this.burstDistance = 0.75,
    this.centreSwell = 0.3,
  });

  final double burstEnd;
  final double burstDistance;
  final double centreSwell;

  @override
  List<StarPose> posesAt(double t) {
    final double time = _clamp01(t);
    final double burst = Curves.easeOutCubic.transform(_unit(time, 0.0, burstEnd));
    final double back = Curves.easeOutBack.transform(_unit(time, burstEnd, 1.0));
    final double spread = burstDistance * burst * (1.0 - back);
    // Two fifths of a turn out and two more on the way back: upright at rest.
    final double spin = kFifthTurn * 2.0 * (burst + back);
    final double dim = 1.0 - 0.15 * math.sin(math.pi * time);
    return <StarPose>[
      for (int i = 0; i < 4; i++)
        StarPose(
          position: FiveStarsLayout.restPositions[i] * (1.0 + spread),
          scale: 1.0 + 0.2 * burst * (1.0 - back),
          rotation: spin,
          opacity: dim,
        ),
      StarPose(
        scale: 1.0 + centreSwell * burst * (1.0 - back),
        rotation: -0.5 * spin,
      ),
    ];
  }
}

/// "Constelação": the five levels of the passport. Lit stars are solid and
/// the others are outlines, so the level never depends on colour alone. The
/// corner stars light up first and the centre star completes the symbol at
/// level 5, mirroring the order of [GatherChoreography]. With an animation,
/// `t` reveals the newest star; at rest use `t = 1`.
///
/// Associating the stars with levels is a Sergiporte design decision, not an
/// interpretation of the flag of Sergipe.
class ConstellationChoreography extends StarChoreography {
  const ConstellationChoreography({
    required this.litStars,
    this.order = lightingOrder,
    this.unlitOpacity = 0.55,
  });

  static const List<int> lightingOrder = <int>[0, 1, 2, 3, 4];

  /// Number of lit stars, from 0 to 5.
  final int litStars;
  final List<int> order;
  final double unlitOpacity;

  @override
  List<StarPose> posesAt(double t) {
    final double time = _clamp01(t);
    final int lit = math.max(0, math.min(FiveStarsLayout.starCount, litStars));
    final List<StarPose> poses = List<StarPose>.of(kRestPoses);
    for (int k = 0; k < order.length; k++) {
      final int index = order[k];
      if (k >= lit) {
        poses[index] = poses[index].copyWith(fill: 0.0, opacity: unlitOpacity);
      } else if (k == lit - 1) {
        final double reveal = Curves.easeOut.transform(time);
        poses[index] = poses[index].copyWith(
          fill: reveal,
          opacity: _lerp(unlitOpacity, 1.0, reveal),
          scale: 1.0 + 0.25 * math.sin(math.pi * time),
        );
      }
    }
    return poses;
  }

  @override
  bool operator ==(Object other) {
    return other is ConstellationChoreography &&
        other.litStars == litStars &&
        other.unlitOpacity == unlitOpacity &&
        _sameInts(other.order, order);
  }

  @override
  int get hashCode => Object.hash(litStars, unlitOpacity, Object.hashAll(order));
}

double _clamp01(double value) => value < 0.0 ? 0.0 : (value > 1.0 ? 1.0 : value);

/// Position of [t] inside the window from [begin] to [end], clamped to 0..1.
double _unit(double t, double begin, double end) {
  if (end <= begin) {
    return t >= end ? 1.0 : 0.0;
  }
  return _clamp01((t - begin) / (end - begin));
}

double _lerp(double a, double b, double t) => a + (b - a) * t;

Offset _quadratic(Offset a, Offset control, Offset b, double t) {
  final double u = 1.0 - t;
  return a * (u * u) + control * (2.0 * u * t) + b * (t * t);
}

Offset _rotate(Offset point, double angle) {
  final double c = math.cos(angle);
  final double s = math.sin(angle);
  return Offset(point.dx * c - point.dy * s, point.dx * s + point.dy * c);
}

StarPose _groupPose(
  int index,
  double scale,
  double rotation,
  double opacity,
  double radialExtra,
) {
  final Offset local = FiveStarsLayout.restPositions[index] * scale +
      FiveStarsLayout.outwardDirection(index) * radialExtra;
  return StarPose(
    position: _rotate(local, rotation),
    scale: scale,
    rotation: rotation,
    opacity: opacity,
  );
}

bool _sameInts(List<int> a, List<int> b) {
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
