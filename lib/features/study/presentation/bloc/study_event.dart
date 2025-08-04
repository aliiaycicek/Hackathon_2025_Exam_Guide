import 'package:equatable/equatable.dart';

abstract class StudyEvent extends Equatable {
  const StudyEvent();

  @override
  List<Object?> get props => [];
}

// Konuları yükle
class LoadTopics extends StudyEvent {
  final String? subject;

  const LoadTopics({this.subject});

  @override
  List<Object?> get props => [subject];
}

// Soru oluştur
class GenerateQuestions extends StudyEvent {
  final String subject;
  final String topic;
  final int count;

  const GenerateQuestions({
    required this.subject,
    required this.topic,
    this.count = 5,
  });

  @override
  List<Object?> get props => [subject, topic, count];
}

// Çalışma oturumu ekle
class AddStudySession extends StudyEvent {
  final String subject;
  final String topic;
  final double studyHours;
  final int questionsSolved;
  final int correctAnswers;
  final int wrongAnswers;

  const AddStudySession({
    required this.subject,
    required this.topic,
    required this.studyHours,
    required this.questionsSolved,
    required this.correctAnswers,
    required this.wrongAnswers,
  });

  @override
  List<Object?> get props => [
        subject,
        topic,
        studyHours,
        questionsSolved,
        correctAnswers,
        wrongAnswers,
      ];
}

// Konu analizi iste
class RequestTopicAnalysis extends StudyEvent {
  final String subject;
  final String topic;

  const RequestTopicAnalysis({
    required this.subject,
    required this.topic,
  });

  @override
  List<Object?> get props => [subject, topic];
}