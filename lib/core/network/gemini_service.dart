import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:logger/logger.dart';

class GeminiService {
  static GenerativeModel? _model;
  static final Logger _logger = Logger();

  // Gemini API modelini başlatma
  static Future<void> initialize() async {
    if (_model != null) return;

    final apiKey = dotenv.env['GEMINI_API_KEY'];

    if (apiKey == null) {
      throw Exception('Gemini API Key bulunamadı. .env dosyasını kontrol edin.');
    }

    _model = GenerativeModel(
      model: 'gemini-pro',
      apiKey: apiKey,
    );
  }

  // Gemini modelini alma
  static GenerativeModel get model {
    if (_model == null) {
      throw Exception('Gemini modeli başlatılmadı. Önce initialize() metodunu çağırın.');
    }
    return _model!;
  }

  // Metin tabanlı istek gönderme
  static Future<String> generateContent(String prompt) async {
    try {
      final content = [Content.text(prompt)];
      final response = await model.generateContent(content);
      return response.text ?? 'Yanıt alınamadı.';
    } catch (e) {
      _logger.e('Gemini API hatası: $e');
      return 'Bir hata oluştu. Lütfen daha sonra tekrar deneyin.';
    }
  }

  // Kitap önerileri alma
  static Future<List<Map<String, dynamic>>> getBookRecommendations({
    required String examType,
    required String targetUniversity,
    required String targetDepartment,
    required String learningStyle,
    required Map<String, double> subjectScores,
  }) async {
    try {
      final subjectScoresText = subjectScores.entries
          .map((e) => '${e.key}: ${e.value}')
          .join(', ');

      final prompt = '''
      Bana aşağıdaki kriterlere göre en uygun ders kitaplarını öner:
      - Sınav türü: $examType
      - Hedef üniversite: $targetUniversity
      - Hedef bölüm: $targetDepartment
      - Öğrenme stili: $learningStyle
      - Ders netleri: $subjectScoresText
      
      Her kitap için şu bilgileri içeren bir JSON listesi döndür:
      - Kitap adı
      - Yayınevi
      - Fiyat (varsa)
      - Uygunluk puanı (1-100 arası)
      - Beklenen net artışı
      - Kısa açıklama
      
      Yanıtını şu formatta ver (sadece JSON):
      [
        {
          "name": "Kitap Adı",
          "publisher": "Yayınevi",
          "price": "Fiyat",
          "suitabilityScore": 85,
          "expectedNetIncrease": "2-3 net",
          "description": "Kısa açıklama"
        },
        ...
      ]
      ''';

      final response = await generateContent(prompt);
      
      // JSON yanıtını ayıklama
      final jsonStart = response.indexOf('[');
      final jsonEnd = response.lastIndexOf(']') + 1;
      
      if (jsonStart == -1 || jsonEnd == 0 || jsonEnd <= jsonStart) {
        _logger.e('Geçerli JSON yanıtı alınamadı: $response');
        return [];
      }
      
      final jsonStr = response.substring(jsonStart, jsonEnd);
      
      try {
        final List<dynamic> parsed = await compute(_parseJson, jsonStr);
        return List<Map<String, dynamic>>.from(parsed);
      } catch (e) {
        _logger.e('JSON ayrıştırma hatası: $e');
        return [];
      }
    } catch (e) {
      _logger.e('Kitap önerileri alınırken hata: $e');
      return [];
    }
  }

  // AI analizi alma
  static Future<Map<String, dynamic>> getAIAnalysis({
    required String userId,
    required Map<String, double> subjectScores,
    required int totalStudyHours,
    required int totalQuestionsSolved,
    required double averageSuccess,
    required String examType,
    required String targetUniversity,
    required String targetDepartment,
    required DateTime examDate,
  }) async {
    try {
      final daysLeft = examDate.difference(DateTime.now()).inDays;
      final subjectScoresText = subjectScores.entries
          .map((e) => '${e.key}: ${e.value}')
          .join(', ');

      final prompt = '''
      Aşağıdaki öğrenci verilerine göre bir analiz yap ve başarı şansını hesapla:
      - Sınav türü: $examType
      - Hedef üniversite: $targetUniversity
      - Hedef bölüm: $targetDepartment
      - Sınava kalan gün: $daysLeft
      - Toplam çalışma saati: $totalStudyHours
      - Toplam çözülen soru: $totalQuestionsSolved
      - Ortalama başarı: %$averageSuccess
      - Ders netleri: $subjectScoresText
      
      Yanıtını şu formatta ver (sadece JSON):
      {
        "successChance": 75,
        "learningStyle": "Görsel",
        "mostProductiveTime": "Sabah",
        "strengths": ["Matematik", "Fizik"],
        "weaknesses": ["Kimya", "Biyoloji"],
        "recommendations": ["Öneri 1", "Öneri 2", "Öneri 3"],
        "dailyStudyPlan": "4 saat"
      }
      ''';

      final response = await generateContent(prompt);
      
      // JSON yanıtını ayıklama
      final jsonStart = response.indexOf('{');
      final jsonEnd = response.lastIndexOf('}') + 1;
      
      if (jsonStart == -1 || jsonEnd == 0 || jsonEnd <= jsonStart) {
        _logger.e('Geçerli JSON yanıtı alınamadı: $response');
        return {};
      }
      
      final jsonStr = response.substring(jsonStart, jsonEnd);
      
      try {
        final Map<String, dynamic> parsed = await compute(_parseJsonMap, jsonStr);
        return parsed;
      } catch (e) {
        _logger.e('JSON ayrıştırma hatası: $e');
        return {};
      }
    } catch (e) {
      _logger.e('AI analizi alınırken hata: $e');
      return {};
    }
  }

  // Soru önerileri alma
  static Future<List<Map<String, dynamic>>> getQuestionRecommendations({
    required String subject,
    required double currentNet,
    required String examType,
    required String learningStyle,
  }) async {
    try {
      final prompt = '''
      Bana aşağıdaki kriterlere göre $subject dersi için soru önerileri yap:
      - Sınav türü: $examType
      - Mevcut net: $currentNet
      - Öğrenme stili: $learningStyle
      
      Her soru için şu bilgileri içeren bir JSON listesi döndür:
      - Soru metni
      - Zorluk seviyesi (Kolay, Orta, Zor)
      - Tahmini çözüm süresi (dakika)
      - Seçenekler (A, B, C, D, E)
      - Doğru cevap
      - Açıklama
      
      Yanıtını şu formatta ver (sadece JSON):
      [
        {
          "question": "Soru metni",
          "difficulty": "Orta",
          "estimatedTime": 3,
          "options": {
            "A": "Seçenek A",
            "B": "Seçenek B",
            "C": "Seçenek C",
            "D": "Seçenek D",
            "E": "Seçenek E"
          },
          "correctAnswer": "C",
          "explanation": "Açıklama"
        },
        ...
      ]
      ''';

      final response = await generateContent(prompt);
      
      // JSON yanıtını ayıklama
      final jsonStart = response.indexOf('[');
      final jsonEnd = response.lastIndexOf(']') + 1;
      
      if (jsonStart == -1 || jsonEnd == 0 || jsonEnd <= jsonStart) {
        _logger.e('Geçerli JSON yanıtı alınamadı: $response');
        return [];
      }
      
      final jsonStr = response.substring(jsonStart, jsonEnd);
      
      try {
        final List<dynamic> parsed = await compute(_parseJson, jsonStr);
        return List<Map<String, dynamic>>.from(parsed);
      } catch (e) {
        _logger.e('JSON ayrıştırma hatası: $e');
        return [];
      }
    } catch (e) {
      _logger.e('Soru önerileri alınırken hata: $e');
      return [];
    }
  }

  // JSON ayrıştırma (isolate'de çalışır)
  static List<dynamic> _parseJson(String jsonStr) {
    return json.decode(jsonStr) as List<dynamic>;
  }

  // JSON map ayrıştırma (isolate'de çalışır)
  static Map<String, dynamic> _parseJsonMap(String jsonStr) {
    return json.decode(jsonStr) as Map<String, dynamic>;
  }
}