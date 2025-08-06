import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

// Giriş isteği olayı
class LoginRequested extends AuthEvent {
  final String email;
  final String password;

  const LoginRequested({
    required this.email,
    required this.password,
  });

  @override
  List<Object?> get props => [email, password];
}

// Kayıt isteği olayı
class RegisterRequested extends AuthEvent {
  final String name;
  final String email;
  final String password;

  const RegisterRequested({
    required this.name,
    required this.email,
    required this.password,
  });

  @override
  List<Object?> get props => [name, email, password];
}

// Çıkış isteği olayı
class LogoutRequested extends AuthEvent {}

// Oturum durumu kontrolü olayı
class CheckAuthStatus extends AuthEvent {}

// E-posta doğrulama kodu gönderme olayı
class SendVerificationCode extends AuthEvent {
  final String email;

  const SendVerificationCode({required this.email});

  @override
  List<Object?> get props => [email];
}

// E-posta doğrulama kodu kontrol olayı
class VerifyEmailCode extends AuthEvent {
  final String email;
  final String code;

  const VerifyEmailCode({
    required this.email,
    required this.code,
  });

  @override
  List<Object?> get props => [email, code];
}