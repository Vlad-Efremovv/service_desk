import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';

class IconButtonSquare extends StatelessWidget {
  final IconData icon;
  final String? tooltip;
  final VoidCallback onTap;
  final bool danger;

  const IconButtonSquare({
    super.key,
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final fg = danger ? c.danger : c.text;

    final btn = Material(
      color: c.card,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: c.border),
          ),
          child: Icon(icon, size: 18, color: fg),
        ),
      ),
    );

    if (tooltip == null) return btn;

    return Tooltip(
      message: tooltip!,
      child: btn,
    );
  }
}