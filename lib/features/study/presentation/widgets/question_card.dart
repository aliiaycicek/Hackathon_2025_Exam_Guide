import 'package:flutter/material.dart';
import 'package:exam_guide/core/theme/app_theme.dart';

class QuestionCard extends StatelessWidget {
  final String questionText;
  final List<dynamic> options;
  final String? selectedOption;
  final String? correctOption;
  final String? explanation;
  final Function(String) onOptionSelected;

  const QuestionCard({
    super.key,
    required this.questionText,
    required this.options,
    this.selectedOption,
    this.correctOption,
    this.explanation,
    required this.onOptionSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isAnswered = selectedOption != null;

    return Card(
      margin: const EdgeInsets.all(16.0),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: AppTheme.cardColor,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Soru metni
            Text(
              questionText,
              style: AppTheme.subtitleStyle,
            ),
            const SizedBox(height: 24),
            
            // Seçenekler
            ...options.map((option) {
              final isSelected = option == selectedOption;
              final isCorrect = option == correctOption;
              
              // Seçenek rengi belirleme
              Color? optionColor;
              if (isAnswered) {
                if (option == correctOption) {
                  optionColor = Colors.green.shade100;
                } else if (isSelected && option != correctOption) {
                  optionColor = Colors.red.shade100;
                }
              } else if (isSelected) {
                optionColor = AppTheme.primaryColor.withValues(alpha: 0.1);
              }

              // Seçenek kenar rengi belirleme
              Color borderColor = Colors.transparent;
              if (isAnswered) {
                if (option == correctOption) {
                  borderColor = Colors.green;
                } else if (isSelected && option != correctOption) {
                  borderColor = Colors.red;
                }
              } else if (isSelected) {
                borderColor = AppTheme.primaryColor;
              }

              // Seçenek ikonu belirleme
              Widget? trailingIcon;
              if (isAnswered) {
                if (option == correctOption) {
                  trailingIcon = const Icon(Icons.check_circle, color: Colors.green);
                } else if (isSelected && option != correctOption) {
                  trailingIcon = const Icon(Icons.cancel, color: Colors.red);
                }
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: InkWell(
                  onTap: isAnswered ? null : () => onOptionSelected(option),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: optionColor ?? AppTheme.backgroundColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: borderColor,
                        width: 2,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            option,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              color: isAnswered && isSelected && !isCorrect
                                  ? Colors.red.shade800
                                  : null,
                            ),
                          ),
                        ),
                        if (trailingIcon != null) trailingIcon,
                      ],
                    ),
                  ),
                ),
              );
            }),
            
            // Açıklama (cevap verildikten sonra gösterilir)
            if (isAnswered && explanation != null && explanation!.isNotEmpty) ...{  
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),
              const Text(
                'Açıklama:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              Text(
                explanation!,
                style: const TextStyle(fontSize: 15),
              )
            }
          ],
        ),
      ),
    );
  }
}