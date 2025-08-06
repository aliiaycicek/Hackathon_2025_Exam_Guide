import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:exam_guide/core/constants/app_constants.dart';
import 'package:exam_guide/core/theme/app_theme.dart';
import 'package:exam_guide/features/auth/presentation/screens/register_screen.dart';
import 'package:exam_guide/features/auth/presentation/screens/email_verification_screen.dart';
import 'package:exam_guide/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:exam_guide/features/auth/presentation/bloc/auth_event.dart';
import 'package:exam_guide/features/auth/presentation/bloc/auth_state.dart';
import 'package:exam_guide/features/home/presentation/screens/home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // E-posta doğrulama
  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return AppConstants.emptyFieldError;
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return AppConstants.invalidEmailError;
    }
    return null;
  }

  // Şifre doğrulama
  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return AppConstants.emptyFieldError;
    }
    if (value.length < 6) {
      return AppConstants.passwordLengthError;
    }
    return null;
  }

  // Giriş işlemi
  void _login() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      // BLoC kullanarak giriş işlemini başlat
      context.read<AuthBloc>().add(
            LoginRequested(
              email: _emailController.text.trim(),
              password: _passwordController.text,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthLoading) {
            setState(() {
              _isLoading = true;
            });
          } else if (state is AuthSuccess) {
            setState(() {
              _isLoading = false;
            });
            // Giriş başarılı, ana sayfaya yönlendir
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (context) => const HomeScreen()),
            );
          } else if (state is VerificationCodeSent) {
            setState(() {
              _isLoading = false;
            });
            // E-posta doğrulama gerekiyor, doğrulama ekranına yönlendir
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (context) => BlocProvider.value(
                  value: context.read<AuthBloc>(),
                  child: EmailVerificationScreen(
                    email: _emailController.text.trim(),
                    verificationCode: state.code,
                  ),
                ),
              ),
            );
          } else if (state is AuthFailure) {
            setState(() {
              _isLoading = false;
            });
            // Hata mesajını göster
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
          return Scaffold(
            backgroundColor: AppTheme.backgroundColor,
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 40),
                      // Uygulama adı
                      Center(
                        child: Text(
                          AppConstants.appName,
                          style: const TextStyle(
                            color: AppTheme.accentColor,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 60),
                      // Giriş başlığı
                      const Text(
                        'Giriş Yap',
                        style: TextStyle(
                          color: AppTheme.textColor,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 24),
                      // E-posta alanı
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'E-posta',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                        validator: _validateEmail,
                      ),
                      const SizedBox(height: 16),
                      // Şifre alanı
                      TextFormField(
                        controller: _passwordController,
                        obscureText: !_isPasswordVisible,
                        decoration: InputDecoration(
                          labelText: 'Şifre',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _isPasswordVisible
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                            onPressed: () {
                              setState(() {
                                _isPasswordVisible = !_isPasswordVisible;
                              });
                            },
                          ),
                        ),
                        validator: _validatePassword,
                      ),
                      const SizedBox(height: 24),
                      // Giriş butonu
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _login,
                          child: _isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white),
                                  ),
                                )
                              : const Text('Giriş Yap'),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Kayıt ol bağlantısı
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'Hesabınız yok mu? ',
                            style: TextStyle(color: AppTheme.secondaryTextColor),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => BlocProvider.value(
                                    value: context.read<AuthBloc>(),
                                    child: const RegisterScreen(),
                                  ),
                                ),
                              );
                            },
                            child: const Text('Kayıt Ol'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
  }
}