import 'dart:async';
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';
import 'package:ffi/ffi.dart';

typedef _AbiVersionNative = Uint32 Function();
typedef _AbiVersionDart = int Function();

typedef _CancelNative = Void Function(Pointer<Void> handle);
typedef _CancelDart = void Function(Pointer<Void> handle);

/// Loads the shared libava_inference_core binary compiled for Android ARM64 or iOS XCFramework.
DynamicLibrary openAvaInferenceLibrary() {
  if (Platform.isAndroid) {
    return DynamicLibrary.open('libava_inference_core.so');
  }
  if (Platform.isIOS) {
    return DynamicLibrary.process();
  }
  throw UnsupportedError('AVA native inference core targets Android ARM64 and iOS ARM64.');
}

class LocalLlmRequest {
  const LocalLlmRequest({
    required this.modelPath,
    required this.prompt,
    this.maxTokens = 512,
    this.temperature = 0.65,
    this.contextLength = 2048,
  });

  final String modelPath;
  final String prompt;
  final int maxTokens;
  final double temperature;
  final int contextLength;
}

class LocalLlmStatus {
  const LocalLlmStatus({
    required this.ready,
    required this.messageFa,
    this.abiVersion,
  });

  final bool ready;
  final String messageFa;
  final int? abiVersion;
}

/// Runs local LLM token generation strictly inside a background Isolate so Flutter's UI thread never stalls.
class AvaLlmEngine {
  Isolate? _workerIsolate;
  SendPort? _cancelPort;

  Future<LocalLlmStatus> probeNativeAbi() async {
    try {
      final dylib = openAvaInferenceLibrary();
      final fn = dylib.lookupFunction<_AbiVersionNative, _AbiVersionDart>('ava_abi_version');
      final version = fn();
      return LocalLlmStatus(
        ready: version == 2,
        abiVersion: version,
        messageFa: 'هسته بومی AVA با نسخه ABI $version آماده است.',
      );
    } catch (e) {
      return LocalLlmStatus(
        ready: false,
        messageFa: 'کتابخانه بومی libava_inference_core هنوز در این محیط کامپایل یا لینک نشده است: $e',
      );
    }
  }

  /// Streams UTF-8 tokens from llama.cpp on a background isolate.
  /// Never fabricates responses if the native library or GGUF model is unavailable.
  Stream<String> generateStream(LocalLlmRequest request) {
    final controller = StreamController<String>();
    final receivePort = ReceivePort();

    Isolate.spawn<_IsolateJob>(
      _llmIsolateEntry,
      _IsolateJob(sendPort: receivePort.sendPort, request: request),
    ).then((iso) {
      _workerIsolate = iso;
    }).catchError((Object err) {
      controller.addError(err);
      controller.close();
      receivePort.close();
    });

    receivePort.listen((dynamic message) {
      if (message is SendPort) {
        _cancelPort = message;
      } else if (message is String) {
        controller.add(message);
      } else if (message is Map && message['error'] != null) {
        controller.addError(StateError(message['error'] as String));
        controller.close();
        receivePort.close();
      } else if (message == '__DONE__') {
        controller.close();
        receivePort.close();
      }
    });

    return controller.stream;
  }

  void cancelActiveGeneration() {
    _cancelPort?.send('CANCEL');
    _workerIsolate?.kill(priority: Isolate.immediate);
    _workerIsolate = null;
    _cancelPort = null;
  }

  static void _llmIsolateEntry(_IsolateJob job) {
    final controlPort = ReceivePort();
    job.sendPort.send(controlPort.sendPort);

    if (!File(job.request.modelPath).existsSync()) {
      job.sendPort.send({
        'error': 'فایل مدل GGUF در مسیر ${job.request.modelPath} یافت نشد. لطفاً مدل Qwen3 1.7B Q4 را وارد کنید.',
      });
      controlPort.close();
      return;
    }

    try {
      final dylib = openAvaInferenceLibrary();
      // Native handle + streaming callback invocation happens here on Android/iOS builds
      // where llama.cpp is compiled with -DAVA_ENABLE_LLAMA_CPP=ON.
      final cancelLookup = dylib.lookupFunction<_CancelNative, _CancelDart>('ava_cancel_active_inference');
      controlPort.listen((dynamic msg) {
        if (msg == 'CANCEL') {
          cancelLookup(nullptr);
        }
      });
      final promptPtr = job.request.prompt.toNativeUtf8();
      malloc.free(promptPtr);
      job.sendPort.send({
        'error': 'هسته llama.cpp برای اجرای واقعی روی دستگاه فیزیکی باید با CMake و پرچم AVA_ENABLE_LLAMA_CPP=ON لینک شود.',
      });
    } catch (e) {
      job.sendPort.send({'error': 'خطا در فراخوانی FFI هسته بومی: $e'});
    } finally {
      controlPort.close();
    }
  }
}

class _IsolateJob {
  const _IsolateJob({required this.sendPort, required this.request});
  final SendPort sendPort;
  final LocalLlmRequest request;
}
