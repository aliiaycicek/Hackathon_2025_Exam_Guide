import 'package:equatable/equatable.dart';

abstract class StudyState extends Equatable {
  const StudyState();

  @override
  List<Object?> get props => [];
}

// Başlangıç durumu
class StudyInitial extends StudyState {}

// Yükleniyor durumu
class StudyLoading extends StudyState {}

// Konular yüklendi durumu
class TopicsLoaded extends StudyState {
  final List<Map<String, dynamic>> topics;
  final String? selectedSubject;

  const TopicsLoaded({
    required this.topics,
    this.selectedSubject,
  });

  @override
  List<Object?> get props => [topics, selectedSubject];
}

// Sorular oluşturuldu durumu
class QuestionsGenerated extends StudyState {
  final List<Map<String, dynamic>> questions;

  const QuestionsGenerated({required this.questions});

  @override
  List<Object?> get props => [questions];
}

// Çalışma oturumu eklendi durumu
class StudySessionAdded extends StudyState {
  final String subject;
  final String topic;
  final double studyHours;
  final int questionsSolved;
  final int correctAnswers;
  final double successRate;

  const StudySessionAdded({
    required this.subject,
    required this.topic,
    required this.studyHours,
    required this.questionsSolved,
    required this.correctAnswers,
    required this.successRate,
  });

  @override
  List<Object?> get props => [
        subject,
        topic,
        studyHours,
        questionsSolved,
        correctAnswers,
        successRate,
      ];
}

// Konu analizi durumu
class TopicAnalysisLoaded extends StudyState {
  final String subject;
  final String topic;
  final String analysis;
  final List<String> recommendations;

  const TopicAnalysisLoaded({
    required this.subject,
    required this.topic,
    required this.analysis,
    required this.recommendations,
  });

  @override
  List<Object?> get props => [subject, topic, analysis, recommendations];
}

// Hata durumu
class StudyError extends StudyState {
  final String message;

  const StudyError({required this.message});

  @override
  List<Object?> get props => [message];
}