DEBUG ?= 0
FINALPACKAGE ?= 1
ARCHS = arm64e
TARGET = iphone:clang:16.5:15.0
THEOS_PACKAGE_SCHEME ?= roothide

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = AxsLiquidifyTabBar
AxsLiquidifyTabBar_FILES = \
    Sources/AxsLiquidifyTabBarUIKitEntry.m \
    Sources/AxsLiquidifyTabBarUIKitPreferences.m \
    Sources/TabBar/AxsLiquidifyTabBarRh15TabBar.m \
    Sources/TabBar/AxsLiquidifyTabBarRh23TabBarItems.m \
    Sources/TabBar/AxsLiquidifyTabBarRh23TabBarView.m \
    Sources/UIKitNative/AxsLiquidifyTabBarUIKitNativeView.m \
    Sources/UIKitNative/AxsLiquidifyTabBarUIKitNativeConfiguration.m \
    Sources/UIKitNative/AxsLiquidifyTabBarUIKitNativeMesh.m
AxsLiquidifyTabBar_CFLAGS = -fobjc-arc -fblocks -I./Headers -I./Sources/TabBar -I./Sources/UIKitNative
Sources/UIKitNative/AxsLiquidifyTabBarUIKitNativeMesh.m_CFLAGS += -fno-objc-arc
AxsLiquidifyTabBar_FRAMEWORKS = UIKit Foundation CoreFoundation CoreGraphics QuartzCore
AxsLiquidifyTabBar_LIBRARIES = substrate

include $(THEOS_MAKE_PATH)/tweak.mk

SUBPROJECTS += Prefs
include $(THEOS_MAKE_PATH)/aggregate.mk
