import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sergiporte/core/animations/five_stars/choreographies.dart';
import 'package:sergiporte/core/theme/app_theme.dart';
import 'package:sergiporte/ui/widgets/five_stars_symbol.dart';
import 'package:sergiporte/ui/widgets/sergiporte_loader.dart';

Widget _host(Widget child, {bool reduceMotion = false}) {
  return MaterialApp(
    theme: AppTheme.light(),
    home: Builder(
      builder: (BuildContext context) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
          child: Scaffold(body: Center(child: child)),
        );
      },
    ),
  );
}

void main() {
  testWidgets('the loader is announced to screen readers', (WidgetTester tester) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    await tester.pumpWidget(_host(const SergiporteLoader()));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.bySemanticsLabel('Carregando'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('the loader keeps running in a loop', (WidgetTester tester) async {
    await tester.pumpWidget(_host(const SergiporteLoader()));
    for (int i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 400));
    }
    expect(tester.hasRunningAnimations, isTrue);
  });

  testWidgets('with reduced motion the loader still signals activity', (WidgetTester tester) async {
    await tester.pumpWidget(_host(const SergiporteLoader(), reduceMotion: true));
    await tester.pump(const Duration(milliseconds: 300));
    // The opacity-only pulse keeps ticking; nothing moves on screen.
    expect(tester.hasRunningAnimations, isTrue);
  });

  testWidgets('a one-shot player reports completion once', (WidgetTester tester) async {
    int completed = 0;
    await tester.pumpWidget(
      _host(
        FiveStarsPlayer(
          choreography: const GatherChoreography(),
          duration: const Duration(milliseconds: 600),
          onCompleted: () => completed++,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(completed, 0);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    expect(completed, 1);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('with reduced motion a one-shot player jumps to its last pose', (WidgetTester tester) async {
    int completed = 0;
    await tester.pumpWidget(
      _host(
        FiveStarsPlayer(
          choreography: const StampChoreography(),
          duration: const Duration(seconds: 1),
          onCompleted: () => completed++,
        ),
        reduceMotion: true,
      ),
    );
    await tester.pump();
    expect(completed, 1);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('changing the trigger plays the animation again', (WidgetTester tester) async {
    int completed = 0;
    Widget player(int run) => _host(
          FiveStarsPlayer(
            choreography: const CelebrateChoreography(),
            duration: const Duration(milliseconds: 200),
            trigger: run,
            onCompleted: () => completed++,
          ),
        );
    await tester.pumpWidget(player(0));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump();
    await tester.pumpWidget(player(1));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump();
    expect(completed, 2);
  });

  testWidgets('cues fire when the animation crosses them', (WidgetTester tester) async {
    int impacts = 0;
    await tester.pumpWidget(
      _host(
        FiveStarsPlayer(
          choreography: const StampChoreography(),
          duration: const Duration(milliseconds: 1000),
          cues: <FiveStarsCue>[FiveStarsCue(at: 0.42, onReached: () => impacts++)],
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(impacts, 0);
    await tester.pump(const Duration(milliseconds: 300));
    expect(impacts, 1);
    await tester.pump(const Duration(milliseconds: 600));
    expect(impacts, 1);
  });

  testWidgets('the static symbol is hidden from screen readers unless labelled', (WidgetTester tester) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    await tester.pumpWidget(_host(const FiveStarsSymbol(semanticLabel: 'Símbolo do Sergiporte')));
    expect(find.bySemanticsLabel('Símbolo do Sergiporte'), findsOneWidget);
    semantics.dispose();
  });
}
