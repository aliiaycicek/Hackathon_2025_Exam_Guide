import 'package:flutter/material.dart';
import 'package:exam_guide/core/theme/app_theme.dart';

class TipCard extends StatelessWidget {
  final String title;
  final String content;
  final IconData icon;
  final Color color;

  const TipCard({
    super.key,
    required this.title,
    required this.content,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTheme.bodyBoldStyle.copyWith(color: color),
                ),
                const SizedBox(height: 4),
                Text(
                  content,
                  style: AppTheme.bodyStyle,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}