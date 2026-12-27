/// Native stubs — theme bridging is only used by the browser live demo.
bool isDemoLightThemeRequested() => false;
void registerDemoThemeBridge(void Function(bool isLight) onThemeChanged) {}
