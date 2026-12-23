#import "AxsLiquidifyTabBarUIKitPreferences.h"
#import <CoreFoundation/CoreFoundation.h>
#import <UIKit/UIKit.h>
#if __has_include(<roothide.h>)
// The upstream header has one unused inline parameter under strict -Werror.
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wunused-parameter"
#import <roothide.h>
#pragma clang diagnostic pop
#else
extern NSString *rootfs(NSString *) __attribute__((overloadable));
extern NSString *jbroot(NSString *) __attribute__((overloadable));
#endif
#import <math.h>

NSString * const AxsLiquidifyTabBarUIKitPreferencesDidChangeNotification = @"AxsLiquidifyTabBarUIKitPreferencesDidChange";
static NSString * const AxsLiquidifyTabBarUIKitDomain = @"com.axs.liquidify.tabbar";
static NSString * const AxsLiquidifyTabBarUIKitDarwinName = @"com.axs.liquidify.tabbar.preferences-changed";
static NSDictionary *AxsLiquidifyTabBarUIKitSnapshot;
static NSDictionary *AxsLiquidifyTabBarUIKitDefaults;
static dispatch_once_t AxsLiquidifyTabBarUIKitOnce;
@interface AxsLiquidifyTabBarUIKitPreferences : NSObject @end
@implementation AxsLiquidifyTabBarUIKitPreferences @end

static NSDictionary *AxsLiquidifyTabBarUIKitReadSnapshot(void) {
    NSUserDefaults *defaults=[[NSUserDefaults alloc] initWithSuiteName:AxsLiquidifyTabBarUIKitDomain];
    [defaults synchronize];
    NSMutableDictionary *snapshot=[[defaults persistentDomainForName:AxsLiquidifyTabBarUIKitDomain] mutableCopy] ?: [NSMutableDictionary dictionary];
    CFPreferencesAppSynchronize((__bridge CFStringRef)AxsLiquidifyTabBarUIKitDomain);
    id copied=CFBridgingRelease(CFPreferencesCopyMultiple(NULL,
        (__bridge CFStringRef)AxsLiquidifyTabBarUIKitDomain,
        kCFPreferencesCurrentUser,kCFPreferencesAnyHost));
    if ([copied isKindOfClass:NSDictionary.class]) {
        for (NSString *key in AxsLiquidifyTabBarUIKitDefaults)
            if (!snapshot[key] && copied[key]) snapshot[key]=copied[key];
    }
    NSString *logicalPath=@"/var/mobile/Library/Preferences/com.axs.liquidify.tabbar.plist";
    for (NSString *path in @[rootfs(logicalPath) ?: @"", jbroot(logicalPath) ?: @""]) {
        if (!path.length) continue;
        NSDictionary *disk=[NSDictionary dictionaryWithContentsOfFile:path];
        if (![disk isKindOfClass:NSDictionary.class]) continue;
        for (NSString *key in AxsLiquidifyTabBarUIKitDefaults)
            if (!snapshot[key] && disk[key]) snapshot[key]=disk[key];
    }
    return [snapshot copy];
}

static void AxsLiquidifyTabBarUIKitReload(CFNotificationCenterRef center,void *observer,CFStringRef name,const void *object,CFDictionaryRef info) {
    (void)center; (void)observer; (void)name; (void)object; (void)info;
    @synchronized (AxsLiquidifyTabBarUIKitPreferences.class) {
        AxsLiquidifyTabBarUIKitSnapshot=AxsLiquidifyTabBarUIKitReadSnapshot();
    }
    dispatch_async(dispatch_get_main_queue(),^{
        [NSNotificationCenter.defaultCenter postNotificationName:AxsLiquidifyTabBarUIKitPreferencesDidChangeNotification object:nil];
    });
}

void AxsLiquidifyTabBarUIKitStartPreferences(void) {
    dispatch_once(&AxsLiquidifyTabBarUIKitOnce,^{
        // The visible master switch controls this sole route and defaults off;
        // the compatibility feature gate is on unless explicitly disabled.
        AxsLiquidifyTabBarUIKitDefaults=@{@"enabled":@NO, @"tabBarEnabled":@YES,
            @"refractionThickness":@0.5, @"dispersion":@0.5, @"blur":@0.5};
        AxsLiquidifyTabBarUIKitSnapshot=AxsLiquidifyTabBarUIKitReadSnapshot();
        CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(),NULL,
            AxsLiquidifyTabBarUIKitReload,(__bridge CFStringRef)AxsLiquidifyTabBarUIKitDarwinName,
            NULL,CFNotificationSuspensionBehaviorDeliverImmediately);
        [NSNotificationCenter.defaultCenter addObserverForName:UIApplicationDidBecomeActiveNotification object:nil
            queue:NSOperationQueue.mainQueue usingBlock:^(__unused NSNotification *note) {
                AxsLiquidifyTabBarUIKitReload(NULL,NULL,NULL,NULL,NULL);
            }];
    });
}

id AxsLiquidifyTabBarUIKitPreference(NSString *key) {
    if (![key isKindOfClass:NSString.class] || !key.length) return nil;
    AxsLiquidifyTabBarUIKitStartPreferences();
    @synchronized (AxsLiquidifyTabBarUIKitPreferences.class) {
        return AxsLiquidifyTabBarUIKitSnapshot[key] ?: AxsLiquidifyTabBarUIKitDefaults[key];
    }
}

BOOL AxsLiquidifyTabBarUIKitFeatureEnabled(NSString *key) {
    id global=AxsLiquidifyTabBarUIKitPreference(@"enabled");
    id feature=AxsLiquidifyTabBarUIKitPreference(key);
    return [global respondsToSelector:@selector(boolValue)] && [global boolValue] &&
        [feature respondsToSelector:@selector(boolValue)] && [feature boolValue];
}

static double AxsLiquidifyTabBarUIKitUnitNumber(NSString *key) {
    id value=AxsLiquidifyTabBarUIKitPreference(key);
    double number=[value respondsToSelector:@selector(doubleValue)] ? [value doubleValue] : .5;
    return isfinite(number) ? fmin(1.0,fmax(0.0,number)) : .5;
}

NSDictionary<NSString *,NSNumber *> *AxsLiquidifyTabBarUIKitGlassConfiguration(void) {
    double t=AxsLiquidifyTabBarUIKitUnitNumber(@"refractionThickness");
    double d=AxsLiquidifyTabBarUIKitUnitNumber(@"dispersion");
    double b=AxsLiquidifyTabBarUIKitUnitNumber(@"blur");
    BOOL newer=[NSProcessInfo.processInfo isOperatingSystemAtLeastVersion:(NSOperatingSystemVersion){17,0,0}];
    return @{@"blurRadius":@((newer?4.0:12.0)*b),
             @"refractionStrength":@(40.0*d),
             @"refractionEdgeDistance":@(1.0+22.0*t),
             @"refractionOuterEdgeDistance":@2.0,
             @"meshCornerResolution":@12.0};
}
