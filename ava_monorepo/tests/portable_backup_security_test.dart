import 'package:ava_security/ava_security.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('portable .avabackup encrypts and decrypts across Android/iOS without platform keys', () async {
    final cipher = AvaPortableBackupCipher();
    const payload = PortableBackupPayload(
      schemaVersion: 2,
      exportedAtIso: '2026-12-01T00:00:00Z',
      sourcePlatform: 'android',
      memories: [
        {'id': 'm1', 'category': 'goals', 'title': 'انتشار آوا ۲', 'content': 'اجرای کاملاً آفلاین'},
      ],
      tasks: [
        {'id': 't1', 'title': 'یادآوری دارو', 'completed': 0},
      ],
      pronunciationRules: [],
      documentMetadata: [],
      compatibleVoiceProfiles: [],
    );

    final envelope = await cipher.encryptBackup(
      payload: payload,
      userPassphrase: 'HooshAban-Offline-Passphrase-2026!',
    );

    final decoded = await cipher.decryptBackup(
      envelopeJson: envelope,
      userPassphrase: 'HooshAban-Offline-Passphrase-2026!',
    );

    expect(decoded['contains_platform_keys'], isFalse);
    expect(decoded['contains_proprietary_model_weights'], isFalse);
    expect((decoded['memories'] as List).length, 1);
  });
}
