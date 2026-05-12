import 'package:flutter/material.dart';
import 'package:ketabna/core/theme/app_spacing.dart';
import 'package:ketabna/core/theme/app_theme.dart';

/// Matches [ClubDetailScreen] detail header: status bar + 38px inset, 48px row, 12px below;
/// RTL chevron, centered title (18 / w600 / onSurface), [AppTheme.surfaceColor] bar.
PreferredSizeWidget buildDetailScreenAppBar(
  BuildContext context, {
  required String title,
  VoidCallback? onBackPressed,
  Widget? trailing,
}) {
  final theme = Theme.of(context);
  final topPad = MediaQuery.paddingOf(context).top;
  const belowStatusInset = 38.0;
  const rowHeight = 48.0;
  const bottomPad = 12.0;
  final barHeight = topPad + belowStatusInset + rowHeight + bottomPad;

  final chevronBack = Directionality.of(context) == TextDirection.rtl
      ? Icons.chevron_right
      : Icons.chevron_left;

  final titleStyle = theme.textTheme.titleLarge?.copyWith(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: theme.colorScheme.onSurface,
    height: 1.2,
  );

  return PreferredSize(
    preferredSize: Size.fromHeight(barHeight),
    child: Material(
      color: AppTheme.surfaceColor,
      elevation: 0,
      shadowColor: Colors.transparent,
      child: Padding(
        padding: EdgeInsets.only(
          top: topPad + belowStatusInset,
          left: AppSpacing.screenHorizontal,
          right: AppSpacing.screenHorizontal,
          bottom: bottomPad,
        ),
        child: SizedBox(
          height: rowHeight,
          child: Row(
            children: [
              IconButton(
                icon: Icon(chevronBack),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: onBackPressed,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(
                  minWidth: 48,
                  minHeight: 48,
                ),
              ),
              Expanded(
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: titleStyle,
                ),
              ),
              trailing ??
                  const SizedBox(
                    width: 48,
                    height: 48,
                  ),
            ],
          ),
        ),
      ),
    ),
  );
}
