import 'package:flutter/material.dart';

import '../../core/animations/five_stars/choreographies.dart';
import '../../core/animations/five_stars/five_stars_painter.dart';

/// Hero tags shared by screens that show the symbol, so it can fly between
/// the splash and the first screen.
abstract final class SergiporteHeroTags {
  static const String symbol = 'sergiporte-symbol';
}

/// Hero flight for the symbol: cross-fades the symbol of the screen being
/// left into the symbol of the screen being opened, so its colour changes
/// smoothly (cream on the red splash, red on light screens) while it flies.
Widget symbolFlightShuttle(
  BuildContext flightContext,
  Animation<double> animation,
  HeroFlightDirection flightDirection,
  BuildContext fromHeroContext,
  BuildContext toHeroContext,
) {
  final Widget from = (fromHeroContext.widget as Hero).child;
  final Widget to = (toHeroContext.widget as Hero).child;
  return AnimatedBuilder(
    animation: animation,
    builder: (BuildContext context, Widget? child) {
      final double raw = flightDirection == HeroFlightDirection.push
          ? animation.value
          : 1.0 - animation.value;
      final double t = raw < 0.0 ? 0.0 : (raw > 1.0 ? 1.0 : raw);
      return Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Opacity(opacity: 1.0 - t, child: from),
          Opacity(opacity: t, child: to),
        ],
      );
    },
  );
}

/// The Sergiporte symbol at rest.
class FiveStarsSymbol extends StatelessWidget {
  const FiveStarsSymbol({
    super.key,
    this.size = 48.0,
    this.colour,
    this.centreColour,
    this.semanticLabel,
  });

  final double size;

  /// Defaults to the theme's primary colour.
  final Color? colour;

  /// Colour of the centre star; defaults to [colour].
  final Color? centreColour;

  /// Describe the symbol for screen readers only when it carries meaning;
  /// leave null when it is decorative.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return AnimatedFiveStars(
      animation: kAlwaysCompleteAnimation,
      choreography: const RestChoreography(),
      size: size,
      colour: colour,
      centreColour: centreColour,
      semanticLabel: semanticLabel,
    );
  }
}

/// Paints [choreography] driven by an external [animation]. Use it when a
/// screen orchestrates several animations with one controller (the splash);
/// otherwise prefer [FiveStarsPlayer], which owns its controller.
class AnimatedFiveStars extends StatelessWidget {
  const AnimatedFiveStars({
    super.key,
    required this.animation,
    required this.choreography,
    this.size = 48.0,
    this.colour,
    this.centreColour,
    this.semanticLabel,
  });

  final Animation<double> animation;
  final StarChoreography choreography;
  final double size;
  final Color? colour;
  final Color? centreColour;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final Color base = colour ?? Theme.of(context).colorScheme.primary;
    final Widget painting = RepaintBoundary(
      child: CustomPaint(
        size: Size.square(size),
        painter: FiveStarsPainter(
          choreography: choreography,
          progress: animation,
          colours: <Color>[base, base, base, base, centreColour ?? base],
        ),
      ),
    );
    if (semanticLabel == null) {
      return ExcludeSemantics(child: painting);
    }
    return Semantics(
      label: semanticLabel,
      image: true,
      child: ExcludeSemantics(child: painting),
    );
  }
}

/// Calls [onReached] when a playing [FiveStarsPlayer] crosses [at].
@immutable
class FiveStarsCue {
  const FiveStarsCue({required this.at, required this.onReached});

  final double at;
  final VoidCallback onReached;
}

/// Plays a [StarChoreography] once or in a loop with its own controller.
///
/// * Change [trigger] to play again from the start (for example, a counter
///   incremented by a button).
/// * When the platform asks for reduced motion (`MediaQuery.disableAnimations`),
///   it plays [reducedMotionChoreography] instead, or, if that is null, jumps
///   straight to the final pose.
/// * The controller is disposed with the widget.
class FiveStarsPlayer extends StatefulWidget {
  const FiveStarsPlayer({
    super.key,
    required this.choreography,
    required this.duration,
    this.loop = false,
    this.autoplay = true,
    this.trigger,
    this.size = 48.0,
    this.colour,
    this.centreColour,
    this.semanticLabel,
    this.reducedMotionChoreography,
    this.reducedMotionDuration,
    this.cues = const <FiveStarsCue>[],
    this.onCompleted,
  });

  final StarChoreography choreography;
  final Duration duration;
  final bool loop;
  final bool autoplay;
  final Object? trigger;
  final double size;
  final Color? colour;
  final Color? centreColour;
  final String? semanticLabel;
  final StarChoreography? reducedMotionChoreography;
  final Duration? reducedMotionDuration;
  final List<FiveStarsCue> cues;

  /// Called after a one-shot animation ends (not used by loops).
  final VoidCallback? onCompleted;

  @override
  State<FiveStarsPlayer> createState() => _FiveStarsPlayerState();
}

class _FiveStarsPlayerState extends State<FiveStarsPlayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: widget.duration);
  bool _configured = false;
  bool _reduceMotion = false;
  double _previous = 0.0;

  @override
  void initState() {
    super.initState();
    _controller
      ..addListener(_checkCues)
      ..addStatusListener(_handleStatus);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (!_configured || reduce != _reduceMotion) {
      _configured = true;
      _reduceMotion = reduce;
      _configure(play: widget.autoplay);
    }
  }

  @override
  void didUpdateWidget(FiveStarsPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trigger != widget.trigger ||
        oldWidget.loop != widget.loop ||
        oldWidget.duration != widget.duration ||
        oldWidget.reducedMotionDuration != widget.reducedMotionDuration) {
      _configure(play: true);
    }
  }

  StarChoreography get _choreography => _reduceMotion
      ? (widget.reducedMotionChoreography ?? widget.choreography)
      : widget.choreography;

  void _configure({required bool play}) {
    _controller.stop();
    _controller.duration = _reduceMotion
        ? (widget.reducedMotionDuration ?? widget.duration)
        : widget.duration;
    if (_reduceMotion && widget.reducedMotionChoreography == null) {
      // No movement: show the final pose at once.
      _previous = 0.0;
      _controller
        ..value = 0.0
        ..value = 1.0;
      return;
    }
    if (!play) {
      return;
    }
    _previous = 0.0;
    if (widget.loop) {
      _controller.repeat();
    } else {
      _controller.forward(from: 0.0);
    }
  }

  void _checkCues() {
    final double value = _controller.value;
    for (final FiveStarsCue cue in widget.cues) {
      final bool crossed = _previous < cue.at && value >= cue.at;
      final bool wrapped =
          widget.loop && value < _previous && (cue.at > _previous || cue.at <= value);
      if (crossed || wrapped) {
        cue.onReached();
      }
    }
    _previous = value;
  }

  void _handleStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && !widget.loop) {
      // The status may change during a build (reduced motion), so the
      // callback runs after the frame.
      WidgetsBinding.instance.addPostFrameCallback((Duration _) {
        if (mounted) {
          widget.onCompleted?.call();
        }
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedFiveStars(
      animation: _controller,
      choreography: _choreography,
      size: widget.size,
      colour: widget.colour,
      centreColour: widget.centreColour,
      semanticLabel: widget.semanticLabel,
    );
  }
}
