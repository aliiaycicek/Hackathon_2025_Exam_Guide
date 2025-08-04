import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:exam_guide/core/constants/app_constants.dart';
import 'package:exam_guide/core/network/supabase_service.dart';
import 'package:exam_guide/features/auth/presentation/bloc/auth_event.dart';
import 'package:exam_guide/features/auth/presentation/bloc/auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final SupabaseService _supabaseService = SupabaseService();

  AuthBloc() : super(AuthInitial()) {
    on<LoginRequested>(_onLoginRequested);
    on<RegisterRequested>(_onRegisterRequested);
    on<LogoutRequested>(_onLogoutRequested);
    on<CheckAuthStatus>(_onCheckAuthStatus);
  }

  // Giriş isteği işleyicisi
  Future<void> _onLoginRequested(LoginRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final response = await SupabaseService.signIn(
        email: event.email,
        password: event.password,
      );
      
      final userId = response.user?.id;

      if (userId != null) {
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
      final response = await SupabaseService.signUp(
        email: event.email,
        password: event.password,
        data: {'name': event.name},
      );
      
      final userId = response.user?.id;

      if (userId != null) {
        // Onboarding durumunu false olarak ayarla
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool(AppConstants.prefOnboardingCompleted, false);

        emit(const AuthSuccess(
          isOnboardingCompleted: false,
        ));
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
      final userId = _supabaseService.getCurrentUserId();

      if (userId != null) {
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
}