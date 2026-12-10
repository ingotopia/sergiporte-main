import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sergiporte/app/app.dart';
import 'package:sergiporte/app/app_services.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  testWidgets('first run: splash, onboarding, then the home screen', (WidgetTester tester) async {
    // Real start-up work (files, SQLite) runs outside the fake clock.
    final Directory photos = (await tester.runAsync(() => Directory.systemTemp.createTemp('sergiporte_app')))!;
    final AppServices services = (await tester.runAsync(() => AppServices.open(
          databaseFactory: databaseFactoryFfiNoIsolate,
          databasePath: inMemoryDatabasePath,
          loadAsset: (String key) => File(key).readAsString(),
          documentsDirectory: () async => photos,
        )))!;

    await tester.pumpWidget(SergiporteApp(initialisation: Future<AppServices>.value(services)));
    await tester.pump();
    // Compressed introduction, then the cross-fade to the next screen.
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Descubra Sergipe'), findsOneWidget);

    await tester.tap(find.text('Pular'));
    for (int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.text('Olá, Viajante!'), findsOneWidget);
    expect(find.text('Explorar'), findsWidgets);
    expect(await tester.runAsync(services.profile.onboardingDone), isTrue);

    await tester.runAsync(() async {
      await services.database.close();
      await photos.delete(recursive: true);
    });
  });
}
