import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/animations/five_stars/choreographies.dart';
import '../../../core/animations/motion_tokens.dart';
import '../../../core/theme/app_colours.dart';
import '../../../core/theme/app_typography.dart';
import '../../widgets/five_stars_symbol.dart';
import '../../widgets/mosaic_pattern.dart';
import '../../widgets/sergiporte_wordmark.dart';

/// Animated opening shown after the native splash, while [initialisation]
/// runs (database, catalogue import, preferences).
///
/// Timeline (master brief, section 8.1): red background, the four corner
/// stars arrive one by one, then the centre star, the composition settles,
/// the wordmark rises line by line and the tagline fades in. The mosaic
/// assembles in the top-right corner at the same time.
///
/// It never waits for the sake of the animation:
/// * if the app is ready before the introduction ends, the rest of the
///   introduction is compressed into at most [SergiporteMotion.fastForward];
/// * if the app is still loading when it ends, the stars dance the orbit
///   loop until it is ready, then return to rest within
///   [SergiporteMotion.settleLoop];
/// * with reduced motion the final composition is shown at once and the
///   screen closes as soon as the app is ready.
///
/// [onFinished] receives the initialisation error, or null. It is called
/// once; the caller decides where to go next.
class AnimatedSplashScreen extends StatefulWidget {
  const AnimatedSplashScreen({
    super.key,
    required this.initialisation,
    required this.onFinished,
    this.showMosaic = true,
  });

  final Future<void> initialisation;
  final ValueChanged<Object?> onFinished;
  final bool showMosaic;

  @override
  State<AnimatedSplashScreen> createState() => _AnimatedSplashScreenState();
}

class _AnimatedSplashScreenState extends State<AnimatedSplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _intro =
      AnimationController(vsync: this, duration: SergiporteMotion.splashIntro);
  late final AnimationController _waiting =
      AnimationController(vsync: this, duration: SergiporteMotion.orbitCycle);

  late final Animation<double> _stars =
      _intro.drive(CurveTween(curve: SergiporteMotion.splashStars));
  late final Animation<double> _mosaic =
      _intro.drive(CurveTween(curve: SergiporteMotion.splashMosaic));
  late final Animation<double> _firstLine =
      _intro.drive(CurveTween(curve: SergiporteMotion.splashFirstLine));
  late final Animation<double> _secondLine =
      _intro.drive(CurveTween(curve: SergiporteMotion.splashSecondLine));
  late final Animation<double> _tagline =
      _intro.drive(CurveTween(curve: SergiporteMotion.splashTagline));

  bool _started = false;
  bool _reduceMotion = false;
  bool _ready = false;
  bool _waitingForApp = false;
  bool _finished = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _intro.addStatusListener(_handleIntroStatus);
    widget.initialisation.then<void>(
      (_) => _handleReady(null),
      onError: (Object error, StackTrace stack) {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stack,
            library: 'sergiporte',
            context: ErrorDescription('while initialising the app'),
          ),
        );
        _handleReady(error);
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) {
      return;
    }
    _started = true;
    _reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (_reduceMotion) {
      _intro.value = 1.0;
    } else {
      _intro.forward();
    }
  }

  void _handleIntroStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) {
      return;
    }
    if (_ready) {
      _finish();
    } else if (!_reduceMotion) {
      setState(() => _waitingForApp = true);
      _waiting.repeat();
    }
  }

  void _handleReady(Object? error) {
    if (!mounted || _ready) {
      return;
    }
    _ready = true;
    _error = error;
    if (_reduceMotion) {
      _finish();
    } else if (_intro.isAnimating) {
      // Compress what is left of the introduction; completion finishes.
      _intro.animateTo(
        1.0,
        duration: SergiporteMotion.fastForward * (1.0 - _intro.value),
        curve: Curves.easeOut,
      );
    } else if (_waitingForApp) {
      _waiting
          .animateTo(
            1.0,
            duration: SergiporteMotion.settleLoop * (1.0 - _waiting.value),
          )
          .whenCompleteOrCancel(_finish);
    } else {
      _finish();
    }
  }

  void _finish() {
    if (_finished || !mounted) {
      return;
    }
    _finished = true;
    widget.onFinished(_error);
  }

  @override
  void dispose() {
    _intro.dispose();
    _waiting.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Size screen = MediaQuery.sizeOf(context);
    final double symbolSize = math.max(72.0, math.min(120.0, screen.shortestSide * 0.26));
    final double wordmarkSize = math.max(40.0, math.min(76.0, screen.width * 0.16));
    final double mosaicSide = screen.width * 0.68;

    return Scaffold(
      backgroundColor: AppColours.red,
      body: Stack(
        children: <Widget>[
          if (widget.showMosaic)
            Positioned(
              top: 0,
              right: 0,
              width: mosaicSide,
              height: mosaicSide,
              child: MosaicPattern(progress: _mosaic),
            ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 24, 28, 44),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Hero(
                    tag: SergiporteHeroTags.symbol,
                    flightShuttleBuilder: symbolFlightShuttle,
                    child: AnimatedFiveStars(
                      animation: _waitingForApp ? _waiting : _stars,
                      choreography: _waitingForApp
                          ? const OrbitChoreography()
                          : const GatherChoreography(),
                      size: symbolSize,
                      colour: AppColours.cream,
                    ),
                  ),
                  SizedBox(height: symbolSize * 0.32),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: SergiporteWordmark(
                      fontSize: wordmarkSize,
                      colour: AppColours.cream,
                      firstLineReveal: _firstLine,
                      secondLineReveal: _secondLine,
                    ),
                  ),
                  const SizedBox(height: 18),
                  FadeTransition(
                    opacity: _tagline,
                    child: Text(
                      'SEU PASSAPORTE DE SABORES',
                      style: AppTypography.text(
                        13,
                        weight: 700,
                        colour: AppColours.cream,
                        letterSpacing: 1.6,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
