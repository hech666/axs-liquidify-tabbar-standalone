#import "AxsLiquidifyTabBarUIKitPreferences.h"
#import "TabBar/AxsLiquidifyTabBarRh15TabBar.h"
#import <UIKit/UIKit.h>
#import <dispatch/dispatch.h>

static BOOL AxsLiquidifyTabBarShouldDeferToExistingCarrier(void) {
    // The full Liquidify carrier owns the same UITabBar hook. Package metadata
    // already prevents co-installation; this runtime check is a second guard
    // for manually copied dylibs and older package managers.
    if (NSClassFromString(@"LTBSourceTabBar")) return YES;
    if (NSClassFromString(@"AxsHomeBackdropGlassTestRh23TabBarView")) return YES;
    return NO;
}

__attribute__((constructor)) static void AxsLiquidifyTabBarUIKitInitialize(void) {
    dispatch_async(dispatch_get_main_queue(),^{
        if (AxsLiquidifyTabBarShouldDeferToExistingCarrier()) return;
        AxsLiquidifyTabBarUIKitStartPreferences();
        AxsLiquidifyTabBarRh15TabBarInstall();
    });
}
