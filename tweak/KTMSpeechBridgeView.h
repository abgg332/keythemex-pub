#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface KTMSpeechBridgeView : UIView

@property (nonatomic, assign) long long themeID;
@property (nonatomic, assign) BOOL darkMode;
@property (nonatomic, assign) BOOL isNineKey;
@property (nonatomic, assign) CGFloat cornerRadius;
@property (nonatomic, assign) CGRect bubbleRect;
@property (nonatomic, assign) CGRect spaceRect;

- (instancetype)initWithFrame:(CGRect)frame;
- (void)setThemeID:(long long)themeID;
- (void)setBubbleRect:(CGRect)bubbleRect;
- (void)setSpaceRect:(CGRect)spaceRect;
- (void)setCornerRadius:(CGFloat)cornerRadius;
- (void)setDarkMode:(BOOL)darkMode;
- (void)setIsNineKey:(BOOL)isNineKey;
- (void)drawRect:(CGRect)rect;

@end

NS_ASSUME_NONNULL_END
