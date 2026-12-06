import 'dart:convert';
import 'dart:math';
import 'package:cryptography/cryptography.dart';

/// Versioned portable backup format (.avabackup) for offline Android <-> iPhone transfer.
/// Security guarantees:
/// 1. Platform-specific Android Keystore / Apple Keychain keys are NEVER exported.
/// 2. Proprietary AI model weights are excluded unless redistribution is explicitly permitted.
/// 3. Encrypted with user-supplied passphrase via PBKDF2-HMAC-SHA256 + AES-256-GCM.
class PortableBackupPayload {
  const PortableBackupPayload({
    required this.schemaVersion,
    required this.exportedAtIso,
    required this.sourcePlatform,
    required this.memories,
    required this.tasks,
    required this.pronunciationRules,
    required this.documentMetadata,
    required this.compatibleVoiceProfiles,
  });

  final int schemaVersion;
  final String exportedAtIso;
  final String sourcePlatform;
  final List<Map<String, dynamic>> memories;
  final List<Map<String, dynamic>> tasks;
  final List<Map<String, dynamic>> pronunciationRules;
  final List<Map<String, dynamic>> documentMetadata;
  final List<Map<String, dynamic>> compatibleVoiceProfiles;

  Map<String, dynamic> toJson() => {
        'schema_version': schemaVersion,
        'exported_at': exportedAtIso,
        'source_platform': sourcePlatform,
        'contains_platform_keys': false,
        'contains_proprietary_model_weights': false,
        'memories': memories,
        'tasks': tasks,
        'pronunciation_rules': pronunciationRules,
        'document_metadata': documentMetadata,
        'compatible_voice_profiles': compatibleVoiceProfiles,
      };
}

class AvaPortableBackupCipher {
  static const int formatVersion = 2;
  static const int pbkdf2Iterations = 210000;

  final _aesGcm = AesGcm.with256bits();
  final _pbkdf2 = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: pbkdf2Iterations,
    bits: 256,
  );

  Future<String> encryptBackup({
    required PortableBackupPayload payload,
    required String userPassphrase,
  }) async {
    if (userPassphrase.length < 10) {
      throw ArgumentError('گذرواژه پشتیبان‌گیری باید حداقل ۱۰ کاراکتر باشد.');
    }

    final rng = Random.secure();
    final salt = List<int>.generate(16, (_) => rng.nextInt(256));
    final nonce = _aesGcm.newNonce();

    final secretKey = await _pbkdf2.deriveKeyFromPassword(
      password: userPassphrase,
      nonce: salt,
    );

    final clearBytes = utf8.encode(jsonEncode(payload.toJson()));
    final secretBox = await _aesGcm.encrypt(
      clearBytes,
      secretKey: secretKey,
      nonce: nonce,
    );

    return jsonEncode({
      'magic': 'AVA_BACKUP_V2',
      'format_version': formatVersion,
      'kdf': 'PBKDF2-HMAC-SHA256',
      'iterations': pbkdf2Iterations,
      'cipher': 'AES-256-GCM',
      'salt_b64': base64Encode(salt),
      'nonce_b64': base64Encode(secretBox.nonce),
      'mac_b64': base64Encode(secretBox.mac.bytes),
      'ciphertext_b64': base64Encode(secretBox.cipherText),
    });
  }

  Future<Map<String, dynamic>> decryptBackup({
    required String envelopeJson,
    required String userPassphrase,
  }) async {
    final envelope = jsonDecode(envelopeJson) as Map<String, dynamic>;
    if (envelope['magic'] != 'AVA_BACKUP_V2') {
      throw const FormatException('فرمت فایل پشتیبان AVA معتبر نیست.');
    }

    final salt = base64Decode(envelope['salt_b64'] as String);
    final nonce = base64Decode(envelope['nonce_b64'] as String);
    final mac = Mac(base64Decode(envelope['mac_b64'] as String));
    final cipherText = base64Decode(envelope['ciphertext_b64'] as String);

    final secretKey = await _pbkdf2.deriveKeyFromPassword(
      password: userPassphrase,
      nonce: salt,
    );

    final clearBytes = await _aesGcm.decrypt(
      SecretBox(cipherText, nonce: nonce, mac: mac),
      secretKey: secretKey,
    );

    return jsonDecode(utf8.decode(clearBytes)) as Map<String, dynamic>;
  }
}
