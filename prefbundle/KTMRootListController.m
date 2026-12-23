#import "KTMRootListController.h"

// Preferences 私有头里没暴露这个方法（iOS 16 SDK 的 Preferences 头被精简过）
@interface PSListController (KTMPrivate)
- (NSArray *)loadSpecifiersFromPlistName:(NSString *)name specifiers:(NSArray *)specifiers;
@end

@implementation KTMRootListController

- (instancetype)init
{
    if (self = [super init]) {
        self.title = @"KeyThemeX";
    }
    return self;
}

- (NSArray *)specifiers
{
    if (!_specifiers) {
        _specifiers = (NSMutableArray *)[self loadSpecifiersFromPlistName:@"Root" specifiers:nil];
    }
    return _specifiers;
}

@end
