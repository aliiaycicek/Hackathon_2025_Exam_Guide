import 'package:equatable/equatable.dart';

abstract class SubjectProgressEvent extends Equatable {
  const SubjectProgressEvent();

  @override
  List<Object?> get props => [];
}

// Konu ilerlemelerini yükleme olayı
class LoadSubjectProgress extends SubjectProgressEvent {}

// Konu ilerlemesi güncelleme olayı
class UpdateSubjectProgress extends SubjectProgressEvent {
  final String subject;
  final double percentage;

  const UpdateSubjectProgress({
    required this.subject,
    required this.percentage,
  });

  @override
  List<Object?> get props => [subject, percentage];
}