#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface KTMStickerOverlayView : UIView

@property (nonatomic, assign) long long themeID;
@property (nonatomic, assign) BOOL showHJKSticker;
@property (nonatomic, assign) BOOL showPeekingSticker;
@property (nonatomic, assign) BOOL darkMode;
@property (nonatomic, assign) CGPoint peekingAnchor;
@property (nonatomic, assign) CGRect hjkRect;
@property (nonatomic, assign) CGRect polarBearRect;

- (instancetype)initWithFrame:(CGRect)frame;
- (void)setDarkMode:(BOOL)darkMode;
- (void)setThemeID:(long long)themeID;
- (void)setHjkRect:(CGRect)hjkRect;
- (void)setShowHJKSticker:(BOOL)showHJKSticker;
- (void)setPeekingAnchor:(CGPoint)peekingAnchor;
- (void)setShowPeekingSticker:(BOOL)showPeekingSticker;
- (void)setPolarBearRect:(CGRect)polarBearRect;
- (void)drawRect:(CGRect)rect;

@end

NS_ASSUME_NONNULL_END
