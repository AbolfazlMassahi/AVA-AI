import 'dart:io';
import 'package:crypto/crypto.dart';

class ModelManifestItem {
  const ModelManifestItem({
    required this.id,
    required this.displayName,
    required this.persianLabel,
    required this.engine,
    required this.estimatedSizeMb,
    required this.licenseSpdx,
    required this.commercialUseAllowed,
    this.supportsVoiceCloning = false,
    this.isInstalled = false,
    this.localPath,
  });

  final String id;
  final String displayName;
  final String persianLabel;
  final String engine;
  final int estimatedSizeMb;
  final String licenseSpdx;
  final bool commercialUseAllowed;
  final bool supportsVoiceCloning;
  final bool isInstalled;
  final String? localPath;
}

class AvaModelManager {
  /// Streams SHA-256 calculation over large GGUF/ONNX files without loading the whole file into RAM.
  static Future<String> computeFileSha256(String filePath) async {
    final file = File(filePath);
    if (!file.existsSync()) {
      throw FileSystemException('Model file not found', filePath);
    }
    final digest = await sha256.bind(file.openRead()).first;
    return digest.toString();
  }

  static bool verifyCommercialLicense(ModelManifestItem model) {
    return model.commercialUseAllowed &&
        model.licenseSpdx != 'VERIFY_BEFORE_COMMERCIAL_RELEASE';
  }
}
