#import "KTMHomeController.h"
#import <UIKit/UIKit.h>
#import <dlfcn.h>

// 皮肤选择/液态键盘参数都写在 com.wkk.keythemex.plist，皮肤图案本身是 dylib 内代码绘制
static NSString * const kKTMPrefsDir  = @"/var/mobile/Library/Preferences";
static NSString * const kKTMPrefsFile = @"/var/mobile/Library/Preferences/com.wkk.keythemex.plist";

@implementation KTMHomeController

+ (void)load
{
    // 根页面自己重建（去掉原版顶部大图、补皮肤路径 / Filza 跳转），
    // 「液态键盘」子页仍复用原版二进制里的 KTMLiquidGlassController：
    // 原版二进制在 bundle 内改名为 KeyThemeXPrefsCore，这里 dlopen 进来注册它的类。
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSString *dir = [[NSBundle bundleForClass:[self class]] bundlePath];
        NSString *p = [dir stringByAppendingPathComponent:@"KeyThemeXPrefsCore"];
        if (![[NSFileManager defaultManager] fileExistsAtPath:p]) {
            p = @"/Library/PreferenceBundles/KeyThemeXPrefs.bundle/KeyThemeXPrefsCore";
        }
        void *h = dlopen(p.fileSystemRepresentation, RTLD_NOW | RTLD_GLOBAL);
        if (!h) {
            NSLog(@"[KeyThemeX] dlopen core failed: %s", dlerror());
        }
    });
}

- (instancetype)init
{
    if ((self = [super init])) {
        self.title = @"KeyThemeX";
    }
    return self;
}

- (PSSpecifier *)groupSpec:(NSString *)header footer:(NSString *)footer
{
    PSSpecifier *g = [PSSpecifier preferenceSpecifierNamed:header target:nil set:NULL get:NULL
                                                    detail:nil cell:PSGroupCell edit:nil];
    if (footer.length) [g setProperty:footer forKey:@"footerText"];
    return g;
}

- (NSMutableArray *)specifiers
{
    if (_specifiers) return _specifiers;

    // Root.plist 里那几行（启用开关 / 选择皮肤 / 液态键盘入口）交给
    // PSListController 原生流程解析，默认值回调等由它设好。
    NSArray *raw = [super specifiers];

    PSSpecifier *enabled = nil, *skin = nil, *liquid = nil;
    for (PSSpecifier *s in raw) {
        NSString *key = [s propertyForKey:@"key"];
        id detail = [s propertyForKey:@"detail"];
        if ([key isEqualToString:@"enabled"]) enabled = s;
        else if ([key isEqualToString:@"selectedTheme"]) skin = s;
        else if ([detail isKindOfClass:[NSString class]] && [detail isEqualToString:@"KTMLiquidGlassController"]) liquid = s;
    }

    BOOL hasLiquid = (NSClassFromString(@"KTMLiquidGlassController") != nil);

    NSMutableArray *a = [NSMutableArray array];

    [a addObject:[self groupSpec:@"KeyThemeX" footer:@"修改后立即生效，无需注销。"]];

    if (enabled) [a addObject:enabled];

    if (skin) {
        [a addObject:[self groupSpec:@"皮肤" footer:
            [NSString stringWithFormat:@"皮肤配置文件：%@（皮肤图案由插件内置代码绘制）", kKTMPrefsFile]]];
        [a addObject:skin];

        // 皮肤路径行：直接显示配置文件路径
        PSSpecifier *pathSpec = [PSSpecifier preferenceSpecifierNamed:@"皮肤路径"
                                                               target:self
                                                                  set:NULL
                                                                  get:@selector(skinPathValue:)
                                                               detail:nil
                                                                 cell:PSStaticTextCell
                                                                 edit:nil];
        [a addObject:pathSpec];

        // Filza 跳转按钮：跳到皮肤配置文件所在目录
        PSSpecifier *filza = [PSSpecifier preferenceSpecifierNamed:@"在 Filza 中打开路径"
                                                            target:self
                                                               set:NULL
                                                               get:NULL
                                                            detail:nil
                                                              cell:PSButtonCell
                                                              edit:nil];
        [filza setButtonAction:@selector(openSkinPath:)];
        [a addObject:filza];
    }

    if (liquid) {
        [a addObject:[self groupSpec:@"液态键盘" footer:hasLiquid ? nil : @"原版设置内核未加载，液态键盘设置不可用。"]];
        if (hasLiquid) [a addObject:liquid];
    }

    _specifiers = a;
    return _specifiers;
}

- (id)skinPathValue:(PSSpecifier *)spec
{
    return kKTMPrefsFile;
}

- (void)openSkinPath:(PSSpecifier *)spec
{
    NSString *path = kKTMPrefsDir;
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"跳转到 Filza？"
                                                                   message:path
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil]];
    __weak typeof(self) weakSelf = self;
    [alert addAction:[UIAlertAction actionWithTitle:@"跳转" style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) {
        [weakSelf openFilzaPath:path];
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)openFilzaPath:(NSString *)path
{
    // Filza 官方 URL 格式：filza://view/路径（路径做百分号编码）
    NSCharacterSet *allowed = [NSCharacterSet characterSetWithCharactersInString:
        @"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~/"];
    NSString *enc = [path stringByAddingPercentEncodingWithAllowedCharacters:allowed];
    NSURL *url = [NSURL URLWithString:[NSString stringWithFormat:@"filza://view%@", enc]];
    if (!url) return;

    UIApplication *app = [UIApplication sharedApplication];
    [app openURL:url options:@{} completionHandler:^(BOOL success) {
        if (!success) {
            UIAlertController *a = [UIAlertController alertControllerWithTitle:@"无法打开 Filza"
                                                                       message:@"请确认已安装 Filza。"
                                                                preferredStyle:UIAlertControllerStyleAlert];
            [a addAction:[UIAlertAction actionWithTitle:@"好" style:UIAlertActionStyleDefault handler:nil]];
            [self presentViewController:a animated:YES completion:nil];
        }
    }];
}

@end
