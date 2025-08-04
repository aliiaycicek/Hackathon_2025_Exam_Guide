import 'package:equatable/equatable.dart';

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

// Profil bilgilerini yükle
class LoadProfile extends ProfileEvent {}

// Profil bilgilerini güncelle
class UpdateProfile extends ProfileEvent {
  final Map<String, dynamic> profile;

  const UpdateProfile({required this.profile});

  @override
  List<Object?> get props => [profile];
}

// Şifre değiştir
class ChangePassword extends ProfileEvent {
  final String currentPassword;
  final String newPassword;

  const ChangePassword({
    required this.currentPassword,
    required this.newPassword,
  });

  @override
  List<Object?> get props => [currentPassword, newPassword];
}