import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:exam_guide/core/constants/app_constants.dart';
import 'package:exam_guide/core/theme/app_theme.dart';
import 'package:exam_guide/features/resources/presentation/bloc/resources_bloc.dart';
import 'package:exam_guide/features/resources/presentation/bloc/resources_event.dart';
import 'package:exam_guide/features/resources/presentation/bloc/resources_state.dart';
import 'package:exam_guide/features/resources/presentation/widgets/book_recommendation_card.dart';
import 'package:exam_guide/features/resources/presentation/widgets/subject_progress_card.dart';
import 'package:exam_guide/features/resources/presentation/widgets/tip_card.dart';

class ResourcesScreen extends StatefulWidget {
  const ResourcesScreen({super.key});

  @override
  State<ResourcesScreen> createState() => _ResourcesScreenState();
}

class _ResourcesScreenState extends State<ResourcesScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ResourcesBloc>().add(LoadResourcesData());
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ResourcesBloc(),
      child: BlocBuilder<ResourcesBloc, ResourcesState>(
        builder: (context, state) {
          if (state is ResourcesLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is ResourcesLoaded) {
            return _buildResourcesContent(context, state);
          } else if (state is ResourcesError) {
            return Center(child: Text('Hata: ${state.message}'));
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }

  Widget _buildResourcesContent(BuildContext context, ResourcesLoaded state) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Başlık
            const Text(
              'Kaynaklar',
              style: AppTheme.headingStyle,
            ),
            const SizedBox(height: 24),
            
            // Günün Motivasyonu & İpucu
            TipCard(
              title: 'Günün Motivasyonu',
              content: state.motivationalQuote,
              icon: Icons.lightbulb_outline,
              color: AppTheme.accentColor,
            ),
            const SizedBox(height: 12),
            TipCard(
              title: 'Çalışma İpucu',
              content: state.studyTip,
              icon: Icons.tips_and_updates_outlined,
              color: AppTheme.primaryColor,
            ),
            const SizedBox(height: 24),
            
            // Ders İlerlemen
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Ders İlerlemen',
                  style: AppTheme.subheadingStyle,
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    // state'in ResourcesLoaded olduğundan emin ol
                    final currentState = context.read<ResourcesBloc>().state;
                    if (currentState is ResourcesLoaded) {
                      _showAddProgressBottomSheet(context, currentState);
                    }
                  },
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Yeni İlerleme Ekle'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Ders İlerleme Kartları
            if (state.subjectProgress.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    'Henüz ders ilerleme kaydınız bulunmuyor. Yeni ilerleme ekleyin.',
                    textAlign: TextAlign.center,
                    style: AppTheme.bodyStyle,
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: state.subjectProgress.length,
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final progress = state.subjectProgress[index];
                  return SubjectProgressCard(
                    subject: progress['subject'],
                    currentNet: progress['current_net'].toDouble(),
                    targetNet: progress['target_net'].toDouble(),
                    lastUpdated: DateTime.parse(progress['updated_at']),
                  );
                },
              ),
            const SizedBox(height: 24),
            
            // AI Kitap Önerileri
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'AI Kitap Önerileri',
                  style: AppTheme.subheadingStyle,
                ),
                IconButton(
                  onPressed: () {
                    context.read<ResourcesBloc>().add(LoadBookRecommendations());
                  },
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Önerileri Yenile',
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Kitap Önerileri
            if (state.isLoadingRecommendations)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (state.bookRecommendations.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    'Kitap önerileri yüklenirken bir hata oluştu. Lütfen tekrar deneyin.',
                    textAlign: TextAlign.center,
                    style: AppTheme.bodyStyle,
                  ),
                ),
              )
            else
              SizedBox(
                height: 220,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: state.bookRecommendations.length,
                  itemBuilder: (context, index) {
                    final book = state.bookRecommendations[index];
                    return Padding(
                      padding: const EdgeInsets.only(right: 16.0),
                      child: BookRecommendationCard(
                        title: book['title'],
                        publisher: book['publisher'],
                        price: book['price'],
                        suitabilityScore: book['suitability_score'],
                        expectedNetIncrease: book['expected_net_increase'],
                        imageUrl: book['image_url'],
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  // İlerleme Ekleme Bottom Sheet
  void _showAddProgressBottomSheet(BuildContext context, ResourcesLoaded state) {
    // Kullanıcının sınav türüne ve alanına göre ders listesini belirle
    List<String> userSubjects = [];
    if (state.userExamType == 'YKS') {
      userSubjects.addAll(AppConstants.tybSubjects);
      if (state.userAytField != null && AppConstants.aytSubjects.containsKey(state.userAytField)) {
        userSubjects.addAll(AppConstants.aytSubjects[state.userAytField]!);
      }
    } else {
      // Diğer sınav türleri için genel dersler (varsa)
      // Şimdilik YKS'ye odaklanıyoruz
    }

    if (userSubjects.isEmpty) {
      // Eğer gösterilecek ders yoksa, kullanıcıya bilgi ver
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen profil ayarlarınızdan sınav türünüzü ve alanınızı kontrol edin.')),
      );
      return;
    }

    String selectedSubject = userSubjects.first;
    double currentNet = 0.0;
    double targetNet = 0.0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.backgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 24,
            right: 24,
            top: 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Yeni İlerleme Ekle',
                style: AppTheme.subheadingStyle,
              ),
              const SizedBox(height: 24),
              // Ders Seçimi
              DropdownButtonFormField<String>(
                value: selectedSubject,
                decoration: const InputDecoration(
                  labelText: 'Ders',
                  border: OutlineInputBorder(),
                ),
                items: userSubjects
                    .map((subject) => DropdownMenuItem(
                          value: subject,
                          child: Text(subject),
                        ))
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    selectedSubject = value;
                  }
                },
              ),
              const SizedBox(height: 16),
              // Mevcut Net
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Mevcut Net',
                  border: OutlineInputBorder(),
                  suffixText: 'net',
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  currentNet = double.tryParse(value) ?? 0.0;
                },
              ),
              const SizedBox(height: 16),
              // Hedef Net
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Hedef Net',
                  border: OutlineInputBorder(),
                  suffixText: 'net',
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  targetNet = double.tryParse(value) ?? 0.0;
                },
              ),
              const SizedBox(height: 24),
              // Kaydet Butonu
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    // BLoC'a ilerleme ekleme olayını gönder
                    context.read<ResourcesBloc>().add(
                          AddSubjectProgress(
                            subject: selectedSubject,
                            currentNet: currentNet,
                            targetNet: targetNet,
                          ),
                        );
                    Navigator.pop(context);
                  },
                  child: const Text('Kaydet'),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }
}