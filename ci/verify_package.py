#!/usr/bin/env python3
"""Static source and payload contracts; does not install or assert visual success."""
import argparse
import io
import plistlib
import re
import struct
import subprocess
import tarfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PKG = 'com.axs.liquidify.tabbar'
VERSION = '0.1.0-standalone1'
TWEAK = 'AxsLiquidifyTabBar'
BUNDLE = 'AxsLiquidifyTabBarPrefs'
DOMAIN = 'com.axs.liquidify.tabbar'


def check(ok, message):
    if not ok:
        raise ValueError(message)


def text(path):
    return (ROOT / path).read_text()


def verify_sources():
    make = text('Makefile').replace('\\\n', ' ')
    expected = {
        'Sources/AxsLiquidifyTabBarUIKitEntry.m',
        'Sources/AxsLiquidifyTabBarUIKitPreferences.m',
        'Sources/TabBar/AxsLiquidifyTabBarRh15TabBar.m',
        'Sources/TabBar/AxsLiquidifyTabBarRh23TabBarItems.m',
        'Sources/TabBar/AxsLiquidifyTabBarRh23TabBarView.m',
        'Sources/UIKitNative/AxsLiquidifyTabBarUIKitNativeView.m',
        'Sources/UIKitNative/AxsLiquidifyTabBarUIKitNativeConfiguration.m',
        'Sources/UIKitNative/AxsLiquidifyTabBarUIKitNativeMesh.m',
    }
    m = re.search(r'^' + TWEAK + r'_FILES\s*=\s*(.*)$', make, re.M)
    check(m and set(m.group(1).split()) == expected, 'Unexpected standalone TU set')
    check(f'{TWEAK}_CFLAGS = -fobjc-arc -fblocks' in make, 'Tweak must use ARC')
    check('Sources/UIKitNative/AxsLiquidifyTabBarUIKitNativeMesh.m_CFLAGS += -fno-objc-arc' in make,
          'Geometry mesh TU must use MRC')
    prefs = text('Sources/AxsLiquidifyTabBarUIKitPreferences.m')
    for token in ('com.axs.liquidify.tabbar', 'tabBarEnabled', 'preferences-changed'):
        check(token in prefs, 'Independent preferences contract missing: ' + token)
    check('@"enabled":@NO' in prefs and '@"tabBarEnabled":@YES' in prefs,
          'Standalone switch default must be off')
    entry = text('Sources/AxsLiquidifyTabBarUIKitEntry.m')
    check('AxsLiquidifyTabBarRh15TabBarInstall();' in entry, 'TabBar route not installed')
    check('NSClassFromString(@"LTBSourceTabBar")' in entry, 'Original carrier guard missing')
    host = text('Sources/TabBar/AxsLiquidifyTabBarRh15TabBar.m')
    items = text('Sources/TabBar/AxsLiquidifyTabBarRh23TabBarItems.m')
    view = text('Sources/TabBar/AxsLiquidifyTabBarRh23TabBarView.m')
    for token in ('pointInside:withEvent:', 'hitTest:withEvent:', 'Liquidify TabBar'):
        if token == 'Liquidify TabBar':
            continue
        check(token in host, 'TabBar hook contract missing: ' + token)
    for token in ('AxsLiquidifyTabBarRh23TabBarActivateIndex', 'badgeValue', 'accessibilityActivate'):
        check(token in items, 'Native item/accessibility path missing: ' + token)
    check('CASpringAnimation' in view and 'AxsLiquidifyTabBarUIKitNativeView' in view,
          'Live glass/lens route missing')
    check('LiquidGlassKeyboard.dylib' not in make and 'Liquidify.dylib' not in make,
          'Original mixed-function carrier must not be linked')
    control = text('control')
    check('Package: ' + PKG in control and 'Version: ' + VERSION in control,
          'Control package/version mismatch')
    check('Conflicts: com.charlieleung.liquidify' in control and
          'com.axs.home-backdrop-glass-test' in control and 'com.axs.liquidass.tabbar' in control,
          'TabBar hook conflict declaration missing')
    filter_data = plistlib.loads((ROOT / (TWEAK + '.plist')).read_bytes())
    check(filter_data == {'Filter': {'Bundles': ['com.apple.UIKit']}}, 'Injection scope must remain UIKit-only')
    root = plistlib.loads((ROOT / 'Prefs' / BUNDLE / 'Resources/Root.plist').read_bytes())
    root_copy = plistlib.loads((ROOT / 'Prefs' / BUNDLE / 'Resources/AxsLiquidifyTabBarRoot.plist').read_bytes())
    check(root == root_copy, 'Preference tables differ')
    rows = [x for x in root['items'] if isinstance(x, dict) and 'key' in x]
    by_key = {x['key']: x for x in rows}
    check(set(by_key) == {'enabled', 'refractionThickness', 'dispersion', 'blur'}, 'Unexpected preference keys')
    check(by_key['enabled']['default'] is False, 'Master switch must default off')
    check(all(x['defaults'] == DOMAIN for x in rows), 'Preference domain mismatch')
    loader = plistlib.loads((ROOT / 'layout/Library/PreferenceLoader/Preferences/AxsLiquidifyTabBarPrefs.plist').read_bytes())
    check(loader['entry']['bundle'] == BUNDLE, 'PreferenceLoader bundle mismatch')
    check(not list(ROOT.rglob('LiquidGlassKeyboard.dylib')), 'Keyboard carrier payload/source must be absent')
    print('SOURCE CONTRACTS VERIFIED')


def verify_macho(raw, label):
    check(len(raw) >= 32 and raw[:4] == b'\xcf\xfa\xed\xfe', label + ': expected little-endian Mach-O 64')
    cpu, subtype = struct.unpack_from('<II', raw, 4)
    check(cpu == 0x0100000C, label + ': not arm64')
    check(subtype & 0x00FFFFFF == 2, label + ': not arm64e subtype')


def verify_package(path):
    meta = subprocess.check_output(['dpkg-deb', '-f', str(path)], text=True)
    fields = dict(line.split(': ', 1) for line in meta.splitlines() if ': ' in line)
    check(fields.get('Package') == PKG and fields.get('Version') == VERSION, 'Wrong package/version')
    check(fields.get('Architecture') == 'iphoneos-arm64e', 'Wrong package architecture')
    with tarfile.open(fileobj=io.BytesIO(subprocess.check_output(['dpkg-deb', '--fsys-tarfile', str(path)])), mode='r:') as tf:
        entries = {x.name.lstrip('./'): x for x in tf.getmembers()}
        def locate(name):
            matches = [member for path, member in entries.items()
                       if path == name or path.endswith('/' + name)]
            check(len(matches) == 1 and matches[0].isfile(), 'Missing/ambiguous payload: ' + name)
            return matches[0]
        def read(name):
            return tf.extractfile(locate(name)).read()
        dylib = read('Library/MobileSubstrate/DynamicLibraries/AxsLiquidifyTabBar.dylib')
        verify_macho(dylib, 'AxsLiquidifyTabBar.dylib')
        check(b'AxsLiquidifyTabBarUIKitNativeView' in dylib, 'Namespaced glass renderer absent')
        check(b'LTBSourceTabBar' in dylib, 'Original carrier coexistence guard absent')
        check(plistlib.loads(read('Library/MobileSubstrate/DynamicLibraries/AxsLiquidifyTabBar.plist')) ==
              {'Filter': {'Bundles': ['com.apple.UIKit']}}, 'Wrong UIKit filter')
        paths = set(entries)
        check(not any('LiquidGlassKeyboard' in p or p.endswith('/Liquidify.dylib') for p in paths),
              'Mixed-function original binary shipped')
        root = plistlib.loads(read('Library/PreferenceBundles/AxsLiquidifyTabBarPrefs.bundle/Root.plist'))
        check(any(isinstance(x, dict) and x.get('key') == 'enabled' for x in root['items']), 'Preference switch absent')
        read('Library/PreferenceBundles/AxsLiquidifyTabBarPrefs.bundle/Info.plist')
        read('Library/PreferenceLoader/Preferences/AxsLiquidifyTabBarPrefs.plist')
    print('PACKAGE STRUCTURE VERIFIED:', path.name)


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('package', nargs='?', type=Path)
    parser.add_argument('--source-only', action='store_true')
    args = parser.parse_args()
    check(args.source_only != (args.package is not None), 'Choose --source-only OR one deb path')
    verify_sources()
    if args.package:
        verify_package(args.package.resolve())
