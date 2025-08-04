import 'package:equatable/equatable.dart';

abstract class ResourcesEvent extends Equatable {
  const ResourcesEvent();

  @override
  List<Object?> get props => [];
}

// Kaynaklar verilerini yükleme olayı
class LoadResourcesData extends ResourcesEvent {}

// Kitap önerilerini yükleme olayı
class LoadBookRecommendations extends ResourcesEvent {}

// Ders ilerleme ekleme olayı
class AddSubjectProgress extends ResourcesEvent {
  final String subject;
  final double currentNet;
  final double targetNet;

  const AddSubjectProgress({
    required this.subject,
    required this.currentNet,
    required this.targetNet,
  });

  @override
  List<Object?> get props => [subject, currentNet, targetNet];
}