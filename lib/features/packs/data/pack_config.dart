import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Configuration for the serverless static pack manifest hosted on GitHub
/// Releases / raw content.
///
/// Override at build time with:
/// `flutter build apk --dart-define=PACK_MANIFEST_URL=https://...`
abstract final class PackConfig {
  static const String manifestUrl = String.fromEnvironment(
    'PACK_MANIFEST_URL',
    defaultValue:
        'https://raw.githubusercontent.com/istiqamati/istiqamati-packs/main/manifest.json',
  );

  static const String packsFolderName = 'packs';
  static const String tempFolderName = '.tmp';

  /// Returns `<ApplicationDocumentsDirectory>/packs`, creating it if needed.
  static Future<Directory> resolvePacksDirectory() async {
    final docsDir = await getApplicationDocumentsDirectory();
    final packsDir = Directory(p.join(docsDir.path, packsFolderName));
    if (!await packsDir.exists()) {
      await packsDir.create(recursive: true);
    }
    return packsDir;
  }
}
