#import <AVFoundation/AVFoundation.h>
#import <Foundation/Foundation.h>
#import <CoreFoundation/CoreFoundation.h>

static NSString * const kUMDomain = @"com.arhangellok.uppermic";
static BOOL gUMApplying = NO;

static BOOL UMPreference(NSString *key, BOOL fallback) {
    CFPropertyListRef value = CFPreferencesCopyAppValue((__bridge CFStringRef)key, (__bridge CFStringRef)kUMDomain);
    BOOL result = value ? CFBooleanGetValue((CFBooleanRef)value) : fallback;
    if (value) CFRelease(value);
    return result;
}

static BOOL UMEnabled(void) {
    return UMPreference(@"Enabled", YES);
}

static NSString *UMPreferredMode(void) {
    CFPropertyListRef value = CFPreferencesCopyAppValue(CFSTR("PreferredMic"), (__bridge CFStringRef)kUMDomain);
    NSString *mode = value ? [(__bridge id)value description] : @"top";
    if (value) CFRelease(value);
    return mode;
}

static void UMApplyPreferredMic(NSString *reason) {
    if (gUMApplying || !UMEnabled() || [UMPreferredMode() isEqualToString:@"auto"]) return;
    gUMApplying = YES;

    AVAudioSession *session = [AVAudioSession sharedInstance];
    NSError *error = nil;
    AVAudioSessionPortDescription *builtIn = nil;

    for (AVAudioSessionPortDescription *port in session.availableInputs) {
        if ([port.portType isEqualToString:AVAudioSessionPortBuiltInMic]) {
            builtIn = port;
            break;
        }
    }

    if (!builtIn) {
        NSLog(@"[UpperMic] %@: built-in microphone input not available; category=%@ mode=%@", reason, session.category, session.mode);
        gUMApplying = NO;
        return;
    }

    AVAudioSessionDataSourceDescription *upper = nil;
    for (AVAudioSessionDataSourceDescription *source in builtIn.dataSources) {
        NSLog(@"[UpperMic] candidate source name=%@ location=%@ orientation=%@",
              source.dataSourceName, source.location, source.orientation);
        if ([source.location isEqualToString:AVAudioSessionLocationUpper] ||
            [source.dataSourceName localizedCaseInsensitiveContainsString:@"upper"] ||
            [source.dataSourceName localizedCaseInsensitiveContainsString:@"top"]) {
            upper = source;
            break;
        }
    }

    if (!upper) {
        NSLog(@"[UpperMic] %@: no source identified as Upper/Top; leaving route unchanged", reason);
        gUMApplying = NO;
        return;
    }

    if (![session.preferredInput.UID isEqualToString:builtIn.UID]) {
        error = nil;
        if (![session setPreferredInput:builtIn error:&error]) {
            NSLog(@"[UpperMic] setPreferredInput failed: %@", error);
            gUMApplying = NO;
            return;
        }
    }

    error = nil;
    if (![builtIn setPreferredDataSource:upper error:&error]) {
        NSLog(@"[UpperMic] setPreferredDataSource failed: %@", error);
    } else {
        NSLog(@"[UpperMic] requested upper source %@ (%@) for %@", upper.dataSourceName, upper.location, reason);
    }
    gUMApplying = NO;
}

%hook AVAudioSession
- (BOOL)setActive:(BOOL)active withOptions:(AVAudioSessionSetActiveOptions)options error:(NSError **)outError {
    BOOL result = %orig;
    if (active && result) {
        dispatch_async(dispatch_get_main_queue(), ^{
            UMApplyPreferredMic(@"session activated");
        });
    }
    return result;
}

- (BOOL)setCategory:(NSString *)category mode:(NSString *)mode options:(AVAudioSessionCategoryOptions)options error:(NSError **)outError {
    BOOL result = %orig;
    if (result) {
        dispatch_async(dispatch_get_main_queue(), ^{
            UMApplyPreferredMic(@"category changed");
        });
    }
    return result;
}
%end

%ctor {
    @autoreleasepool {
        NSLog(@"[UpperMic] functional routing tweak loaded");
        dispatch_async(dispatch_get_main_queue(), ^{
            NSNotificationCenter *center = [NSNotificationCenter defaultCenter];
            [center addObserverForName:AVAudioSessionRouteChangeNotification
                                object:nil
                                 queue:[NSOperationQueue mainQueue]
                            usingBlock:^(NSNotification *note) {
                UMApplyPreferredMic(@"audio route changed");
            }];
            [center addObserverForName:UIApplicationDidBecomeActiveNotification
                                object:nil
                                 queue:[NSOperationQueue mainQueue]
                            usingBlock:^(NSNotification *note) {
                UMApplyPreferredMic(@"application became active");
            }];
        });
    }
}
