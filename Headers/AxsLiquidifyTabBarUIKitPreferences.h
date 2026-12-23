#pragma once
#import <Foundation/Foundation.h>
NS_ASSUME_NONNULL_BEGIN
FOUNDATION_EXPORT NSString * const AxsLiquidifyTabBarUIKitPreferencesDidChangeNotification;
FOUNDATION_EXPORT void AxsLiquidifyTabBarUIKitStartPreferences(void);
FOUNDATION_EXPORT id _Nullable AxsLiquidifyTabBarUIKitPreference(NSString *key);
FOUNDATION_EXPORT BOOL AxsLiquidifyTabBarUIKitFeatureEnabled(NSString *key);
FOUNDATION_EXPORT NSDictionary<NSString *,NSNumber *> *AxsLiquidifyTabBarUIKitGlassConfiguration(void);
NS_ASSUME_NONNULL_END
