import 'package:flutter/material.dart';
import 'package:ketabna/core/theme/app_spacing.dart';
import 'package:ketabna/core/theme/app_theme.dart';
import 'package:ketabna/core/utils/app_icons.dart';

/// Matches [ClubDetailScreen] detail header: status bar + 38px inset, 48px row, 12px below;
/// centered title (18 / w600 / onSurface), [AppTheme.surfaceColor] bar.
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
        padding: EdgeInsetsDirectional.only(
          top: topPad + belowStatusInset,
          start: AppSpacing.screenHorizontal,
          end: AppSpacing.screenHorizontal,
          bottom: bottomPad,
        ),
        child: SizedBox(
          height: rowHeight,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: IconButton(
                  icon: const Icon(AppIcons.back),
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: onBackPressed,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 48),
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: titleStyle,
                ),
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: trailing ??
                    const SizedBox(
                      width: 48,
                      height: 48,
                    ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
