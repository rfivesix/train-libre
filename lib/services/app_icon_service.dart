import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../theme/app_icon_choice.dart';

/// Outcome of requesting a platform launcher icon update.
enum AppIconApplyStatus { applied, unchanged, unsupported, failed }

/// Platform bridge abstraction for querying and switching launcher icons.
abstract interface class AppIconPlatformBridge {
  Future<bool> isSupported();
  Future<String?> getCurrentIcon();
  Future<bool> setIcon(String? iconName);
}

/// Default [MethodChannel] implementation targeting `trainlibre.app/icon` on
/// iOS and Android.
class MethodChannelAppIconBridge implements AppIconPlatformBridge {
  MethodChannelAppIconBridge({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(channelName);

  static const String channelName = 'trainlibre.app/icon';

  final MethodChannel _channel;

  bool get _isSupportedPlatform =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.android);

  @override
  Future<bool> isSupported() async {
    if (!_isSupportedPlatform) return false;
    final supported = await _channel.invokeMethod<bool>('isSupported');
    return supported ?? false;
  }

  @override
  Future<String?> getCurrentIcon() async {
    if (!_isSupportedPlatform) return null;
    return _channel.invokeMethod<String?>('getCurrentIcon');
  }

  @override
  Future<bool> setIcon(String? iconName) async {
    if (!_isSupportedPlatform) return false;
    final updated = await _channel.invokeMethod<bool>('setIcon', {
      'iconName': iconName,
    });
    return updated ?? false;
  }
}

/// Coordinates native app icon switching on iOS and Android.
class AppIconService {
  AppIconService({AppIconPlatformBridge? bridge})
    : _bridge = bridge ?? MethodChannelAppIconBridge();

  static final AppIconService instance = AppIconService();

  final AppIconPlatformBridge _bridge;

  /// Whether the current platform supports runtime app icon switching.
  Future<bool> isSupported() async {
    try {
      return await _bridge.isSupported();
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  /// Reads the currently active native launcher icon variant, or `null` when
  /// unavailable/unrecognized.
  Future<AppIconVariant?> getCurrentIcon() async {
    try {
      final iconName = await _bridge.getCurrentIcon();
      return appIconVariantFromNativeName(iconName);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  /// Applies [variant] as the native launcher icon.
  Future<AppIconApplyStatus> applyVariant(AppIconVariant variant) async {
    try {
      final applied = await _bridge.setIcon(variant.nativeIconName);
      return applied ? AppIconApplyStatus.applied : AppIconApplyStatus.failed;
    } on MissingPluginException {
      return AppIconApplyStatus.unsupported;
    } on PlatformException catch (error) {
      if (error.code == 'unsupported') {
        return AppIconApplyStatus.unsupported;
      }
      return AppIconApplyStatus.failed;
    }
  }
}
