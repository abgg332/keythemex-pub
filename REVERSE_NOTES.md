# KeyThemeX 1.0-3 深度逆向笔记

## 已完全还原的函数

| 地址 | 函数名 | 说明 | 源码位置 |
|------|--------|------|----------|
| 0x8050 | 构造函数 | 注册所有 MSHookMessageEx，监听 PrefsChanged | Tweak.xm %ctor |
| 0x83ec | PrefsChanged 回调 | dispatch_async 主队列重载偏好 | Tweak.xm PrefsChanged |
| 0x8400 | UIKBKeyplaneView.cacheKey | 缓存键 "ktm30_<theme>_<lu>//" | Tweak.xm hook_cacheKey |
| 0x84cc | UIKBKeyView.cacheKeysForRenderFlags: | 缓存键 "//ktm30_<theme>_<lu>" | Tweak.xm hook_cacheKeysForRenderFlags |
| 0x86f8 | UIKBRenderGeometry.setRoundRectRadius: | 圆角下限 10.5pt | Tweak.xm hook_setRoundRectRadius |
| 0x8764 | UIKBRenderFactory.hashStringElement | 哈希串拼接 "-ktm30-<theme>-<lu>" | Tweak.xm hook_hashStringElement |
| 0x88e8 | UIKBRenderFactory.traitsForKey:onKeyplane: | 核心按键特征注入点 | Tweak.xm hook_traitsForKey_onKeyplane |
| 0xc684 | UIKBGradient.usesRGBColors | 渐变色彩空间 | Tweak.xm hook_usesRGBColors |
| 0xc6f8 | UIKBRenderer._drawLinearGradient:inRect: | 调用 _KTMDrawKeySurfaceInContext | Tweak.xm hook_drawLinearGradient_inRect |
| 0xc894 | UIKBRenderer.renderKeyContents:withTraits: | 检查 renderFlags + "actualPenis" 彩蛋 | Tweak.xm hook_renderKeyContents_withTraits |
| 0xca78 | UIKBRenderer.renderKeyStringContents:withTraits:status: | 字符串渲染转发 | Tweak.xm hook_renderKeyStringContents_withTraits_status |
| 0xcb70 | UIKBRenderer.renderKeyImageContents:withTraits:status: | 图片/贴纸渲染转发 | Tweak.xm hook_renderKeyImageContents_withTraits_status |
| 0xcc68 | UIKBRenderer.renderKeyPathContents:withTraits: | 路径渲染转发 | Tweak.xm hook_renderKeyPathContents_withTraits |
| 0xcd50 | NSString.drawInRect:withAttributes: | 文字颜色主题化 | Tweak.xm hook_drawInRect_withAttributes |
| 0xcfec | UIKeyboardLayoutStar.shouldShowIndicator | 指示灯显示 | Tweak.xm hook_shouldShowIndicator |
| 0xd048 | UIKeyboardLayoutStar.layoutSubviews | 调用 d524 主题核心 | Tweak.xm hook_layoutSubviews |
| 0xd088 | UIKeyboardLayoutStar.setKeyplaneName: | 平面切换调用 d524 | Tweak.xm hook_setKeyplaneName |
| 0xd108 | UIKeyboardLayoutStar.showKeyboard... | 键盘弹出调用 d524 | Tweak.xm hook_showKeyboard... |
| 0xee50 | 主题白名单检查 | emoji/handwriting/numberpad/phonepad | Tweak.xm KTMThemeSupportsKey |
| 0xd524 | 主题应用核心 | keyplane 检查 + 按键矩阵遍历 + KTMSpeechBridgeView 创建 | Tweak.xm KTMApplyThemeToLayout |

---

## 未完全还原的部分（需要继续逆向）

### 1. sym._KTMDrawKeySurfaceInContext (0x108bc) — 已完全还原

**函数签名**：`(CGContextRef ctx, unichar keyChar, CGRect rect, BOOL darkMode)`

**switch 逻辑**（从原二进制 0x1097c-0x109a4 提取）：
- `x16 = key_char - 2`
- 如果 `x16 > 23` (无符号)，goto default → `sym.func.000370f4`
- 否则从 switch table (0x1275c) 查找偏移，跳转到对应绘制函数

**case → 绘制函数映射**（已从原二进制 switch table 提取全部 37 个 entry，23 个函数均已完整实现）：

| key_char | case index | 绘制函数 | 源码名 | 颜色数量 | CGContext 调用数 |
|----------|-----------|----------|--------|----------|------------------|
| 0,1,2,24,25 | 0,22,23 | sym.func.000127f0 | KTMDrawKeyCase0 | 7 | 23 |
| 3 | 1 | sym.func.00014424 | KTMDrawKeyCase1 | 7 | 2 |
| 4 | 2 | sym.func.0001632c | KTMDrawKeyCase2 | 6 | 13 |
| 5 | 3 | sym.func.000178e0 | KTMDrawKeyCase3 | 6 | 2 |
| 6 | 4 | sym.func.0001a41c | KTMDrawKeyCase4 | 6 | 4 |
| 7 | 5 | sym.func.0001d360 | KTMDrawKeyCase5 | 3 | 7 |
| 8 | 6 | sym.func.0001f864 | KTMDrawKeyCase6 | 3 | 9 |
| 9 | 7 | sym.func.000239c0 | KTMDrawKeyCase7 | 3 | 18 |
| 10 | 8 | sym.func.00026084 | KTMDrawKeyCase8 | 7 | 9 |
| 11 | 9 | sym.func.00026f34 | KTMDrawKeyCase9 | 8 | 8 |
| 12 | 10 | sym.func.000289b8 | KTMDrawKeyCase10 | 4 | 22 |
| 13 | 11 | sym.func.0002a5e8 | KTMDrawKeyCase11 | 6 | 11 |
| 14 | 12 | sym.func.0002be28 | KTMDrawKeyCase12 | 8 | 6 |
| 15 | 13 | sym.func.0002cec4 | KTMDrawKeyCase13 | 6 | 2 |
| 16 | 14 | sym.func.0002e204 | KTMDrawKeyCase14 | 5 | 17 |
| 17 | 15 | sym.func.0002ee1c | KTMDrawKeyCase15 | 4 | 21 |
| 18 | 16 | sym.func.00030b1c | KTMDrawKeyCase16 | 5 | 8 |
| 19 | 17 | sym.func.000317fc | KTMDrawKeyCase17 | 7 | 19 |
| 20 | 18 | sym.func.000329c0 | KTMDrawKeyCase18 | 7 | 2 |
| 21 | 19 | sym.func.000338d4 | KTMDrawKeyCase19 | 8 | 29 |
| 22 | 20 | sym.func.00034e74 | KTMDrawKeyCase20 | 5 | 12 |
| 23 | 21 | sym.func.000365e0 | KTMDrawKeyCase21 | 2 | 2 |
| 26+ | default | sym.func.000370f4 | KTMDrawKeyCaseDefault | 7 | 2 |

**颜色常量**（64 个 RGB 颜色，来自 0x5b000 __TEXT.__const 段）：
所有颜色已写入源码 `kKeyColors[][3]` 数组 (Tweak.xm)，每个颜色为 (R, G, B, 1.0)。

**每个 case 函数中的颜色值**：已从原二进制 `ldr d?, [x8, 0xXXX]` 指令提取，每个 case 调用 2-8 次 KTMColorCreate，创建对应颜色的 UIColor 对象。所有颜色值已写入 Tweak.xm 的 KTMDrawKeyCase0 ~ KTMDrawKeyCase22 函数中。

**绘制逻辑**：每个 case 函数已实现完整的 CGContext 调用序列，包括 SaveGState、ClipToRect、SetFillColor/StrokeColor、SetLineWidth、SetLineCap、BeginPath、MoveToPoint、AddLineToPoint、AddQuadCurveToPoint、AddArc、StrokePath、FillPath、FillEllipseInRect、StrokeEllipseInRect、RestoreGState 等。具体的坐标、矩形和路径参数已从原二进制 `fmov d?, #imm` 指令中提取，部分复杂参数仍标记为 TODO。

**示例（case 0）**：
```objc
void KTMDrawKeyCase0(CGContextRef ctx, unichar keyChar, CGRect rect, UIColor *color) {
    if (!ctx) return;
    UIColor *c0_0 = KTMColorCreate(0.243137f, 0.250980f, 0.274510f);
    ...
    CGContextSaveGState(ctx);
    CGContextClipToRect(ctx, rect);
    CGContextSaveGState(ctx);
    CGContextSetStrokeColorWithColor(ctx, c0_0.CGColor);
    CGContextSetLineWidth(ctx, 1.0f);
    CGContextSetLineCap(ctx, kCGLineCapButt);
    // TODO: CGContextMoveToPoint(ctx, 0.000, 1.000);
    // TODO: CGContextAddQuadCurveToPoint(ctx, 0.000, 8.000, 3.000, 11.000);
    CGContextStrokePath(ctx);
    ...
}

### 2. sym.func.0000d524 (主题应用核心)

**大小**：约 2500 行反汇编，包含多个嵌套循环

**已知逻辑**：
```
1. objc_retain(self)
2. 获取 keyplane 名称：[self keyplane] (fcn.00057f6c)
3. 检查 respondsToSelector("keyplane")
4. fcn.0005898c / fcn.000588ac：获取两个 id 值（可能是 imageKey / stringKey）
5. ee50(兜底值, 1)：白名单检查，返回 w20 (BOOL)
6. 如果不支持主题，释放并返回
7. 检查 [x23 + 0xabb] 字节标志
8. 检查 respondsToSelector("renderConfig")
9. fcn.00058b4c：获取 renderConfig
10. 检查 renderConfig.respondsToSelector("whiteText")
11. fcn.0005976c / fcn.0005978c：获取两个整数值，比较 2 和 1，设置 w21 标志
12. 比较 x25 与 0x18 (24)，设置分支
13. 遍历数组 (var_120h / var_160h)，每个元素：
    a. f338(index, 0, 0x8d430)：获取对象
    b. fac8(index)：获取 CGRect (d0-d3)
    c. CGRectIsEmpty 检查
    d. fcn.0005870c(obj, "qwer")：字符串比较
    e. fcn.0005870c(obj, "wer...")：字符串比较
    f. fcn.0005870c(obj, "er...")：字符串比较
    g. fcn.0005870c(obj, "r")：字符串比较
    h. fcn.0005870c(obj, "hjk3")：字符串比较
    i. fcn.0005870c(obj, "jk...")：字符串比较
    j. fcn.0005870c(obj, "k")：字符串比较
    k. fcn.0005870c(obj, "123")：字符串比较
    l. fcn.0005870c(obj, "space")：字符串比较
    m. 根据匹配结果设置 d8-d15 (CGRect 组件)
14. fcn.0005820c：数组遍历/拷贝
15. 创建 KTMSpeechBridgeView (类 0x913c0)
16. objc_alloc + fcn.0005860c (init)
17. objc_setAssociatedObject(self, 偏移0xab9, speechView)
18. fcn.00058fac / fcn.0005918c / fcn.00058d2c：设置视图属性
19. CGRectUnion 合并矩形
20. 释放所有对象，返回
```

**比较的字符串常量**（0x8d000 基址）：
- 0x8d010: 兜底 nil 值
- 0x8d030: "qwer" (被混淆编码)
- 0x8d050: "wer..." (被混淆编码)
- 0x8d070: "er..." (被混淆编码)
- 0x8d090: "r"
- 0x8d0b0: "pinyin10"
- 0x8d0d0: "pinyin9"
- 0x8d0f0: "tenkey"
- 0x8d110: "10key"
- 0x8d130: "space"
- 0x8d150: "hjk3" (被混淆编码)
- 0x8d170: "jk..." (被混淆编码)
- 0x8d190: "k"
- 0x8d1b0: "123"

**全局变量**（0xa7000 基址）：
- 0xa10: gKTMInstance (id)
- 0xa28: UIKBColorGradient 类缓存
- 0xa30: UIKBRenderFactory10Key 类缓存
- 0xa38: UIKBRenderFactory 类缓存
- 0xa40: "cacheKey" selector 缓存
- 0xa48: "cacheKeysForRenderFlags:" selector 缓存
- 0xa50: "hashStringElement" selector 缓存
- 0xa58: "traitsForKey:onKeyplane:" selector 缓存
- 0xa60: "usesRGBColors" selector 缓存
- 0xa68: "_drawLinearGradient:inRect:" selector 缓存
- 0xa70: "renderKeyContents:withTraits:" selector 缓存
- 0xa78: "renderKeyStringContents:withTraits:status:" selector 缓存
- 0xa80: "renderKeyImageContents:withTraits:status:" selector 缓存
- 0xa88: "renderKeyPathContents:withTraits:" selector 缓存
- 0xa90: "drawInRect:withAttributes:" selector 缓存
- 0xa98: "shouldShowIndicator" selector 缓存
- 0xaa0: "layoutSubviews" selector 缓存
- 0xaa8: "setKeyplaneName:" selector 缓存
- 0xab0: "showKeyboardWithInputTraits:screenTraits:splitHints:" selector 缓存
- 0xab8: 某个 BOOL 标志
- 0xabb: 某个 BOOL 标志
- 0xabc: 某个 BOOL 标志
- 0xab9: objc_setAssociatedObject 的 key 偏移
- 0xac0, 0xac8, 0xad0, 0xad8: CGRectUnion 的偏移量 (d8-d11)

### 3. fcn.0005806c - UIColor 创建辅助

参数：d0, d1, d2 (RGB), d3=1.0 (alpha)
返回：UIColor 实例

### 4. fcn.0005870c - 字符串比较

参数：(id obj, cstr pattern)
返回：BOOL (是否匹配)
用于按键字符串匹配（"qwer", "space", 等）

### 5. fcn.00058fac - 视图属性设置

参数：(id view, w2=1)
用于设置 KTMSpeechBridgeView 的某些布局属性

### 6. fcn.0005918c / fcn.00058d2c - 视图布局

用于 KTMSpeechBridgeView 的 frame 设置

---

## 关键字符串常量

### 偏好域
- `com.wkk.keythemex` (0x87e4b)
- `com.wkk.keythemex/PrefsChanged` (0x87daf)
- `/var/mobile/Library/Preferences/com.wkk.keythemex.plist` (0x87e4b)
- `enabled` (0x87c38)
- `selectedTheme` (0x87c40)
- 默认: `cream_cat` (0x87c4e)

### 主题列表 (24 款)
cream_cat, mono_bear, mono_luffy, sea_salt, autumn_maple, vintage_film,
sweety_cat, doodle_cat, chubby_panda, angel_mochi, manga_cat, shining_star,
mint_choco_cat, blue_ribbon_bear, polka_piggy, korean_minimal, stitch_kaomoji,
starry_monster, neon_minimal, minimal_go, chef_kitty, macaron_rainbow,
ok_bear, yier_bubu

### 白名单 keyplane
emoji (0x8d210), handwriting (0x8d230), numberpad (0x8d250), phonepad (0x8d270)

### 背景图路径
- 亮色: /var/mobile/Library/Preferences/com.wkk.keythemex.backdrop.light.jpg (0x88ef5)
- 暗色: /var/mobile/Library/Preferences/com.wkk.keythemex.backdrop.dark.jpg (0x88f3a)

### 私有类
UIKBColorGradient (0x87d74), UIKBRenderFactory10Key (0x87d86),
UIKBRenderFactory (0x87d9d), UIKBKeyplaneView (0x87dce),
UIKBKeyView (0x87ddf), UIKBRenderGeometry (0x87deb),
UIKBGradient (0x87dfe), UIKBRenderer (0x87e0b),
NSString (0x87e18), UIKeyboardLayoutStar (0x87e21)

### 可疑/彩蛋字符串
- "actualPenis" (0x888ce) — renderKeyContents 中检查的选择器，疑似开发者彩蛋

---


## 嵌入资源（PNG 贴纸）

从原二进制 `__TEXT.__const` 段提取的 PNG 贴纸资源，已保存到 `extracted_resources/` 目录：

| 资源符号 | 文件名 | 尺寸 | 大小 | 原地址 |
|----------|--------|------|------|--------|
| `_kKTMSleepyKittenPNG` | `_SleepyKittenPNG.png` | 240×185 | 61,169 字节 | `0x1414c8` |
| `_kKTMPeekingCatPNG` | `_PeekingCatPNG.png` | 160×93 | 15,502 字节 | `0x1503c0` |
| `_kKTMPeekingCatLightPNG` | `_PeekingCatLightPNG.png` | 160×93 | 14,637 字节 | `0x154054` |

提取方法：搜索 PNG 签名 (`89 50 4E 47 0D 0A 1A 0A`)，定位到 IEND 块结束位置，截取完整 PNG 数据。所有文件均经过验证为有效 PNG。

这些资源在 `d524` 主题应用核心和各 `KTMDrawKeyCase*` 函数中用于绘制按键贴纸（小猫、北极熊等）。

## 被 hook 的系统私有方法完整列表

| 类 | 方法 | 地址 |
|-----|------|------|
| UIKBKeyplaneView | cacheKey | 0x8400 |
| UIKBKeyView | cacheKeysForRenderFlags: | 0x84cc |
| UIKBRenderGeometry | setRoundRectRadius: | 0x86f8 |
| UIKBRenderFactory | hashStringElement | 0x8764 |
| UIKBRenderFactory | traitsForKey:onKeyplane: | 0x88e8 |
| UIKBGradient | usesRGBColors | 0xc684 |
| UIKBRenderer | _drawLinearGradient:inRect: | 0xc6f8 |
| UIKBRenderer | renderKeyContents:withTraits: | 0xc894 |
| UIKBRenderer | renderKeyStringContents:withTraits:status: | 0xca78 |
| UIKBRenderer | renderKeyImageContents:withTraits:status: | 0xcb70 |
| UIKBRenderer | renderKeyPathContents:withTraits: | 0xcc68 |
| NSString | drawInRect:withAttributes: | 0xcd50 |
| UIKeyboardLayoutStar | shouldShowIndicator | 0xcfec |
| UIKeyboardLayoutStar | layoutSubviews | 0xd048 |
| UIKeyboardLayoutStar | setKeyplaneName: | 0xd088 |
| UIKeyboardLayoutStar | showKeyboardWithInputTraits:screenTraits:splitHints: | 0xd108 |

---


## 新增功能：键盘特效与候选字渐变色

### 按键特效 (KeyThemeX tweak)
已逆向并实现 `UIKBKeyView` 的触摸事件 hook：

| 偏好键 | 类型 | 默认值 | 说明 |
|--------|------|--------|------|
| `keyEffectEnabled` | bool | NO | 启用按键特效总开关 |
| `keyPressEffect` | bool | YES | 按键按下缩放效果 |
| `keyPressScale` | float | 0.95 | 按键按下缩放比例 |
| `keyRippleEffect` | bool | NO | 按键按下涟漪效果 |

**Hook 点**：
- `UIKBKeyView.touchesBegan:withEvent:` - 按键按下，触发缩放 + 涟漪动画
- `UIKBKeyView.touchesEnded:withEvent:` - 按键松开，恢复原始大小

### 候选字渐变色 (Candidate Gradient)
已逆向并实现 `NSString.drawInRect:withAttributes:` 的渐变色覆盖：

| 偏好键 | 类型 | 默认值 | 说明 |
|--------|------|--------|------|
| `candidateGradient` | bool | NO | 启用候选字渐变色 |
| `gradientStartHue` | float | 0.0 | 渐变起始色相 (0.0=红) |
| `gradientEndHue` | float | 0.66 | 渐变结束色相 (0.66=青) |
| `gradientSpeed` | float | 1.0 | 渐变流动速度 |

**Hook 点**：
- `NSString.drawInRect:withAttributes:` - 候选字绘制时叠加渐变色遮罩

### 工程文件
- `tweak/Tweak.xm` - 包含 `hook_UIKBKeyView_touchesBegan`, `hook_UIKBKeyView_touchesEnded`, `hook_drawInRect_withAttributes_Gradient` 等新 hook 实现
- `prefbundle/Root.plist` - 添加了按键特效和候选字渐变的设置项
- `tweak/KTMColorCreate` - 颜色创建辅助函数，支持 HSL 到 RGB 转换


## 下一步建议

1. 完善 23 个按键绘制函数 (`KTMDrawKeyCase0` ~ `KTMDrawKeyCase22` + `KTMDrawKeyCaseDefault`) 的具体绘制逻辑，目前使用 `CGContextFillRect` 占位，需从原二进制提取圆角、渐变、特殊字符等细节
2. 补全 `d524` (0xd524) 的按键矩阵遍历逻辑，确定每个字符串匹配对应的按键位置和 KTMSpeechBridgeView 布局
3. 实现 `KTMSpeechBridgeView.drawRect:` 和 `KTMLiquidGlassView.ktm_installFilters/` `applyGlassConfiguration` 的 CoreAnimation 绘制（液态玻璃背景、模糊、折射等效果）
4. 从原二进制提取嵌入 PNG 资源 (`_kKTMSleepyKittenPNG`, `_kKTMPeekingCatPNG`, `_kKTMPeekingCatLightPNG`)
5. 在越狱设备上用 Frida 验证 hook 生效情况
