// Only used by the browser target. Present iOS controls without probing a host OS.
export 'dart:io' hide Platform;
class Platform {
 static const isIOS = true;
 static const isAndroid = false;
 static const isMacOS = false;
 static const operatingSystem = 'web';
 static const operatingSystemVersion = 'web';
 static const environment = <String,String>{};
 static const localeName = 'en_US';
}
