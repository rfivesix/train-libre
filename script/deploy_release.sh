#!/bin/bash
set -euo pipefail

# ==============================================================================
# Train Libre Automated Release Script (Android, iOS & GitHub)
# ==============================================================================

RELEASE_TEMP_DIR=$(mktemp -d /tmp/train-libre-release-XXXXXX)
CHANGELOG_TEMP_FILE="$RELEASE_TEMP_DIR/changelog.md"
FLUTTER_BUILD_LOG="$RELEASE_TEMP_DIR/flutter-build.log"
cleanup() {
  rm -rf "$RELEASE_TEMP_DIR"
}
trap cleanup EXIT

# Avoid reusing a long-lived Gradle daemon for release builds. Gradle may still
# start a single-use daemon when the build requires different JVM settings.
# Scope this setting to the script so Android Studio keeps its normal behavior.
run_flutter() {
  GRADLE_OPTS="-Dorg.gradle.daemon=false${GRADLE_OPTS:+ $GRADLE_OPTS}" flutter "$@"
}

# Retry known transient SQLite download and Gradle daemon connection failures.
# Retry only the failed build so Flutter can reuse downloaded native assets.
run_flutter_build() {
  local attempt=1 max_attempts=3 delay retry_reason
  local -a status

  while true; do
    if run_flutter "$@" 2>&1 | tee "$FLUTTER_BUILD_LOG"; then
      return 0
    else
      status=("${PIPESTATUS[@]}")
    fi

    if (( status[1] != 0 )); then
      return "${status[1]}"
    fi
    retry_reason=''
    if grep -Fq 'Could not connect to the Gradle daemon.' "$FLUTTER_BUILD_LOG"; then
      retry_reason='Gradle daemon connection failed'
    elif grep -Fq 'https://github.com/simolus3/sqlite3.dart/releases/download/' "$FLUTTER_BUILD_LOG" &&
      grep -Eq 'Unexpected response code: (408|429|500|502|503|504)([[:space:]]|$)' "$FLUTTER_BUILD_LOG"; then
      retry_reason='SQLite download failed temporarily'
    fi
    if (( attempt >= max_attempts )) || [ -z "$retry_reason" ]; then
      return "${status[0]}"
    fi

    delay=$((attempt * 5))
    printf '%s. Retrying flutter %s in %s seconds (%s/%s).\n' \
      "$retry_reason" "$*" "$delay" "$((attempt + 1))" "$max_attempts" >&2
    sleep "$delay"
    attempt=$((attempt + 1))
  done
}

# ------------------------------------------------------------------------------
# STEP 1: Version & Pre-Release Detection
# ------------------------------------------------------------------------------
echo "Detecting version from pubspec.yaml..."
VERSION_LINE=$(grep "^version:" pubspec.yaml)
if [ -z "$VERSION_LINE" ]; then
  echo "Error: version key not found in pubspec.yaml"
  exit 1
fi
FULL_VERSION=${VERSION_LINE#version: }
FULL_VERSION=$(echo "$FULL_VERSION" | xargs)
VERSION_NUMBER=${FULL_VERSION%+*}

echo "Active version: $VERSION_NUMBER"

# The build number advances independently. Reusing the marketing version
# would collide with an existing release even when the binary has a new build.
if [[ ! "$FULL_VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-[a-zA-Z0-9.-]+)?\+[0-9]+$ ]]; then
  echo "Error: Expected a version with a numeric build number, e.g. 1.8.0+1008011." >&2
  exit 1
fi
RELEASE_TAG="v$VERSION_NUMBER"
git check-ref-format "refs/tags/$RELEASE_TAG"
if git show-ref --verify --quiet "refs/tags/$RELEASE_TAG"; then
  echo "Error: Local tag $RELEASE_TAG exists. Choose a new version in pubspec.yaml." >&2
  exit 1
fi
REMOTE_TAG=$(git ls-remote --tags --refs origin "refs/tags/$RELEASE_TAG")
if [ -n "$REMOTE_TAG" ]; then
  echo "Error: Remote tag $RELEASE_TAG exists. Choose a new version in pubspec.yaml." >&2
  exit 1
fi
# Include draft releases without a tag. An auth/network error must stop the
# preflight, so don't interpret a failed API request as an available version.
RELEASES=$(gh api --paginate 'repos/{owner}/{repo}/releases?per_page=100' --jq '.[].tag_name')
if grep -Fxq "$RELEASE_TAG" <<< "$RELEASES"; then
  echo "Error: GitHub release $RELEASE_TAG exists. Choose a new version in pubspec.yaml." >&2
  exit 1
fi

if [[ "$VERSION_NUMBER" =~ [a-zA-Z] ]]; then
  IS_PRERELEASE=true
  echo "Pre-release version detected."
else
  IS_PRERELEASE=false
  echo "Production/stable version detected."
fi

# Sanitize version string for iOS (Apple rejects pre-release suffixes like -alpha.xx or -beta.xx)
IOS_BUILD_NAME="${VERSION_NUMBER%%-*}"
echo "iOS build version (cleaned): $IOS_BUILD_NAME"

# Apple rejects a submission after upload when a privacy manifest contains an
# unknown Required Reason API code. Build 1003004 exposed the easy-to-miss
# C61E.1/C617.1 typo, so fail locally before spending time on release artifacts.
echo "Validating Apple privacy manifests..."
for PRIVACY_MANIFEST in \
  ios/Runner/PrivacyInfo.xcprivacy \
  macos/Runner/PrivacyInfo.xcprivacy; do
  plutil -lint "$PRIVACY_MANIFEST"
  if grep -q '<string>C61E\.1</string>' "$PRIVACY_MANIFEST"; then
    echo "Error: $PRIVACY_MANIFEST contains invalid reason code C61E.1; use C617.1."
    exit 1
  fi
done

# ------------------------------------------------------------------------------
# STEP 1b: User-Facing Release Notes Preflight
# ------------------------------------------------------------------------------
# Regenerate derived release-note files first, then verify that every source
# locale has a section for this version. The Markdown remains the source of
# truth; a missing translation is intentionally a release-stopping error.
echo "Checking user-facing release notes for $VERSION_NUMBER..."
python3 script/build_whats_new.py --write --sync-store
python3 script/build_whats_new.py --check

# ------------------------------------------------------------------------------
# STEP 2: Branch Verification & PR Automation
# ------------------------------------------------------------------------------
CURRENT_BRANCH=$(git branch --show-current)
if [ -z "$CURRENT_BRANCH" ]; then
  CURRENT_BRANCH=$(git rev-parse --abbrev-ref HEAD)
fi

echo "Current branch: $CURRENT_BRANCH"

if [ "$CURRENT_BRANCH" != "main" ]; then
  echo "Branch is not main. Ensuring all work is committed..."
  if [ -n "$(git status --porcelain)" ]; then
    echo "Found uncommitted changes. Staging and committing..."
    git add .
    git commit -m "chore: pre-release changes commit"
  else
    echo "Clean working directory."
  fi

  echo "Pushing $CURRENT_BRANCH to origin..."
  git push origin "$CURRENT_BRANCH"

  # Only trigger PR creation for actual production/stable releases!
  if [ "$IS_PRERELEASE" = "false" ]; then
    echo "Stable version detected. Opening Pull Request into main..."
    gh pr create --base main --title "Merge release $VERSION_NUMBER into main" --body "Automated release synchronization split." || echo "Pull request creation skipped (may already exist)."
  else
    echo "Pre-release version (Alpha/Beta) detected. Skipping Pull Request creation."
  fi
fi

# ------------------------------------------------------------------------------
# STEP 3: Clean & Generate All Release Artifacts with the Next Build Number
# ------------------------------------------------------------------------------
echo "Running core build preparation pipeline..."
run_flutter clean

OLD_BUILD_NUMBER=${FULL_VERSION#*+}
NEW_BUILD_NUMBER=$((10#$OLD_BUILD_NUMBER + 1))

echo "Preparing the next build number: $OLD_BUILD_NUMBER -> $NEW_BUILD_NUMBER"

run_flutter pub get
run_flutter gen-l10n

echo "Updating iOS deployment target to 14.0 in project..."
sed -i '' 's/IPHONEOS_DEPLOYMENT_TARGET = 13.0/IPHONEOS_DEPLOYMENT_TARGET = 14.0/g' ios/Runner.xcodeproj/project.pbxproj

echo "Building Android Production Release Artifacts (Build: $NEW_BUILD_NUMBER)..."
run_flutter_build build appbundle --release --build-number="$NEW_BUILD_NUMBER"
run_flutter_build build apk --release --split-per-abi --build-number="$NEW_BUILD_NUMBER"
run_flutter_build build apk --release --build-number="$NEW_BUILD_NUMBER"

# Freshly prepare l10n and CocoaPods infrastructure before building iOS.
# The updated Podfile enforces iOS 14.0 deployment target across all targets (including Swift packages).
echo "Regenerating iOS configuration with correct 14.0 deployment target (Version: $IOS_BUILD_NAME)..."
run_flutter build ios --config-only --build-name="$IOS_BUILD_NAME" --build-number="$NEW_BUILD_NUMBER"

echo "Building iOS Production Release Artifact (IPA) (Build: $NEW_BUILD_NUMBER, Version: $IOS_BUILD_NAME)..."
run_flutter_build build ipa --release --build-name="$IOS_BUILD_NAME" --build-number="$NEW_BUILD_NUMBER"

echo "Saving build number $NEW_BUILD_NUMBER in pubspec.yaml..."
sed -i '' "s/^version: .*/version: $VERSION_NUMBER+$NEW_BUILD_NUMBER/" pubspec.yaml

# ------------------------------------------------------------------------------
# STEP 4: Changelog Extraction
# ------------------------------------------------------------------------------
echo "Extracting release notes from CHANGELOG.md..."
awk -v ver="$VERSION_NUMBER" '
  BEGIN { found=0; target1="## [" ver "]"; target2="## " ver }
  (index($0, target1) == 1 || index($0, target2) == 1) { found=1; next }
  found && index($0, "## ") == 1 { found=0; exit }
  found { print }
' CHANGELOG.md > "$CHANGELOG_TEMP_FILE"

if [ ! -s "$CHANGELOG_TEMP_FILE" ]; then
  echo "Warning: No section found for version $VERSION_NUMBER in CHANGELOG.md"
  echo "Release v$VERSION_NUMBER. Please see CHANGELOG.md for detailed changes." > "$CHANGELOG_TEMP_FILE"
fi

# ------------------------------------------------------------------------------
# STEP 5: Git Tagging & Local Commit
# ------------------------------------------------------------------------------
echo "Staging release files..."
git add pubspec.yaml CHANGELOG.md ios/Runner.xcodeproj/project.pbxproj

if [ -n "$(git status --porcelain pubspec.yaml CHANGELOG.md ios/Runner.xcodeproj/project.pbxproj)" ]; then
  echo "Committing release version changes..."
  git commit -m "chore: release v$VERSION_NUMBER"
else
  echo "No changes to commit for release."
fi

git tag -a "v$VERSION_NUMBER" -m "Release v$VERSION_NUMBER"
git push origin "$CURRENT_BRANCH"
git push origin "refs/tags/$RELEASE_TAG"

# ------------------------------------------------------------------------------
# STEP 6: GitHub Release & Asset Upload
# ------------------------------------------------------------------------------
echo "Generating GitHub Release Container as Draft..."
if [ "$IS_PRERELEASE" = "true" ]; then
  gh release create "v$VERSION_NUMBER" \
    --draft --verify-tag \
    --title "Release v$VERSION_NUMBER" \
    --notes-file "$CHANGELOG_TEMP_FILE" \
    --prerelease
else
  gh release create "v$VERSION_NUMBER" \
    --draft --verify-tag \
    --title "Release v$VERSION_NUMBER" \
    --notes-file "$CHANGELOG_TEMP_FILE"
fi

echo "Uploading Android Binaries to GitHub Release..."
gh release upload "v$VERSION_NUMBER" build/app/outputs/bundle/release/app-release.aab
gh release upload "v$VERSION_NUMBER" build/app/outputs/flutter-apk/app-release.apk
for apk in build/app/outputs/flutter-apk/app-*-release.apk; do
  gh release upload "v$VERSION_NUMBER" "$apk"
done

echo "Publishing GitHub Release (undrafting)..."
gh release edit "v$VERSION_NUMBER" --draft=false

# ------------------------------------------------------------------------------
# STEP 7: Trigger Xcode Upload Pipeline via Fastlane
# ------------------------------------------------------------------------------
echo "Triggering Fastlane for iOS Deployment..."
cd ios
bundle exec fastlane upload_beta
cd ..

echo "=============================================================================="
echo "SUCCESS: Version v$VERSION_NUMBER deployed to GitHub (with Android Assets) & TestFlight!"
echo "=============================================================================="
