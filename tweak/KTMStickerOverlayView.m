#import "KTMStickerOverlayView.h"

@implementation KTMStickerOverlayView

@synthesize themeID = _themeID;
@synthesize showHJKSticker = _showHJKSticker;
@synthesize showPeekingSticker = _showPeekingSticker;
@synthesize darkMode = _darkMode;
@synthesize peekingAnchor = _peekingAnchor;
@synthesize hjkRect = _hjkRect;
@synthesize polarBearRect = _polarBearRect;

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        _darkMode = NO;
        _showHJKSticker = NO;
        _showPeekingSticker = NO;
        _peekingAnchor = CGPointZero;
    }
    return self;
}

- (void)setDarkMode:(BOOL)darkMode { _darkMode = darkMode; }
- (void)setThemeID:(long long)themeID { _themeID = themeID; }
- (void)setHjkRect:(CGRect)hjkRect { _hjkRect = hjkRect; }
- (void)setShowHJKSticker:(BOOL)showHJKSticker { _showHJKSticker = showHJKSticker; }
- (void)setPeekingAnchor:(CGPoint)peekingAnchor { _peekingAnchor = peekingAnchor; }
- (void)setShowPeekingSticker:(BOOL)showPeekingSticker { _showPeekingSticker = showPeekingSticker; }
- (void)setPolarBearRect:(CGRect)polarBearRect { _polarBearRect = polarBearRect; }

- (void)drawRect:(CGRect)rect
{
    // TODO: 根据原二进制 0x00014110 类的 drawRect 实现补全贴纸绘制逻辑
    // 涉及：_kKTMPeekingCatPNG、_kKTMSleepyKittenPNG、_kKTMPeekingCatLightPNG 嵌入 PNG 资源
    [super drawRect:rect];
}

@end
