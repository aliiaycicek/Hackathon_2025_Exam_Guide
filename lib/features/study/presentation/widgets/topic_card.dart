import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:exam_guide/core/theme/app_theme.dart';

class TopicCard extends StatelessWidget {
  final String subject;
  final String topic;
  final DateTime? lastStudied;
  final int totalQuestions;
  final int correctAnswers;
  final int wrongAnswers;
  final VoidCallback onTap;

  const TopicCard({
    super.key,
    required this.subject,
    required this.topic,
    this.lastStudied,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.wrongAnswers,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Başarı oranını hesapla
    final successRate = totalQuestions > 0
        ? (correctAnswers / totalQuestions * 100).round()
        : 0;
    
    // Başarı oranına göre renk belirle
    Color successColor;
    if (successRate >= 80) {
      successColor = Colors.green;
    } else if (successRate >= 60) {
      successColor = Colors.orange;
    } else {
      successColor = Colors.red;
    }

    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: AppTheme.cardColor,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Ders ve konu adı
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      subject,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                topic,
                style: AppTheme.subtitleStyle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              // Son çalışma tarihi
              if (lastStudied != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 16, color: AppTheme.secondaryTextColor),
                      const SizedBox(width: 4),
                      Text(
                        'Son çalışma: ${DateFormat('dd.MM.yyyy').format(lastStudied!)}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.secondaryTextColor,
                        ),
                      ),
                    ],
                  ),
                ),
              // İstatistikler
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Toplam soru
                  Row(
                    children: [
                      const Icon(Icons.question_answer_outlined, size: 16),
                      const SizedBox(width: 4),
                      Text('$totalQuestions soru'),
                    ],
                  ),
                  // Başarı oranı
                  Row(
                    children: [
                      Icon(Icons.check_circle_outline, size: 16, color: successColor),
                      const SizedBox(width: 4),
                      Text(
                        '%$successRate',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: successColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}