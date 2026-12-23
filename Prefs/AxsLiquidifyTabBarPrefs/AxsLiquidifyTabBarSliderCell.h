#import <Preferences/PSTableCell.h>
#import <Preferences/PSSpecifier.h>

@protocol AxsLiquidifyTabBarSliderCellHandler <NSObject>
- (double)axs_liquidifyTabBarSliderValueForSpecifier:(PSSpecifier *)specifier;
- (void)axs_liquidifyTabBarSetSliderValue:(double)value specifier:(PSSpecifier *)specifier;
@end

@interface AxsLiquidifyTabBarSliderCell : PSTableCell
@property(nonatomic, weak) id<AxsLiquidifyTabBarSliderCellHandler> handler;
- (void)axs_liquidifyTabBarReloadState;
@end
