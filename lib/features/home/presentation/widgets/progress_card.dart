import 'package:flutter/material.dart';
import 'package:exam_guide/core/theme/app_theme.dart';

class ProgressCard extends StatelessWidget {
  final String title;
  final double current;
  final double target;
  final String unit;
  final Color color;

  const ProgressCard({
    super.key,
    required this.title,
    required this.current,
    required this.target,
    required this.unit,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    // Yüzde hesaplama (0-1 arasında)
    final progress = target > 0 ? (current / target).clamp(0.0, 1.0) : 0.0;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: AppTheme.bodyBoldStyle),
              Text(
                '$current/$target $unit',
                style: AppTheme.bodyStyle,
              ),
            ],
          ),
          const SizedBox(height: 12),
          // İlerleme çubuğu
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: AppTheme.disabledColor,
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }
}