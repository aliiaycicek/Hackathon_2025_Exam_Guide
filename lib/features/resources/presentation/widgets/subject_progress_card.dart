import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:exam_guide/core/theme/app_theme.dart';

class SubjectProgressCard extends StatelessWidget {
  final String subject;
  final double currentNet;
  final double targetNet;
  final DateTime lastUpdated;

  const SubjectProgressCard({
    super.key,
    required this.subject,
    required this.currentNet,
    required this.targetNet,
    required this.lastUpdated,
  });

  @override
  Widget build(BuildContext context) {
    // Yüzde hesaplama (0-1 arasında)
    final progress = targetNet > 0 ? (currentNet / targetNet).clamp(0.0, 1.0) : 0.0;
    final dateFormat = DateFormat('dd.MM.yyyy');
    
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
              Text(
                subject,
                style: AppTheme.bodyBoldStyle,
              ),
              Text(
                'Son Güncelleme: ${dateFormat.format(lastUpdated)}',
                style: AppTheme.captionStyle,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Mevcut Net: $currentNet',
                style: AppTheme.bodyStyle,
              ),
              Text(
                'Hedef Net: $targetNet',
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
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 8),
          // İlerleme yüzdesi
          Text(
            '%${(progress * 100).round()}',
            style: AppTheme.captionStyle.copyWith(
              color: AppTheme.primaryColor,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.end,
          ),
        ],
      ),
    );
  }
}