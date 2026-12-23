#import "KTMRootListController.h"
#import <CoreFoundation/CoreFoundation.h>

// ============================================================================
// 偏好读写：域 com.wkk.keythemex，和 Tweak.xm 里 LoadPrefs() 完全一致。
// 改完统一发 Darwin 通知 com.wkk.keythemex/PrefsChanged，键盘侧立即重读。
// 注意：全部用 PSSwitchCell / PSSliderCell / PSButtonCell / PSGroupCell 代码构造，
// 不用 Root.plist（里面原本的 PSHeaderCell / PSLinkListCell 在 iOS 16 解析即崩）。
// ============================================================================

static NSString * const kKTMDomain = @"com.wkk.keythemex";
static NSString * const kKTMNotify = @"com.wkk.keythemex/PrefsChanged";

static void KTMPostReload(void)
{
    CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(),
                                         (__bridge CFStringRef)kKTMNotify,
                                         NULL, NULL, YES);
}

static id KTMReadPref(NSString *key, id def)
{
    CFPreferencesAppSynchronize((__bridge CFStringRef)kKTMDomain);
    id v = CFBridgingRelease(CFPreferencesCopyAppValue((__bridge CFStringRef)key,
                                                       (__bridge CFStringRef)kKTMDomain));
    return v ?: def;
}

static void KTMWritePref(NSString *key, id value)
{
    if (!key.length) return;
    CFPreferencesSetAppValue((__bridge CFStringRef)key,
                             (__bridge CFPropertyListRef)value,
                             (__bridge CFStringRef)kKTMDomain);
    CFPreferencesAppSynchronize((__bridge CFStringRef)kKTMDomain);
    KTMPostReload();
}

static NSArray<NSString *> *KTMSkinValues(void)
{
    return @[@"cream_cat", @"mono_bear", @"mono_luffy", @"sea_salt", @"autumn_maple",
             @"vintage_film", @"sweety_cat", @"doodle_cat", @"chubby_panda", @"angel_mochi",
             @"manga_cat", @"shining_star", @"mint_choco_cat", @"blue_ribbon_bear",
             @"polka_piggy", @"korean_minimal", @"stitch_kaomoji", @"starry_monster",
             @"neon_minimal", @"minimal_go", @"chef_kitty", @"macaron_rainbow",
             @"ok_bear", @"yier_bubu"];
}

static NSArray<NSString *> *KTMSkinTitles(void)
{
    return @[@"奶霜炭灰 · 小猫日记", @"黑白双熊 · 极简盐系", @"极简草帽 · 黑白灰",
             @"海盐苏打 · 晴空云鲸", @"枫林晚 · 落叶秋语", @"银盐胶片 · 复古相机",
             @"软萌手账 · 幽灵小猫", @"小猫日常 · 笔记本简笔", @"团子熊猫 · 极简奶白",
             @"天使糯米团 · 奶油蓝胖", @"漫画小猫 · 日系分镜", @"微光闪耀 · 星夜流萤",
             @"薄荷巧猫 · 奶霜可可", @"蓝格蝴蝶结 · 奶熊兔兔", @"黑白波点 · 胖猪双宝",
             @"韩系盐白 · 纸笺拼贴", @"Line 缝线 · 颜文字布艺", @"星夜小怪兽 · 酷灰涂鸦",
             @"极简霓光 · 炫彩符号", @"极简留白 · 炭黑标签", @"小猫主厨 · 黑白甜点",
             @"微彩虹光 · 马卡龙", @"奶蓝 OK 小白熊 · 软萌手绘", @"一二布布 · 奶咖贴贴"];
}

static NSString *KTMCurrentSkinValue(void)
{
    id v = KTMReadPref(@"selectedTheme", @"cream_cat");
    return [v isKindOfClass:[NSString class]] ? v : @"cream_cat";
}

static NSString *KTMCurrentSkinTitle(void)
{
    NSString *v = KTMCurrentSkinValue();
    NSArray *vals = KTMSkinValues(), *titles = KTMSkinTitles();
    NSUInteger idx = [vals indexOfObject:v];
    return (idx == NSNotFound) ? titles[0] : titles[idx];
}

// ============================================================================
// 通用基类：所有页面共用的构造/读写
// ============================================================================
@interface KTMBaseListController : PSListController
@end

@implementation KTMBaseListController

- (id)readPreferenceValue:(PSSpecifier *)spec
{
    NSString *key = [spec propertyForKey:@"key"];
    if (!key.length) return nil;
    return KTMReadPref(key, [spec propertyForKey:@"default"]);
}

- (void)setPreferenceValue:(id)value specifier:(PSSpecifier *)spec
{
    NSString *key = [spec propertyForKey:@"key"];
    if (!key.length) return;
    KTMWritePref(key, value);
}

- (PSSpecifier *)groupSpec:(NSString *)header footer:(NSString *)footer
{
    PSSpecifier *s = [PSSpecifier preferenceSpecifierNamed:header target:nil set:NULL get:NULL
                                                    detail:nil cell:PSGroupCell edit:nil];
    if (footer.length) [s setProperty:footer forKey:@"footerText"];
    return s;
}

- (PSSpecifier *)switchSpec:(NSString *)name key:(NSString *)key def:(id)def
{
    PSSpecifier *s = [PSSpecifier preferenceSpecifierNamed:name target:self
        set:@selector(setPreferenceValue:specifier:) get:@selector(readPreferenceValue:)
        detail:nil cell:PSSwitchCell edit:nil];
    [s setProperty:key forKey:@"key"];
    [s setProperty:kKTMDomain forKey:@"defaults"];
    [s setProperty:def forKey:@"default"];
    return s;
}

- (PSSpecifier *)sliderSpec:(NSString *)name key:(NSString *)key def:(NSNumber *)def
                        min:(NSNumber *)mn max:(NSNumber *)mx
{
    PSSpecifier *s = [PSSpecifier preferenceSpecifierNamed:name target:self
        set:@selector(setPreferenceValue:specifier:) get:@selector(readPreferenceValue:)
        detail:nil cell:PSSliderCell edit:nil];
    [s setProperty:key forKey:@"key"];
    [s setProperty:kKTMDomain forKey:@"defaults"];
    [s setProperty:def forKey:@"default"];
    [s setProperty:mn forKey:@"min"];
    [s setProperty:mx forKey:@"max"];
    return s;
}

- (PSSpecifier *)buttonSpec:(NSString *)name action:(SEL)sel
{
    PSSpecifier *s = [PSSpecifier preferenceSpecifierNamed:name target:self set:NULL get:NULL
                                                    detail:nil cell:PSButtonCell edit:nil];
    [s setButtonAction:sel];
    return s;
}

@end

// ============================================================================
// 皮肤选择页：24 套皮肤用 PSButtonCell 行内点选（避开 PSLinkListCell / PSListItemsController）
// ============================================================================
@interface KTMSkinListController : KTMBaseListController
@end

@implementation KTMSkinListController

- (instancetype)init
{
    if ((self = [super init])) self.title = @"选择皮肤";
    return self;
}

- (void)refresh
{
    _specifiers = nil;
    [self reloadSpecifiers];
}

- (NSArray *)specifiers
{
    if (!_specifiers) {
        NSString *cur = KTMCurrentSkinValue();
        NSArray *vals = KTMSkinValues(), *titles = KTMSkinTitles();
        NSMutableArray *a = [NSMutableArray array];
        [a addObject:[self groupSpec:@"点一下即切换（当前皮肤标 ✓）" footer:@"切换后键盘立即刷新，无需注销。"]];
        for (NSUInteger i = 0; i < vals.count; i++) {
            BOOL on = [vals[i] isEqualToString:cur];
            NSString *label = on ? [NSString stringWithFormat:@"✓ %@", titles[i]] : titles[i];
            PSSpecifier *s = [self buttonSpec:label action:@selector(pickSkin:)];
            [s setProperty:vals[i] forKey:@"ktmSkin"];
            [a addObject:s];
        }
        _specifiers = a;
    }
    return _specifiers;
}

- (void)pickSkin:(PSSpecifier *)spec
{
    NSString *v = [spec propertyForKey:@"ktmSkin"];
    if (!v.length) return;
    KTMWritePref(@"selectedTheme", v);
    [self refresh];
}

@end

// ============================================================================
// 根页面
// ============================================================================
@implementation KTMRootListController

- (instancetype)init
{
    if ((self = [super init])) self.title = @"KeyThemeX";
    return self;
}

- (NSArray *)specifiers
{
    if (!_specifiers) {
        NSMutableArray *a = [NSMutableArray array];

        [a addObject:[self groupSpec:@"KeyThemeX · 键盘皮肤" footer:@"修改后立即生效，无需注销。"]];
        [a addObject:[self switchSpec:@"启用插件" key:@"enabled" def:@YES]];
        [a addObject:[self buttonSpec:[NSString stringWithFormat:@"选择皮肤（当前：%@）", KTMCurrentSkinTitle()]
                               action:@selector(openSkins)]];

        [a addObject:[self groupSpec:@"按键特效" footer:nil]];
        [a addObject:[self switchSpec:@"启用按键特效" key:@"keyEffectEnabled" def:@NO]];
        [a addObject:[self switchSpec:@"按键按下缩放" key:@"keyPressEffect" def:@YES]];
        [a addObject:[self sliderSpec:@"按键缩放比例" key:@"keyPressScale" def:@0.95
                                  min:@0.5 max:@1.0]];
        [a addObject:[self switchSpec:@"按键涟漪效果" key:@"keyRippleEffect" def:@NO]];

        [a addObject:[self groupSpec:@"候选字渐变" footer:nil]];
        [a addObject:[self switchSpec:@"启用渐变色" key:@"candidateGradient" def:@NO]];
        [a addObject:[self sliderSpec:@"起始色相" key:@"gradientStartHue" def:@0.0
                                  min:@0.0 max:@1.0]];
        [a addObject:[self sliderSpec:@"结束色相" key:@"gradientEndHue" def:@0.66
                                  min:@0.0 max:@1.0]];
        [a addObject:[self sliderSpec:@"渐变流动速度" key:@"gradientSpeed" def:@1.0
                                  min:@0.0 max:@3.0]];

        _specifiers = a;
    }
    return _specifiers;
}

- (void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    // 从皮肤页返回后刷新「当前：xxx」标题
    _specifiers = nil;
    [self reloadSpecifiers];
}

- (void)openSkins
{
    @try {
        Class cls = NSClassFromString(@"KTMSkinListController");
        if (!cls) return;
        UIViewController *vc = [[cls alloc] init];
        if (!vc) return;
        UINavigationController *nav = self.navigationController;
        if (nav) {
            [nav pushViewController:vc animated:YES];
        } else {
            UIViewController *host = self;
            [host presentViewController:[[UINavigationController alloc] initWithRootViewController:vc]
                               animated:YES completion:nil];
        }
    } @catch (NSException *e) {
        // 任何异常只忽略，不闪退
    }
}

@end
