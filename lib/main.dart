import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/storage/hive_boxes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _registerFontLicenses();
  await HiveBoxes.init();
  runApp(const ProviderScope(child: RustForgeApp()));
}

/// Les polices embarquées sont sous licence SIL OFL 1.1, qui impose de
/// distribuer leur licence avec l'application.
void _registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final (family, file) in const [
      ('Manrope', 'assets/fonts/Manrope-OFL.txt'),
      ('JetBrains Mono', 'assets/fonts/JetBrainsMono-OFL.txt'),
    ]) {
      yield LicenseEntryWithLineBreaks([family], await rootBundle.loadString(file));
    }
  });
}
