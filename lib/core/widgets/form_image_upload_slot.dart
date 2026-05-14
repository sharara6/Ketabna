import 'package:flutter/material.dart';

/// Dashed rounded-rect border for [FormImageUploadSlot].
class _DashedRRectBorderPainter extends CustomPainter {
  _DashedRRectBorderPainter({
    required this.color,
    required this.borderRadius,
  });

  static const double _strokeWidth = 1.5;
  static const double _dashLength = 6;
  static const double _gapLength = 4;

  final Color color;
  final double borderRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final inset = _strokeWidth / 2;
    final rect = Rect.fromLTWH(
      inset,
      inset,
      size.width - _strokeWidth,
      size.height - _strokeWidth,
    );
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(borderRadius));
    final path = Path()..addRRect(rrect);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth;

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = (distance + _dashLength).clamp(0.0, metric.length);
        if (end <= distance) break;
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance = end + _gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRRectBorderPainter oldDelegate) {
    return color != oldDelegate.color ||
        borderRadius != oldDelegate.borderRadius;
  }
}

/// Shared empty / filled image picker: dashed border, [Icons.add] when empty, no caption inside.
class FormImageUploadSlot extends StatelessWidget {
  const FormImageUploadSlot({
    super.key,
    this.width = 160,
    this.height = 240,
    this.borderRadius = 12,
    required this.onTap,
    this.enabled = true,
    this.image,
  });

  static const double defaultWidth = 160;
  static const double defaultHeight = 240;

  final double width;
  final double height;
  final double borderRadius;
  final VoidCallback? onTap;
  final bool enabled;
  /// Fills the slot (e.g. [Image.file], [CachedNetworkImage]). When null, shows [Icons.add] only.
  final Widget? image;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final borderColor = scheme.outline.withValues(alpha: 0.65);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(borderRadius),
        child: SizedBox(
          width: width,
          height: height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(borderRadius),
                child: ColoredBox(
                  color: scheme.surfaceContainerHighest,
                  child: image != null
                      ? FittedBox(
                          fit: BoxFit.cover,
                          clipBehavior: Clip.hardEdge,
                          child: image!,
                        )
                      : Center(
                          child: Icon(
                            Icons.add,
                            size: 44,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                ),
              ),
              IgnorePointer(
                child: CustomPaint(
                  painter: _DashedRRectBorderPainter(
                    color: borderColor,
                    borderRadius: borderRadius,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
