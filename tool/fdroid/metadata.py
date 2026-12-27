"""Generate a candidate fdroiddata entry from a committed Train Libre revision."""
import argparse
from pathlib import Path
import re
import subprocess


def git(*args):
    return subprocess.check_output(['git', *args], text=True).strip()


parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('revision', help='stable vX.Y.Z tag, or HEAD with --preview')
parser.add_argument('--preview', action='store_true', help='allow an untagged test build')
parser.add_argument('--license', default='GPL-3.0-or-later', choices=['GPL-3.0-or-later'])
parser.add_argument('--worktree', action='store_true', help='preview tracked changes in local version and build inputs')
args = parser.parse_args()
if args.worktree and (not args.preview or args.revision != 'HEAD'):
    parser.error('--worktree requires HEAD --preview')
commit = git('rev-parse', '--verify', '--end-of-options', args.revision + '^{commit}')
pubspec = Path('pubspec.yaml').read_text() if args.worktree else git('show', commit + ':pubspec.yaml')
version, code = re.search(r'^version: ([-.\w]+)\+(\d+)$', pubspec, re.M).groups()
if not args.preview:
    if not re.fullmatch(r'\d+\.\d+\.\d+', version) or args.revision != 'v' + version:
        parser.error('expected a stable tag matching pubspec.yaml')
    git('show', commit + ':tool/fdroid/flutter.version')
    git('show', commit + ':tool/fdroid/no-sdk.patch')
    git('show', commit + ':tool/fdroid/sqlite-source.sh')
    git('show', commit + ':fastlane/metadata/android/en-US/changelogs/' + code + '.txt')
    git('show', commit + ':tool/fdroid/abi.sh')
    for digit in (1, 2, 4):
        git('show', commit + f':fastlane/metadata/android/en-US/changelogs/{code}{digit}.txt')
sdk = '$(cat tool/fdroid/flutter.version)'
if args.preview:
    sdk = Path(__file__).with_name('flutter.version').read_text().strip()
    if not re.fullmatch('[0-9a-f]{40}', sdk):
        parser.error('invalid Flutter revision')
print(rf"""AntiFeatures:
  NonFreeNet:
    en-US: Optional AI features link to proprietary providers. A custom endpoint is
      supported. Survey submissions go to PostHog EU.
  Tracking:
    en-US: The app automatically checks GitHub for exercise catalog updates on startup.
Categories:
  - Sports & Health
License: {args.license}
SourceCode: https://github.com/rfivesix/train-libre
IssueTracker: https://github.com/rfivesix/train-libre/issues

AutoName: Train Libre

RepoType: git
Repo: https://github.com/rfivesix/train-libre.git

Builds:""")
for abi, digit in [('armeabi-v7a', 1), ('arm64-v8a', 2), ('x86_64', 4)]:
    if digit != 1:
        print()
    print(rf"""  - versionName: {version}
    versionCode: {code}{digit}
    commit: {commit}
    output: build/app/outputs/flutter-apk/app-{abi}-release.apk
    srclibs:
      - flutter@stable
    rm:
      - ios
      - linux
      - macos
      - web
      - windows
      - docs
      - screenshot_editor
      - assets/maestro_assets
    prebuild:
      - git -C $$flutter$$ checkout -f "{sdk}"
      - git apply tool/fdroid/no-sdk.patch
      - bash tool/fdroid/sqlite-source.sh
      - sed -i '/signingConfig = signingConfigs.getByName("release")/d' android/app/build.gradle.kts
      - export flutter_bin=$(realpath $$flutter$$/bin/flutter)
      - export src=$PWD
      - cd ..
      - mkdir -m 700 /tmp/train-libre-fdroid-source-{abi}
      - mv -T "$src" /tmp/train-libre-fdroid-source-{abi}
      - cd /tmp/train-libre-fdroid-source-{abi}
      - export PUB_CACHE=$PWD/.pub-cache
      - $flutter_bin pub get --enforce-lockfile
      - cd ..
      - mv -T /tmp/train-libre-fdroid-source-{abi} "$src"
      - cd "$src"
    scandelete:
      - .pub-cache
    build:
      - export flutter_bin=$(realpath $$flutter$$/bin/flutter)
      - export src=$PWD
      - cd ..
      - mkdir -m 700 /tmp/train-libre-fdroid-source-{abi}
      - mv -T "$src" /tmp/train-libre-fdroid-source-{abi}
      - cd /tmp/train-libre-fdroid-source-{abi}
      - export PUB_CACHE=$PWD/.pub-cache
      - bash tool/fdroid/abi.sh {abi} "$flutter_bin"
      - cd ..
      - mv -T /tmp/train-libre-fdroid-source-{abi} "$src"
      - cd "$src"
    ndk: 28.2.13676358""")
print(rf"""
AutoUpdateMode: Version
UpdateCheckMode: Tags ^v[0-9]+\.[0-9]+\.[0-9]+$
VercodeOperation:
  - 10 * %c + 1
  - 10 * %c + 2
  - 10 * %c + 4
UpdateCheckData: pubspec.yaml|version:\s.+\+(\d+)|.|version:\s(.+)\+
CurrentVersion: {version}
CurrentVersionCode: {code}4""")
