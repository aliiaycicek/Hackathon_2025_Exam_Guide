import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:exam_guide/core/network/supabase_service.dart';
import 'package:exam_guide/features/profile/presentation/bloc/profile_event.dart';
import 'package:exam_guide/features/profile/presentation/bloc/profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final SupabaseService _supabaseService;

  ProfileBloc({required SupabaseService supabaseService})
      : _supabaseService = supabaseService,
        super(ProfileInitial()) {
    on<LoadProfile>(_onLoadProfile);
    on<UpdateProfile>(_onUpdateProfile);
    on<ChangePassword>(_onChangePassword);
  }

  // Profil bilgilerini yükle
  Future<void> _onLoadProfile(LoadProfile event, Emitter<ProfileState> emit) async {
    emit(ProfileLoading());

    try {
      final userId = _supabaseService.getCurrentUserId();
      if (userId == null) {
        emit(const ProfileError(message: 'Kullanıcı oturumu bulunamadı'));
        return;
      }

      final userProfile = await _supabaseService.getUserProfile(userId);
      if (userProfile == null) {
        emit(const ProfileError(message: 'Kullanıcı profili bulunamadı'));
        return;
      }

      // Kullanıcı e-postasını al
      final userEmail = await _supabaseService.getUserEmail();
      if (userEmail != null) {
        userProfile['email'] = userEmail;
      }

      emit(ProfileLoaded(profile: userProfile));
    } catch (e) {
      emit(ProfileError(message: 'Profil yüklenirken hata oluştu: $e'));
    }
  }

  // Profil bilgilerini güncelle
  Future<void> _onUpdateProfile(UpdateProfile event, Emitter<ProfileState> emit) async {
    emit(ProfileLoading());

    try {
      final userId = _supabaseService.getCurrentUserId();
      if (userId == null) {
        emit(const ProfileError(message: 'Kullanıcı oturumu bulunamadı'));
        return;
      }

      // Profil bilgilerini güncelle
      final updatedProfile = await _supabaseService.updateUserProfile(
        userId,
        event.profile,
      );

      if (updatedProfile == null) {
        emit(const ProfileError(message: 'Profil güncellenemedi'));
        return;
      }

      // Kullanıcı e-postasını ekle
      final userEmail = await _supabaseService.getUserEmail();
      if (userEmail != null) {
        updatedProfile['email'] = userEmail;
      }

      emit(ProfileUpdated(profile: updatedProfile));
      emit(ProfileLoaded(profile: updatedProfile));
    } catch (e) {
      emit(ProfileError(message: 'Profil güncellenirken hata oluştu: $e'));
    }
  }

  // Şifre değiştir
  Future<void> _onChangePassword(ChangePassword event, Emitter<ProfileState> emit) async {
    emit(ProfileLoading());

    try {
      final success = await _supabaseService.changePassword(
        event.currentPassword,
        event.newPassword,
      );

      if (success) {
        emit(PasswordChanged());
        // Profil bilgilerini tekrar yükle
        add(LoadProfile());
      } else {
        emit(const ProfileError(message: 'Şifre değiştirilemedi'));
      }
    } catch (e) {
      emit(ProfileError(message: 'Şifre değiştirilirken hata oluştu: $e'));
    }
  }
}