import 'package:equatable/equatable.dart';

abstract class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

// Ana sayfa verilerini yükleme olayı
class LoadHomeData extends HomeEvent {}

// Günlük hedefleri güncelleme olayı
class UpdateDailyGoals extends HomeEvent {
  final double studyHoursTarget;
  final double questionsSolvedTarget;

  const UpdateDailyGoals({
    required this.studyHoursTarget,
    required this.questionsSolvedTarget,
  });

  @override
  List<Object?> get props => [studyHoursTarget, questionsSolvedTarget];
}

// Günlük çalışma kaydı ekleme olayı
class AddStudyLog extends HomeEvent {
  final String subject;
  final double studyHours;
  final double questionsSolved;
  final double correctAnswers;

  const AddStudyLog({
    required this.subject,
    required this.studyHours,
    required this.questionsSolved,
    required this.correctAnswers,
  });

  @override
  List<Object?> get props => [subject, studyHours, questionsSolved, correctAnswers];
}