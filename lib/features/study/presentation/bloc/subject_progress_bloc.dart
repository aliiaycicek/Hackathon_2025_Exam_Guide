import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:exam_guide/core/network/supabase_service.dart';
import 'package:exam_guide/features/study/presentation/bloc/subject_progress_event.dart';
import 'package:exam_guide/features/study/presentation/bloc/subject_progress_state.dart';

class SubjectProgressBloc extends Bloc<SubjectProgressEvent, SubjectProgressState> {
  final SupabaseService _supabaseService = SupabaseService();

  SubjectProgressBloc() : super(SubjectProgressInitial()) {
    on<LoadSubjectProgress>(_onLoadSubjectProgress);
    on<UpdateSubjectProgress>(_onUpdateSubjectProgress);
  }

  // Konu ilerlemelerini yükleme işleyicisi
  Future<void> _onLoadSubjectProgress(LoadSubjectProgress event, Emitter<SubjectProgressState> emit) async {
    emit(SubjectProgressLoading());
    try {
      final userId = _supabaseService.getCurrentUserId();
      if (userId != null) {
        final progressList = await SupabaseService.getSubjectProgress(userId);
        
        // Konu ilerlemelerini işle
        final Map<String, double> subjectProgress = {};
        for (final progress in progressList) {
          final subject = progress['subject'] as String;
          final percentage = progress['completion_percentage']?.toDouble() ?? 0.0;
          subjectProgress[subject] = percentage;
        }
        
        emit(SubjectProgressLoaded(subjectProgress: subjectProgress));
      } else {
        emit(SubjectProgressError(message: 'Kullanıcı oturumu bulunamadı.'));
      }
    } catch (e) {
      emit(SubjectProgressError(message: 'Konu ilerlemeleri yüklenirken hata: $e'));
    }
  }

  // Konu ilerlemesi güncelleme işleyicisi
  Future<void> _onUpdateSubjectProgress(UpdateSubjectProgress event, Emitter<SubjectProgressState> emit) async {
    try {
      if (state is SubjectProgressLoaded) {
        final currentState = state as SubjectProgressLoaded;
        final userId = _supabaseService.getCurrentUserId();
        
        if (userId != null) {
          // Konu ilerlemesini güncelle
          await SupabaseService.upsertSubjectProgress({
            'user_id': userId,
            'subject': event.subject,
            'completion_percentage': event.percentage,
            'last_study_date': DateTime.now().toIso8601String(),
          });
          
          // Durumu güncelle
          final updatedProgress = Map<String, double>.from(currentState.subjectProgress);
          updatedProgress[event.subject] = event.percentage;
          
          emit(SubjectProgressLoaded(subjectProgress: updatedProgress));
        } else {
          emit(SubjectProgressError(message: 'Kullanıcı oturumu bulunamadı.'));
        }
      }
    } catch (e) {
      emit(SubjectProgressError(message: 'Konu ilerlemesi güncellenirken hata: $e'));
    }
  }
}