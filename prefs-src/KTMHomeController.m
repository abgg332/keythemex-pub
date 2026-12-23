#import "KTMHomeController.h"
#import <UIKit/UIKit.h>
#import <dlfcn.h>

// iOS 16 精简过的 Preferences 头文件里没有暴露这个私有方法
@interface PSListController (KTMPrivate)
- (NSArray *)loadSpecifiersFromPlistName:(NSString *)name specifiers:(NSArray *)specifiers;
@end

// 皮肤选择/液态键盘参数都写在 com.wkk.keythemex.plist，皮肤图案本身是 dylib 内代码绘制
static NSString * const kKTMPrefsDir  = @"/var/mobile/Library/Preferences";
static NSString * const kKTMPrefsFile = @"/var/mobile/Library/Preferences/com.wkk.keythemex.plist";

@implementation KTMHomeController

+ (void)load
{
    // 根页面自己重建（去掉原版顶部大图、补皮肤路径/Filza 跳转），
    // 「液态键盘」子页仍复用原版二进制里的 KTMLiquidGlassController：
    // 这里把原版二进制改名成 KeyThemeXPrefsCore 后 dlopen 进来，注册它的类。
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSBundle *b = [NSBundle bundleForClass:[self class]];
        NSString *p = [b pathForResource:@"KeyThemeXPrefsCore" ofType:nil];
        if (!p.length) p = @"/Library/PreferenceBundles/KeyThemeXPrefs.bundle/KeyThemeXPrefsCore";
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

- (NSArray *)buildSpecifiers
{
    NSArray *raw = [self loadSpecifiersFromPlistName:@"Root" specifiers:nil];
    PSSpecifier *enabled = nil, *skin = nil, *liquid = nil;
    for (PSSpecifier *s in raw) {
        NSString *key = [s propertyForKey:@"key"];
        id detail = [s propertyForKey:@"detail"];
        if ([key isEqualToString:@"enabled"]) enabled = s;
        else if ([key isEqualToString:@"selectedTheme"]) skin = s;
        else if ([detail isKindOfClass:[NSString class]] && [detail isEqualToString:@"KTMLiquidGlassController"]) liquid = s;
    }

    NSMutableArray *a = [NSMutableArray array];

    [a addObject:[self groupSpec:@"KeyThemeX" footer:@"修改后立即生效，无需注销。"]];

    if (enabled) [a addObject:enabled];

    NSString *skinFooter = [NSString stringWithFormat:@"皮肤目录：%@\n配置文件：%@（皮肤图案由插件内置代码绘制）",
                            kKTMPrefsDir, kKTMPrefsFile];
    [a addObject:[self groupSpec:@"" footer:skinFooter]];

    if (skin) [a addObject:skin];

    // 皮肤路径行：直接显示路径文本
    PSSpecifier *pathSpec = [PSSpecifier preferenceSpecifierNamed:@"皮肤路径"
                                                           target:self
                                                              set:NULL
                                                              get:@selector(skinPathValue:)
                                                           detail:nil
                                                             cell:PSStaticTextCell
                                                             edit:nil];
    [pathSpec setProperty:kKTMPrefsDir forKey:@"ktmPath"];
    [a addObject:pathSpec];

    // Filza 跳转按钮
    PSSpecifier *filza = [PSSpecifier preferenceSpecifierNamed:@"在 Filza 中打开路径"
                                                        target:self
                                                           set:NULL
                                                           get:NULL
                                                        detail:nil
                                                          cell:PSButtonCell
                                                          edit:nil];
    [filza setButtonAction:@selector(openSkinPath:)];
    [a addObject:filza];

    [a addObject:[self groupSpec:@"液态键盘" footer:nil]];

    if (liquid) [a addObject:liquid];

    return a;
}

- (NSArray *)specifiers
{
    if (!_specifiers) {
        _specifiers = (NSMutableArray *)[self buildSpecifiers];
    }
    return _specifiers;
}

- (id)skinPathValue:(PSSpecifier *)spec
{
    return kKTMPrefsDir;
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
    // Filza 官方 URL 格式：filza://view/路径（路径做严格百分号编码）
    NSCharacterSet *allowed = [NSCharacterSet characterSetWithCharactersInString:
        @"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~/"];
    NSString *enc = [path stringByAddingPercentEncodingWithAllowedCharacters:allowed];
    NSURL *url = [NSURL URLWithString:[NSString stringWithFormat:@"filza://view%@", enc]];
    if (!url) url = [NSURL URLWithString:[NSString stringWithFormat:@"filza://%@", enc]];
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
