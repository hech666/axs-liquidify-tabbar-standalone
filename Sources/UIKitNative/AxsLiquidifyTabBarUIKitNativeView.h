// Isolated live CA factory; recovered rendering, not original author source.
#pragma once
#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
NS_ASSUME_NONNULL_BEGIN
__attribute__((visibility("hidden")))
@interface AxsLiquidifyTabBarUIKitNativeView : UIView
// initWithFrame: follows UIView's nonnull initializer contract; the namespaced factory
// reports capability failure with nil and remains main-thread-only.
+ (nullable instancetype)axs_liquidifyTabBarCreateWithFrame:(CGRect)frame;
- (instancetype)initWithFrame:(CGRect)frame;
- (instancetype)initWithCoder:(NSCoder *)coder NS_UNAVAILABLE;
// Always source:nil, main scope. Call after every bounds/radius/corners/trait change.
- (void)axs_liquidifyTabBarUpdateForHost:(UIView *)host style:(NSInteger)style;
// Structural attachment/readback only. NOT pixels, first-frame or compositing proof.
- (BOOL)axs_liquidifyTabBarNativeReady;
// Explicit single retry for non-Dock route owners; ordinary updates are unchanged.
- (BOOL)axs_liquidifyTabBarRebuildForHost:(UIView *)host style:(NSInteger)style;
@property (nonatomic, strong, nullable) NSNumber *blurRadiusOverride;
@property (nonatomic, strong, nullable) NSNumber *refractionStrengthOverride;
@property (nonatomic, strong, nullable) NSNumber *refractionHeightOverride;
@property (nonatomic, strong, nullable) UIColor *glassFillColorOverride;
@property (nonatomic, copy, nullable) NSArray<NSNumber *> *backdropColorMatrixOverride;
// Per-instance numbers only; no preference reader or notifications. Unknown keys ignored.
// blurRadius, refractionStrength, refractionEdgeDistance,
// refractionOuterEdgeDistance, meshCornerResolution. nil => recovered defaults.
@property (nonatomic, copy, nullable) NSDictionary<NSString *,NSNumber *> *AxsLiquidifyTabBarUIKitNative_configurationNumbers;
@property (nonatomic) BOOL AxsLiquidifyTabBarUIKitNative_glassShellEnabled;
@property (nonatomic) BOOL AxsLiquidifyTabBarUIKitNative_directionalBorderEnabled;
@end
NS_ASSUME_NONNULL_END
