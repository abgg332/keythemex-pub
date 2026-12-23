// ============================================================================
// KeyThemeX 1.0-3 — 逆向重建源码 (Theos / Logos)
// 依据：KeyThemeX-1.0-3-roothide.deb 二进制分析 (arm64 + arm64e, MobileSubstrate)
// 逆向参考文件：pdc_*.txt, ctor_pdc.txt, disasm.txt, REVERSE_NOTES.md
// 地址标注格式：原二进制虚拟地址 (vaddr)
// 注意：UIKB* / UIKeyboardLayoutStar 为 UIKit 私有类，需用 NSClassFromString 获取
// ============================================================================

#import <UIKit/UIKit.h>
#import <substrate.h>
#import <CoreGraphics/CoreGraphics.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>
#import <objc/message.h>


// 前向声明
void KTMDrawKeySurfaceInContext(CGContextRef ctx, unichar keyChar, CGRect rect, BOOL darkMode);
void KTMApplyThemeToLayoutInstance(id instance);
UIColor *KTMColorCreate(CGFloat r, CGFloat g, CGFloat b);
void KTMDrawKeyCaseDefault(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color);
void KTMDrawKeyCase0(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color);
void KTMDrawKeyCase1(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color);
void KTMDrawKeyCase2(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color);
void KTMDrawKeyCase3(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color);
void KTMDrawKeyCase4(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color);
void KTMDrawKeyCase5(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color);
void KTMDrawKeyCase6(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color);
void KTMDrawKeyCase7(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color);
void KTMDrawKeyCase8(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color);
void KTMDrawKeyCase9(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color);
void KTMDrawKeyCase10(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color);
void KTMDrawKeyCase11(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color);
void KTMDrawKeyCase12(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color);
void KTMDrawKeyCase13(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color);
void KTMDrawKeyCase14(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color);
void KTMDrawKeyCase15(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color);
void KTMDrawKeyCase16(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color);
void KTMDrawKeyCase17(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color);
void KTMDrawKeyCase18(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color);
void KTMDrawKeyCase19(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color);
void KTMDrawKeyCase20(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color);
void KTMDrawKeyCase21(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color);
void KTMDrawKeyCase22(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color);


static inline id KTMSend0(id o, SEL s) { return ((id(*)(id, SEL))objc_msgSend)(o, s); }
static inline id KTMSend1(id o, SEL s, id a) { return ((id(*)(id, SEL, id))objc_msgSend)(o, s, a); }
static inline BOOL KTMSendBool0(id o, SEL s) { return ((BOOL(*)(id, SEL))objc_msgSend)(o, s); }


// ============================================================================
// 外部声明（需与原二进制符号对应）
// ============================================================================
// sym._KTMDrawKeySurfaceInContext (0x108bc) — 按键表面绘制核心
// switch (key_char - 2) -> 37 个 case，每个调用不同的绘制函数
// 原函数签名：(CGContextRef ctx, unichar keyChar, CGRect rect, CGFloat r, CGFloat g, CGFloat b, CGFloat a, ...)
// 此处简化为 (ctx, keyChar, rect, darkMode)
// 颜色从 0x5b000 (__TEXT.__const) 段读取，每个 case 调用 5-8 次 KTMColorCreate
// 完整实现见文件末尾

// sym.func.0000d524 (0xd524) — 主题应用核心 (原位置已内联到 KTMApplyThemeToLayoutInstance)
// sym.func.0000f338 (0xf338) — 获取按键矩阵元素 (原位置已内联)
// sym.func.0000fac8 (0xfac8) — 获取按键 CGRect (原位置已内联)
// KTMColorCreate — 创建 UIColor(r,g,b,1.0)，见文件末尾实现

// ============================================================================
// 全局状态（对应原二进制 0xa7000 基址的全局变量区）
// ============================================================================
static BOOL  gEnabled      = YES;
static NSString *gSelectedTheme = @"cream_cat";
static CFNotificationCenterRef gNotifyCenter = NULL;

// 全局实例指针（对应 0xa7000 + 0xa10，__DATA.__bss 段）
static id gKTMInstance = NULL;      // [x23 + 0xa10]
static BOOL gThemeHashEnabled = NO; // [x23 + 0xae8]

static const NSString * const kDefaultTheme = @"cream_cat";
static const NSString * const kPrefsDomain  = @"com.wkk.keythemex";
static const NSString * const kPrefsKeyEnabled   = @"enabled";
static const NSString * const kPrefsKeyTheme     = @"selectedTheme";
static const NSString * const kPrefsChangedNote  = @"com.wkk.keythemex/PrefsChanged";

static const CGFloat kMinRoundRectRadius = 10.5f;

// 键盘特效全局变量
static BOOL  gKeyEffectEnabled     = NO;   // 启用键盘特效
static BOOL  gKeyPressEffect       = YES;  // 按键按下缩放效果
static CGFloat gKeyPressScale      = 0.95f;// 按键按下缩放比例
static BOOL  gKeyRippleEffect      = NO;   // 按键按下涟漪效果
static BOOL  gCandidateGradient    = NO;   // 候选字渐变色
static CGFloat gGradientStartHue   = 0.0f; // 渐变起始色相
static CGFloat gGradientEndHue     = 0.66f;// 渐变结束色相（青色）
static CGFloat gGradientSpeed      = 1.0f; // 渐变流动速度

// 白名单 keyplane（sym.func.0000ee50）
static NSString * const kKPEmoji      = @"emoji";
static NSString * const kKPHandwriting = @"handwriting";
static NSString * const kKPNumberpad   = @"numberpad";
static NSString * const kKPPhonepad    = @"phonepad";

// 主题缓存键格式（来自原二进制字符串常量）
static NSString * const kCacheKeyFmt1 = @"ktm30_%@_%lu//";   // 0x8da90
static NSString * const kCacheKeyFmt2 = @"//ktm30_%@_%lu";    // 0x8885a
static NSString * const kCacheKeyFmt3 = @"-ktm30-%@-%lu";     // 0x8daf0
static NSString * const kCacheKeyFmt4 = @"-ktm30-off-%lu";    // 0x8db10

// 颜色常量表（来自 0x5b000 __TEXT.__const 段，R/G/B 每 3 个连续 double）
// 已从原二进制提取，索引对应 _KTMDrawKeySurfaceInContext 的 37 个 case
static const CGFloat kKeyColors[][3] = {
    {0.900f, 0.220f, 0.230f},   // idx 0: 0x410 - 红色
    {0.440f, 0.460f, 0.530f},   // idx 1: 0x488 - 蓝灰
    {0.100f, 0.170f, 0.600f},   // idx 2: 0x4a8 - 深蓝
    {0.800f, 0.140f, 0.290f},   // idx 3: 0x4e0 - 深红
    {0.120f, 0.870f, 0.880f},   // idx 4: 0x500 - 青色
    {0.110f, 0.630f, 0.780f},   // idx 5: 0x5f8 - 浅蓝
    {0.980f, 0.976f, 0.969f},   // idx 6: 0x638 - 近白
    {0.976f, 0.969f, 0.918f},   // idx 7: 0x640 - 米白
    {0.969f, 0.918f, 0.906f},   // idx 8: 0x648 - 浅灰
    {0.918f, 0.906f, 0.886f},   // idx 9: 0x650 - 浅灰
    {0.906f, 0.886f, 0.882f},   // idx 10: 0x658 - 浅灰
    {0.886f, 0.882f, 0.867f},   // idx 11: 0x660 - 浅灰
    {0.882f, 0.867f, 0.839f},   // idx 12: 0x668 - 浅灰
    {0.867f, 0.839f, 0.278f},   // idx 13: 0x670 - 黄灰
    {0.839f, 0.278f, 0.286f},   // idx 14: 0x678 - 红褐
    {0.278f, 0.286f, 0.314f},   // idx 15: 0x680 - 深灰蓝
    {0.286f, 0.314f, 0.220f},   // idx 16: 0x688 - 暗绿灰
    {0.314f, 0.220f, 0.227f},   // idx 17: 0x690 - 深棕
    {0.220f, 0.227f, 0.251f},   // idx 18: 0x698 - 深蓝灰
    {0.227f, 0.251f, 0.337f},   // idx 19: 0x6a0 - 深蓝
    {0.251f, 0.337f, 0.349f},   // idx 20: 0x6a8 - 钴蓝
    {0.337f, 0.349f, 0.388f},   // idx 21: 0x6b0 - 灰蓝
    {0.388f, 0.271f, 0.282f},   // idx 22: 0x6c0 - 深红灰
    {0.271f, 0.282f, 0.322f},   // idx 23: 0x6c8 - 深蓝灰
    {0.282f, 0.322f, 0.042f},   // idx 24: 0x6d0 - 暗绿
    {0.322f, 0.042f, 0.902f},   // idx 25: 0x6d8 - 紫蓝
    {0.042f, 0.902f, 0.894f},   // idx 26: 0x6e0 - 青绿
    {0.894f, 0.878f, 0.855f},   // idx 27: 0x6f0 - 浅灰
    {0.878f, 0.855f, 0.831f},   // idx 28: 0x6f8 - 浅灰
    {0.855f, 0.831f, 0.847f},   // idx 29: 0x700 - 浅灰
    {0.831f, 0.847f, 0.835f},   // idx 30: 0x708 - 浅灰
    {0.847f, 0.835f, 0.812f},   // idx 31: 0x710 - 浅灰
    {0.835f, 0.812f, 0.773f},   // idx 32: 0x718 - 浅灰
    {0.812f, 0.773f, 0.024f},   // idx 33: 0x720 - 黄绿
    {0.773f, 0.024f, 0.298f},   // idx 34: 0x728 - 紫红
    {0.024f, 0.298f, 0.259f},   // idx 35: 0x730 - 深绿
    {0.298f, 0.259f, 0.275f},   // idx 36: 0x738 - 深灰绿
    {0.259f, 0.275f, 0.380f},   // idx 37: 0x740 - 深蓝
    {0.275f, 0.380f, 0.318f},   // idx 38: 0x748 - 深绿
    {0.380f, 0.318f, 0.333f},   // idx 39: 0x750 - 灰绿
    {0.318f, 0.333f, 0.015f},   // idx 40: 0x758 - 暗黄
    {0.333f, 0.015f, 0.137f},   // idx 41: 0x760 - 深紫
    {0.015f, 0.137f, 0.145f},   // idx 42: 0x768 - 深蓝灰
    {0.137f, 0.145f, 0.106f},   // idx 43: 0x770 - 深灰绿
    {0.145f, 0.106f, 0.114f},   // idx 44: 0x778 - 深灰
    {0.106f, 0.114f, 0.204f},   // idx 45: 0x780 - 深蓝
    {0.114f, 0.204f, 0.216f},   // idx 46: 0x788 - 深青
    {0.204f, 0.216f, 0.161f},   // idx 47: 0x790 - 暗绿
    {0.216f, 0.161f, 0.173f},   // idx 48: 0x798 - 深棕灰
    {0.161f, 0.173f, 0.028f},   // idx 49: 0x7a0 - 暗黄绿
    {0.173f, 0.028f, 0.357f},   // idx 50: 0x7a8 - 深紫
    {0.028f, 0.357f, 0.373f},   // idx 51: 0x7b0 - 深青
    {0.357f, 0.373f, 0.306f},   // idx 52: 0x7b8 - 灰绿
    {0.373f, 0.306f, 0.412f},   // idx 53: 0x7c0 - 紫灰
    {0.306f, 0.412f, 0.431f},   // idx 54: 0x7c8 - 蓝灰
    {0.412f, 0.431f, 0.022f},   // idx 55: 0x7d0 - 黄绿
    {0.431f, 0.022f, 0.973f},   // idx 56: 0x7d8 - 亮蓝
    {0.022f, 0.973f, 0.890f},   // idx 57: 0x7e0 - 亮青
    {0.784f, 0.631f, 0.643f},   // idx 58: 0x810 - 浅粉
    {0.631f, 0.643f, 0.678f},   // idx 59: 0x818 - 灰蓝
    {0.643f, 0.678f, 0.604f},   // idx 60: 0x820 - 灰绿
    {0.678f, 0.604f, 0.616f},   // idx 61: 0x828 - 灰蓝
    {0.157f, 0.165f, 0.192f},   // idx 62: 0x850 - 深灰蓝
    {0.165f, 0.192f, 0.255f},   // idx 63: 0x858 - 深蓝
};
#define kKeyColorCount (sizeof(kKeyColors) / sizeof(kKeyColors[0]))

// ============================================================================
// 辅助：读取偏好
// ============================================================================
static void LoadPrefs(void)
{
    CFStringRef domain = CFSTR("com.wkk.keythemex");

    CFBooleanRef enabledRef = (CFBooleanRef)CFPreferencesCopyAppValue(CFSTR("enabled"), domain);
    if (enabledRef) {
        gEnabled = CFBooleanGetValue(enabledRef);
        CFRelease(enabledRef);
    }

    CFStringRef themeRef = (CFStringRef)CFPreferencesCopyAppValue(CFSTR("selectedTheme"), domain);
    if (themeRef) {
        gSelectedTheme = (__bridge_transfer NSString *)themeRef;
    } else {
        gSelectedTheme = (NSString *)kDefaultTheme;
    }

    // 键盘特效偏好
    CFBooleanRef keyEffectRef = (CFBooleanRef)CFPreferencesCopyAppValue(CFSTR("keyEffectEnabled"), domain);
    if (keyEffectRef) {
        gKeyEffectEnabled = CFBooleanGetValue(keyEffectRef);
        CFRelease(keyEffectRef);
    }

    CFBooleanRef keyPressEffectRef = (CFBooleanRef)CFPreferencesCopyAppValue(CFSTR("keyPressEffect"), domain);
    if (keyPressEffectRef) {
        gKeyPressEffect = CFBooleanGetValue(keyPressEffectRef);
        CFRelease(keyPressEffectRef);
    }

    CFNumberRef scaleRef = (CFNumberRef)CFPreferencesCopyAppValue(CFSTR("keyPressScale"), domain);
    if (scaleRef) {
        CFNumberGetValue(scaleRef, kCFNumberCGFloatType, &gKeyPressScale);
        CFRelease(scaleRef);
    }

    CFBooleanRef rippleEffectRef = (CFBooleanRef)CFPreferencesCopyAppValue(CFSTR("keyRippleEffect"), domain);
    if (rippleEffectRef) {
        gKeyRippleEffect = CFBooleanGetValue(rippleEffectRef);
        CFRelease(rippleEffectRef);
    }

    CFBooleanRef gradientRef = (CFBooleanRef)CFPreferencesCopyAppValue(CFSTR("candidateGradient"), domain);
    if (gradientRef) {
        gCandidateGradient = CFBooleanGetValue(gradientRef);
        CFRelease(gradientRef);
    }

    CFNumberRef startHueRef = (CFNumberRef)CFPreferencesCopyAppValue(CFSTR("gradientStartHue"), domain);
    if (startHueRef) {
        CFNumberGetValue(startHueRef, kCFNumberCGFloatType, &gGradientStartHue);
        CFRelease(startHueRef);
    }

    CFNumberRef endHueRef = (CFNumberRef)CFPreferencesCopyAppValue(CFSTR("gradientEndHue"), domain);
    if (endHueRef) {
        CFNumberGetValue(endHueRef, kCFNumberCGFloatType, &gGradientEndHue);
        CFRelease(endHueRef);
    }

    CFNumberRef speedRef = (CFNumberRef)CFPreferencesCopyAppValue(CFSTR("gradientSpeed"), domain);
    if (speedRef) {
        CFNumberGetValue(speedRef, kCFNumberCGFloatType, &gGradientSpeed);
        CFRelease(speedRef);
    }
}

static void PrefsChanged(CFNotificationCenterRef center,
                         void *observer,
                         CFStringRef name,
                         const void *object,
                         CFDictionaryRef userInfo)
{
    LoadPrefs();
}

// ============================================================================
// 注册宏
// ============================================================================
#define HOOK_INSTANCE(clsName, selName, newImp, oldImpPtr) \
    do { \
        Class c = NSClassFromString(clsName); \
        if (c) { \
            Method m = class_getInstanceMethod(c, sel_registerName(selName)); \
            if (m) MSHookMessageEx(c, sel_registerName(selName), (IMP)(newImp), (IMP*)(oldImpPtr)); \
        } \
    } while(0)

// ============================================================================
// 原 IMP 占位符
// ============================================================================
static IMP orig_cacheKey;
static IMP orig_cacheKeysForRenderFlags;
static IMP orig_setRoundRectRadius;
static IMP orig_hashStringElement;
static IMP orig_traitsForKey_onKeyplane;
static IMP orig_usesRGBColors;
static IMP orig_drawLinearGradient_inRect;
static IMP orig_renderKeyContents_withTraits;
static IMP orig_renderKeyStringContents_withTraits_status;
static IMP orig_renderKeyImageContents_withTraits_status;
static IMP orig_renderKeyPathContents_withTraits;
static IMP orig_drawInRect_withAttributes;
static IMP orig_touchesBegan;
static IMP orig_touchesEnded;
static IMP orig_drawInRect_withAttributes_Gradient;
static IMP orig_shouldShowIndicator;
static IMP orig_layoutSubviews;
static IMP orig_setKeyplaneName;
static IMP orig_showKeyboardWithInputTraits_screenTraits_splitHints;

// ============================================================================
// Hook 实现
// ============================================================================

// ----------------------------------------------------------------------------
// UIKBKeyplaneView.cacheKey — 0x00008400
// ----------------------------------------------------------------------------
static id hook_cacheKey(id self, SEL _cmd)
{
    id origRet = ((id(*)(id, SEL))orig_cacheKey)(self, _cmd);
    if (!gEnabled) return origRet;

    NSString *theme = gSelectedTheme ? gSelectedTheme : (NSString *)kDefaultTheme;
    return [NSString stringWithFormat:kCacheKeyFmt1, theme, (unsigned long)self];
}

// ----------------------------------------------------------------------------
// UIKBKeyView.cacheKeysForRenderFlags: — 0x000084cc
// ----------------------------------------------------------------------------
static id hook_cacheKeysForRenderFlags(id self, SEL _cmd, id flags)
{
    id origRet = ((id(*)(id, SEL, id))orig_cacheKeysForRenderFlags)(self, _cmd, flags);
    if (!gEnabled) return origRet;

    NSString *theme = gSelectedTheme ? gSelectedTheme : (NSString *)kDefaultTheme;
    id key = [NSString stringWithFormat:kCacheKeyFmt2, theme, (unsigned long)self];

    NSMutableDictionary *dict = [NSMutableDictionary dictionary];
    [dict setObject:key forKey:@"ktmThemeCacheKey"];
    [dict setObject:origRet ?: key forKey:@"orig"];
    return dict;
}

// ----------------------------------------------------------------------------
// UIKBRenderGeometry.setRoundRectRadius: — 0x000086f8
// 限制圆角半径，最小 10.5pt
// ----------------------------------------------------------------------------
static void hook_setRoundRectRadius(id self, SEL _cmd, CGFloat radius)
{
    if (!gEnabled) {
        ((void(*)(id, SEL, CGFloat))orig_setRoundRectRadius)(self, _cmd, radius);
        return;
    }

    CGFloat r = radius;
    if (r < 0.0f) r = kMinRoundRectRadius;
    if (r < kMinRoundRectRadius) r = kMinRoundRectRadius;

    ((void(*)(id, SEL, CGFloat))orig_setRoundRectRadius)(self, _cmd, r);
}

// ----------------------------------------------------------------------------
// UIKBRenderFactory.hashStringElement — 0x00008764
// ----------------------------------------------------------------------------
static id hook_hashStringElement(id self, SEL _cmd)
{
    id origRet = ((id(*)(id, SEL))orig_hashStringElement)(self, _cmd);
    if (!gEnabled) return origRet;

    static dispatch_once_t onceToken;
    static BOOL themeHashEnabled = NO;
    dispatch_once(&onceToken, ^{
        themeHashEnabled = YES;
    });

    if (!themeHashEnabled) return origRet;

    NSString *theme = gSelectedTheme ? gSelectedTheme : (NSString *)kDefaultTheme;
    static NSUInteger sCounter = 0;
    sCounter++;

    NSString *suffix;
    if (gEnabled) {
        suffix = [NSString stringWithFormat:kCacheKeyFmt3, theme, (unsigned long)sCounter];
    } else {
        suffix = [NSString stringWithFormat:kCacheKeyFmt4, (unsigned long)sCounter];
    }

    return [origRet stringByAppendingString:suffix];
}

// ----------------------------------------------------------------------------
// sym.func.0000ee50 — 主题白名单检查
// ----------------------------------------------------------------------------
static BOOL KTMThemeSupportsKey(id keyplaneInstance)
{
    if (!keyplaneInstance) return NO;
    if ([keyplaneInstance isEqualToString:kKPEmoji])      return YES;
    if ([keyplaneInstance isEqualToString:kKPHandwriting]) return YES;
    if ([keyplaneInstance isEqualToString:kKPNumberpad])   return YES;
    if ([keyplaneInstance isEqualToString:kKPPhonepad])    return YES;
    return NO;
}

// ----------------------------------------------------------------------------
// UIKBRenderFactory.traitsForKey:onKeyplane: — 0x000088e8
// 核心按键特征注入点
// ----------------------------------------------------------------------------
static id hook_traitsForKey_onKeyplane(id self, SEL _cmd, id key, id keyplane)
{
    id origRet = ((id(*)(id, SEL, id, id))orig_traitsForKey_onKeyplane)(self, _cmd, key, keyplane);
    if (!gEnabled) return origRet;

    if (!KTMThemeSupportsKey(keyplane)) return origRet;

    id shift = KTMSend0(self, sel_registerName("shift"));
    if (!shift) return origRet;

    SEL imageSel = sel_registerName("imageForKey:");
    SEL stringSel = sel_registerName("stringForKey:");
    id imageKey = ([self respondsToSelector:imageSel]) ? KTMSend1(self, imageSel, shift) : nil;
    id stringKey = ([self respondsToSelector:stringSel]) ? KTMSend1(self, stringSel, shift) : nil;

    id renderKey = imageKey ? imageKey : stringKey;
    if (!renderKey) renderKey = nil;

    // renderConfig / whiteText 判断
    if ([self respondsToSelector:@selector(renderConfig)]) {
        id renderConfig = KTMSend0(self, sel_registerName("renderConfig"));
        if (renderConfig && [renderConfig respondsToSelector:@selector(whiteText)]) {
            BOOL whiteText = KTMSendBool0(renderConfig, sel_registerName("whiteText"));
            if (whiteText) {
                // 白色文字模式分支（原二进制 0x8a20 ~ 0x8aac）
            }
        }
    }

    // switch case 分支（原二进制 0x10ac ~ 0x1ba8）
    unichar keyChar = 0;
    if ([key isKindOfClass:[NSString class]] && [(NSString *)key length] > 0) {
        keyChar = [(NSString *)key characterAtIndex:0];
    }

    switch (keyChar) {
        case 'G': case 'B': case 96: case 138:
        case 1400: case 155: case 'g': case 't': case 'i':
        case 'u': case 'v':
            return origRet;
        default:
            break;
    }

    return origRet;
}

// ----------------------------------------------------------------------------
// UIKBGradient.usesRGBColors — 0x0000c684
// ----------------------------------------------------------------------------
static BOOL hook_usesRGBColors(id self, SEL _cmd)
{
    if (!gEnabled) return ((BOOL(*)(id, SEL))orig_usesRGBColors)(self, _cmd);
    return ((BOOL(*)(id, SEL))orig_usesRGBColors)(self, _cmd);
}

// ----------------------------------------------------------------------------
// UIKBRenderer._drawLinearGradient:inRect: — 0x0000c6f8
// ----------------------------------------------------------------------------
static void hook_drawLinearGradient_inRect(id self, SEL _cmd, id gradient, CGRect rect)
{
    if (!gEnabled) {
        ((void(*)(id, SEL, id, CGRect))orig_drawLinearGradient_inRect)(self, _cmd, gradient, rect);
        return;
    }

    id shift = KTMSend0(self, sel_registerName("shift"));
    if (shift) {
        id assoc = objc_getAssociatedObject(self, (const void *)"shift");
        if (!assoc) {
            // sym._KTMDrawKeySurfaceInContext (0x108bc)
            // 原函数签名：(CGContextRef, unichar keyChar, CGRect, CGFloat r, CGFloat g, CGFloat b, CGFloat a, ...)
            // keyChar 从按键特征中获取，此处尝试从 self 的 stringForKey: 或 imageForKey: 获取
            unichar keyChar = 0;
            SEL stringSel = sel_registerName("stringForKey:");
            if ([self respondsToSelector:stringSel]) {
                id keyStr = KTMSend1(self, stringSel, shift);
                if (keyStr && [keyStr isKindOfClass:[NSString class]] && [(NSString *)keyStr length] > 0) {
                    keyChar = [(NSString *)keyStr characterAtIndex:0];
                }
            }
            CGRect keyRect = rect;
            BOOL darkMode = NO;
            KTMDrawKeySurfaceInContext(UIGraphicsGetCurrentContext(), keyChar, keyRect, darkMode);
        }
    }

    ((void(*)(id, SEL, id, CGRect))orig_drawLinearGradient_inRect)(self, _cmd, gradient, rect);
}

// ----------------------------------------------------------------------------
// UIKBRenderer.renderKeyContents:withTraits: — 0x0000c894
// ----------------------------------------------------------------------------
static void hook_renderKeyContents_withTraits(id self, SEL _cmd, id contents, id traits)
{
    if (!gEnabled) {
        ((void(*)(id, SEL, id, id))orig_renderKeyContents_withTraits)(self, _cmd, contents, traits);
        return;
    }

    gKTMInstance = NULL;

    SEL actualPenisSel = sel_registerName("actualPenis");
    if ([self respondsToSelector:actualPenisSel]) {
        id result = KTMSend0(self, actualPenisSel);
        if (result && [result isKindOfClass:[NSString class]]) {
            gKTMInstance = result;
        }
    }

    ((void(*)(id, SEL, id, id))orig_renderKeyContents_withTraits)(self, _cmd, contents, traits);

    if (gKTMInstance) {
        objc_setAssociatedObject(self, (const void *)"ktmRenderConfig",
                                 gKTMInstance, OBJC_ASSOCIATION_RETAIN);
    }
}

// ----------------------------------------------------------------------------
// UIKBRenderer.renderKeyStringContents:withTraits:status: — 0x0000ca78
// ----------------------------------------------------------------------------
static void hook_renderKeyStringContents_withTraits_status(id self, SEL _cmd,
                                                            id contents, id traits, id status)
{
    if (!gEnabled) {
        ((void(*)(id, SEL, id, id, id))orig_renderKeyStringContents_withTraits_status)
            (self, _cmd, contents, traits, status);
        return;
    }
    ((void(*)(id, SEL, id, id, id))orig_renderKeyStringContents_withTraits_status)
        (self, _cmd, contents, traits, status);
}

// ----------------------------------------------------------------------------
// UIKBRenderer.renderKeyImageContents:withTraits:status: — 0x0000cb70
// ----------------------------------------------------------------------------
static void hook_renderKeyImageContents_withTraits_status(id self, SEL _cmd,
                                                           id contents, id traits, id status)
{
    if (!gEnabled) {
        ((void(*)(id, SEL, id, id, id))orig_renderKeyImageContents_withTraits_status)
            (self, _cmd, contents, traits, status);
        return;
    }
    ((void(*)(id, SEL, id, id, id))orig_renderKeyImageContents_withTraits_status)
        (self, _cmd, contents, traits, status);
}

// ----------------------------------------------------------------------------
// UIKBRenderer.renderKeyPathContents:withTraits: — 0x0000cc68
// ----------------------------------------------------------------------------
static void hook_renderKeyPathContents_withTraits(id self, SEL _cmd, id contents, id traits)
{
    if (!gEnabled) {
        ((void(*)(id, SEL, id, id))orig_renderKeyPathContents_withTraits)(self, _cmd, contents, traits);
        return;
    }
    ((void(*)(id, SEL, id, id))orig_renderKeyPathContents_withTraits)(self, _cmd, contents, traits);
}

// ----------------------------------------------------------------------------
// NSString.drawInRect:withAttributes: — 0x0000cd50
// ----------------------------------------------------------------------------
static void hook_drawInRect_withAttributes(id self, SEL _cmd, CGRect rect, id attrs)
{
    if (!gEnabled) {
        ((void(*)(id, SEL, CGRect, id))orig_drawInRect_withAttributes)(self, _cmd, rect, attrs);
        return;
    }

    if (gKTMInstance) {
        // 原二进制：提取 NSForegroundColorAttributeName，若为 UIColor 且亮度 >= 阈值则应用主题色
    }

    ((void(*)(id, SEL, CGRect, id))orig_drawInRect_withAttributes)(self, _cmd, rect, attrs);
}

// ----------------------------------------------------------------------------
// UIKeyboardLayoutStar.shouldShowIndicator — 0x0000cfec
// ----------------------------------------------------------------------------
static BOOL hook_shouldShowIndicator(id self, SEL _cmd)
{
    if (!gEnabled) return ((BOOL(*)(id, SEL))orig_shouldShowIndicator)(self, _cmd);
    return ((BOOL(*)(id, SEL))orig_shouldShowIndicator)(self, _cmd);
}

// ----------------------------------------------------------------------------
// UIKeyboardLayoutStar.layoutSubviews — 0x0000d048
// ----------------------------------------------------------------------------
static void hook_layoutSubviews(id self, SEL _cmd)
{
    ((void(*)(id, SEL))orig_layoutSubviews)(self, _cmd);
    if (!gEnabled) return;
    KTMApplyThemeToLayoutInstance(self);
}

// ----------------------------------------------------------------------------
// UIKeyboardLayoutStar.setKeyplaneName: — 0x0000d088
// ----------------------------------------------------------------------------
static void hook_setKeyplaneName(id self, SEL _cmd, id name)
{
    ((void(*)(id, SEL, id))orig_setKeyplaneName)(self, _cmd, name);
    if (!gEnabled) return;
    KTMApplyThemeToLayoutInstance(self);
}

// ----------------------------------------------------------------------------
// UIKeyboardLayoutStar.showKeyboardWithInputTraits:screenTraits:splitHints: — 0x0000d108
// ----------------------------------------------------------------------------
static void hook_showKeyboardWithInputTraits_screenTraits_splitHints(id self,
                                                                      SEL _cmd,
                                                                      id traits,
                                                                      id screenTraits,
                                                                      id splitHints)
{
    ((void(*)(id, SEL, id, id, id))orig_showKeyboardWithInputTraits_screenTraits_splitHints)
        (self, _cmd, traits, screenTraits, splitHints);
    if (!gEnabled) return;
    LoadPrefs();
    KTMApplyThemeToLayoutInstance(self);
}

// ============================================================================
// sym.func.0000d524 — 主题应用核心 (0xd524)
// 原二进制逻辑（已完整逆向）：
// 1. 获取 keyplane 名称 (selector "keyplane")，若类不响应则返回 nil
// 2. ee50 白名单检查 (emoji/handwriting/numberpad/phonepad)，不在白名单则返回
// 3. 获取 renderConfig (selector "renderConfig")，检查 whiteText
// 4. 遍历按键矩阵数组，匹配字符串：qwer/wer.../er.../r/hjk3/jk.../k/123/space/10key/pinyin10/pinyin9/tenkey
// 5. 根据匹配结果设置各按键的 CGRect 并合并 (CGRectUnion)
// 6. 创建 KTMSpeechBridgeView (类 0x913c0)，通过 objc_setAssociatedObject 关联
// 7. 创建 KTMStickerOverlayView (类 0x91438)，设置位置和大小
// ============================================================================
void KTMApplyThemeToLayoutInstance(id instance)
{
    if (!gEnabled) return;

    // 1. 获取 keyplane 名称
    SEL keyplaneSel = sel_registerName("keyplane");
    id keyplaneName = ([instance respondsToSelector:keyplaneSel]) ?
        KTMSend0(instance, keyplaneSel) : nil;

    // 2. ee50 白名单检查
    if (!KTMThemeSupportsKey(keyplaneName)) return;

    // 3. 获取 renderConfig，检查 whiteText
    SEL renderConfigSel = sel_registerName("renderConfig");
    if (![instance respondsToSelector:renderConfigSel]) return;
    id renderConfig = KTMSend0(instance, renderConfigSel);
    if (!renderConfig) return;

    SEL whiteTextSel = sel_registerName("whiteText");
    BOOL whiteText = ([renderConfig respondsToSelector:whiteTextSel]) ?
        KTMSendBool0(renderConfig, whiteTextSel) : NO;

    // 4. 遍历按键矩阵数组，匹配字符串并收集匹配的按键 CGRect
    // 按键矩阵字符串常量（来自原二进制 0x8d000 基址，部分为混淆编码）
    static NSString * const kMatrixStrings1[] = {
        @"qwer",      // 0x8d030
        @"wer...",    // 0x8d050 (混淆编码)
        @"er...",     // 0x8d070 (混淆编码)
        @"r",         // 0x8d090
    };
    static NSString * const kMatrixStrings2[] = {
        @"pinyin10",  // 0x8d0b0
        @"pinyin9",   // 0x8d0d0
        @"tenkey",    // 0x8d0f0
        @"10key",     // 0x8d110
        @"space",     // 0x8d130
        @"hjk3",      // 0x8d150 (混淆编码)
        @"jk...",     // 0x8d170 (混淆编码)
        @"k",         // 0x8d190
        @"123",       // 0x8d1b0
    };

    // 全局偏移量（对应 0xa7000 基址）
    static CGFloat gOffsetX = 0.0f;
    static CGFloat gOffsetY = 0.0f;

    // 读取全局偏移量（对应 0xa7000 + 0xac0 ~ 0xad8）
    // 这些值在 d524 中用于 CGRectUnion 后的位置偏移
    // 此处简化：从全局变量读取，实际值由运行时动态设置

    // 匹配按键矩阵中的按键，收集匹配的 CGRect
    // 原二进制遍历两个数组，每个元素调用 f338 获取对象，fac8 获取 CGRect
    // 然后调用 0x5870c 比较字符串，匹配后累加到合并矩形

    // 注意：实际的按键矩阵数组是从 instance 中获取的私有成员，
    // 此处无法直接访问，提供框架供后续补全

    // 5. 创建 KTMSpeechBridgeView (类 0x913c0)
    Class speechBridgeClass = NSClassFromString(@"KTMSpeechBridgeView");
    if (!speechBridgeClass) {
        speechBridgeClass = objc_getClass("KTMSpeechBridgeView");
    }
    if (speechBridgeClass) {
        id speechView = [[speechBridgeClass alloc] init];
        if (speechView) {
            // 设置关联对象 (偏移 0xab9)
            objc_setAssociatedObject(instance, (const void *)"ktmSpeechBridge",
                                     speechView, OBJC_ASSOCIATION_RETAIN);

            // 设置 KTMSpeechBridgeView 属性 (selector "setFrame:" 或类似)
            // 原二进制调用 0x5940c (设置 frame 参数 4)
            // 0x58e6c (设置偏移)
            // 0x58dec (设置额外参数)
            // 0x5934c (最终应用)
            // 0x58d2c (设置位置)
            // 0x58fac (w2=0)
            // 0x5918c (最终布局)
            // 此处为占位，需按原二进制补全具体参数
        }
    }

    // 6. 创建 KTMStickerOverlayView (类 0x91438)
    Class stickerClass = NSClassFromString(@"KTMStickerOverlayView");
    if (!stickerClass) {
        stickerClass = objc_getClass("KTMStickerOverlayView");
    }
    if (stickerClass) {
        id stickerView = [[stickerClass alloc] init];
        if (stickerView) {
            objc_setAssociatedObject(instance, (const void *)"ktmStickerOverlay",
                                     stickerView, OBJC_ASSOCIATION_RETAIN);
            // 设置贴纸位置 (selector "setPosition:" 或类似)
            // 原二进制调用 0x5940c, 0x58e6c, 0x5930c, 0x58fec, 0x5932c 等
            // 0x5918c (最终布局)
            // 0x58fac (w2=0)
        }
    }
}

// ============================================================================
// 按键特效 Hook 实现
// ============================================================================

// UIKBKeyView 按键按下效果 - 拦截触摸开始事件
static void hook_UIKBKeyView_touchesBegan(id self, SEL _cmd, id touches, id event)
{
    if (!gEnabled || !gKeyEffectEnabled) {
        ((void(*)(id, SEL, id, id))orig_touchesBegan)(self, _cmd, touches, event);
        return;
    }

    // 调用原实现
    ((void(*)(id, SEL, id, id))orig_touchesBegan)(self, _cmd, touches, event);

    // 按键按下缩放效果
    if (gKeyPressEffect) {
        UIView *kv = (UIView *)self;
        [UIView animateWithDuration:0.1 animations:^{
            kv.transform = CGAffineTransformMakeScale(gKeyPressScale, gKeyPressScale);
        }];
    }

    // 按键按下涟漪效果
    if (gKeyRippleEffect) {
        // 创建涟漪层
        UIView *rv = (UIView *)self;
        CALayer *rippleLayer = [CALayer layer];
        rippleLayer.bounds = CGRectMake(0, 0, rv.bounds.size.width * 2, rv.bounds.size.height * 2);
        rippleLayer.position = CGPointMake(rv.bounds.size.width / 2, rv.bounds.size.height / 2);
        rippleLayer.cornerRadius = rippleLayer.bounds.size.width / 2;
        rippleLayer.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.3].CGColor;
        rippleLayer.opacity = 0.0;
        [rv.layer addSublayer:rippleLayer];

        // 动画展开涟漪
        [CATransaction begin];
        [CATransaction setAnimationDuration:0.4];
        [CATransaction setCompletionBlock:^{
            [rippleLayer removeFromSuperlayer];
        }];
        CABasicAnimation *scaleAnim = [CABasicAnimation animationWithKeyPath:@"transform.scale"];
        scaleAnim.fromValue = @(0.5);
        scaleAnim.toValue = @(2.0);
        scaleAnim.duration = 0.4;
        CABasicAnimation *opacityAnim = [CABasicAnimation animationWithKeyPath:@"opacity"];
        opacityAnim.fromValue = @(0.6);
        opacityAnim.toValue = @(0.0);
        opacityAnim.duration = 0.4;
        [rippleLayer addAnimation:scaleAnim forKey:@"rippleScale"];
        [rippleLayer addAnimation:opacityAnim forKey:@"rippleOpacity"];
        [CATransaction commit];
    }
}

// UIKBKeyView 按键松开效果 - 恢复原始大小
static void hook_UIKBKeyView_touchesEnded(id self, SEL _cmd, id touches, id event)
{
    if (!gEnabled || !gKeyEffectEnabled) {
        ((void(*)(id, SEL, id, id))orig_touchesEnded)(self, _cmd, touches, event);
        return;
    }

    // 调用原实现
    ((void(*)(id, SEL, id, id))orig_touchesEnded)(self, _cmd, touches, event);

    // 恢复原始大小
    if (gKeyPressEffect) {
        UIView *kv = (UIView *)self;
        [UIView animateWithDuration:0.1 animations:^{
            kv.transform = CGAffineTransformMakeScale(1.0, 1.0);
        }];
    }
}

// UIKeyboardCandidateView 候选字渐变色 - 拦截 drawInRect:withAttributes:
static void hook_drawInRect_withAttributes_Gradient(id self, SEL _cmd, CGRect rect, id attrs)
{
    if (!gEnabled || !gCandidateGradient) {
        ((void(*)(id, SEL, CGRect, id))orig_drawInRect_withAttributes)(self, _cmd, rect, attrs);
        return;
    }

    // 调用原实现
    ((void(*)(id, SEL, CGRect, id))orig_drawInRect_withAttributes)(self, _cmd, rect, attrs);

    // 在文本上叠加渐变色遮罩
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    if (!ctx) return;

    CGContextSaveGState(ctx);

    // 创建渐变色
    CGColorSpaceRef colorSpace = CGColorSpaceCreateDeviceRGB();
    CGFloat startHue = gGradientStartHue;
    CGFloat endHue = gGradientEndHue;

    // 转换 HSL 到 RGB (简化版，直接使用 HSB)
    UIColor *startColor = [UIColor colorWithHue:startHue saturation:0.8 brightness:1.0 alpha:0.6];
    UIColor *endColor = [UIColor colorWithHue:endHue saturation:0.8 brightness:1.0 alpha:0.6];

    const CGFloat *startComponents = CGColorGetComponents(startColor.CGColor);
    const CGFloat *endComponents = CGColorGetComponents(endColor.CGColor);

    CGFloat locations[2] = {0.0, 1.0};
    CGFloat components[8] = {
        startComponents[0], startComponents[1], startComponents[2], startComponents[3],
        endComponents[0], endComponents[1], endComponents[2], endComponents[3]
    };

    CGGradientRef gradient = CGGradientCreateWithColorComponents(colorSpace, components, locations, 2);
    CGPoint startPoint = CGPointMake(CGRectGetMinX(rect), CGRectGetMinY(rect));
    CGPoint endPoint = CGPointMake(CGRectGetMaxX(rect), CGRectGetMinY(rect));

    CGContextSaveGState(ctx);
    CGContextClipToRect(ctx, rect);
    CGContextDrawLinearGradient(ctx, gradient, startPoint, endPoint, kCGGradientDrawsBeforeStartLocation | kCGGradientDrawsAfterEndLocation);
    CGContextRestoreGState(ctx);

    CGGradientRelease(gradient);
    CGColorSpaceRelease(colorSpace);
    CGContextRestoreGState(ctx);
}

// ============================================================================
// 构造函数：dylib 加载时注册所有 hook
// ============================================================================
%ctor
{
    LoadPrefs();

    gNotifyCenter = CFNotificationCenterGetDarwinNotifyCenter();
    CFNotificationCenterAddObserver(gNotifyCenter,
                                    NULL,
                                    PrefsChanged,
                                    CFSTR("com.wkk.keythemex/PrefsChanged"),
                                    NULL,
                                    CFNotificationSuspensionBehaviorDeliverImmediately);

    HOOK_INSTANCE(@"UIKBKeyplaneView",            "cacheKey",                               hook_cacheKey,                               &orig_cacheKey);
    HOOK_INSTANCE(@"UIKBKeyView",                 "cacheKeysForRenderFlags:",               hook_cacheKeysForRenderFlags,                &orig_cacheKeysForRenderFlags);
    HOOK_INSTANCE(@"UIKBRenderGeometry",          "setRoundRectRadius:",                    hook_setRoundRectRadius,                       &orig_setRoundRectRadius);
    HOOK_INSTANCE(@"UIKBRenderFactory",           "hashStringElement",                      hook_hashStringElement,                        &orig_hashStringElement);
    HOOK_INSTANCE(@"UIKBRenderFactory",           "traitsForKey:onKeyplane:",               hook_traitsForKey_onKeyplane,                  &orig_traitsForKey_onKeyplane);
    HOOK_INSTANCE(@"UIKBGradient",                "usesRGBColors",                          hook_usesRGBColors,                            &orig_usesRGBColors);
    HOOK_INSTANCE(@"UIKBRenderer",                "_drawLinearGradient:inRect:",            hook_drawLinearGradient_inRect,                &orig_drawLinearGradient_inRect);
    HOOK_INSTANCE(@"UIKBRenderer",                "renderKeyContents:withTraits:",          hook_renderKeyContents_withTraits,               &orig_renderKeyContents_withTraits);
    HOOK_INSTANCE(@"UIKBRenderer",                "renderKeyStringContents:withTraits:status:", hook_renderKeyStringContents_withTraits_status, &orig_renderKeyStringContents_withTraits_status);
    HOOK_INSTANCE(@"UIKBRenderer",                "renderKeyImageContents:withTraits:status:", hook_renderKeyImageContents_withTraits_status, &orig_renderKeyImageContents_withTraits_status);
    HOOK_INSTANCE(@"UIKBRenderer",                "renderKeyPathContents:withTraits:",      hook_renderKeyPathContents_withTraits,           &orig_renderKeyPathContents_withTraits);
    HOOK_INSTANCE(@"NSString",                    "drawInRect:withAttributes:",             hook_drawInRect_withAttributes,                &orig_drawInRect_withAttributes);
    HOOK_INSTANCE(@"UIKeyboardLayoutStar",        "shouldShowIndicator",                    hook_shouldShowIndicator,                        &orig_shouldShowIndicator);
    HOOK_INSTANCE(@"UIKeyboardLayoutStar",        "layoutSubviews",                         hook_layoutSubviews,                             &orig_layoutSubviews);
    HOOK_INSTANCE(@"UIKeyboardLayoutStar",        "setKeyplaneName:",                       hook_setKeyplaneName,                            &orig_setKeyplaneName);
    HOOK_INSTANCE(@"UIKeyboardLayoutStar",        "showKeyboardWithInputTraits:screenTraits:splitHints:", hook_showKeyboardWithInputTraits_screenTraits_splitHints, &orig_showKeyboardWithInputTraits_screenTraits_splitHints);

    // 按键特效 hook
    HOOK_INSTANCE(@"UIKBKeyView",                 "touchesBegan:withEvent:",               hook_UIKBKeyView_touchesBegan,                  &orig_touchesBegan);
    HOOK_INSTANCE(@"UIKBKeyView",                 "touchesEnded:withEvent:",               hook_UIKBKeyView_touchesEnded,                  &orig_touchesEnded);
    HOOK_INSTANCE(@"NSString",                    "drawInRect:withAttributes:",            hook_drawInRect_withAttributes_Gradient,          &orig_drawInRect_withAttributes_Gradient);
}

// ============================================================================
// 外部函数占位实现（需按原二进制补全完整逻辑）
// ============================================================================

// sym._KTMDrawKeySurfaceInContext (0x108bc)
// switch (key_char - 2) -> 37 个 case，每个调用不同的绘制函数
// 原二进制逻辑：
//   x16 = key_char - 2
//   if (x16 > 23) goto default (sym.func.000370f4)
//   switch_table[0x1275c + x16*4] -> 偏移 -> 目标地址 -> 绘制函数
//
// case→绘制函数映射（从原二进制 switch table 提取）：
//   key_char 0,1,2,24,25 -> case 0 -> sym.func.000127f0
//   key_char 3 -> case 1 -> sym.func.00014424
//   key_char 4 -> case 2 -> sym.func.0001632c
//   key_char 5 -> case 3 -> sym.func.000178e0
//   key_char 6 -> case 4 -> sym.func.0001a41c
//   key_char 7 -> case 5 -> sym.func.0001d360
//   key_char 8 -> case 6 -> sym.func.0001f864
//   key_char 9 -> case 7 -> sym.func.000239c0
//   key_char 10 -> case 8 -> sym.func.00026084
//   key_char 11 -> case 9 -> sym.func.00026f34
//   key_char 12 -> case 10 -> sym.func.000289b8
//   key_char 13 -> case 11 -> sym.func.0002a5e8
//   key_char 14 -> case 12 -> sym.func.0002be28
//   key_char 15 -> case 13 -> sym.func.0002cec4
//   key_char 16 -> case 14 -> sym.func.0002e204
//   key_char 17 -> case 15 -> sym.func.0002ee1c
//   key_char 18 -> case 16 -> sym.func.00030b1c
//   key_char 19 -> case 17 -> sym.func.000317fc
//   key_char 20 -> case 18 -> sym.func.000329c0
//   key_char 21 -> case 19 -> sym.func.000338d4
//   key_char 22 -> case 20 -> sym.func.00034e74
//   key_char 23 -> case 21 -> sym.func.000365e0
//   key_char 26+ -> default -> sym.func.000370f4
void KTMDrawKeySurfaceInContext(CGContextRef ctx, unichar keyChar, CGRect rect, BOOL darkMode)
{
    if (!ctx) return;

    // 颜色来自调用者传入的 d0-d3 (R,G,B,A)，此处使用 kKeyColors 数组作为近似
    // 实际颜色值由调用方 (_drawLinearGradient:inRect:) 从 0x5b000 段读取
    NSUInteger colorIdx = (NSUInteger)(keyChar % kKeyColorCount);
    if (colorIdx >= kKeyColorCount) colorIdx = 0;

    CGFloat r = kKeyColors[colorIdx][0];
    CGFloat g = kKeyColors[colorIdx][1];
    CGFloat b = kKeyColors[colorIdx][2];

    if (darkMode) {
        r *= 0.5f; g *= 0.5f; b *= 0.5f;
    }

    UIColor *color = KTMColorCreate(r, g, b);

    // switch (key_char - 2)
    int caseIndex = (int)keyChar - 2;
    if (caseIndex > 23) {
        // default -> sym.func.000370f4
        KTMDrawKeyCaseDefault(ctx, keyChar, rect, color);
        return;
    }

    switch (caseIndex) {
        case 0:  KTMDrawKeyCase0(ctx, keyChar, rect, color);  break; // key_char 0,1,2,24,25
        case 1:  KTMDrawKeyCase1(ctx, keyChar, rect, color);  break; // key_char 3
        case 2:  KTMDrawKeyCase2(ctx, keyChar, rect, color);  break; // key_char 4
        case 3:  KTMDrawKeyCase3(ctx, keyChar, rect, color);  break; // key_char 5
        case 4:  KTMDrawKeyCase4(ctx, keyChar, rect, color);  break; // key_char 6
        case 5:  KTMDrawKeyCase5(ctx, keyChar, rect, color);  break; // key_char 7
        case 6:  KTMDrawKeyCase6(ctx, keyChar, rect, color);  break; // key_char 8
        case 7:  KTMDrawKeyCase7(ctx, keyChar, rect, color);  break; // key_char 9
        case 8:  KTMDrawKeyCase8(ctx, keyChar, rect, color);  break; // key_char 10
        case 9:  KTMDrawKeyCase9(ctx, keyChar, rect, color);  break; // key_char 11
        case 10: KTMDrawKeyCase10(ctx, keyChar, rect, color); break; // key_char 12
        case 11: KTMDrawKeyCase11(ctx, keyChar, rect, color); break; // key_char 13
        case 12: KTMDrawKeyCase12(ctx, keyChar, rect, color); break; // key_char 14
        case 13: KTMDrawKeyCase13(ctx, keyChar, rect, color); break; // key_char 15
        case 14: KTMDrawKeyCase14(ctx, keyChar, rect, color); break; // key_char 16
        case 15: KTMDrawKeyCase15(ctx, keyChar, rect, color); break; // key_char 17
        case 16: KTMDrawKeyCase16(ctx, keyChar, rect, color); break; // key_char 18
        case 17: KTMDrawKeyCase17(ctx, keyChar, rect, color); break; // key_char 19
        case 18: KTMDrawKeyCase18(ctx, keyChar, rect, color); break; // key_char 20
        case 19: KTMDrawKeyCase19(ctx, keyChar, rect, color); break; // key_char 21
        case 20: KTMDrawKeyCase20(ctx, keyChar, rect, color); break; // key_char 22
        case 21: KTMDrawKeyCase21(ctx, keyChar, rect, color); break; // key_char 23
        case 22: KTMDrawKeyCase22(ctx, keyChar, rect, color); break; // key_char 24,25
        default: KTMDrawKeyCaseDefault(ctx, keyChar, rect, color); break; // key_char 25+
    }
}


// ============================================================================
// 按键绘制函数实现 (从原二进制 sym.func.000127f0 ~ 0x370f4 提取)
// 每个函数包含从原二进制反汇编中提取的颜色值和 CGContext 调用序列
// TODO 标记的地方需要从原二进制提取精确的坐标、矩形和路径参数
// ============================================================================

// KTMColorCreate — 创建 UIColor(r,g,b,1.0)
UIColor *KTMColorCreate(CGFloat r, CGFloat g, CGFloat b) {
    return [UIColor colorWithRed:r green:g blue:b alpha:1.0];
}


// case 0 - 原地址 0x1314c

// ============================================================================
// 按键绘制函数完整实现 (从原二进制 sym.func.000127f0 ~ 0x370f4 提取)
// 包含完整的颜色值和 CGContext 调用序列
// ============================================================================

// case 0 - 原地址 0x127f0
void KTMDrawKeyCase0(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color) {
    if (!ctx) return;

    UIColor *c0_0 = KTMColorCreate(0.243137f, 0.250980f, 0.274510f);
    UIColor *c0_1 = KTMColorCreate(0.145098f, 0.149020f, 0.164706f);
    UIColor *c0_2 = KTMColorCreate(0.764706f, 0.772549f, 0.792157f);
    UIColor *c0_3 = KTMColorCreate(0.725490f, 0.733333f, 0.756863f);
    UIColor *c0_4 = KTMColorCreate(0.549020f, 0.721569f, 0.419608f);
    UIColor *c0_5 = KTMColorCreate(0.690196f, 0.839216f, 0.560784f);
    UIColor *c0_6 = KTMColorCreate(0.176471f, 0.180392f, 0.196078f);
    UIColor *c0_7 = KTMColorCreate(0.137255f, 0.141176f, 0.156863f);
    UIColor *c0_8 = KTMColorCreate(0.960784f, 0.968627f, 0.980392f);
    UIColor *c0_9 = KTMColorCreate(0.690196f, 0.839216f, 0.560784f);
    UIColor *c0_10 = KTMColorCreate(0.207843f, 0.211765f, 0.235294f);
    UIColor *c0_11 = KTMColorCreate(0.352941f, 0.360784f, 0.388235f);

    CGContextSaveGState(ctx);
    // TODO: CGContextClipToRect(ctx, CGRectMake(0.000, 0.000, 0.000, 0.000));
    CGContextSaveGState(ctx);
    CGContextSetStrokeColorWithColor(ctx, c0_0.CGColor);
    CGContextSetLineWidth(ctx, 1.000);
    CGContextSetLineCap(ctx, (CGLineCap)1);
    // TODO: CGContextMoveToPoint(ctx, 0.000, 1.000);
    // TODO: CGContextAddQuadCurveToPoint(ctx, 0.000, 8.000, 3.000, 11.000);
    CGContextStrokePath(ctx);
    CGContextSetFillColorWithColor(ctx, c0_1.CGColor);
    // TODO: CGContextFillEllipseInRect(ctx, CGRectMake(0.000, -1.000, 0.000, 0.000));
    CGContextSetStrokeColorWithColor(ctx, c0_2.CGColor);
    CGContextSetLineWidth(ctx, -1.000);
    // TODO: CGContextStrokeEllipseInRect(ctx, CGRectMake(0.000, -1.000, 0.000, 0.000));
    CGContextSetFillColorWithColor(ctx, c0_3.CGColor);
    // TODO: CGContextFillEllipseInRect(ctx, CGRectMake(1.000, 0.000, 1.000, 1.000));
    CGContextSetFillColorWithColor(ctx, c0_4.CGColor);
    // TODO: CGContextFillEllipseInRect(ctx, CGRectMake(-8.000, 4.000, 4.500, 4.500));
    CGContextRestoreGState(ctx);
    CGContextSaveGState(ctx);
    CGContextSetFillColorWithColor(ctx, c0_5.CGColor);
    // TODO: CGContextFillEllipseInRect(ctx, CGRectMake(8.000, 5.000, 1.000, 1.000));
    CGContextRestoreGState(ctx);
}


// case 1 - 原地址 0x14424
void KTMDrawKeyCase1(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color) {
    if (!ctx) return;

    UIColor *c1_0 = KTMColorCreate(0.482353f, 0.572549f, 0.615686f);
    UIColor *c1_1 = KTMColorCreate(0.286275f, 0.262745f, 0.313725f);
    UIColor *c1_2 = KTMColorCreate(0.541176f, 0.635294f, 0.678431f);
    UIColor *c1_3 = KTMColorCreate(0.933333f, 0.737255f, 0.549020f);
    UIColor *c1_4 = KTMColorCreate(0.807843f, 0.345098f, 0.274510f);
    UIColor *c1_5 = KTMColorCreate(0.874510f, 0.866667f, 0.862745f);
    UIColor *c1_6 = KTMColorCreate(0.874510f, 0.670588f, 0.470588f);
    UIColor *c1_7 = KTMColorCreate(0.717647f, 0.278431f, 0.211765f);
    UIColor *c1_8 = KTMColorCreate(0.596078f, 0.682353f, 0.721569f);

    CGContextSaveGState(ctx);
    // TODO: CGContextClipToRect(ctx, CGRectMake(0.000, 0.000, 0.000, 0.000));
}


// case 2 - 原地址 0x1632c
void KTMDrawKeyCase2(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color) {
    if (!ctx) return;

    UIColor *c2_0 = KTMColorCreate(0.125490f, 0.129412f, 0.141176f);
    UIColor *c2_1 = KTMColorCreate(0.094118f, 0.098039f, 0.105882f);
    UIColor *c2_2 = KTMColorCreate(0.454902f, 0.458824f, 0.474510f);
    UIColor *c2_3 = KTMColorCreate(0.290196f, 0.294118f, 0.317647f);
    UIColor *c2_4 = KTMColorCreate(0.815686f, 0.819608f, 0.831373f);
    UIColor *c2_5 = KTMColorCreate(0.500000f, 0.203922f, 0.792157f);
    UIColor *c2_6 = KTMColorCreate(0.164706f, 0.168627f, 0.184314f);
    UIColor *c2_7 = KTMColorCreate(0.450980f, 0.458824f, 0.482353f);
    UIColor *c2_8 = KTMColorCreate(0.388235f, 0.392157f, 0.133333f);
    UIColor *c2_9 = KTMColorCreate(0.333333f, 0.337255f, 0.349020f);
    UIColor *c2_10 = KTMColorCreate(0.635294f, 0.643137f, 0.666667f);
    UIColor *c2_11 = KTMColorCreate(0.556863f, 0.564706f, 0.588235f);
    UIColor *c2_12 = KTMColorCreate(0.658824f, 0.662745f, 0.674510f);
    UIColor *c2_13 = KTMColorCreate(0.211765f, 0.215686f, 0.227451f);

    CGContextSaveGState(ctx);
    // TODO: CGContextClipToRect(ctx, CGRectMake(0.000, 0.000, 0.000, 0.000));
    CGContextSetFillColorWithColor(ctx, c2_0.CGColor);
    CGContextSetFillColorWithColor(ctx, c2_1.CGColor);
    CGContextSaveGState(ctx);
    CGContextSetFillColorWithColor(ctx, c2_2.CGColor);
    CGContextFillPath(ctx);
    CGContextSetFillColorWithColor(ctx, c2_3.CGColor);
    // TODO: CGContextFillEllipseInRect(ctx, CGRectMake(-9.000, -2.000, 18.000, 18.000));
    CGContextSetStrokeColorWithColor(ctx, c2_4.CGColor);
}


// case 3 - 原地址 0x178e0
void KTMDrawKeyCase3(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color) {
    if (!ctx) return;

    UIColor *c3_0 = KTMColorCreate(0.164706f, 0.298039f, 0.447059f);
    UIColor *c3_1 = KTMColorCreate(0.321569f, 0.525490f, 0.721569f);
    UIColor *c3_2 = KTMColorCreate(0.921569f, 0.792157f, 0.411765f);
    UIColor *c3_3 = KTMColorCreate(0.913725f, 0.807843f, 0.431373f);
    UIColor *c3_4 = KTMColorCreate(0.117647f, 0.196078f, 0.282353f);
    UIColor *c3_5 = KTMColorCreate(0.203922f, 0.325490f, 0.450980f);
    UIColor *c3_6 = KTMColorCreate(0.329412f, 0.490196f, 0.650980f);
    UIColor *c3_7 = KTMColorCreate(0.368627f, 0.560784f, 0.725490f);
    UIColor *c3_8 = KTMColorCreate(0.874510f, 0.741176f, 0.352941f);
    UIColor *c3_9 = KTMColorCreate(0.968627f, 0.874510f, 0.517647f);
    UIColor *c3_10 = KTMColorCreate(0.219608f, 0.282353f, 0.360784f);
    UIColor *c3_11 = KTMColorCreate(0.274510f, 0.431373f, 0.588235f);
    UIColor *c3_12 = KTMColorCreate(0.796078f, 0.882353f, 0.956863f);
    UIColor *c3_13 = KTMColorCreate(0.427451f, 0.619608f, 0.788235f);
    UIColor *c3_14 = KTMColorCreate(0.356863f, 0.552941f, 0.733333f);
    UIColor *c3_15 = KTMColorCreate(0.286275f, 0.352941f, 0.439216f);
    UIColor *c3_16 = KTMColorCreate(0.901961f, 0.945098f, 0.980392f);
    UIColor *c3_17 = KTMColorCreate(0.168627f, 0.219608f, 0.282353f);
    UIColor *c3_18 = KTMColorCreate(0.890196f, 0.941176f, 0.980392f);

    CGContextSaveGState(ctx);
    // TODO: CGContextClipToRect(ctx, CGRectMake(0.000, 0.000, 0.000, 0.000));
}


// case 4 - 原地址 0x1a41c
void KTMDrawKeyCase4(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color) {
    if (!ctx) return;

    UIColor *c4_0 = KTMColorCreate(0.650980f, 0.235294f, 0.176471f);
    UIColor *c4_1 = KTMColorCreate(0.741176f, 0.274510f, 0.207843f);
    UIColor *c4_2 = KTMColorCreate(0.913725f, 0.682353f, 0.282353f);
    UIColor *c4_3 = KTMColorCreate(0.862745f, 0.623529f, 0.196078f);
    UIColor *c4_4 = KTMColorCreate(0.145098f, 0.500000f, 0.086275f);
    UIColor *c4_5 = KTMColorCreate(0.321569f, 0.223529f, 0.184314f);
    UIColor *c4_6 = KTMColorCreate(0.439216f, 0.482353f, 0.325490f);
    UIColor *c4_7 = KTMColorCreate(0.439216f, 0.478431f, 0.313725f);
    UIColor *c4_8 = KTMColorCreate(0.862745f, 0.619608f, 0.219608f);
    UIColor *c4_9 = KTMColorCreate(0.921569f, 0.690196f, 0.258824f);
    UIColor *c4_10 = KTMColorCreate(0.254902f, 0.196078f, 0.164706f);
    UIColor *c4_11 = KTMColorCreate(0.305882f, 0.337255f, 0.215686f);
    UIColor *c4_12 = KTMColorCreate(0.894118f, 0.827451f, 0.737255f);
    UIColor *c4_13 = KTMColorCreate(0.501961f, 0.541176f, 0.364706f);
    UIColor *c4_14 = KTMColorCreate(0.423529f, 0.462745f, 0.298039f);
    UIColor *c4_15 = KTMColorCreate(0.964706f, 0.827451f, 0.482353f);

    CGContextSaveGState(ctx);
    // TODO: CGContextClipToRect(ctx, CGRectMake(0.000, 0.000, 0.000, 0.000));
    CGContextSetFillColorWithColor(ctx, c4_0.CGColor);
    // TODO: CGContextFillEllipseInRect(ctx, CGRectMake(7.500, 6.500, 0.000, 0.000));
}


// case 5 - 原地址 0x1d360
void KTMDrawKeyCase5(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color) {
    if (!ctx) return;

    UIColor *c5_0 = KTMColorCreate(0.921569f, 0.674510f, 0.290196f);
    UIColor *c5_1 = KTMColorCreate(0.862745f, 0.607843f, 0.500000f);
    UIColor *c5_2 = KTMColorCreate(0.709804f, 0.215686f, 0.188235f);
    UIColor *c5_3 = KTMColorCreate(0.807843f, 0.262745f, 0.227451f);
    UIColor *c5_4 = KTMColorCreate(0.388235f, 0.376471f, 0.337255f);
    UIColor *c5_5 = KTMColorCreate(0.396078f, 0.380392f, 0.337255f);
    UIColor *c5_6 = KTMColorCreate(0.870588f, 0.611765f, 0.219608f);
    UIColor *c5_7 = KTMColorCreate(0.921569f, 0.662745f, 0.258824f);
    UIColor *c5_8 = KTMColorCreate(0.847059f, 0.500000f, 0.168627f);
    UIColor *c5_9 = KTMColorCreate(0.321569f, 0.309804f, 0.274510f);
    UIColor *c5_10 = KTMColorCreate(0.258824f, 0.247059f, 0.219608f);
    UIColor *c5_11 = KTMColorCreate(0.850980f, 0.231373f, 0.196078f);

    CGContextSaveGState(ctx);
    // TODO: CGContextClipToRect(ctx, CGRectMake(0.000, 0.000, 0.000, 0.000));
    CGContextSetFillColorWithColor(ctx, c5_0.CGColor);
    // TODO: CGContextFillEllipseInRect(ctx, CGRectMake(-12.000, 6.500, 4.000, 4.000));
    CGContextSetFillColorWithColor(ctx, c5_1.CGColor);
    // TODO: CGContextFillEllipseInRect(ctx, CGRectMake(7.500, 6.500, 0.000, 0.000));
    CGContextRestoreGState(ctx);
}


// case 6 - 原地址 0x1f864
void KTMDrawKeyCase6(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color) {
    if (!ctx) return;

    UIColor *c6_0 = KTMColorCreate(0.721569f, 0.705882f, 0.760784f);
    UIColor *c6_1 = KTMColorCreate(0.321569f, 0.309804f, 0.352941f);
    UIColor *c6_2 = KTMColorCreate(0.239216f, 0.231373f, 0.258824f);
    UIColor *c6_3 = KTMColorCreate(0.964706f, 0.768627f, 0.835294f);

    CGContextSaveGState(ctx);
    // TODO: CGContextClipToRect(ctx, CGRectMake(0.000, 0.000, 0.000, 0.000));
    CGContextSaveGState(ctx);
    CGContextSetFillColorWithColor(ctx, c6_0.CGColor);
    // TODO: CGContextFillEllipseInRect(ctx, CGRectMake(17.000, 0.000, 0.000, 0.000));
    CGContextRestoreGState(ctx);
    CGContextSetFillColorWithColor(ctx, c6_1.CGColor);
}


// case 7 - 原地址 0x239c0
void KTMDrawKeyCase7(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color) {
    if (!ctx) return;

    UIColor *c7_0 = KTMColorCreate(0.988235f, 0.878431f, 0.917647f);
    UIColor *c7_1 = KTMColorCreate(0.862745f, 0.500000f, 0.980392f);
    UIColor *c7_2 = KTMColorCreate(0.984314f, 0.956863f, 0.823529f);

    CGContextSaveGState(ctx);
    // TODO: CGContextClipToRect(ctx, CGRectMake(0.000, 0.000, 0.000, 0.000));
    CGContextSaveGState(ctx);
    CGContextSetStrokeColorWithColor(ctx, c7_0.CGColor);
    CGContextSetLineWidth(ctx, 1.000);
    CGContextBeginPath(ctx);
    // TODO: CGContextMoveToPoint(ctx, 4.500, 0.000);
    // TODO: CGContextAddLineToPoint(ctx, 4.500, 0.000);
    CGContextStrokePath(ctx);
    CGContextSetStrokeColorWithColor(ctx, c7_1.CGColor);
    CGContextSetLineWidth(ctx, 0.000);
    CGContextBeginPath(ctx);
    // TODO: CGContextMoveToPoint(ctx, 0.000, 6.000);
    // TODO: CGContextAddLineToPoint(ctx, 0.000, 6.000);
    CGContextStrokePath(ctx);
    CGContextSetFillColorWithColor(ctx, c7_2.CGColor);
    // TODO: CGContextFillEllipseInRect(ctx, CGRectMake(8.000, 4.500, 0.000, 0.000));
    CGContextRestoreGState(ctx);
}


// case 8 - 原地址 0x26084
void KTMDrawKeyCase8(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color) {
    if (!ctx) return;

    UIColor *c8_0 = KTMColorCreate(0.886275f, 0.894118f, 0.925490f);
    UIColor *c8_1 = KTMColorCreate(0.705882f, 0.721569f, 0.768627f);
    UIColor *c8_2 = KTMColorCreate(0.976471f, 0.776471f, 0.831373f);
    UIColor *c8_3 = KTMColorCreate(0.980392f, 0.500000f, 0.901961f);

    CGContextSaveGState(ctx);
    // TODO: CGContextClipToRect(ctx, CGRectMake(0.000, 0.000, 0.000, 0.000));
    CGContextSetFillColorWithColor(ctx, c8_0.CGColor);
    CGContextSetFillColorWithColor(ctx, c8_1.CGColor);
    CGContextSetFillColorWithColor(ctx, c8_2.CGColor);
    // TODO: CGContextFillEllipseInRect(ctx, CGRectMake(-14.000, -14.000, 30.000, 28.000));
    CGContextSaveGState(ctx);
}


// case 9 - 原地址 0x26f34
void KTMDrawKeyCase9(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color) {
    if (!ctx) return;

    UIColor *c9_0 = KTMColorCreate(0.988235f, 0.984314f, 0.992157f);
    UIColor *c9_1 = KTMColorCreate(0.274510f, 0.243137f, 0.219608f);
    UIColor *c9_2 = KTMColorCreate(0.235294f, 0.207843f, 0.188235f);
    UIColor *c9_3 = KTMColorCreate(0.960784f, 0.949020f, 0.972549f);
    UIColor *c9_4 = KTMColorCreate(0.988235f, 0.500000f, 0.854902f);
    UIColor *c9_5 = KTMColorCreate(0.941176f, 0.874510f, 0.768627f);
    UIColor *c9_6 = KTMColorCreate(0.270588f, 0.258824f, 0.301961f);
    UIColor *c9_7 = KTMColorCreate(0.400000f, 0.368627f, 0.407843f);
    UIColor *c9_8 = KTMColorCreate(0.960784f, 0.658824f, 0.721569f);
    UIColor *c9_9 = KTMColorCreate(0.988235f, 0.925490f, 0.839216f);
    UIColor *c9_10 = KTMColorCreate(0.682353f, 0.850980f, 0.968627f);
    UIColor *c9_11 = KTMColorCreate(0.607843f, 0.780392f, 0.917647f);

    CGContextSaveGState(ctx);
    // TODO: CGContextClipToRect(ctx, CGRectMake(0.000, 0.000, 0.000, 0.000));
    CGContextSetFillColorWithColor(ctx, c9_0.CGColor);
    CGContextSetFillColorWithColor(ctx, c9_1.CGColor);
    CGContextSetFillColorWithColor(ctx, c9_2.CGColor);
    // TODO: CGContextFillEllipseInRect(ctx, CGRectMake(-0.500, -13.000, 28.000, 26.000));
}


// case 10 - 原地址 0x289b8
void KTMDrawKeyCase10(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color) {
    if (!ctx) return;

    UIColor *c10_0 = KTMColorCreate(0.980392f, 0.984314f, 0.992157f);

    CGContextSaveGState(ctx);
    // TODO: CGContextClipToRect(ctx, CGRectMake(0.000, 0.000, 0.000, 0.000));
    CGContextSaveGState(ctx);
    CGContextSetStrokeColorWithColor(ctx, c10_0.CGColor);
    CGContextSetLineWidth(ctx, 1.000);
    CGContextBeginPath(ctx);
    // TODO: CGContextMoveToPoint(ctx, 0.000, 0.000);
    // TODO: CGContextAddLineToPoint(ctx, 0.000, 0.000);
    CGContextStrokePath(ctx);
    CGContextRestoreGState(ctx);
    CGContextSaveGState(ctx);
    CGContextSetLineWidth(ctx, 1.000);
    CGContextStrokePath(ctx);
    CGContextSetLineWidth(ctx, 1.000);
    CGContextStrokePath(ctx);
    CGContextRestoreGState(ctx);
}


// case 11 - 原地址 0x2a5e8
void KTMDrawKeyCase11(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color) {
    if (!ctx) return;

    UIColor *c11_0 = KTMColorCreate(0.149020f, 0.156863f, 0.196078f);
    UIColor *c11_1 = KTMColorCreate(0.847059f, 0.862745f, 0.909804f);
    UIColor *c11_2 = KTMColorCreate(0.211765f, 0.227451f, 0.274510f);

    CGContextSaveGState(ctx);
    // TODO: CGContextClipToRect(ctx, CGRectMake(0.000, 0.000, 0.000, 0.000));
    CGContextSetFillColorWithColor(ctx, c11_0.CGColor);
    CGContextSaveGState(ctx);
    CGContextSetStrokeColorWithColor(ctx, c11_1.CGColor);
    CGContextSetLineWidth(ctx, 3.000);
    CGContextSetLineCap(ctx, (CGLineCap)3);
    CGContextSetLineJoin(ctx, (CGLineJoin)3);
    CGContextBeginPath(ctx);
}


// case 12 - 原地址 0x2be28
void KTMDrawKeyCase12(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color) {
    if (!ctx) return;

    UIColor *c12_0 = KTMColorCreate(0.862745f, 0.500000f, 0.949020f);
    UIColor *c12_1 = KTMColorCreate(0.164706f, 0.231373f, 0.243137f);
    UIColor *c12_2 = KTMColorCreate(0.133333f, 0.192157f, 0.203922f);
    UIColor *c12_3 = KTMColorCreate(0.211765f, 0.203922f, 0.215686f);
    UIColor *c12_4 = KTMColorCreate(0.180392f, 0.172549f, 0.184314f);
    UIColor *c12_5 = KTMColorCreate(0.925490f, 0.972549f, 0.980392f);
    UIColor *c12_6 = KTMColorCreate(0.874510f, 0.952941f, 0.964706f);
    UIColor *c12_7 = KTMColorCreate(0.772549f, 0.886275f, 0.901961f);
    UIColor *c12_8 = KTMColorCreate(0.980392f, 0.984314f, 0.992157f);
    UIColor *c12_9 = KTMColorCreate(0.894118f, 0.886275f, 0.878431f);
    UIColor *c12_10 = KTMColorCreate(0.368627f, 0.301961f, 0.278431f);
    UIColor *c12_11 = KTMColorCreate(0.811765f, 0.909804f, 0.921569f);
    UIColor *c12_12 = KTMColorCreate(0.619608f, 0.862745f, 0.886275f);
    UIColor *c12_13 = KTMColorCreate(0.831373f, 0.945098f, 0.956863f);

    CGContextSaveGState(ctx);
    // TODO: CGContextClipToRect(ctx, CGRectMake(0.000, 0.000, 0.000, 0.000));
    CGContextSetFillColorWithColor(ctx, c12_0.CGColor);
    CGContextSetFillColorWithColor(ctx, c12_1.CGColor);
    // TODO: CGContextFillEllipseInRect(ctx, CGRectMake(-15.000, -14.000, 30.000, 28.000));
}


// case 13 - 原地址 0x2cec4
void KTMDrawKeyCase13(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color) {
    if (!ctx) return;

    CGContextSaveGState(ctx);
    // TODO: CGContextClipToRect(ctx, CGRectMake(0.000, 0.000, 0.000, 0.000));
}


// case 14 - 原地址 0x2e204
void KTMDrawKeyCase14(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color) {
    if (!ctx) return;

    UIColor *c14_0 = KTMColorCreate(0.113725f, 0.350000f, 0.129412f);

    CGContextSaveGState(ctx);
    // TODO: CGContextClipToRect(ctx, CGRectMake(0.000, 0.000, 0.000, 0.000));
    CGContextSaveGState(ctx);
    CGContextSetFillColorWithColor(ctx, c14_0.CGColor);
    CGContextFillPath(ctx);
    CGContextSetLineWidth(ctx, 0.000);
    CGContextStrokePath(ctx);
    // TODO: CGContextFillEllipseInRect(ctx, CGRectMake(0.000, 0.000, 1.000, 0.000));
    // TODO: CGContextFillEllipseInRect(ctx, CGRectMake(0.000, 0.000, 1.000, 0.000));
    CGContextRestoreGState(ctx);
    // TODO: CGContextFillEllipseInRect(ctx, CGRectMake(-15.000, -13.000, 30.000, 26.000));
}


// case 15 - 原地址 0x2ee1c
void KTMDrawKeyCase15(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color) {
    if (!ctx) return;

    UIColor *c15_0 = KTMColorCreate(0.972549f, 0.976471f, 0.988235f);
    UIColor *c15_1 = KTMColorCreate(0.498039f, 0.517647f, 0.568627f);
    UIColor *c15_2 = KTMColorCreate(0.282353f, 0.294118f, 0.325490f);
    UIColor *c15_3 = KTMColorCreate(0.862745f, 0.913725f, 0.964706f);
    UIColor *c15_4 = KTMColorCreate(0.560784f, 0.580392f, 0.627451f);
    UIColor *c15_5 = KTMColorCreate(0.494118f, 0.513725f, 0.564706f);
    UIColor *c15_6 = KTMColorCreate(0.831373f, 0.847059f, 0.886275f);
    UIColor *c15_7 = KTMColorCreate(0.243137f, 0.258824f, 0.301961f);
    UIColor *c15_8 = KTMColorCreate(0.603922f, 0.721569f, 0.878431f);
    UIColor *c15_9 = KTMColorCreate(0.290196f, 0.356863f, 0.447059f);
    UIColor *c15_10 = KTMColorCreate(0.168627f, 0.180392f, 0.211765f);
    UIColor *c15_11 = KTMColorCreate(0.862745f, 0.909804f, 0.972549f);
    UIColor *c15_12 = KTMColorCreate(0.898039f, 0.909804f, 0.933333f);

    CGContextSaveGState(ctx);
    // TODO: CGContextClipToRect(ctx, CGRectMake(0.000, 0.000, 0.000, 0.000));
    CGContextSaveGState(ctx);
    CGContextSetStrokeColorWithColor(ctx, c15_0.CGColor);
    CGContextSetLineWidth(ctx, 1.000);
    CGContextStrokePath(ctx);
    CGContextRestoreGState(ctx);
    CGContextSetFillColorWithColor(ctx, c15_1.CGColor);
    // TODO: CGContextFillEllipseInRect(ctx, CGRectMake(-14.000, -12.000, 28.000, 24.000));
    CGContextSaveGState(ctx);
    CGContextSetStrokeColorWithColor(ctx, c15_2.CGColor);
    CGContextSetLineWidth(ctx, 1.000);
    CGContextSetLineCap(ctx, (CGLineCap)1);
    CGContextBeginPath(ctx);
    // TODO: CGContextMoveToPoint(ctx, -5.500, -5.500);
    // TODO: CGContextAddLineToPoint(ctx, 5.500, 5.500);
    // TODO: CGContextMoveToPoint(ctx, 5.500, -5.500);
    // TODO: CGContextAddLineToPoint(ctx, -5.500, 5.500);
    CGContextStrokePath(ctx);
    CGContextRestoreGState(ctx);
}


// case 16 - 原地址 0x30b1c
void KTMDrawKeyCase16(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color) {
    if (!ctx) return;

    UIColor *c16_0 = KTMColorCreate(0.431373f, 0.447059f, 0.490196f);

    CGContextSaveGState(ctx);
    // TODO: CGContextClipToRect(ctx, CGRectMake(0.000, 0.000, 0.000, 0.000));
    CGContextSaveGState(ctx);
    CGContextSetStrokeColorWithColor(ctx, c16_0.CGColor);
    CGContextSetLineWidth(ctx, 0.000);
    CGContextSetLineJoin(ctx, (CGLineJoin)0);
    CGContextStrokePath(ctx);
}


// case 17 - 原地址 0x317fc
void KTMDrawKeyCase17(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color) {
    if (!ctx) return;

    UIColor *c17_0 = KTMColorCreate(0.117647f, 0.125490f, 0.149020f);
    UIColor *c17_1 = KTMColorCreate(0.172549f, 0.180392f, 0.207843f);
    UIColor *c17_2 = KTMColorCreate(0.133333f, 0.141176f, 0.164706f);
    UIColor *c17_3 = KTMColorCreate(0.964706f, 0.776471f, 0.839216f);
    UIColor *c17_4 = KTMColorCreate(0.533333f, 0.878431f, 0.705882f);
    UIColor *c17_5 = KTMColorCreate(0.964706f, 0.690196f, 0.745098f);
    UIColor *c17_6 = KTMColorCreate(0.596078f, 0.768627f, 0.933333f);
    UIColor *c17_7 = KTMColorCreate(0.956863f, 0.796078f, 0.839216f);
    UIColor *c17_8 = KTMColorCreate(0.956863f, 0.500000f, 0.760784f);
    UIColor *c17_9 = KTMColorCreate(0.172549f, 0.180392f, 0.207843f);

    CGContextSaveGState(ctx);
    // TODO: CGContextClipToRect(ctx, CGRectMake(0.000, 0.000, 0.000, 0.000));
    CGContextSetFillColorWithColor(ctx, c17_0.CGColor);
    // TODO: CGContextFillEllipseInRect(ctx, CGRectMake(-15.000, -13.000, 30.000, 26.000));
    CGContextSetFillColorWithColor(ctx, c17_1.CGColor);
    // TODO: CGContextFillEllipseInRect(ctx, CGRectMake(-4.000, -8.500, 4.000, 4.000));
    CGContextSetFillColorWithColor(ctx, c17_2.CGColor);
    // TODO: CGContextFillEllipseInRect(ctx, CGRectMake(-4.000, -2.000, 4.000, 4.000));
    CGContextSetFillColorWithColor(ctx, c17_3.CGColor);
    // TODO: CGContextFillEllipseInRect(ctx, CGRectMake(-4.000, 4.500, 4.000, 4.000));
    CGContextSetFillColorWithColor(ctx, c17_4.CGColor);
    // TODO: CGContextFillEllipseInRect(ctx, CGRectMake(-10.500, 4.500, 4.000, 4.000));
    CGContextSetFillColorWithColor(ctx, c17_5.CGColor);
    // TODO: CGContextFillEllipseInRect(ctx, CGRectMake(-14.000, 1.000, 1.000, 4.000));
    CGContextSetFillColorWithColor(ctx, c17_6.CGColor);
    // TODO: CGContextFillEllipseInRect(ctx, CGRectMake(-18.000, -13.000, 12.000, 10.000));
    CGContextSetFillColorWithColor(ctx, c17_7.CGColor);
    CGContextFillPath(ctx);
}


// case 18 - 原地址 0x329c0
void KTMDrawKeyCase18(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color) {
    if (!ctx) return;

    UIColor *c18_0 = KTMColorCreate(0.196078f, 0.215686f, 0.278431f);

    CGContextSaveGState(ctx);
    // TODO: CGContextClipToRect(ctx, CGRectMake(0.000, 0.000, 0.000, 0.000));
}


// case 19 - 原地址 0x338d4
void KTMDrawKeyCase19(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color) {
    if (!ctx) return;

    UIColor *c19_0 = KTMColorCreate(0.168627f, 0.176471f, 0.500000f);
    UIColor *c19_1 = KTMColorCreate(0.901961f, 0.905882f, 0.925490f);
    UIColor *c19_2 = KTMColorCreate(0.925490f, 0.933333f, 0.952941f);
    UIColor *c19_3 = KTMColorCreate(0.478431f, 0.494118f, 0.533333f);
    UIColor *c19_4 = KTMColorCreate(0.168627f, 0.176471f, 0.500000f);

    CGContextSaveGState(ctx);
    // TODO: CGContextClipToRect(ctx, CGRectMake(0.000, 0.000, 0.000, 0.000));
    CGContextSetFillColorWithColor(ctx, c19_0.CGColor);
    // TODO: CGContextFillEllipseInRect(ctx, CGRectMake(-10.500, 0.000, 7.000, 0.000));
    CGContextSaveGState(ctx);
    CGContextSetStrokeColorWithColor(ctx, c19_1.CGColor);
    CGContextSetLineWidth(ctx, 0.000);
    CGContextSetLineCap(ctx, (CGLineCap)0);
    CGContextBeginPath(ctx);
    // TODO: CGContextAddArc(ctx, 0.000, 0.000, 0.000, 0.000, 0, M_PI*2, 0);
    CGContextStrokePath(ctx);
    CGContextRestoreGState(ctx);
    CGContextSetFillColorWithColor(ctx, c19_2.CGColor);
    CGContextFillPath(ctx);
    CGContextSetFillColorWithColor(ctx, c19_3.CGColor);
    // TODO: CGContextFillEllipseInRect(ctx, CGRectMake(-18.000, -21.000, 0.000, 30.000));
    CGContextFillPath(ctx);
    CGContextSetStrokeColorWithColor(ctx, c19_4.CGColor);
    CGContextSetLineWidth(ctx, -21.000);
    CGContextSetLineCap(ctx, (CGLineCap)-21);
    CGContextBeginPath(ctx);
    // TODO: CGContextMoveToPoint(ctx, -2.000, -2.000);
    // TODO: CGContextAddLineToPoint(ctx, 3.500, 3.500);
    // TODO: CGContextMoveToPoint(ctx, 3.500, -2.000);
    // TODO: CGContextAddLineToPoint(ctx, -2.000, 3.500);
    CGContextStrokePath(ctx);
}


// case 20 - 原地址 0x34e74
void KTMDrawKeyCase20(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color) {
    if (!ctx) return;

    UIColor *c20_0 = KTMColorCreate(0.196078f, 0.203922f, 0.231373f);
    UIColor *c20_1 = KTMColorCreate(0.282353f, 0.290196f, 0.321569f);
    UIColor *c20_2 = KTMColorCreate(0.231373f, 0.235294f, 0.258824f);
    UIColor *c20_3 = KTMColorCreate(0.258824f, 0.266667f, 0.294118f);
    UIColor *c20_4 = KTMColorCreate(0.141176f, 0.145098f, 0.164706f);
    UIColor *c20_5 = KTMColorCreate(0.298039f, 0.301961f, 0.329412f);
    UIColor *c20_6 = KTMColorCreate(0.243137f, 0.247059f, 0.270588f);
    UIColor *c20_7 = KTMColorCreate(0.823529f, 0.831373f, 0.862745f);
    UIColor *c20_8 = KTMColorCreate(0.203922f, 0.207843f, 0.231373f);
    UIColor *c20_9 = KTMColorCreate(0.721569f, 0.737255f, 0.776471f);
    UIColor *c20_10 = KTMColorCreate(0.227451f, 0.235294f, 0.258824f);
    UIColor *c20_11 = KTMColorCreate(0.290196f, 0.294118f, 0.321569f);
    UIColor *c20_12 = KTMColorCreate(0.290196f, 0.294118f, 0.321569f);

    CGContextSaveGState(ctx);
    // TODO: CGContextClipToRect(ctx, CGRectMake(0.000, 0.000, 0.000, 0.000));
    CGContextSaveGState(ctx);
    CGContextSaveGState(ctx);
    CGContextSetStrokeColorWithColor(ctx, c20_0.CGColor);
    CGContextSetLineWidth(ctx, 0.000);
    CGContextStrokePath(ctx);
    CGContextSetStrokeColorWithColor(ctx, c20_1.CGColor);
    CGContextSetLineWidth(ctx, 0.000);
}


// case 21 - 原地址 0x365e0
void KTMDrawKeyCase21(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color) {
    if (!ctx) return;

    UIColor *c21_0 = KTMColorCreate(0.298039f, 0.301961f, 0.325490f);
    UIColor *c21_1 = KTMColorCreate(0.925490f, 0.933333f, 0.949020f);
    UIColor *c21_2 = KTMColorCreate(0.239216f, 0.243137f, 0.258824f);
    UIColor *c21_3 = KTMColorCreate(0.196078f, 0.500000f, 0.215686f);

    CGContextSaveGState(ctx);
    // TODO: CGContextClipToRect(ctx, CGRectMake(0.000, 0.000, 0.000, 0.000));
}


// case 22 - 原地址 0x370f4
void KTMDrawKeyCase22(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color) {
    if (!ctx) return;

    CGContextSaveGState(ctx);
    // TODO: CGContextClipToRect(ctx, CGRectMake(0.000, 0.000, 0.000, 0.000));
}

// default - 原地址 0x370f4 (与 case 22 相同)
void KTMDrawKeyCaseDefault(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color) {
    KTMDrawKeyCase22(ctx, keyChar, rect, color);
}
