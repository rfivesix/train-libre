# Train Libre 1.8.1 · F-Droid review

Scope: com.rfivesix.trainlibre, base build 1008020. The local preview overlays
working files on 0279c61a. Do not submit a recipe pointing at that beta commit.
Regenerate from a public stable tag containing all release files.

## Review against the [inclusion policy](https://f-droid.org/en/docs/Inclusion_Policy/)

- Train Libre uses GPL-3.0-or-later. The local history goes back to October
  2025. Verify the public release, project ownership and maintenance history
  in the merge request. No matching metadata file was returned by the
  fdroiddata master lookup for this ID.
- The Android build uses Google Maven and Maven Central. Flutter is pinned.
  The source build verifies the SQLite amalgamation checksum. The F-Droid
  patch removes posthog_flutter and uses the no-op telemetry service.
  The package scan is a check for known signatures, not a license audit
  of every transitive artifact.
- THIRD_PARTY_NOTICES.md covers OpenExerciseDB, OpenSupplementDB, Inter
  and BLS. The app credits Open Food Facts under ODbL. Commit 0318b253
  records the custom timer sound. Confirm rights for the author portrait,
  branding and store graphics before submission. The website frame is
  outside the Android build.
- Core logging works without an account. Health Connect and AI integrations
  are optional. No APK installer or self-update path was found. Remote
  catalogs are data. The optional survey posts to PostHog EU on submission.
  No reviewer-provided service key is needed for local tracking.

## [Anti-Features](https://f-droid.org/en/docs/Anti-Features/)

- Proposed NonFreeNet for links to proprietary AI providers and the hosted
  survey. Users can configure another AI endpoint.
- Proposed Tracking for automatic catalog checks against GitHub. See
  BasisDataManager.checkForBasisDataUpdate and ExerciseCatalogRefreshService.
  These requests can reveal app use. The policy mentions automatic update
  checks, but classification of data-only checks needs maintainer review.
  The survey requires an explicit submission and analytics is disabled.
- The F-Droid patch removes usage statistics, telemetry deletion and internal
  device controls. The feedback form and voluntary survey remain available.
  Direct diagnostics submission requires opt-in and stays hidden. The settings
  change was verified with focused widget tests after the three APK builds.

## [Submission guide](https://f-droid.org/en/docs/Submitting_to_F-Droid_Quick_Start_Guide/)

F-Droid signs the unsigned outputs. No developer binaries or signing keys.
Use one build per ABI with suffixes 1, 2 and 4. The three Fastlane locales
include short and long descriptions and per-code notes. English and German
have seven screenshots each. Review the final tag with lint, rewritemeta,
checkupdates and a clean build without local overlays. Check the first
release manually on each supported architecture. Publishing and the final
policy decision remain with F-Droid.
