#import "AvaCoreBridge.h"
#include "../../../../../native/ava_inference_core/include/ava_inference_c_api.h"

@implementation AvaCoreBridge

+ (uint32_t)abiVersion {
  return ava_abi_version();
}

+ (void)notifyMemoryPressureLevel:(int32_t)level {
  // Forwarded to shared runtime handle when initialized via XCFramework.
  (void)level;
}

@end
