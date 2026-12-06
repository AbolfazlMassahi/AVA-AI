#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface AvaCoreBridge : NSObject
+ (uint32_t)abiVersion;
+ (void)notifyMemoryPressureLevel:(int32_t)level;
@end

NS_ASSUME_NONNULL_END
