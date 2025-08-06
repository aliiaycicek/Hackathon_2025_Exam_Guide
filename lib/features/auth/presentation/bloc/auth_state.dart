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
  final String? message;

  const AuthSuccess({
    this.userId,
    this.isOnboardingCompleted = false,
    this.message,
  });

  @override
  List<Object?> get props => [userId, isOnboardingCompleted, message];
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

// E-posta doğrulama kodu gönderildi durumu
class VerificationCodeSent extends AuthState {
  final String code;
  final String email;

  const VerificationCodeSent({
    required this.code,
    required this.email,
  });

  @override
  List<Object?> get props => [code, email];
}

// E-posta doğrulama başarılı durumu
class EmailVerified extends AuthState {
  final String email;
  final bool isNewUser;

  const EmailVerified({
    required this.email,
    required this.isNewUser,
  });

  @override
  List<Object?> get props => [email, isNewUser];
}