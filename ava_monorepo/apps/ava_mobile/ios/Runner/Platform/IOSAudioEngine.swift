import AVFoundation
import Foundation

/// AVFoundation foreground-only 16kHz PCM audio recorder & playback session manager for iOS.
final class IOSAudioEngine {
  private let engine = AVAudioEngine()
  private var isRecording = false

  func startCapture(onRmsAmplitude: @escaping (Float) -> Void) throws {
    guard !isRecording else { return }
    let session = AVAudioSession.sharedInstance()
    try session.setCategory(.playAndRecord, mode: .voiceChat, options: [.defaultToSpeaker, .allowBluetooth])
    try session.setActive(true)

    let inputNode = engine.inputNode
    let format = inputNode.outputFormat(forBus: 0)
    inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
      guard let channelData = buffer.floatChannelData?[0] else { return }
      let frameLength = Int(buffer.frameLength)
      var sum: Float = 0
      for i in 0..<frameLength {
        let sample = channelData[i]
        sum += sample * sample
      }
      let rms = sqrt(sum / Float(max(1, frameLength)))
      DispatchQueue.main.async {
        onRmsAmplitude(min(1.0, rms * 4.0))
      }
    }

    try engine.start()
    isRecording = true
  }

  func stopCapture() {
    guard isRecording else { return }
    engine.inputNode.removeTap(onBus: 0)
    engine.stop()
    isRecording = false
  }
}
