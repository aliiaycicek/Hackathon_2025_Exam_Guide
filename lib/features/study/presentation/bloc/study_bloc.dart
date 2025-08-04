import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:exam_guide/core/constants/app_constants.dart';
import 'package:exam_guide/core/network/supabase_service.dart';
import 'package:exam_guide/core/network/gemini_service.dart';
import 'package:exam_guide/features/study/presentation/bloc/study_event.dart';
import 'package:exam_guide/features/study/presentation/bloc/study_state.dart';

class StudyBloc extends Bloc<StudyEvent, StudyState> {
  final SupabaseService _supabaseService;

  StudyBloc({
    required SupabaseService supabaseService,
    required GeminiService geminiService,
  })
      : _supabaseService = supabaseService,
        super(StudyInitial()) {
    on<LoadTopics>(_onLoadTopics);
    on<GenerateQuestions>(_onGenerateQuestions);
    on<AddStudySession>(_onAddStudySession);
    on<RequestTopicAnalysis>(_onRequestTopicAnalysis);
  }

  // Konuları yükle
  Future<void> _onLoadTopics(LoadTopics event, Emitter<StudyState> emit) async {
    emit(StudyLoading());

    try {
      // Kullanıcı profilini al
      final userId = _supabaseService.getCurrentUserId();
      if (userId == null) {
        emit(const StudyError(message: 'Kullanıcı oturumu bulunamadı'));
        return;
      }

      final userProfile = await _supabaseService.getUserProfile(userId);
      if (userProfile == null) {
        emit(const StudyError(message: 'Kullanıcı profili bulunamadı'));
        return;
      }

      final examType = userProfile['exam_type'] as String?;
      if (examType == null) {
        emit(const StudyError(message: 'Sınav tipi bulunamadı'));
        return;
      }

      // Sınav tipine göre konuları filtrele
      final List<Map<String, dynamic>> topics = [];

      // Sınav tipine göre konuları belirle
      if (examType == 'YKS') {
        // YKS konuları
        final yksTopics = {
          'Matematik': [
            'Temel Kavramlar',
            'Sayılar',
            'Rasyonel Sayılar',
            'Denklemler',
            'Eşitsizlikler',
            'Üslü Sayılar',
            'Köklü Sayılar',
            'Çarpanlara Ayırma',
            'Olasılık',
            'Fonksiyonlar',
            'Polinomlar',
            'Permütasyon-Kombinasyon',
            'Trigonometri',
            'Karmaşık Sayılar',
            'Logaritma',
            'İntegral',
            'Türev',
            'Limit',
          ],
          'Fizik': [
            'Hareket',
            'Kuvvet ve Hareket',
            'Enerji',
            'Elektrik',
            'Manyetizma',
            'Dalgalar',
            'Optik',
            'Modern Fizik',
          ],
          'Kimya': [
            'Atomun Yapısı',
            'Periyodik Sistem',
            'Kimyasal Bağlar',
            'Kimyasal Tepkimeler',
            'Asitler ve Bazlar',
            'Gazlar',
            'Çözeltiler',
            'Kimyasal Denge',
            'Organik Kimya',
          ],
          'Biyoloji': [
            'Hücre',
            'Canlıların Sınıflandırılması',
            'Kalıtım',
            'Ekosistem',
            'İnsan Fizyolojisi',
            'Bitki Biyolojisi',
            'Metabolizma',
          ],
          'Türkçe': [
            'Sözcükte Anlam',
            'Cümlede Anlam',
            'Paragraf',
            'Dil Bilgisi',
            'Anlatım Bozuklukları',
            'Yazım Kuralları',
            'Noktalama İşaretleri',
          ],
          'Tarih': [
            'İlk Çağ Uygarlıkları',
            'İslamiyet Öncesi Türk Tarihi',
            'İslam Tarihi',
            'Türk-İslam Devletleri',
            'Osmanlı Devleti',
            'Türkiye Cumhuriyeti Tarihi',
            'Çağdaş Türk ve Dünya Tarihi',
          ],
          'Coğrafya': [
            'Doğa ve İnsan',
            'Dünya\'nın Şekli ve Hareketleri',
            'Haritalar',
            'İklim',
            'Yerleşme',
            'Nüfus',
            'Ekonomik Faaliyetler',
            'Bölgesel Coğrafya',
          ],
          'Felsefe': [
            'Felsefenin Konusu',
            'Bilgi Felsefesi',
            'Varlık Felsefesi',
            'Ahlak Felsefesi',
            'Sanat Felsefesi',
            'Din Felsefesi',
            'Siyaset Felsefesi',
            'Bilim Felsefesi',
          ],
        };

        // Konuları listeye ekle
        yksTopics.forEach((subject, topicList) {
          for (final topic in topicList) {
            topics.add({
              'subject': subject,
              'topic': topic,
              'difficulty': _getRandomDifficulty(),
              'question_count': _getRandomQuestionCount(),
            });
          }
        });
      } else if (examType == 'KPSS') {
        // KPSS konuları
        final kpssTopics = {
          'Genel Yetenek': [
            'Sözel Mantık',
            'Sayısal Mantık',
            'Şekil-Uzay İlişkileri',
            'Temel Matematik',
            'Geometri',
            'Türkçe Dil Bilgisi',
            'Paragraf',
            'Sözcükte Anlam',
            'Cümlede Anlam',
          ],
          'Genel Kültür': [
            'Türkiye Coğrafyası',
            'Dünya Coğrafyası',
            'Osmanlı Tarihi',
            'Türkiye Cumhuriyeti Tarihi',
            'Türk Kültür ve Medeniyeti',
            'Anayasa',
            'Vatandaşlık Bilgisi',
            'Güncel Bilgiler',
          ],
          'Eğitim Bilimleri': [
            'Gelişim Psikolojisi',
            'Öğrenme Psikolojisi',
            'Program Geliştirme',
            'Öğretim Yöntemleri',
            'Ölçme ve Değerlendirme',
            'Rehberlik',
            'Sınıf Yönetimi',
          ],
        };

        // Konuları listeye ekle
        kpssTopics.forEach((subject, topicList) {
          for (final topic in topicList) {
            topics.add({
              'subject': subject,
              'topic': topic,
              'difficulty': _getRandomDifficulty(),
              'question_count': _getRandomQuestionCount(),
            });
          }
        });
      } else if (examType == 'ALES') {
        // ALES konuları
        final alesTopics = {
          'Sözel': [
            'Sözel Mantık',
            'Paragraf',
            'Sözcükte Anlam',
            'Cümlede Anlam',
            'Dil Bilgisi',
          ],
          'Sayısal': [
            'Temel Matematik',
            'Sayısal Mantık',
            'Problem Çözme',
            'Geometri',
            'Sayı Problemleri',
            'Oran-Orantı',
            'Yüzde Problemleri',
          ],
        };

        // Konuları listeye ekle
        alesTopics.forEach((subject, topicList) {
          for (final topic in topicList) {
            topics.add({
              'subject': subject,
              'topic': topic,
              'difficulty': _getRandomDifficulty(),
              'question_count': _getRandomQuestionCount(),
            });
          }
        });
      } else {
        // Diğer sınav tipleri için varsayılan konular
        for (final subject in AppConstants.subjects) {
          topics.add({
            'subject': subject,
            'topic': 'Genel Konular',
            'difficulty': _getRandomDifficulty(),
            'question_count': _getRandomQuestionCount(),
          });
        }
      }

      // Eğer belirli bir ders seçilmişse, konuları filtrele
      final filteredTopics = event.subject != null
          ? topics.where((topic) => topic['subject'] == event.subject).toList()
          : topics;

      emit(TopicsLoaded(
        topics: filteredTopics,
        selectedSubject: event.subject,
      ));
    } catch (e) {
      emit(StudyError(message: 'Konular yüklenirken hata oluştu: $e'));
    }
  }

  // Rastgele zorluk seviyesi
  String _getRandomDifficulty() {
    final difficulties = ['Kolay', 'Orta', 'Zor'];
    return difficulties[DateTime.now().millisecond % difficulties.length];
  }

  // Rastgele soru sayısı
  int _getRandomQuestionCount() {
    return 10 + (DateTime.now().millisecond % 40); // 10-50 arası
  }

  // Soru oluştur
  Future<void> _onGenerateQuestions(
      GenerateQuestions event, Emitter<StudyState> emit) async {
    emit(StudyLoading());

    try {
      // Kullanıcı profilini al
      final userId = _supabaseService.getCurrentUserId();
      if (userId == null) {
        emit(const StudyError(message: 'Kullanıcı oturumu bulunamadı'));
        return;
      }

      final userProfile = await _supabaseService.getUserProfile(userId);
      if (userProfile == null) {
        emit(const StudyError(message: 'Kullanıcı profili bulunamadı'));
        return;
      }

      final examType = userProfile['exam_type'] as String?;
      final learningStyle = userProfile['learning_style'] as String?;

      // Gemini API ile soru oluştur
      final questions = await GeminiService.getQuestionRecommendations(
        examType: examType ?? 'YKS',
        subject: event.subject,
        currentNet: 0.0, // Varsayılan değer
        learningStyle: learningStyle ?? 'Görsel',
      );

      if (questions.isEmpty) {
        emit(const StudyError(message: 'Soru oluşturulamadı'));
        return;
      }

      emit(QuestionsGenerated(questions: questions));
    } catch (e) {
      emit(StudyError(message: 'Sorular oluşturulurken hata oluştu: $e'));
    }
  }

  // Çalışma oturumu ekle
  Future<void> _onAddStudySession(
      AddStudySession event, Emitter<StudyState> emit) async {
    emit(StudyLoading());

    try {
      final userId = _supabaseService.getCurrentUserId();
      if (userId == null) {
        emit(const StudyError(message: 'Kullanıcı oturumu bulunamadı'));
        return;
      }

      // Çalışma kaydını ekle
      final studyLog = {
        'user_id': userId,
        'subject': event.subject,
        'topic': event.topic,
        'study_hours': event.studyHours,
        'questions_solved': event.questionsSolved,
        'correct_answers': event.correctAnswers,
        'date': DateTime.now().toIso8601String(),
      };

      await SupabaseService.addStudyLog(studyLog);

      // Başarı oranını hesapla
      final successRate = event.questionsSolved > 0
          ? (event.correctAnswers / event.questionsSolved) * 100
          : 0.0;

      emit(StudySessionAdded(
        subject: event.subject,
        topic: event.topic,
        studyHours: event.studyHours,
        questionsSolved: event.questionsSolved,
        correctAnswers: event.correctAnswers,
        successRate: successRate,
      ));
    } catch (e) {
      emit(StudyError(message: 'Çalışma kaydı eklenirken hata oluştu: $e'));
    }
  }

  // Konu analizi iste
  Future<void> _onRequestTopicAnalysis(
      RequestTopicAnalysis event, Emitter<StudyState> emit) async {
    emit(StudyLoading());

    try {
      final userId = _supabaseService.getCurrentUserId();
      if (userId == null) {
        emit(const StudyError(message: 'Kullanıcı oturumu bulunamadı'));
        return;
      }

      // Kullanıcının çalışma kayıtlarını al
      await SupabaseService.getStudyLogs(userId);

      // Gemini API ile konu analizi iste
      final analysisResult = await GeminiService.getAIAnalysis(
        userId: userId,
        subjectScores: {event.subject: 0.0}, // Varsayılan değer
        totalStudyHours: 0,
        totalQuestionsSolved: 0,
        averageSuccess: 0.0,
        examType: 'YKS', // Varsayılan değer
        targetUniversity: '',
        targetDepartment: '',
        examDate: DateTime.now().add(const Duration(days: 30)), // Varsayılan değer
      );

      if (analysisResult.isEmpty) {
        emit(const StudyError(message: 'Konu analizi oluşturulamadı'));
        return;
      }

      final analysis = analysisResult['analysis'] as String? ?? '';
      final recommendations =
          (analysisResult['recommendations'] as List<dynamic>? ?? [])
              .map((item) => item.toString())
              .toList();

      emit(TopicAnalysisLoaded(
        subject: event.subject,
        topic: event.topic,
        analysis: analysis,
        recommendations: recommendations,
      ));
    } catch (e) {
      emit(StudyError(message: 'Konu analizi istenirken hata oluştu: $e'));
    }
  }
}