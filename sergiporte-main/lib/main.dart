import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'app/app.dart';
import 'app/app_services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  _registerFontLicences();
  runApp(SergiporteApp(initialisation: initialiseApp(), retry: initialiseApp));
}

/// Start-up work, the single place where it runs (docs/architecture.md):
/// opening the database, running migrations and importing the bundled
/// catalogue when its version changed. The splash waits for it, never for
/// the animation.
Future<AppServices> initialiseApp() => AppServices.open();

/// Adds the fonts' SIL Open Font License texts to the licences page.
void _registerFontLicences() {
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(
      <String>['Lexend Exa'],
      await rootBundle.loadString('assets/fonts/lexend_exa/OFL.txt'),
    );
    yield LicenseEntryWithLineBreaks(
      <String>['Plus Jakarta Sans'],
      await rootBundle.loadString('assets/fonts/plus_jakarta_sans/OFL.txt'),
    );
  });
}
