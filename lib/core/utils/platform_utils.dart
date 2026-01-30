// Exposes isMobilePlatform: true only on Android/iOS, false on web and desktop.
import 'platform_utils_stub.dart'
    if (dart.library.io) 'platform_utils_io.dart' as impl;

bool get isMobilePlatform => impl.isMobilePlatform;
