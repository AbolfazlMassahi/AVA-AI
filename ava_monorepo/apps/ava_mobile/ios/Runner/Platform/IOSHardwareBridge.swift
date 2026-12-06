import Foundation
import Metal
import UIKit

final class IOSHardwareBridge {
  func getHardwareSnapshot() -> [String: Any] {
    let totalRamMb = Int(ProcessInfo.processInfo.physicalMemory / (1024 * 1024))
    let availableRamMb = Int(os_proc_available_memory() / (1024 * 1024))
    let metalSupported = MTLCreateSystemDefaultDevice() != nil

    let thermalState: String
    switch ProcessInfo.processInfo.thermalState {
    case .nominal: thermalState = "nominal"
    case .fair: thermalState = "fair"
    case .serious: thermalState = "serious"
    case .critical: thermalState = "critical"
    @unknown default: thermalState = "nominal"
    }

    return [
      "modelName": UIDevice.current.model,
      "socName": "Apple Silicon (ARM64)",
      "totalRamMb": totalRamMb,
      "availableRamMb": availableRamMb,
      "thermalState": thermalState,
      "supportsVulkan": false,
      "supportsQnn": false,
      "supportsMetal": metalSupported,
      "supportsCoreMl": true,
    ]
  }

  func notifyMemoryWarningToNativeCore() {
    // Dispatches level-2 pressure via AvaCoreBridge Objective-C++ wrapper so secondary engines unload.
    AvaCoreBridge.notifyMemoryPressureLevel(2)
  }
}
