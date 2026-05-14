import 'dart:ui' show Color;

/// Discussion / thread UI icons ([android/app/assets]).
abstract class DiscussionAssets {
  static const String reply = 'android/app/assets/reply.svg';
  static const String delete = 'android/app/assets/delete.svg';
  /// Original filename includes a suffix.
  static const String comment = 'android/app/assets/comment (1).svg';
}

/// Discussion thread UI colors.
abstract class DiscussionUi {
  static const Color deleteColor = Color(0xFFE73838);
  /// Reply count row (icon + label).
  static const Color replyRowColor = Color(0xFF8B8B8B);
}
