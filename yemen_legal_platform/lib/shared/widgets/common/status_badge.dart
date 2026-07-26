import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class StatusBadge extends StatelessWidget {
  final String label;
  final Color? color;
  final IconData? icon;
  final double fontSize;

  const StatusBadge({
    super.key,
    required this.label,
    this.color,
    this.icon,
    this.fontSize = 11,
  });

  const StatusBadge.green(this.label, {this.fontSize = 11})
      : color = AppTheme.emerald,
      icon = Icons.check_circle_rounded;

  const StatusBadge.amber(this.label, {this.fontSize = 11})
      : color = AppTheme.amber,
      icon = Icons.schedule_rounded;

  const StatusBadge.red(this.label, {this.fontSize = 11})
      : color = AppTheme.rose,
      icon = Icons.cancel_rounded;

  const StatusBadge.grey(this.label, {this.fontSize = 11})
      : color = Colors.grey,
      icon = Icons.remove_red_eye_rounded;

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppTheme.goldColor;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: c.withAlpha(20),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.withAlpha(60), width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: fontSize + 2, color: c),
            const SizedBox(width: 4),
          ],
          Text(label, style: TextStyle(fontSize: fontSize, color: c, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
