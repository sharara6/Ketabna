import 'package:ketabna/core/constants/app_constants.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/features/clubs/domain/models/book_club_model.dart';
import 'package:share_plus/share_plus.dart';

/// Whether [userId] may share an invite link for [club].
bool canShareClubInvite(BookClub club, String? userId) {
  if (userId == null) return false;
  if (!club.isPrivate) return true;
  return club.creatorId == userId;
}

Future<void> shareClubInvite({
  required BookClub club,
  required AppStrings strings,
}) async {
  final link = AppConstants.clubInviteUrl(club.id);
  await SharePlus.instance.share(
    ShareParams(
      text: strings.clubInviteShareMessage(club.name, link),
      subject: strings.clubInviteShareSubject,
    ),
  );
}
