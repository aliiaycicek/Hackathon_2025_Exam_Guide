import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:exam_guide/core/theme/app_theme.dart';
import 'package:exam_guide/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:exam_guide/features/auth/presentation/bloc/auth_event.dart';
import 'package:exam_guide/features/auth/presentation/bloc/auth_state.dart';
import 'package:exam_guide/features/auth/presentation/screens/login_screen.dart';
import 'package:exam_guide/features/auth/presentation/screens/onboarding_screen.dart';
import 'package:exam_guide/features/home/presentation/screens/home_screen.dart';

class EmailVerificationScreen extends StatefulWidget {
  final String email;
  final String? verificationCode;

  const EmailVerificationScreen({
    super.key, 
    required this.email, 
    this.verificationCode,
  });

  @override
  State<EmailVerificationScreen> createState() => _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;
  
  @override
  void initState() {
    super.initState();
    // Eğer verificationCode parametresi varsa otomatik doldur
    if (widget.verificationCode != null && widget.verificationCode!.isNotEmpty) {
      _codeController.text = widget.verificationCode!;
    }
  }
  
  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }
  
  // Doğrulama kodunu doğrulama
  String? _validateCode(String? value) {
    if (value == null || value.isEmpty) {
      return 'Doğrulama kodu boş olamaz';
    }
    if (value.length != 6) {
      return 'Doğrulama kodu 6 haneli olmalıdır';
    }
    return null;
  }
  
  // Doğrulama kodunu gönderme
  void _resendCode() {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    
    context.read<AuthBloc>().add(SendVerificationCode(email: widget.email));
  }
  
  // Doğrulama kodunu kontrol etme
  void _verifyCode() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
      
      context.read<AuthBloc>().add(
        VerifyEmailCode(
          email: widget.email,
          code: _codeController.text.trim(),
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
          } else if (state is VerificationCodeSent) {

            setState(() {
              _isLoading = false;
              // Yeni kod geldiğinde her zaman güncelle
              _codeController.text = state.code;
            });
            
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Doğrulama kodu gönderildi. Lütfen kontrol edin.')),
            );
          } else if (state is EmailVerified) {

            setState(() {
              _isLoading = false;
            });
            
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('E-posta doğrulaması başarılı!')),
            );
            
            // Doğrulama başarılı, kullanıcı tipine göre yönlendir
            if (state.isNewUser) {

              // Yeni kullanıcı - onboarding ekranına yönlendir
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (context) => const OnboardingScreen(),
                ),
                (route) => false,
              );
            } else {

              // Mevcut kullanıcı - ana sayfaya yönlendir
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (context) => const HomeScreen(),
                ),
                (route) => false,
              );
            }
          } else if (state is AuthFailure) {

            setState(() {
              _isLoading = false;
              _errorMessage = state.message;
            });
          }
        },
        builder: (context, state) {
          return Scaffold(
            backgroundColor: AppTheme.backgroundColor,
            appBar: AppBar(
              title: const Text('E-posta Doğrulama'),
              backgroundColor: Colors.transparent,
              elevation: 0,
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),
                      const Icon(
                        Icons.mark_email_read,
                        size: 80,
                        color: AppTheme.accentColor,
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'E-posta Doğrulama',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textColor,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '${ widget.email } adresine bir doğrulama kodu gönderdik. Lütfen e-postanızı kontrol edin ve aşağıdaki alana doğrulama kodunu girin.',
                        style: const TextStyle(
                          fontSize: 16,
                          color: AppTheme.secondaryTextColor,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 32),
                      // Doğrulama kodu giriş alanı
                      TextFormField(
                        controller: _codeController,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        decoration: const InputDecoration(
                          labelText: 'Doğrulama Kodu',
                          hintText: '6 haneli kodu girin',
                          prefixIcon: Icon(Icons.security),
                          counterText: '',
                        ),
                        validator: _validateCode,
                      ),
                      if (_errorMessage != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(
                              color: Colors.red,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      const SizedBox(height: 24),
                      // Doğrula butonu
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _verifyCode,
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
                              : const Text('Doğrula'),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Kodu tekrar gönder butonu
                      TextButton(
                        onPressed: _isLoading ? null : _resendCode,
                        child: const Text('Kodu Tekrar Gönder'),
                      ),
                      const SizedBox(height: 16),
                      // Giriş ekranına dön butonu
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(
                              builder: (context) => const LoginScreen(),
                            ),
                            (route) => false,
                          );
                        },
                        child: const Text('Giriş Ekranına Dön'),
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