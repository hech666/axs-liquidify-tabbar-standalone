from pathlib import Path
import json
import os
import shutil
import subprocess

ROOT = Path(__file__).resolve().parents[1]
THEOS = os.environ.get('THEOS', '/var/minis/shared/toolchains/theos')
if shutil.which('xcrun'):
    COMPILER = os.environ.get('OBJC_COMPILER') or subprocess.check_output(['xcrun', '--find', 'clang++'], text=True).strip()
    SDK = os.environ.get('IOS_SDK') or subprocess.check_output(['xcrun', '--sdk', 'iphoneos', '--show-sdk-path'], text=True).strip()
else:
    COMPILER = os.environ.get('OBJC_COMPILER', '/var/minis/shared/toolchains/arm64e-modern/clang++')
    SDK = os.environ.get('IOS_SDK', '/var/minis/shared/toolchains/sdks/iPhoneOS16.5.sdk')

sources = sorted((ROOT / 'Sources').rglob('*.m')) + sorted((ROOT / 'Prefs').rglob('*.m'))
common = [COMPILER, '-target', 'arm64e-apple-ios15.0', '-isysroot', SDK,
          '-fsyntax-only', '-x', 'objective-c', '-Wall', '-Wextra', '-Werror', '-fblocks',
          '-F' + SDK + '/System/Library/Frameworks',
          '-F' + SDK + '/System/Library/PrivateFrameworks',
          '-I' + THEOS + '/include', '-I' + THEOS + '/vendor/include',
          '-I' + str(ROOT / 'Headers'), '-I' + str(ROOT / 'Sources/TabBar'),
          '-I' + str(ROOT / 'Sources/UIKitNative'), '-I' + str(ROOT / 'Prefs/AxsLiquidifyTabBarPrefs')]
results = []
for path in sources:
    arc = '-fno-objc-arc' if path.name.endswith('UIKitNativeMesh.m') else '-fobjc-arc'
    result = subprocess.run(common + [arc, str(path)], stdout=subprocess.PIPE,
                            stderr=subprocess.PIPE, text=True)
    item = {'path': path.relative_to(ROOT).as_posix(), 'returncode': result.returncode,
            'diagnostics': result.stdout + result.stderr}
    results.append(item)
    print(('PASS ' if result.returncode == 0 else 'FAIL ') + item['path'], flush=True)
    if result.returncode:
        print(item['diagnostics'], flush=True)
(ROOT / 'ci/SYNTAX.json').write_text(json.dumps(results, ensure_ascii=False, indent=2) + '\n')
raise SystemExit(any(x['returncode'] for x in results))
