import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';

class LabeledField extends StatelessWidget {
  final String label;
  final bool optional;
  final Widget child;

  const LabeledField({
    super.key,
    required this.label,
    required this.child,
    this.optional = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: c.text,
              ),
            ),
            if (optional) ...[
              const SizedBox(width: 6),
              Text(
                'необязательно',
                style: TextStyle(fontSize: 12, color: c.textSecondary),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}