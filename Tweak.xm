#import <AVFoundation/AVFoundation.h>
#import <Foundation/Foundation.h>

static void UMLogAudioRoute(NSString *reason) {
    AVAudioSession *session = [AVAudioSession sharedInstance];
    NSLog(@"[UpperMic] %@ category=%@ mode=%@ route=%@", reason,
          session.category, session.mode, session.currentRoute);

    for (AVAudioSessionPortDescription *port in session.availableInputs) {
        NSLog(@"[UpperMic] INPUT port type=%@ name=%@ uid=%@",
              port.portType, port.portName, port.UID);
        for (AVAudioSessionDataSourceDescription *source in port.dataSources) {
            NSLog(@"[UpperMic] SOURCE name=%@ id=%@ location=%@ orientation=%@",
                  source.dataSourceName, source.dataSourceID,
                  source.location, source.orientation);
        }
    }
}

%hook AVAudioSession
- (BOOL)setActive:(BOOL)active withOptions:(AVAudioSessionSetActiveOptions)options error:(NSError **)outError {
    BOOL result = %orig;
    if (active) {
        dispatch_async(dispatch_get_main_queue(), ^{
            UMLogAudioRoute(@"session activated");
        });
    }
    return result;
}
%end

%ctor {
    @autoreleasepool {
        NSLog(@"[UpperMic] diagnostic tweak loaded");
        dispatch_async(dispatch_get_main_queue(), ^{
            UMLogAudioRoute(@"initial route");
        });
    }
}
