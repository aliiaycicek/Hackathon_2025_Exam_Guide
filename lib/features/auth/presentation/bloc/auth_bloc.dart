import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:exam_guide/core/constants/app_constants.dart';
import 'package:exam_guide/core/network/supabase_service.dart';
import 'package:exam_guide/features/auth/presentation/bloc/auth_event.dart';
import 'package:exam_guide/features/auth/presentation/bloc/auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final SupabaseService _supabaseService = SupabaseService();
  bool _isNewUser = false; // Yeni kullanıcı mı yoksa giriş yapan kullanıcı mı
  String? _currentUserId; // Mevcut kullanıcının ID'si

  AuthBloc() : super(AuthInitial()) {
    on<LoginRequested>(_onLoginRequested);
    on<RegisterRequested>(_onRegisterRequested);
    on<LogoutRequested>(_onLogoutRequested);
    on<CheckAuthStatus>(_onCheckAuthStatus);
    on<SendVerificationCode>(_onSendVerificationCode);
    on<VerifyEmailCode>(_onVerifyEmailCode);
  }

  // Giriş isteği işleyicisi
  Future<void> _onLoginRequested(LoginRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      _isNewUser = false; // Giriş yapan kullanıcı
      final response = await SupabaseService.signIn(
        email: event.email,
        password: event.password,
      );
      
      final userId = response.user?.id;

      if (userId != null) {
        // E-posta doğrulaması yapılmış mı kontrol et
        final isEmailConfirmed = response.user?.emailConfirmedAt != null;
        
        if (!isEmailConfirmed) {
          // Doğrulama kodu oluştur ve gönder
          final verificationCode = await SupabaseService.createVerificationCode(event.email);
          
          if (verificationCode != null) {
            emit(VerificationCodeSent(
              code: verificationCode,
              email: event.email,
            ));
          } else {
            emit(const AuthFailure(
              message: 'E-posta doğrulaması gerekiyor. Doğrulama kodu oluşturulamadı. Lütfen tekrar deneyin.',
            ));
          }
          return;
        }
        
        // Onboarding durumunu kontrol et
        final prefs = await SharedPreferences.getInstance();
        final isOnboardingCompleted = prefs.getBool(AppConstants.prefOnboardingCompleted) ?? false;

        emit(AuthSuccess(
          userId: userId,
          isOnboardingCompleted: isOnboardingCompleted,
        ));
      } else {
        emit(const AuthFailure(message: 'Giriş başarısız. Lütfen bilgilerinizi kontrol edin.'));
      }
    } catch (e) {
      emit(AuthFailure(message: 'Giriş hatası: ${e.toString()}'));
    }
  }

  // Kayıt isteği işleyicisi
  Future<void> _onRegisterRequested(RegisterRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      _isNewUser = true; // Yeni kayıt olan kullanıcı
      final response = await SupabaseService.signUp(
        email: event.email,
        password: event.password,
        data: {'name': event.name},
      );
      
      final userId = response.user?.id;

      if (userId != null) {
        _currentUserId = userId; // userId'yi sakla
        // Onboarding durumunu false olarak ayarla
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool(AppConstants.prefOnboardingCompleted, false);
        
        // Doğrulama kodu oluştur ve gönder
        final verificationCode = await SupabaseService.createVerificationCode(event.email, userId: userId);
        
        if (verificationCode != null) {
          emit(VerificationCodeSent(
            code: verificationCode,
            email: event.email,
          ));
        } else {
          emit(const AuthFailure(message: 'Doğrulama kodu oluşturulamadı. Lütfen tekrar deneyin.'));
        }
      } else {
        emit(const AuthFailure(message: 'Kayıt başarısız. Lütfen tekrar deneyin.'));
      }
    } catch (e) {
      emit(AuthFailure(message: 'Kayıt hatası: ${e.toString()}'));
    }
  }

  // Çıkış isteği işleyicisi
  Future<void> _onLogoutRequested(LogoutRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      await SupabaseService.signOut();
      emit(AuthUnauthenticated());
    } catch (e) {
      emit(AuthFailure(message: 'Çıkış hatası: ${e.toString()}'));
    }
  }

  // Oturum durumu kontrolü işleyicisi
  Future<void> _onCheckAuthStatus(CheckAuthStatus event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      // Önce Supabase'in kendi auth durumunu kontrol et
      await Future.delayed(const Duration(milliseconds: 500)); // Supabase'in başlatılması için kısa bekleme
      
      final userId = _supabaseService.getCurrentUserId();


      if (userId != null) {
        // E-posta doğrulaması yapılmış mı kontrol et
        final isEmailVerified = _supabaseService.isEmailVerified();

        
        if (!isEmailVerified) {
          final email = await _supabaseService.getUserEmail();

          if (email != null) {
            // Doğrulama kodu oluştur ve gönder
            final verificationCode = await SupabaseService.createVerificationCode(email);
            
            if (verificationCode != null) {
              emit(VerificationCodeSent(
                code: verificationCode,
                email: email,
              ));
              return;
            }
          }
          // E-posta doğrulanmamışsa oturum kapatıp login'e yönlendir
          await SupabaseService.signOut();
          emit(AuthUnauthenticated());
          return;
        }
        
        // Onboarding durumunu kontrol et
        final prefs = await SharedPreferences.getInstance();
        final isOnboardingCompleted = prefs.getBool(AppConstants.prefOnboardingCompleted) ?? false;


        emit(AuthSuccess(
          userId: userId,
          isOnboardingCompleted: isOnboardingCompleted,
        ));
      } else {

        emit(AuthUnauthenticated());
      }
    } catch (e) {

      emit(AuthUnauthenticated());
    }
  }
  
  // E-posta doğrulama kodu gönderme işleyicisi
  Future<void> _onSendVerificationCode(SendVerificationCode event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final verificationCode = await SupabaseService.createVerificationCode(event.email);
      
      if (verificationCode != null) {
        emit(VerificationCodeSent(
          code: verificationCode,
          email: event.email,
        ));
      } else {
        emit(const AuthFailure(message: 'Doğrulama kodu oluşturulamadı. Lütfen tekrar deneyin.'));
      }
    } catch (e) {
      emit(AuthFailure(message: 'Doğrulama kodu gönderme hatası: ${e.toString()}'));
    }
  }
  
  // E-posta doğrulama kodu kontrol işleyicisi
  Future<void> _onVerifyEmailCode(VerifyEmailCode event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final isVerified = await SupabaseService.verifyEmailCode(event.email, event.code, userId: _currentUserId);
      
      if (isVerified) {

        emit(EmailVerified(
          email: event.email,
          isNewUser: _isNewUser,
        ));
      } else {

        emit(const AuthFailure(message: 'Doğrulama kodu geçersiz. Lütfen tekrar deneyin.'));
      }
    } catch (e) {

      emit(AuthFailure(message: 'Doğrulama kodu kontrolü hatası: ${e.toString()}'));
    }
  }
}