#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface KTMSurfacePayload : NSObject

@property (nonatomic, assign) long long themeID;
@property (nonatomic, assign) long long kind;
@property (nonatomic, assign) BOOL pressed;
@property (nonatomic, assign) BOOL shiftActive;
@property (nonatomic, assign) BOOL darkMode;

@end

NS_ASSUME_NONNULL_END
