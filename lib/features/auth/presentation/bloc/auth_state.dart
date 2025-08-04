import 'package:equatable/equatable.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

// Başlangıç durumu
class AuthInitial extends AuthState {}

// Yükleniyor durumu
class AuthLoading extends AuthState {}

// Başarılı durum
class AuthSuccess extends AuthState {
  final String? userId;
  final bool isOnboardingCompleted;

  const AuthSuccess({
    this.userId,
    this.isOnboardingCompleted = false,
  });

  @override
  List<Object?> get props => [userId, isOnboardingCompleted];
}

// Başarısız durum
class AuthFailure extends AuthState {
  final String message;

  const AuthFailure({required this.message});

  @override
  List<Object?> get props => [message];
}

// Kimlik doğrulama yapılmamış durum
class AuthUnauthenticated extends AuthState {}