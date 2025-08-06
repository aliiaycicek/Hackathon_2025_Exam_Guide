import 'package:equatable/equatable.dart';

abstract class ResourcesState extends Equatable {
  const ResourcesState();

  @override
  List<Object?> get props => [];
}

// Başlangıç durumu
class ResourcesInitial extends ResourcesState {}

// Yükleniyor durumu
class ResourcesLoading extends ResourcesState {}

// Yükleme başarılı durumu
class ResourcesLoaded extends ResourcesState {
  final String motivationalQuote;
  final String studyTip;
  final List<Map<String, dynamic>> subjectProgress;
  final List<Map<String, dynamic>> bookRecommendations;
  final bool isLoadingRecommendations;
  final String? userExamType;
  final String? userAytField;

    const ResourcesLoaded({
    required this.motivationalQuote,
    required this.studyTip,
    required this.subjectProgress,
    required this.bookRecommendations,
    this.isLoadingRecommendations = false,
    this.userExamType,
    this.userAytField,
  });

  @override
  @override
  List<Object?> get props => [
        motivationalQuote,
        studyTip,
        subjectProgress,
        bookRecommendations,
        isLoadingRecommendations,
        userExamType,
        userAytField,
      ];

  // Yeni değerlerle güncelleme
  ResourcesLoaded copyWith({
    String? motivationalQuote,
    String? studyTip,
    List<Map<String, dynamic>>? subjectProgress,
    List<Map<String, dynamic>>? bookRecommendations,
    bool? isLoadingRecommendations,
    String? userExamType,
    String? userAytField,
  }) {
    return ResourcesLoaded(
      motivationalQuote: motivationalQuote ?? this.motivationalQuote,
      studyTip: studyTip ?? this.studyTip,
      subjectProgress: subjectProgress ?? this.subjectProgress,
      bookRecommendations: bookRecommendations ?? this.bookRecommendations,
      isLoadingRecommendations: isLoadingRecommendations ?? this.isLoadingRecommendations,
      userExamType: userExamType ?? this.userExamType,
      userAytField: userAytField ?? this.userAytField,
    );
  }
}

// Hata durumu
class ResourcesError extends ResourcesState {
  final String message;

  const ResourcesError({required this.message});

  @override
  List<Object?> get props => [message];
}