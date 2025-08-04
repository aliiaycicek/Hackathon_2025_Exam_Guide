import 'package:equatable/equatable.dart';

abstract class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object?> get props => [];
}

// Başlangıç durumu
class HomeInitial extends HomeState {}

// Yükleniyor durumu
class HomeLoading extends HomeState {}

// Yükleme başarılı durumu
class HomeLoaded extends HomeState {
  final String userName;
  
  // Günlük istatistikler
  final double dailyStudyHours;
  final double dailyQuestionsSolved;
  final double dailySuccessRate;
  
  // Hedefler
  final double dailyStudyHoursTarget;
  final double dailyQuestionsSolvedTarget;
  
  // Genel istatistikler
  final double totalStudyHours;
  final double totalQuestionsSolved;
  final double overallSuccessRate;
  final double totalPracticeTests;

  const HomeLoaded({
    required this.userName,
    required this.dailyStudyHours,
    required this.dailyQuestionsSolved,
    required this.dailySuccessRate,
    required this.dailyStudyHoursTarget,
    required this.dailyQuestionsSolvedTarget,
    required this.totalStudyHours,
    required this.totalQuestionsSolved,
    required this.overallSuccessRate,
    required this.totalPracticeTests,
  });

  @override
  List<Object?> get props => [
        userName,
        dailyStudyHours,
        dailyQuestionsSolved,
        dailySuccessRate,
        dailyStudyHoursTarget,
        dailyQuestionsSolvedTarget,
        totalStudyHours,
        totalQuestionsSolved,
        overallSuccessRate,
        totalPracticeTests,
      ];

  // Yeni değerlerle güncelleme
  HomeLoaded copyWith({
    String? userName,
    double? dailyStudyHours,
    double? dailyQuestionsSolved,
    double? dailySuccessRate,
    double? dailyStudyHoursTarget,
    double? dailyQuestionsSolvedTarget,
    double? totalStudyHours,
    double? totalQuestionsSolved,
    double? overallSuccessRate,
    double? totalPracticeTests,
  }) {
    return HomeLoaded(
      userName: userName ?? this.userName,
      dailyStudyHours: dailyStudyHours ?? this.dailyStudyHours,
      dailyQuestionsSolved: dailyQuestionsSolved ?? this.dailyQuestionsSolved,
      dailySuccessRate: dailySuccessRate ?? this.dailySuccessRate,
      dailyStudyHoursTarget: dailyStudyHoursTarget ?? this.dailyStudyHoursTarget,
      dailyQuestionsSolvedTarget: dailyQuestionsSolvedTarget ?? this.dailyQuestionsSolvedTarget,
      totalStudyHours: totalStudyHours ?? this.totalStudyHours,
      totalQuestionsSolved: totalQuestionsSolved ?? this.totalQuestionsSolved,
      overallSuccessRate: overallSuccessRate ?? this.overallSuccessRate,
      totalPracticeTests: totalPracticeTests ?? this.totalPracticeTests,
    );
  }
}

// Hata durumu
class HomeError extends HomeState {
  final String message;

  const HomeError({required this.message});

  @override
  List<Object?> get props => [message];
}