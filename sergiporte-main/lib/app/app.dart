import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_theme.dart';
import '../ui/screens/onboarding/onboarding_screen.dart';
import '../ui/screens/shell/shell_screen.dart';
import '../ui/screens/splash/animated_splash_screen.dart';
import '../ui/screens/startup/startup_error_screen.dart';
import 'app_services.dart';
import 'routes.dart';

/// Root widget. The animated splash waits for start-up (database, catalogue
/// import); then the first run opens the onboarding and later runs open the
/// shell. A start-up error opens an error screen instead of hanging.
class SergiporteApp extends StatefulWidget {
  const SergiporteApp({super.key, required this.initialisation, this.retry});

  /// Start-up work that the animated splash waits for.
  final Future<AppServices> initialisation;

  /// Starts the work again after an error; by default the error screen asks
  /// the user to reopen the app.
  final Future<AppServices> Function()? retry;

  @override
  State<SergiporteApp> createState() => _SergiporteAppState();
}

class _SergiporteAppState extends State<SergiporteApp> {
  final AppServicesHolder _holder = AppServicesHolder();
  final GlobalKey<NavigatorState> _navigator = GlobalKey<NavigatorState>();
  bool _onboardingDone = false;
  late Future<void> _ready = _prepare(widget.initialisation);

  Future<void> _prepare(Future<AppServices> initialisation) async {
    final AppServices services = await initialisation;
    _holder.services = services;
    _onboardingDone = await services.profile.onboardingDone();
  }

  void _onSplashFinished(BuildContext context, Object? error) {
    final bool reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final Widget next;
    if (error != null || !_holder.isReady) {
      next = StartupErrorScreen(onRetry: _retry);
    } else if (_onboardingDone) {
      next = const ShellScreen();
    } else {
      next = const OnboardingScreen();
    }
    _navigator.currentState?.pushReplacement(fadeRoute<void>(next, instant: reduceMotion));
  }

  void _retry() {
    final Future<AppServices> Function()? retry = widget.retry;
    if (retry == null) {
      return;
    }
    setState(() {
      _ready = _prepare(retry());
    });
    _navigator.currentState?.pushReplacement(
      MaterialPageRoute<void>(builder: (BuildContext context) => _splash(context)),
    );
  }

  Widget _splash(BuildContext context) {
    return AnimatedSplashScreen(
      initialisation: _ready,
      onFinished: (Object? error) => _onSplashFinished(context, error),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Provider<AppServicesHolder>.value(
      value: _holder,
      child: MaterialApp(
        title: 'Sergiporte',
        debugShowCheckedModeBanner: false,
        navigatorKey: _navigator,
        theme: AppTheme.light(),
        locale: const Locale('pt', 'BR'),
        supportedLocales: const <Locale>[Locale('pt', 'BR')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Builder(builder: _splash),
      ),
    );
  }
}
