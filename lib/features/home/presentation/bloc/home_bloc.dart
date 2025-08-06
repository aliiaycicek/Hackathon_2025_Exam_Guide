import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:exam_guide/core/network/supabase_service.dart';
import 'package:exam_guide/features/home/presentation/bloc/home_event.dart';
import 'package:exam_guide/features/home/presentation/bloc/home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final SupabaseService _supabaseService = SupabaseService();

  HomeBloc() : super(HomeInitial()) {
    on<LoadHomeData>(_onLoadHomeData);
    on<UpdateDailyGoals>(_onUpdateDailyGoals);
    on<AddStudyLog>(_onAddStudyLog);
    on<AddPracticeTest>(_onAddPracticeTest);
  }

  // Ana sayfa verilerini yükleme işleyicisi
  Future<void> _onLoadHomeData(LoadHomeData event, Emitter<HomeState> emit) async {
    emit(HomeLoading());
    try {
      // Kullanıcı profili bilgilerini al
      final profile = await _supabaseService.getCurrentUserProfile();
      final userName = profile?['full_name'] ?? 'Kullanıcı';

      // Günlük hedefleri al
      final userId = _supabaseService.getCurrentUserId();
      final dailyGoals = userId != null ? await SupabaseService.getDailyGoals(userId) : null;
      final dailyStudyHoursTarget = dailyGoals?['study_hours_target']?.toDouble() ?? 6.0;
      final dailyQuestionsSolvedTarget = dailyGoals?['questions_target']?.toDouble() ?? 300.0;

      // Tüm çalışma kayıtlarını al
      final allLogs = userId != null ? await SupabaseService.getStudyLogs(userId) : [];

      // Günlük istatistikleri hesapla (sadece bugünün logları)
      final today = DateTime.now();
      final dailyLogs = allLogs.where((log) {
        // created_at alanının null olup olmadığını kontrol et
        if (log['created_at'] == null) return false;
        final logDate = DateTime.parse(log['created_at']);
        return logDate.year == today.year && logDate.month == today.month && logDate.day == today.day;
      }).toList();

      double dailyStudyHours = 0.0;
      double dailyQuestionsSolved = 0.0;
      double dailyCorrectAnswers = 0.0;

      if (dailyLogs.isNotEmpty) {
        for (final log in dailyLogs) {
          dailyStudyHours += log['study_hours']?.toDouble() ?? 0;
          dailyQuestionsSolved += log['questions_solved']?.toInt() ?? 0;
          dailyCorrectAnswers += log['correct_answers']?.toInt() ?? 0;
        }
      }

      // Başarı oranını hesapla
      final dailySuccessRate = dailyQuestionsSolved > 0
          ? ((dailyCorrectAnswers / dailyQuestionsSolved) * 100)
          : 0.0;
      
      // Genel istatistikleri hesapla
      double totalStudyHours = 0.0;
      double totalQuestionsSolved = 0.0;
      double totalCorrectAnswers = 0.0;
      double totalPracticeTests = 0.0;
      
      if (allLogs.isNotEmpty) {
        for (final log in allLogs) {
          totalStudyHours += log['study_hours']?.toDouble() ?? 0.0;
          totalQuestionsSolved += log['questions_solved']?.toDouble() ?? 0.0;
          totalCorrectAnswers += log['correct_answers']?.toDouble() ?? 0.0;
          
          // Deneme sınavı sayısını hesapla (is_practice_test true olanlar)
          if (log['is_practice_test'] == true) {
            totalPracticeTests += 1.0;
          }
        }
      }
      
      // Genel başarı oranını hesapla
      final overallSuccessRate = totalQuestionsSolved > 0
          ? ((totalCorrectAnswers / totalQuestionsSolved) * 100)
          : 0.0;

      emit(HomeLoaded(
        userName: userName,
        dailyStudyHours: dailyStudyHours,
        dailyQuestionsSolved: dailyQuestionsSolved,
        dailySuccessRate: dailySuccessRate,
        dailyStudyHoursTarget: dailyStudyHoursTarget,
        dailyQuestionsSolvedTarget: dailyQuestionsSolvedTarget,
        totalStudyHours: totalStudyHours,
        totalQuestionsSolved: totalQuestionsSolved,
        overallSuccessRate: overallSuccessRate,
        totalPracticeTests: totalPracticeTests,
      ));
    } catch (e) {
      emit(HomeError(message: 'Veriler yüklenirken hata: $e'));
    }
  }

  // Günlük hedefleri güncelleme işleyicisi
  Future<void> _onUpdateDailyGoals(UpdateDailyGoals event, Emitter<HomeState> emit) async {
    try {
      // Mevcut durumu al
      if (state is HomeLoaded) {
        final currentState = state as HomeLoaded;
        
        // Günlük hedefleri güncelle
        final userId = _supabaseService.getCurrentUserId();
        if (userId != null) {
          final goals = await SupabaseService.getDailyGoals(userId);
          if (goals != null) {
            await SupabaseService.updateDailyGoals(goals['id'], {
              'study_hours_target': event.studyHoursTarget,
              'questions_target': event.questionsSolvedTarget,
            });
          }
        }
        
        // Durumu güncelle
        emit(currentState.copyWith(
          dailyStudyHoursTarget: event.studyHoursTarget,
          dailyQuestionsSolvedTarget: event.questionsSolvedTarget,
        ));
      }
    } catch (e) {
      emit(HomeError(message: 'Hedefler güncellenirken hata: $e'));
    }
  }

  // Çalışma kaydı ekleme işleyicisi
  Future<void> _onAddStudyLog(AddStudyLog event, Emitter<HomeState> emit) async {
    try {
      // Mevcut durumu al
      if (state is HomeLoaded) {
        final currentState = state as HomeLoaded;
        
        // Çalışma kaydı ekle
        final userId = _supabaseService.getCurrentUserId();
        if (userId != null) {
          await SupabaseService.addStudyLog({
            'user_id': userId,
            'subject': event.subject,
            'study_hours': event.studyHours,
            'questions_solved': event.questionsSolved,
            'correct_answers': event.correctAnswers,
            'is_practice_test': false, // Normal çalışma kaydı
            'date': DateTime.now().toIso8601String(),
          });
        }
        
        // Başarı oranını hesapla
        final successRate = event.questionsSolved > 0
            ? ((event.correctAnswers / event.questionsSolved) * 100)
            : 0.0;
        
        // Günlük istatistikleri güncelle
        final newDailyStudyHours = currentState.dailyStudyHours + event.studyHours;
        final newDailyQuestionsSolved = currentState.dailyQuestionsSolved + event.questionsSolved;
        
        // Yeni günlük başarı oranını hesapla (ağırlıklı ortalama)
        final totalOldQuestions = currentState.dailyQuestionsSolved;
        final totalNewQuestions = totalOldQuestions + event.questionsSolved;
        
        double newDailySuccessRate = currentState.dailySuccessRate;
        if (totalNewQuestions > 0) {
          final oldSuccessWeight = totalOldQuestions / totalNewQuestions;
          final newSuccessWeight = event.questionsSolved / totalNewQuestions;
          newDailySuccessRate = (currentState.dailySuccessRate * oldSuccessWeight + 
                               successRate * newSuccessWeight);
        }
        
        // Genel istatistikleri güncelle
        final newTotalStudyHours = currentState.totalStudyHours + event.studyHours;
        final newTotalQuestionsSolved = currentState.totalQuestionsSolved + event.questionsSolved;
        
        // Yeni genel başarı oranını hesapla (ağırlıklı ortalama)
        final totalOldTotalQuestions = currentState.totalQuestionsSolved;
        final totalNewTotalQuestions = totalOldTotalQuestions + event.questionsSolved;
        
        double newOverallSuccessRate = currentState.overallSuccessRate;
        if (totalNewTotalQuestions > 0) {
          final oldSuccessWeight = totalOldTotalQuestions / totalNewTotalQuestions;
          final newSuccessWeight = event.questionsSolved / totalNewTotalQuestions;
          newOverallSuccessRate = (currentState.overallSuccessRate * oldSuccessWeight + 
                                 successRate * newSuccessWeight);
        }
        
        // Durumu güncelle
        emit(currentState.copyWith(
          dailyStudyHours: newDailyStudyHours,
          dailyQuestionsSolved: newDailyQuestionsSolved,
          dailySuccessRate: newDailySuccessRate,
          totalStudyHours: newTotalStudyHours,
          totalQuestionsSolved: newTotalQuestionsSolved,
          overallSuccessRate: newOverallSuccessRate,
        ));
      }
    } catch (e) {
      emit(HomeError(message: 'Çalışma kaydı eklenirken hata: $e'));
    }
  }
  
  // Deneme sınavı ekleme işleyicisi
  Future<void> _onAddPracticeTest(AddPracticeTest event, Emitter<HomeState> emit) async {
    try {
      // Mevcut durumu al
      if (state is HomeLoaded) {
        final currentState = state as HomeLoaded;
        
        // Deneme sınavı kaydı ekle
        final userId = _supabaseService.getCurrentUserId();
        if (userId != null) {
          await SupabaseService.addStudyLog({
            'user_id': userId,
            'subject': event.subject,
            'study_hours': event.duration,
            'questions_solved': event.totalQuestions,
            'correct_answers': event.correctAnswers,
            'is_practice_test': true, // Deneme sınavı kaydı
            'date': DateTime.now().toIso8601String(),
          });
        }
        
        // Başarı oranını hesapla
        final successRate = event.totalQuestions > 0
            ? ((event.correctAnswers / event.totalQuestions) * 100)
            : 0.0;
        
        // Günlük istatistikleri güncelle
        final newDailyStudyHours = currentState.dailyStudyHours + event.duration;
        final newDailyQuestionsSolved = currentState.dailyQuestionsSolved + event.totalQuestions;
        
        // Yeni günlük başarı oranını hesapla (ağırlıklı ortalama)
        final totalOldQuestions = currentState.dailyQuestionsSolved;
        final totalNewQuestions = totalOldQuestions + event.totalQuestions;
        
        double newDailySuccessRate = currentState.dailySuccessRate;
        if (totalNewQuestions > 0) {
          final oldSuccessWeight = totalOldQuestions / totalNewQuestions;
          final newSuccessWeight = event.totalQuestions / totalNewQuestions;
          newDailySuccessRate = (currentState.dailySuccessRate * oldSuccessWeight + 
                               successRate * newSuccessWeight);
        }
        
        // Genel istatistikleri güncelle
        final newTotalStudyHours = currentState.totalStudyHours + event.duration;
        final newTotalQuestionsSolved = currentState.totalQuestionsSolved + event.totalQuestions;
        final newTotalPracticeTests = currentState.totalPracticeTests + 1.0;
        
        // Yeni genel başarı oranını hesapla (ağırlıklı ortalama)
        final totalOldTotalQuestions = currentState.totalQuestionsSolved;
        final totalNewTotalQuestions = totalOldTotalQuestions + event.totalQuestions;
        
        double newOverallSuccessRate = currentState.overallSuccessRate;
        if (totalNewTotalQuestions > 0) {
          final oldSuccessWeight = totalOldTotalQuestions / totalNewTotalQuestions;
          final newSuccessWeight = event.totalQuestions / totalNewTotalQuestions;
          newOverallSuccessRate = (currentState.overallSuccessRate * oldSuccessWeight + 
                                 successRate * newSuccessWeight);
        }
        
        // Durumu güncelle
        emit(currentState.copyWith(
          dailyStudyHours: newDailyStudyHours,
          dailyQuestionsSolved: newDailyQuestionsSolved,
          dailySuccessRate: newDailySuccessRate,
          totalStudyHours: newTotalStudyHours,
          totalQuestionsSolved: newTotalQuestionsSolved,
          overallSuccessRate: newOverallSuccessRate,
          totalPracticeTests: newTotalPracticeTests,
        ));
      }
    } catch (e) {
      emit(HomeError(message: 'Deneme sınavı eklenirken hata: $e'));
    }
  }
}