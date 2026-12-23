#import "KTMLiquidGlassView.h"

@implementation KTMLiquidGlassView

@synthesize contentView = _contentView;
@synthesize wallpaperView = _wallpaperView;
@synthesize backdropLayer = _backdropLayer;
@synthesize directionalBorderLayer = _directionalBorderLayer;
@synthesize directionalBorderMaskLayer = _directionalBorderMaskLayer;

@synthesize filtersInstalled = _filtersInstalled;
@synthesize cachedMeshSize = _cachedMeshSize;
@synthesize cachedMeshRadius = _cachedMeshRadius;
@synthesize cachedMeshKey = _cachedMeshKey;
@synthesize cachedMeshTransform = _cachedMeshTransform;

@synthesize lightBackdropImage = _lightBackdropImage;
@synthesize darkBackdropImage = _darkBackdropImage;

@synthesize backdropOpacity = _backdropOpacity;
@synthesize blurRadius = _blurRadius;
@synthesize refractionStrength = _refractionStrength;
@synthesize edgeDistance = _edgeDistance;
@synthesize outerEdgeDistance = _outerEdgeDistance;
@synthesize cornerResolution = _cornerResolution;
@synthesize edgeHighlightPercent = _edgeHighlightPercent;
@synthesize topCornerRadius = _topCornerRadius;

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        _backdropOpacity = 0.5f;
        _blurRadius = 20.0f;
        _refractionStrength = 0.8f;
        _edgeDistance = 4.0f;
        _outerEdgeDistance = 8.0f;
        _cornerResolution = 32;
        _edgeHighlightPercent = 0.2f;
        _topCornerRadius = 24.0f;
        _filtersInstalled = NO;
    }
    return self;
}

- (void)ktm_installFilters
{
    // TODO: 原二进制 0x000141460 类的 ktm_installFilters —— 安装 CAFilter / CAMutableMeshTransform
    _filtersInstalled = YES;
}

- (void)applyGlassConfiguration
{
    // TODO: 根据 liquidGlass* 偏好应用玻璃拟态参数（backdropOpacity / blurRadius / refractionStrength 等）
}

- (void)layoutSubviews
{
    [super layoutSubviews];
    [self applyGlassConfiguration];
}

- (void)didMoveToWindow
{
    [super didMoveToWindow];
    if (self.window && !_filtersInstalled) {
        [self ktm_installFilters];
    }
}

- (void)traitCollectionDidChange:(UITraitCollection *)previousTraitCollection
{
    [super traitCollectionDidChange:previousTraitCollection];
    [self applyGlassConfiguration];
}

@end
