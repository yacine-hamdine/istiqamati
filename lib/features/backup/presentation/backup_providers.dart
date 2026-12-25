import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:istiqamati/core/database/database_provider.dart';
import 'package:istiqamati/core/providers/app_preferences_provider.dart';
import 'package:istiqamati/features/backup/data/backup_file_service.dart';
import 'package:istiqamati/features/backup/data/backup_serializer.dart';
import 'package:istiqamati/features/backup/data/google_drive_backup_service.dart';

final Provider<BackupSerializer> backupSerializerProvider =
    Provider<BackupSerializer>((ref) {
      return BackupSerializer(
        db: ref.watch(appDatabaseProvider),
        prefs: ref.watch(sharedPreferencesProvider),
      );
    });

final Provider<BackupFileService> backupFileServiceProvider =
    Provider<BackupFileService>((ref) => const BackupFileService());

final Provider<GoogleDriveBackupService> googleDriveBackupServiceProvider =
    Provider<GoogleDriveBackupService>((ref) {
      return GoogleDriveBackupService(
        prefs: ref.watch(sharedPreferencesProvider),
      );
    });
