import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:math';

class SupabaseService {
  static SupabaseClient? _client;

  // Supabase istemcisini başlatma
  static Future<void> initialize() async {
    if (_client != null) return;

    final supabaseUrl = dotenv.env['SUPABASE_URL'];
    final supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY'];

    if (supabaseUrl == null || supabaseAnonKey == null) {
      throw Exception('Supabase URL veya Anon Key bulunamadı. .env dosyasını kontrol edin.');
    }

    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
    );

    _client = Supabase.instance.client;
  }
  
  // Mevcut kullanıcı ID'sini alma
  String? getCurrentUserId() {
    try {
      final user = client.auth.currentUser;
      if (user != null) {
        return user.id;
      }
      return null;
    } catch (e) {
      print('getCurrentUserId hatası: $e');
      return null;
    }
  }
  
  // Mevcut kullanıcı e-postasını alma
  Future<String?> getUserEmail() async {
    return client.auth.currentUser?.email;
  }
  
  // E-posta doğrulama durumunu kontrol etme
  bool isEmailVerified() {
    return client.auth.currentUser?.emailConfirmedAt != null;
  }
  
  // E-posta doğrulama kodu oluşturma
  static Future<String?> createVerificationCode(String email, {String? userId}) async {
    try {
      final currentUserId = userId ?? client.auth.currentUser?.id;
      print('createVerificationCode - userId: $currentUserId, email: $email');
      if (currentUserId == null) {
        print('createVerificationCode - userId null, null döndürülüyor');
        return null;
      }

      final response = await client.rpc(
        'create_verification_code',
        params: {
          'user_uuid': currentUserId,
          'user_email': email,
        },
      );
      
      print('createVerificationCode - RPC response: $response');
      final result = response as String?;
      print('createVerificationCode - Final result: $result');
      return result;
    } catch (e) {
      print('Doğrulama kodu oluşturma hatası: $e');
      return null;
    }
  }
  
  // E-posta doğrulama kodunu kontrol etme
  static Future<bool> verifyEmailCode(String email, String code, {String? userId}) async {
    try {
      final currentUserId = userId ?? client.auth.currentUser?.id;
      print('verifyEmailCode - userId: $currentUserId, email: $email, code: $code');
      if (currentUserId == null) {
        print('verifyEmailCode - userId null, false döndürülüyor');
        return false;
      }

      final response = await client.rpc(
        'verify_email_code',
        params: {
          'user_uuid': currentUserId,
          'verification_code': code,
        },
      );
      
      print('verifyEmailCode - RPC response: $response');
      final result = response == true;
      print('verifyEmailCode - Final result: $result');
      return result;
    } catch (e) {
      print('E-posta doğrulama hatası: $e');
      return false;
    }
  }

  // Supabase istemcisini alma
  static SupabaseClient get client {
    if (_client == null) {
      throw Exception('Supabase istemcisi başlatılmadı. Önce initialize() metodunu çağırın.');
    }
    return _client!;
  }

  // Mevcut kullanıcıyı alma
  static User? get currentUser => _client?.auth.currentUser;

  // Kullanıcı oturumunu kontrol etme
  static bool get isAuthenticated {
    try {
      final user = currentUser;
      return user != null && user.emailConfirmedAt != null;
    } catch (e) {
      print('isAuthenticated kontrol hatası: $e');
      return false;
    }
  }

  // Kullanıcı kaydı
  static Future<AuthResponse> signUp({
    required String email,
    required String password,
    Map<String, dynamic>? data,
  }) async {
    return await client.auth.signUp(
      email: email,
      password: password,
      data: data,
    );
  }

  // Kullanıcı girişi
  static Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  // Kullanıcı çıkışı
  static Future<void> signOut() async {
    await client.auth.signOut();
  }

  // Profil verilerini alma
  static Future<Map<String, dynamic>?> getProfile(String userId) async {
    final response = await client
        .from('profiles')
        .select()
        .eq('id', userId)
        .single();
    return response;
  }
  
  // Kullanıcı profilini alma
  Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    final response = await client
        .from('profiles')
        .select()
        .eq('id', userId)
        .single();
    return response;
  }
  
  // Mevcut kullanıcının profilini alma
  Future<Map<String, dynamic>?> getCurrentUserProfile() async {
    final userId = getCurrentUserId();
    if (userId == null) return null;
    return await getUserProfile(userId);
  }

  // Profil verilerini güncelleme
  static Future<void> updateProfile(String userId, Map<String, dynamic> data) async {
    await client
        .from('profiles')
        .update(data)
        .eq('id', userId);
  }
  
  // Kullanıcı profilini güncelleme
  Future<Map<String, dynamic>?> updateUserProfile(String userId, Map<String, dynamic> data) async {
    await client
        .from('profiles')
        .update(data)
        .eq('id', userId);
    return await getUserProfile(userId);
  }
  
  // Şifre değiştirme
  Future<bool> changePassword(String currentPassword, String newPassword) async {
    try {
      final user = client.auth.currentUser;
      if (user == null) return false;
      
      // Mevcut şifre ile oturum açarak doğrulama
      final email = user.email;
      if (email == null) return false;
      
      try {
        await client.auth.signInWithPassword(
          email: email,
          password: currentPassword,
        );
      } catch (e) {
        // Mevcut şifre yanlış
        return false;
      }
      
      // Şifre güncelleme
      await client.auth.updateUser(
        UserAttributes(password: newPassword),
      );
      
      return true;
    } catch (e) {
      return false;
    }
  }

  // Profil oluşturma
  static Future<void> createProfile(Map<String, dynamic> data) async {
    await client
        .from('profiles')
        .insert(data);
  }

  // Çalışma loglarını alma
  static Future<List<Map<String, dynamic>>> getStudyLogs(String userId) async {
    final response = await client
        .from('study_logs')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(response);
  }

  // Çalışma logu ekleme
  static Future<void> addStudyLog(Map<String, dynamic> data) async {
    await client
        .from('study_logs')
        .insert(data);
  }

  // Günlük hedefleri alma
  static Future<Map<String, dynamic>?> getDailyGoals(String userId) async {
    final response = await client
        .from('daily_goals')
        .select()
        .eq('user_id', userId)
        .single();
    return response;
  }

  // Günlük hedefleri güncelleme
  static Future<void> updateDailyGoals(String goalId, Map<String, dynamic> data) async {
    await client
        .from('daily_goals')
        .update(data)
        .eq('id', goalId);
  }

  // Günlük hedef oluşturma
  static Future<void> createDailyGoals(Map<String, dynamic> data) async {
    await client
        .from('daily_goals')
        .insert(data);
  }

  // Konu ilerlemelerini alma
  static Future<List<Map<String, dynamic>>> getSubjectProgress(String userId) async {
    final response = await client
        .from('subject_progress')
        .select()
        .eq('user_id', userId);
    return List<Map<String, dynamic>>.from(response);
  }

  // Konu ilerlemesi ekleme/güncelleme
  static Future<void> upsertSubjectProgress(Map<String, dynamic> data) async {
    await client
        .from('subject_progress')
        .upsert(data, onConflict: 'user_id, subject');
  }
}