// For Android/iOS: enable Firestore persistence on phone only.
import 'dart:io';

bool get isMobilePlatform => Platform.isAndroid || Platform.isIOS;
