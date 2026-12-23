TARGET = iphone:clang:16.5:15.0
ARCHS = arm64e

include $(THEOS)/makefiles/common.mk

BUNDLE_NAME = AxsLiquidifyTabBarPrefs
AxsLiquidifyTabBarPrefs_FILES = AxsLiquidifyTabBarPrefs/AxsLiquidifyTabBarRootListController.m AxsLiquidifyTabBarPrefs/AxsLiquidifyTabBarSliderCell.m
AxsLiquidifyTabBarPrefs_CFLAGS = -fobjc-arc -IAxsLiquidifyTabBarPrefs
AxsLiquidifyTabBarPrefs_FRAMEWORKS = UIKit Foundation CoreFoundation CoreGraphics
AxsLiquidifyTabBarPrefs_PRIVATE_FRAMEWORKS = Preferences
AxsLiquidifyTabBarPrefs_INSTALL_PATH = /Library/PreferenceBundles
AxsLiquidifyTabBarPrefs_RESOURCE_DIRS = AxsLiquidifyTabBarPrefs/Resources

include $(THEOS_MAKE_PATH)/bundle.mk
