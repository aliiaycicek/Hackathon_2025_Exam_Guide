import 'package:equatable/equatable.dart';

abstract class ProfileState extends Equatable {
  const ProfileState();

  @override
  List<Object?> get props => [];
}

// Başlangıç durumu
class ProfileInitial extends ProfileState {}

// Yükleniyor durumu
class ProfileLoading extends ProfileState {}

// Profil yüklendi durumu
class ProfileLoaded extends ProfileState {
  final Map<String, dynamic> profile;

  const ProfileLoaded({required this.profile});

  @override
  List<Object?> get props => [profile];
}

// Profil güncellendi durumu
class ProfileUpdated extends ProfileState {
  final Map<String, dynamic> profile;

  const ProfileUpdated({required this.profile});

  @override
  List<Object?> get props => [profile];
}

// Şifre değiştirildi durumu
class PasswordChanged extends ProfileState {}

// Hata durumu
class ProfileError extends ProfileState {
  final String message;

  const ProfileError({required this.message});

  @override
  List<Object?> get props => [message];
}