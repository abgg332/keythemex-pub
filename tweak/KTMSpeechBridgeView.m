#import "KTMSpeechBridgeView.h"

@implementation KTMSpeechBridgeView

@synthesize themeID = _themeID;
@synthesize darkMode = _darkMode;
@synthesize isNineKey = _isNineKey;
@synthesize cornerRadius = _cornerRadius;
@synthesize bubbleRect = _bubbleRect;
@synthesize spaceRect = _spaceRect;

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        _darkMode = NO;
        _isNineKey = NO;
        _cornerRadius = 16.0f;
    }
    return self;
}

- (void)setThemeID:(long long)themeID { _themeID = themeID; }
- (void)setBubbleRect:(CGRect)bubbleRect { _bubbleRect = bubbleRect; }
- (void)setSpaceRect:(CGRect)spaceRect { _spaceRect = spaceRect; }
- (void)setCornerRadius:(CGFloat)cornerRadius { _cornerRadius = cornerRadius; }
- (void)setDarkMode:(BOOL)darkMode { _darkMode = darkMode; }
- (void)setIsNineKey:(BOOL)isNineKey { _isNineKey = isNineKey; }

- (void)drawRect:(CGRect)rect
{
    // TODO: 根据原二进制 0x0001413c 类的 drawRect 实现补全气泡绘制逻辑
    [super drawRect:rect];
}

@end
