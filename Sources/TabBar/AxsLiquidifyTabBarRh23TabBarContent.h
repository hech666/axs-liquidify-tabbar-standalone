#pragma once
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN
@interface AxsLiquidifyTabBarRh23TabBarView : UIView
- (void)AxsLiquidifyTabBarRh23TabBarSetController:(UITabBarController *)controller;
- (nullable NSError *)AxsLiquidifyTabBarRh23TabBarRenderError;
- (void)AxsLiquidifyTabBarRh23TabBarSetContentControls:(NSArray<UIView *> *)controls;
- (void)AxsLiquidifyTabBarRh23TabBarSetPlatterFrame:(CGRect)frame;
- (void)AxsLiquidifyTabBarRh23TabBarSynchronize;
- (void)AxsLiquidifyTabBarRh23TabBarSetHighlightedIndex:(NSInteger)index anchor:(CGFloat)anchor dragging:(BOOL)dragging animated:(BOOL)animated;
- (void)AxsLiquidifyTabBarRh23TabBarSetTrackingLocation:(CGPoint)location initialLocation:(CGPoint)initialLocation;
- (void)AxsLiquidifyTabBarRh23TabBarResetHighlightAnimated:(BOOL)animated;
- (nullable UIView *)AxsLiquidifyTabBarRh23TabBarControlAtPoint:(CGPoint)point event:(nullable UIEvent *)event;
@end
FOUNDATION_EXPORT NSArray<UIView *> *AxsLiquidifyTabBarRh23TabBarCreateContentControls(UITabBarController *controller);
FOUNDATION_EXPORT void AxsLiquidifyTabBarRh23TabBarUpdateContentControls(NSArray<UIView *> *controls, UITabBarController *controller);
FOUNDATION_EXPORT void AxsLiquidifyTabBarRh23TabBarHandleTracking(UITabBar *bar, NSInteger state, CGPoint location);
FOUNDATION_EXPORT UIView * _Nullable AxsLiquidifyTabBarRh23TabBarPortForBar(UITabBar *bar);
FOUNDATION_EXPORT UITabBarController * _Nullable AxsLiquidifyTabBarRh23TabBarControllerForBar(UITabBar *bar);
FOUNDATION_EXPORT void AxsLiquidifyTabBarRh23TabBarActivateIndex(UITabBarController *controller, NSInteger index);
FOUNDATION_EXPORT NSDictionary<NSString *, id> *AxsLiquidifyTabBarRh23TabBarGeometry(CGRect bounds, NSArray<NSNumber *> *measuredWidths, BOOL compact, BOOL rightToLeft);
FOUNDATION_EXPORT void AxsLiquidifyTabBarRh23TabBarResetTracking(UITabBar *bar);
FOUNDATION_EXPORT void AxsLiquidifyTabBarRh23TabBarInstall(void);
FOUNDATION_EXPORT void AxsLiquidifyTabBarRh23TabBarUninstall(void);
FOUNDATION_EXPORT void AxsLiquidifyTabBarRh23TabBarReconcile(UITabBar * _Nullable bar);
NS_ASSUME_NONNULL_END
