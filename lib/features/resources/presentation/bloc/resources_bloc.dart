import 'dart:math';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:exam_guide/core/constants/app_constants.dart';
import 'package:exam_guide/core/network/gemini_service.dart';
import 'package:exam_guide/core/network/supabase_service.dart';
import 'package:exam_guide/features/resources/presentation/bloc/resources_event.dart';
import 'package:exam_guide/features/resources/presentation/bloc/resources_state.dart';

class ResourcesBloc extends Bloc<ResourcesEvent, ResourcesState> {
  final SupabaseService _supabaseService = SupabaseService();
  final Random _random = Random();

  ResourcesBloc() : super(ResourcesInitial()) {
    on<LoadResourcesData>(_onLoadResourcesData);
    on<LoadBookRecommendations>(_onLoadBookRecommendations);
    on<AddSubjectProgress>(_onAddSubjectProgress);
  }

  // Kaynaklar verilerini yükleme işleyicisi
  Future<void> _onLoadResourcesData(LoadResourcesData event, Emitter<ResourcesState> emit) async {
    emit(ResourcesLoading());
    try {
      // Rastgele motivasyon sözü ve çalışma ipucu seç
      final motivationalQuote = _getRandomMotivationalQuote();
      final studyTip = _getRandomStudyTip();

      // Ders ilerlemelerini al
      final userId = _supabaseService.getCurrentUserId();
      final subjectProgress = userId != null ? await SupabaseService.getSubjectProgress(userId) : [];

      // Kullanıcı profilini al
      final userProfile = userId != null ? await _supabaseService.getCurrentUserProfile() : null;
      final userExamType = userProfile?['exam_type'] as String?;
      final userAytField = userProfile?['ayt_field'] as String?;

      // Kitap önerilerini al
      final bookRecommendations = await _getBookRecommendations();

      emit(ResourcesLoaded(
        motivationalQuote: motivationalQuote,
        studyTip: studyTip,
        subjectProgress: List<Map<String, dynamic>>.from(subjectProgress),
        bookRecommendations: bookRecommendations,
        userExamType: userExamType,
        userAytField: userAytField,
      ));
    } catch (e) {
      emit(ResourcesError(message: 'Veriler yüklenirken hata: $e'));
    }
  }

  // Kitap önerilerini yükleme işleyicisi
  Future<void> _onLoadBookRecommendations(LoadBookRecommendations event, Emitter<ResourcesState> emit) async {
    if (state is ResourcesLoaded) {
      final currentState = state as ResourcesLoaded;
      
      // Yükleniyor durumunu güncelle
      emit(currentState.copyWith(isLoadingRecommendations: true));
      
      try {
        // Kitap önerilerini al
        final bookRecommendations = await _getBookRecommendations();
        
        // Durumu güncelle
        emit(currentState.copyWith(
          bookRecommendations: bookRecommendations,
          isLoadingRecommendations: false,
        ));
      } catch (e) {
        emit(ResourcesError(message: 'Kitap önerileri yüklenirken hata: $e'));
      }
    }
  }

  // Ders ilerleme ekleme işleyicisi
  Future<void> _onAddSubjectProgress(AddSubjectProgress event, Emitter<ResourcesState> emit) async {
    try {
      if (state is ResourcesLoaded) {
        final currentState = state as ResourcesLoaded;
        
        // Ders ilerlemesini ekle
        final userId = _supabaseService.getCurrentUserId();
        if (userId != null) {
          await SupabaseService.upsertSubjectProgress({
            'user_id': userId,
            'subject': event.subject,
            'current_net': event.currentNet,
            'target_net': event.targetNet,
          });
        }
        
        // Güncel ders ilerlemelerini al
        final updatedSubjectProgress = userId != null ? await SupabaseService.getSubjectProgress(userId) : [];
        
        // Durumu güncelle
        emit(currentState.copyWith(
          subjectProgress: List<Map<String, dynamic>>.from(updatedSubjectProgress),
        ));
      }
    } catch (e) {
      emit(ResourcesError(message: 'İlerleme eklenirken hata: $e'));
    }
  }

  // Rastgele motivasyon sözü seçme
  String _getRandomMotivationalQuote() {
    return AppConstants.motivationalQuotes[_random.nextInt(AppConstants.motivationalQuotes.length)];
  }

  // Rastgele çalışma ipucu seçme
  String _getRandomStudyTip() {
    return AppConstants.studyTips[_random.nextInt(AppConstants.studyTips.length)];
  }

  // Kitap önerilerini alma
  Future<List<Map<String, dynamic>>> _getBookRecommendations() async {
    try {
      // Kullanıcı profil bilgilerini al
      final profile = await _supabaseService.getCurrentUserProfile();
      
      if (profile != null) {
        // Gemini API'den kitap önerileri al
        final recommendations = await GeminiService.getBookRecommendations(
          examType: profile['exam_type'] ?? 'YKS',
          targetUniversity: profile['target_university'] ?? '',
          targetDepartment: profile['target_department'] ?? '',
          learningStyle: profile['learning_style'] ?? 'Görsel',
          subjectScores: {'Matematik': profile['math_net_score']?.toDouble() ?? 0.0},
        );
        
        return recommendations;
      }
      
      // Profil bilgisi yoksa boş liste döndür
      return [];
    } catch (e) {
      // Hata durumunda örnek kitap önerileri döndür
      return [
        {
          'title': 'TYT Matematik Soru Bankası',
          'publisher': 'Palme Yayınevi',
          'price': '120 TL',
          'suitability_score': 85,
          'expected_net_increase': 5.2,
          'image_url': '',
        },
        {
          'title': 'AYT Fizik Konu Anlatımı',
          'publisher': 'Aydın Yayınları',
          'price': '95 TL',
          'suitability_score': 75,
          'expected_net_increase': 3.8,
          'image_url': '',
        },
        {
          'title': 'TYT-AYT Kimya Soru Bankası',
          'publisher': 'Limit Yayınları',
          'price': '110 TL',
          'suitability_score': 90,
          'expected_net_increase': 4.5,
          'image_url': '',
        },
      ];
    }
  }
}