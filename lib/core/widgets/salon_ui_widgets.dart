import 'package:flutter/material.dart';

import '../../data/models/appointment.dart';
import '../l10n/app_strings.dart';
import '../theme/app_theme.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.status,
    required this.strings,
    this.compact = false,
  });

  final AppointmentStatus status;
  final AppStrings strings;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.statusColor(status, Theme.of(context).brightness);
    final isLive = status == AppointmentStatus.inProgress;
    final k = context.k;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 8,
        vertical: compact ? 2 : 3.5,
      ),
      decoration: BoxDecoration(
        color: isLive ? k.signal : color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(2),
        border: Border.all(
          color: isLive ? k.signal : color.withValues(alpha: 0.45),
          width: 1,
        ),
      ),
      child: Text(
        strings.statusLabel(status).toUpperCase(),
        style: KineticText.mono(
          color: isLive ? k.onSignal : color,
          size: compact ? 9.5 : 10.5,
          weight: FontWeight.w800,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class StylistAvatar extends StatelessWidget {
  const StylistAvatar({
    super.key,
    required this.initials,
    required this.color,
    this.radius = 20,
    this.showBorder = false,
  });

  final String initials;
  final Color color;
  final double radius;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        color: showBorder ? color : color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(3),
        border: Border.all(
          color: showBorder ? k.line : color,
          width: 1.5,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: KineticText.mono(
          color: showBorder ? Colors.white : color,
          weight: FontWeight.w900,
          size: radius * 0.68,
        ),
      ),
    );
  }
}

class EmptyStateCard extends StatelessWidget {
  const EmptyStateCard({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Container(
          padding: const EdgeInsets.all(24),
          constraints: const BoxConstraints(maxWidth: 380),
          decoration: BoxDecoration(
            color: k.panel,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: k.softLine, width: 1.5),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: k.bg,
                  borderRadius: BorderRadius.circular(3),
                  border: Border.all(color: k.line, width: 1.5),
                ),
                child: Icon(icon, size: 22, color: k.signal),
              ),
              const SizedBox(height: 14),
              Text(
                title.toUpperCase(),
                textAlign: TextAlign.center,
                style: KineticText.mono(
                  size: 13.5,
                  weight: FontWeight.w800,
                  color: k.ink,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 6),
                Text(
                  subtitle!,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12.5, color: k.muted),
                ),
              ],
              if (action != null) ...[
                const SizedBox(height: 16),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class MetricTile extends StatelessWidget {
  const MetricTile({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.accent,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    final tint = accent ?? k.signal;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: k.panel,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: k.softLine, width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: tint.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(3),
              border: Border.all(color: tint.withValues(alpha: 0.5)),
            ),
            child: Icon(icon, size: 17, color: tint),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: KineticText.mono(
                    size: 16,
                    weight: FontWeight.w900,
                    color: k.ink,
                  ),
                ),
                Text(
                  label.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: KineticText.mono(
                    size: 10,
                    weight: FontWeight.w700,
                    color: k.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Sharp dashed border container for KINETIC MONO free-gap slots.
class KineticDashedBox extends StatelessWidget {
  const KineticDashedBox({
    super.key,
    required this.color,
    required this.child,
    this.fillColor,
    this.onTap,
  });

  final Color color;
  final Color? fillColor;
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedRectPainter(color: color),
      child: Material(
        color: fillColor ?? color.withValues(alpha: 0.07),
        child: InkWell(
          onTap: onTap,
          child: child,
        ),
      ),
    );
  }
}

class _DashedRectPainter extends CustomPainter {
  _DashedRectPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    const dash = 6.0;
    const gap = 4.0;

    void drawDashedLine(Offset start, Offset end) {
      final total = (end - start).distance;
      final dir = (end - start) / total;
      double pos = 0;
      while (pos < total) {
        final next = (pos + dash).clamp(0.0, total);
        canvas.drawLine(start + dir * pos, start + dir * next, paint);
        pos += dash + gap;
      }
    }

    drawDashedLine(Offset.zero, Offset(size.width, 0));
    drawDashedLine(Offset(size.width, 0), Offset(size.width, size.height));
    drawDashedLine(Offset(size.width, size.height), Offset(0, size.height));
    drawDashedLine(Offset(0, size.height), Offset.zero);
  }

  @override
  bool shouldRepaint(covariant _DashedRectPainter oldDelegate) =>
      oldDelegate.color != color;
}
