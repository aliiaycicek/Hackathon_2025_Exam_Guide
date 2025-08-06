import 'package:flutter/material.dart';
import 'package:exam_guide/core/theme/app_theme.dart';

class SubjectProgressCard extends StatelessWidget {
  final String subject;
  final double progress;
  final Function(double) onUpdateProgress;

  const SubjectProgressCard({
    super.key,
    required this.subject,
    required this.progress,
    required this.onUpdateProgress,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              subject,
              style: AppTheme.titleStyle.copyWith(fontSize: 18),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(
                    value: progress / 100,
                    backgroundColor: Colors.grey[200],
                    valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
                    minHeight: 10,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '${progress.toInt()}%',
                  style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildProgressButton(context, -10, 'Azalt'),
                _buildProgressButton(context, 10, 'Artır'),
                _buildProgressButton(context, 100, 'Tamamla'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressButton(BuildContext context, int change, String label) {
    return ElevatedButton(
      onPressed: () {
        double newProgress = progress + change;
        // Sınırları kontrol et
        if (newProgress < 0) newProgress = 0;
        if (newProgress > 100) newProgress = 100;
        onUpdateProgress(newProgress);
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: _getButtonColor(change),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: Text(label, style: const TextStyle(color: Colors.white)),
    );
  }

  Color _getButtonColor(int change) {
    if (change < 0) return Colors.red;
    if (change == 100) return Colors.green;
    return AppTheme.primaryColor;
  }
}