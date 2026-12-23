# Liquidify Tab Bar Standalone

This package is a clean UIKit-only extraction based on static analysis of the supplied `Liquidify-cc18-appdata-轻触手势 arm64e.deb`.

## Static finding

The original application TabBar path lives in the original package's `LiquidGlassKeyboard.dylib`, alongside keyboard classes. Its original `LTBSourceTabBar` / `LTBSourceGlassRenderer` implementation is not safely separable as a binary slice. This project therefore rebuilds only the TabBar route with namespaced classes:

- `UITabBar` layout, hit-test and touch routing;
- native tab item icon/title/badge/accessibility content;
- selected lens, drag tracking, lift and spring release;
- live CA backdrop / mesh glass surfaces;
- independent preference domain `com.axs.liquidify.tabbar`;
- UIKit-only injection filter.

The source is a functional standalone adapter, **not a claim of pixel-identical recovery of the original private 320-IMP Metal renderer**. The original 22 Metal/JSON resources are intentionally not shipped because this implementation does not execute the original renderer pipeline; unused resources would not make the binary equivalent.

## Installation boundary

Do not install together with the full `com.charlieleung.liquidify`, another TabBar hook, or the existing Axs TabBar package. The DEB declares conflicts and the constructor also defers when the original `LTBSourceTabBar` class is already present.

The preference page is `液态底栏（独立版）`; the master switch defaults off. After enabling, reload the affected app or respring as appropriate.

## Validation boundary

Static source checks and an arm64e Theos build do not prove injection, private CA availability, visual output, animation curves or device behavior. Those require installation and device testing.
