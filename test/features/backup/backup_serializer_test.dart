import 'package:flutter_test/flutter_test.dart';

import 'package:istiqamati/core/config/support_config.dart';
import 'package:istiqamati/features/backup/data/backup_serializer.dart';
import 'package:istiqamati/features/backup/data/google_drive_backup_service.dart';

void main() {
  group('BackupSnapshot schema & validation', () {
    test('round-trips versioned JSON snapshot with installedPackIds only', () {
      final original = BackupSnapshot(
        schemaVersion: kBackupSchemaVersion,
        app: kBackupAppId,
        exportedAt: DateTime.utc(2026, 12, 25, 16, 30),
        userSettings: const <String, Object?>{
          'calculationMethod': 'algeria',
          'madhab': 'shafi',
          'hijriOffset': -1,
          'preferredQuranScript': 'warsh',
          'locale': 'fr',
          'themeMode': 'dark',
        },
        routineDefinitions: const <Map<String, Object?>>[
          <String, Object?>{
            'key': 'duha',
            'title': 'Duha',
            'category': 'prayer',
            'scheduleType': 'daily',
            'targetCount': 1,
            'isArchived': false,
            'sortOrder': 0,
          },
        ],
        routineLogs: const <Map<String, Object?>>[
          <String, Object?>{
            'routineRef': 'key:duha',
            'routineKey': 'duha',
            'dateKey': '2026-12-25',
            'completedCount': 1,
          },
        ],
        bookmarks: const <Map<String, Object?>>[
          <String, Object?>{
            'type': 'quran',
            'refKey': '18:10',
            'label': 'Al-Kahf 18:10',
          },
        ],
        installedPackIds: const <String>[
          'quran_warsh_ar',
          'hadith_bukhari_ar',
        ],
        routineReminders: const <String, String>{
          'key:duha': '08:30',
        },
      );

      final encoded = original.toJsonString();
      final decoded = BackupSnapshot.fromJsonString(encoded);

      expect(decoded.schemaVersion, 1);
      expect(decoded.app, 'istiqamati');
      expect(decoded.userSettings['preferredQuranScript'], 'warsh');
      expect(decoded.userSettings['hijriOffset'], -1);
      expect(decoded.routineDefinitions.length, 1);
      expect(decoded.routineLogs.length, 1);
      expect(decoded.bookmarks.length, 1);
      expect(decoded.installedPackIds, <String>[
        'quran_warsh_ar',
        'hadith_bukhari_ar',
      ]);
      expect(decoded.routineReminders['key:duha'], '08:30');
    });

    test('rejects invalid JSON, wrong app id, and unsupported schemaVersion', () {
      expect(
        () => BackupSnapshot.fromJsonString('{not valid json'),
        throwsA(isA<BackupValidationException>()),
      );

      expect(
        () => BackupSnapshot.fromJsonString(
          '{"app":"other_app","schemaVersion":1,"exportedAt":"2026-12-25T00:00:00Z","userSettings":{},"routineDefinitions":[],"routineLogs":[],"bookmarks":[],"installedPackIds":[]}',
        ),
        throwsA(isA<BackupValidationException>()),
      );

      expect(
        () => BackupSnapshot.fromJsonString(
          '{"app":"istiqamati","schemaVersion":99,"exportedAt":"2026-12-25T00:00:00Z","userSettings":{},"routineDefinitions":[],"routineLogs":[],"bookmarks":[],"installedPackIds":[]}',
        ),
        throwsA(isA<BackupValidationException>()),
      );
    });
  });

  group('GoogleDriveBackupService', () {
    test('uses narrow drive.appdata scope and targets appDataFolder', () {
      expect(
        GoogleDriveBackupService.scopes,
        equals(const <String>['https://www.googleapis.com/auth/drive.appdata']),
      );

      final body = GoogleDriveBackupService.buildMultipartRelatedBody(
        boundary: 'b123',
        fileName: GoogleDriveBackupService.backupFileName,
        jsonContent: '{"schemaVersion":1}',
      );
      expect(body, contains('"parents":["appDataFolder"]'));
      expect(body, contains('"name":"istiqamati_backup_v1.json"'));
      expect(body, contains('--b123--'));
    });
  });

  group('SupportConfig store-safe flavor gating', () {
    test('enables external support only for github and fdroid flavors', () {
      expect(
        SupportConfig.allowExternalSupportFor(DistributionFlavor.github),
        isTrue,
      );
      expect(
        SupportConfig.allowExternalSupportFor(DistributionFlavor.fdroid),
        isTrue,
      );
      expect(
        SupportConfig.allowExternalSupportFor(DistributionFlavor.playStore),
        isFalse,
      );
      expect(
        SupportConfig.allowExternalSupportFor(DistributionFlavor.appStore),
        isFalse,
      );
    });
  });
}
