import 'package:equatable/equatable.dart';

abstract class SubjectProgressState extends Equatable {
  const SubjectProgressState();

  @override
  List<Object?> get props => [];
}

// Başlangıç durumu
class SubjectProgressInitial extends SubjectProgressState {}

// Yükleniyor durumu
class SubjectProgressLoading extends SubjectProgressState {}

// Yüklendi durumu
class SubjectProgressLoaded extends SubjectProgressState {
  final Map<String, double> subjectProgress;

  const SubjectProgressLoaded({
    required this.subjectProgress,
  });

  @override
  List<Object?> get props => [subjectProgress];

  SubjectProgressLoaded copyWith({
    Map<String, double>? subjectProgress,
  }) {
    return SubjectProgressLoaded(
      subjectProgress: subjectProgress ?? this.subjectProgress,
    );
  }
}

// Hata durumu
class SubjectProgressError extends SubjectProgressState {
  final String message;

  const SubjectProgressError({
    required this.message,
  });

  @override
  List<Object?> get props => [message];
}