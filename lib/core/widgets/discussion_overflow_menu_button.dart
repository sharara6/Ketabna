import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:ketabna/core/constants/discussion_assets.dart';
import 'package:ketabna/core/l10n/app_strings.dart';

/// Three-dot overflow with a single destructive **Delete** row (asset icon + #E73838).
class DiscussionOverflowMenuButton extends StatelessWidget {
  const DiscussionOverflowMenuButton({
    super.key,
    required this.t,
    required this.onDeleteChosen,
  });

  final AppStrings t;
  final Future<void> Function() onDeleteChosen;

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return PopupMenuButton<String>(
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(
        minWidth: 48,
        minHeight: 48,
      ),
      tooltip: t.delete,
      icon: Icon(Icons.more_horiz, color: onSurface),
      onSelected: (value) async {
        if (value == 'delete') await onDeleteChosen();
      },
      itemBuilder: (context) => [
        PopupMenuItem<String>(
          value: 'delete',
          child: Row(
            children: [
              SvgPicture.asset(
                DiscussionAssets.delete,
                width: 20,
                height: 20,
                colorFilter: const ColorFilter.mode(
                  DiscussionUi.deleteColor,
                  BlendMode.srcIn,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                t.delete,
                style: const TextStyle(
                  color: DiscussionUi.deleteColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
