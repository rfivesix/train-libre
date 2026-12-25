import 'dart:js_interop';

@JS('__trainLibreSetTheme')
external set _demoThemeHandler(JSFunction? handler);

@JS('__trainLibreTheme')
external JSString? get _currentDemoTheme;

/// Returns whether the host page has already requested light mode before
/// Flutter finished booting (via URL query param or early `postMessage`).
bool isDemoLightThemeRequested() => _currentDemoTheme?.toDart == 'light';

/// Registers a JS bridge called by `web/demo.js` when the host page toggles
/// Light/Dark mode in the live demo toolbar, switching the running Flutter
/// app's theme immediately without reloading the iframe.
void registerDemoThemeBridge(void Function(bool isLight) onThemeChanged) {
  _demoThemeHandler = ((JSString theme) {
    onThemeChanged(theme.toDart == 'light');
  }).toJS;
  final buffered = _currentDemoTheme?.toDart;
  if (buffered != null) {
    onThemeChanged(buffered == 'light');
  }
}
