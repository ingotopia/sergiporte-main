import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sergiporte/core/theme/app_theme.dart';
import 'package:sergiporte/ui/screens/splash/animated_splash_screen.dart';

Widget _splash(Future<void> initialisation, List<Object?> finished, {bool reduceMotion = false}) {
  return MaterialApp(
    theme: AppTheme.light(),
    home: Builder(
      builder: (BuildContext context) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
          child: AnimatedSplashScreen(
            initialisation: initialisation,
            onFinished: finished.add,
          ),
        );
      },
    ),
  );
}

void main() {
  testWidgets('waits for the app and then finishes once', (WidgetTester tester) async {
    final Completer<void> loading = Completer<void>();
    final List<Object?> finished = <Object?>[];
    await tester.pumpWidget(_splash(loading.future, finished));

    // The introduction ends and the stars keep dancing while the app loads.
    await tester.pump(const Duration(milliseconds: 1800));
    await tester.pump(const Duration(milliseconds: 1600));
    expect(finished, isEmpty);
    expect(tester.hasRunningAnimations, isTrue);

    loading.complete();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump();
    expect(finished, <Object?>[null]);

    await tester.pump(const Duration(seconds: 1));
    expect(finished, hasLength(1));
  });

  testWidgets('does not pad a fast start-up with the full animation', (WidgetTester tester) async {
    final List<Object?> finished = <Object?>[];
    await tester.pumpWidget(_splash(Future<void>.value(), finished));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    // Finished well before the 1.7 s introduction would have ended.
    expect(finished, <Object?>[null]);
  });

  testWidgets('with reduced motion it closes as soon as the app is ready', (WidgetTester tester) async {
    final Completer<void> loading = Completer<void>();
    final List<Object?> finished = <Object?>[];
    await tester.pumpWidget(_splash(loading.future, finished, reduceMotion: true));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.hasRunningAnimations, isFalse);
    expect(finished, isEmpty);

    loading.complete();
    await tester.pump();
    expect(finished, <Object?>[null]);
  });

  testWidgets('reports an initialisation error and still finishes', (WidgetTester tester) async {
    final Completer<void> loading = Completer<void>();
    final List<Object?> finished = <Object?>[];
    await tester.pumpWidget(_splash(loading.future, finished));
    loading.completeError(StateError('database unavailable'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();

    expect(tester.takeException(), isA<StateError>());
    expect(finished, hasLength(1));
    expect(finished.single, isA<StateError>());
  });

  testWidgets('shows the wordmark to screen readers as one word', (WidgetTester tester) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    await tester.pumpWidget(_splash(Completer<void>().future, <Object?>[]));
    await tester.pump(const Duration(milliseconds: 1800));
    expect(find.bySemanticsLabel('Sergiporte'), findsOneWidget);
    expect(find.text('SEU PASSAPORTE DE SABORES'), findsOneWidget);
    semantics.dispose();
  });
}
