import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:exam_guide/core/theme/app_theme.dart';
import 'package:exam_guide/features/study/presentation/bloc/study_bloc.dart';
import 'package:exam_guide/features/study/presentation/bloc/study_event.dart';
import 'package:exam_guide/features/study/presentation/bloc/study_state.dart';
import 'package:exam_guide/features/study/presentation/widgets/question_card.dart';

class TopicStudyScreen extends StatefulWidget {
  final String subject;
  final String topic;

  const TopicStudyScreen({
    super.key,
    required this.subject,
    required this.topic,
  });

  @override
  State<TopicStudyScreen> createState() => _TopicStudyScreenState();
}

class _TopicStudyScreenState extends State<TopicStudyScreen> {
  final PageController _pageController = PageController();
  int _currentQuestionIndex = 0;
  List<Map<String, dynamic>> _questions = [];
  bool _isLoading = true;
  bool _isSubmitting = false;
  int _correctAnswers = 0;
  int _wrongAnswers = 0;
  bool _isStudyCompleted = false;
  Duration _studyDuration = Duration.zero;
  DateTime? _startTime;

  @override
  void initState() {
    super.initState();
    _startTime = DateTime.now();
    _loadQuestions();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // Soruları yükle
  Future<void> _loadQuestions() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // BLoC'tan soruları al
      context.read<StudyBloc>().add(
            GenerateQuestions(
              subject: widget.subject,
              topic: widget.topic,
            ),
          );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Sorular yüklenirken hata: $e')),
        );
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // Çalışmayı tamamla
  void _completeStudy() {
    if (_startTime != null) {
      _studyDuration = DateTime.now().difference(_startTime!);
    }

    // Çalışma kaydını ekle
    context.read<StudyBloc>().add(
          AddStudySession(
            subject: widget.subject,
            topic: widget.topic,
            studyHours: _studyDuration.inMinutes / 60,
            questionsSolved: _questions.length,
            correctAnswers: _correctAnswers,
            wrongAnswers: _wrongAnswers,
          ),
        );

    setState(() {
      _isStudyCompleted = true;
    });
  }

  // Cevabı kontrol et
  void _checkAnswer(int questionIndex, String selectedOption) {
    if (_isSubmitting) return;

    setState(() {
      _isSubmitting = true;
    });

    final question = _questions[questionIndex];
    final correctOption = question['correct_option'];

    // Doğru/yanlış sayısını güncelle
    if (selectedOption == correctOption) {
      _correctAnswers++;
    } else {
      _wrongAnswers++;
    }

    // Soruyu cevaplandı olarak işaretle
    _questions[questionIndex]['selected_option'] = selectedOption;
    _questions[questionIndex]['is_answered'] = true;

    setState(() {
      _isSubmitting = false;
    });

    // Sonraki soruya geç veya çalışmayı tamamla
    if (questionIndex < _questions.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _completeStudy();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<StudyBloc, StudyState>(
      listener: (context, state) {
        if (state is QuestionsGenerated) {
          setState(() {
            _questions = state.questions;
            _isLoading = false;
          });
        } else if (state is StudySessionAdded) {
          // Çalışma kaydı başarıyla eklendi
        } else if (state is StudyError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Hata: ${state.message}')),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        appBar: AppBar(
          title: Text('${widget.subject} - ${widget.topic}'),
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: [
            // Çalışmayı tamamla butonu
            if (!_isStudyCompleted && !_isLoading && _questions.isNotEmpty)
              TextButton.icon(
                onPressed: _completeStudy,
                icon: const Icon(Icons.check),
                label: const Text('Tamamla'),
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.accentColor,
                ),
              ),
          ],
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _isStudyCompleted
                ? _buildStudyCompletedView()
                : _questions.isEmpty
                    ? _buildNoQuestionsView()
                    : _buildQuestionsView(),
      ),
    );
  }

  // Sorular görünümü
  Widget _buildQuestionsView() {
    return Column(
      children: [
        // İlerleme göstergesi
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            children: [
              Text(
                'Soru ${_currentQuestionIndex + 1}/${_questions.length}',
                style: AppTheme.bodyBoldStyle,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: LinearProgressIndicator(
                  value: (_currentQuestionIndex + 1) / _questions.length,
                  backgroundColor: AppTheme.disabledColor,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
        ),
        // Sorular
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            physics: const NeverScrollableScrollPhysics(),
            onPageChanged: (index) {
              setState(() {
                _currentQuestionIndex = index;
              });
            },
            itemCount: _questions.length,
            itemBuilder: (context, index) {
              final question = _questions[index];
              return QuestionCard(
                questionText: question['question'],
                options: question['options'],
                selectedOption: question['selected_option'],
                correctOption: question['is_answered'] ? question['correct_option'] : null,
                explanation: question['explanation'],
                onOptionSelected: (option) {
                  _checkAnswer(index, option);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  // Çalışma tamamlandı görünümü
  Widget _buildStudyCompletedView() {
    final studyMinutes = _studyDuration.inMinutes;
    final hours = studyMinutes ~/ 60;
    final minutes = studyMinutes % 60;
    final durationText = hours > 0 ? '$hours saat $minutes dakika' : '$minutes dakika';
    final successRate = _questions.isEmpty ? 0 : (_correctAnswers / _questions.length * 100).round();

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.check_circle_outline,
              color: Colors.green,
              size: 80,
            ),
            const SizedBox(height: 24),
            const Text(
              'Çalışma Tamamlandı!',
              style: AppTheme.headingStyle,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            // İstatistikler
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.cardColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  _buildStatRow('Çalışma Süresi', durationText, Icons.access_time),
                  const Divider(),
                  _buildStatRow(
                    'Çözülen Soru',
                    _questions.length.toString(),
                    Icons.question_answer,
                  ),
                  const Divider(),
                  _buildStatRow(
                    'Doğru Cevap',
                    '$_correctAnswers (${successRate.toString()}%)',
                    Icons.check_circle,
                    color: Colors.green,
                  ),
                  const Divider(),
                  _buildStatRow(
                    'Yanlış Cevap',
                    _wrongAnswers.toString(),
                    Icons.cancel,
                    color: Colors.red,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            // Ana sayfaya dön butonu
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('Çalışma Ekranına Dön'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Soru yok görünümü
  Widget _buildNoQuestionsView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              color: AppTheme.accentColor,
              size: 80,
            ),
            const SizedBox(height: 24),
            const Text(
              'Soru Oluşturulamadı',
              style: AppTheme.headingStyle,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            const Text(
              'Seçilen konu için soru oluşturulurken bir hata oluştu. Lütfen tekrar deneyin.',
              style: AppTheme.bodyStyle,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            // Tekrar dene butonu
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loadQuestions,
                child: const Text('Tekrar Dene'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // İstatistik satırı
  Widget _buildStatRow(String title, String value, IconData icon, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: color ?? AppTheme.primaryColor),
          const SizedBox(width: 12),
          Text(title, style: AppTheme.bodyStyle),
          const Spacer(),
          Text(
            value,
            style: AppTheme.bodyBoldStyle,
          ),
        ],
      ),
    );
  }
}