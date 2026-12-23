#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>

NS_ASSUME_NONNULL_BEGIN

@interface KTMLiquidGlassView : UIView

@property (nonatomic, strong) UIView *contentView;
@property (nonatomic, strong) UIImageView *wallpaperView;
@property (nonatomic, strong) CALayer *backdropLayer;
@property (nonatomic, strong) CAGradientLayer *directionalBorderLayer;
@property (nonatomic, strong) CALayer *directionalBorderMaskLayer;

@property (nonatomic, assign) BOOL filtersInstalled;
@property (nonatomic, assign) CGSize cachedMeshSize;
@property (nonatomic, assign) CGFloat cachedMeshRadius;
@property (nonatomic, strong) NSString *cachedMeshKey;
@property (nonatomic, strong) id cachedMeshTransform; // CAMutableMeshTransform

@property (nonatomic, strong) UIImage *lightBackdropImage;
@property (nonatomic, strong) UIImage *darkBackdropImage;

@property (nonatomic, assign) CGFloat backdropOpacity;
@property (nonatomic, assign) CGFloat blurRadius;
@property (nonatomic, assign) CGFloat refractionStrength;
@property (nonatomic, assign) CGFloat edgeDistance;
@property (nonatomic, assign) CGFloat outerEdgeDistance;
@property (nonatomic, assign) long long cornerResolution;
@property (nonatomic, assign) CGFloat edgeHighlightPercent;
@property (nonatomic, assign) CGFloat topCornerRadius;

- (instancetype)initWithFrame:(CGRect)frame;
- (void)ktm_installFilters;
- (void)applyGlassConfiguration;
- (void)layoutSubviews;
- (void)didMoveToWindow;
- (void)traitCollectionDidChange:(nullable UITraitCollection *)previousTraitCollection;

@end

NS_ASSUME_NONNULL_END
