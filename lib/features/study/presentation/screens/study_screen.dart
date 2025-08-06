import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:exam_guide/core/theme/app_theme.dart';
import 'package:exam_guide/features/study/presentation/bloc/study_bloc.dart';
import 'package:exam_guide/features/study/presentation/bloc/study_event.dart';
import 'package:exam_guide/features/study/presentation/bloc/study_state.dart';
import 'package:exam_guide/features/study/presentation/screens/topic_study_screen.dart';
import 'package:exam_guide/features/study/presentation/widgets/subject_filter_chip.dart';
import 'package:exam_guide/features/study/presentation/widgets/topic_card.dart';

class StudyScreen extends StatefulWidget {
  const StudyScreen({super.key});

  @override
  State<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends State<StudyScreen> {
  String _selectedSubject = 'Tümü';

  @override
  void initState() {
    super.initState();
    context.read<StudyBloc>().add(const LoadTopics());
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StudyBloc, StudyState>(
      builder: (context, state) {
        if (state is StudyLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is TopicsLoaded) {
          return _buildStudyContent(context, state);
        } else if (state is StudyError) {
          return Center(child: Text('Hata: ${state.message}'));
        }
        return const Center(child: CircularProgressIndicator());
      },
    );
  }

  Widget _buildStudyContent(BuildContext context, TopicsLoaded state) {
    // Seçilen derse göre konuları filtrele
    final filteredTopics = _selectedSubject == 'Tümü'
        ? state.topics
        : state.topics.where((topic) => topic['subject'] == _selectedSubject).toList();

    // Konulardan ders listesini çıkar
    final subjects = state.topics.map((t) => t['subject'] as String).toSet().toList();

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Başlık
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Çalışma',
                  style: AppTheme.headingStyle,
                ),
                IconButton(
                  onPressed: () {
                    context.read<StudyBloc>().add(const LoadTopics());
                  },
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Yenile',
                ),
              ],
            ),
          ),
          
          // Ders filtreleri
          SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                // Tümü filtresi
                SubjectFilterChip(
                  label: 'Tümü',
                  isSelected: _selectedSubject == 'Tümü',
                  onSelected: (selected) {
                    setState(() {
                      _selectedSubject = 'Tümü';
                    });
                  },
                ),
                // Diğer ders filtreleri
                ...subjects.map((subject) {
                  return SubjectFilterChip(
                    label: subject,
                    isSelected: _selectedSubject == subject,
                    onSelected: (selected) {
                      setState(() {
                        _selectedSubject = subject;
                      });
                    },
                  );
                }),
              ],
            ),
          ),
          
          // Konu kartları
          Expanded(
            child: filteredTopics.isEmpty
                ? const Center(
                    child: Text(
                      'Bu ders için henüz çalışma kaydınız bulunmuyor.',
                      style: AppTheme.bodyStyle,
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredTopics.length,
                    itemBuilder: (context, index) {
                      final topic = filteredTopics[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: TopicCard(
                          subject: topic['subject'],
                          topic: topic['topic'],
                          lastStudied: topic['last_studied'] != null
                              ? DateTime.parse(topic['last_studied'])
                              : null,
                          totalQuestions: topic['total_questions'],
                          correctAnswers: topic['correct_answers'],
                          wrongAnswers: topic['wrong_answers'],
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => TopicStudyScreen(
                                  subject: topic['subject'],
                                  topic: topic['topic'],
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}