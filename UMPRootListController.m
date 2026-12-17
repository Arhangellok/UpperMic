#import "UMPRootListController.h"
#import <Preferences/PSSpecifier.h>

@implementation UMPRootListController
- (NSArray *)specifiers {
    if (!_specifiers) {
        _specifiers = [self loadSpecifiersFromPlistName:@"Root" target:self];
    }
    return _specifiers;
}
@end
