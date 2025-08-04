import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:exam_guide/core/theme/app_theme.dart';

class BookRecommendationCard extends StatelessWidget {
  final String title;
  final String publisher;
  final String price;
  final int suitabilityScore;
  final double expectedNetIncrease;
  final String? imageUrl;

  const BookRecommendationCard({
    super.key,
    required this.title,
    required this.publisher,
    required this.price,
    required this.suitabilityScore,
    required this.expectedNetIncrease,
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180,
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Kitap Görseli
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: SizedBox(
              height: 100,
              width: double.infinity,
              child: imageUrl != null && imageUrl!.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: imageUrl!,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => const Center(
                        child: CircularProgressIndicator(),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: AppTheme.primaryColor.withValues(alpha: 0.2),
                        child: const Icon(
                          Icons.book,
                          color: AppTheme.primaryColor,
                          size: 40,
                        ),
                      ),
                    )
                  : Container(
                      color: AppTheme.primaryColor.withValues(alpha: 0.2),
                      child: const Icon(
                        Icons.book,
                        color: AppTheme.primaryColor,
                        size: 40,
                      ),
                    ),
            ),
          ),
          // Kitap Bilgileri
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTheme.bodyBoldStyle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  publisher,
                  style: AppTheme.captionStyle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      price,
                      style: AppTheme.bodyStyle.copyWith(
                        color: AppTheme.accentColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    _buildRatingStars(suitabilityScore),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Beklenen Net Artışı: +$expectedNetIncrease',
                  style: AppTheme.captionStyle.copyWith(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Uygunluk puanını yıldızlarla gösterme
  Widget _buildRatingStars(int score) {
    // 1-5 arası puan
    final normalizedScore = (score / 20).round().clamp(1, 5);
    
    return Row(
      children: List.generate(5, (index) {
        return Icon(
          index < normalizedScore ? Icons.star : Icons.star_border,
          color: AppTheme.accentColor,
          size: 14,
        );
      }),
    );
  }
}