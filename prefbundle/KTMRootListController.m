#import "KTMRootListController.h"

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
        _specifiers = [self loadSpecifiersFromPlistName:@"Root" specifiers:nil];
    }
    return _specifiers;
}

@end
