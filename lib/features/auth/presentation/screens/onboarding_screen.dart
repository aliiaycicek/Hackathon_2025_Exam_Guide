import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:exam_guide/core/constants/app_constants.dart';
import 'package:exam_guide/core/network/supabase_service.dart';
import 'package:exam_guide/core/theme/app_theme.dart';
import 'package:exam_guide/features/home/presentation/screens/home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  final SupabaseService _supabaseService = SupabaseService();
  int _currentPage = 0;
  bool _isLoading = false;

  // Kullanıcı bilgileri
  String _userName = '';
  String _selectedExamType = AppConstants.examTypes.first;
  String _targetUniversity = '';
  String _targetDepartment = '';
  DateTime _examDate = DateTime.now().add(const Duration(days: 180)); // 6 ay sonrası
  double _mathNetScore = 0.0;
  String _learningStyle = AppConstants.learningStyles.first;

  @override
  void initState() {
    super.initState();
    _loadUserName();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // Kullanıcı adını yükle
  Future<void> _loadUserName() async {
    try {
      final profile = await _supabaseService.getCurrentUserProfile();
      if (profile != null && profile['full_name'] != null) {
        setState(() {
          _userName = profile['full_name'];
        });
      }
    } catch (e) {
      debugPrint('Kullanıcı adı yüklenirken hata: $e');
    }
  }

  // Profil bilgilerini kaydet
  Future<void> _saveProfileData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Supabase'e profil bilgilerini kaydet
      final userId = _supabaseService.getCurrentUserId();
      if (userId != null) {
        await _supabaseService.updateUserProfile(userId, {
        'exam_type': _selectedExamType,
        'target_university': _targetUniversity,
        'target_department': _targetDepartment,
        'exam_date': _examDate.toIso8601String(),
        'math_net_score': _mathNetScore,
        'learning_style': _learningStyle,
      });
      }

      // Onboarding tamamlandı olarak işaretle
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(AppConstants.prefOnboardingCompleted, true);

      // Ana sayfaya yönlendir
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Profil kaydedilirken hata: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // Sonraki sayfaya geç
  void _nextPage() {
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _saveProfileData();
    }
  }

  // Önceki sayfaya dön
  void _previousPage() {
    _pageController.previousPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Profil Kurulumu'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // İlerleme göstergesi
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
              child: Row(
                children: List.generate(
                  3,
                  (index) => Expanded(
                    child: Container(
                      height: 4,
                      margin: const EdgeInsets.symmetric(horizontal: 4.0),
                      decoration: BoxDecoration(
                        color: index <= _currentPage
                            ? AppTheme.primaryColor
                            : AppTheme.disabledColor,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Sayfa içeriği
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (page) {
                  setState(() {
                    _currentPage = page;
                  });
                },
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildWelcomeAndExamSelection(),
                  _buildTargetSelection(),
                  _buildLevelAndStyleSelection(),
                ],
              ),
            ),
            // Navigasyon butonları
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Geri butonu
                  _currentPage > 0
                      ? TextButton(
                          onPressed: _previousPage,
                          child: const Text('Geri'),
                        )
                      : const SizedBox(width: 80),
                  // İleri/Tamamla butonu
                  ElevatedButton(
                    onPressed: _isLoading ? null : _nextPage,
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Text(_currentPage < 2 ? 'İleri' : 'Tamamla'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Adım 1: Hoş Geldin & Sınav Seçimi
  Widget _buildWelcomeAndExamSelection() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Harika, $_userName! Şimdi hedeflerini belirleyelim.',
            style: AppTheme.headingStyle,
          ),
          const SizedBox(height: 24),
          const Text(
            'Hangi sınava hazırlanıyorsun?',
            style: AppTheme.subheadingStyle,
          ),
          const SizedBox(height: 16),
          // Sınav seçimi dropdown
          DropdownButtonFormField<String>(
            value: _selectedExamType,
            decoration: const InputDecoration(
              labelText: 'Sınav Türü',
              border: OutlineInputBorder(),
            ),
            items: AppConstants.examTypes
                .map((type) => DropdownMenuItem(
                      value: type,
                      child: Text(type),
                    ))
                .toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  _selectedExamType = value;
                });
              }
            },
          ),
        ],
      ),
    );
  }

  // Adım 2: Hedef Belirleme
  Widget _buildTargetSelection() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Hedefin nedir?',
            style: AppTheme.headingStyle,
          ),
          const SizedBox(height: 24),
          // Hedef Üniversite
          TextFormField(
            decoration: const InputDecoration(
              labelText: 'Hedef Üniversite',
              border: OutlineInputBorder(),
            ),
            onChanged: (value) {
              setState(() {
                _targetUniversity = value;
              });
            },
          ),
          const SizedBox(height: 16),
          // Hedef Bölüm
          TextFormField(
            decoration: const InputDecoration(
              labelText: 'Hedef Bölüm',
              border: OutlineInputBorder(),
            ),
            onChanged: (value) {
              setState(() {
                _targetDepartment = value;
              });
            },
          ),
          const SizedBox(height: 16),
          // Sınav Tarihi
          InkWell(
            onTap: () async {
              final DateTime? picked = await showDatePicker(
                context: context,
                initialDate: _examDate,
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
              );
              if (picked != null && picked != _examDate) {
                setState(() {
                  _examDate = picked;
                });
              }
            },
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Sınav Tarihi',
                border: OutlineInputBorder(),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${_examDate.day}/${_examDate.month}/${_examDate.year}',
                  ),
                  const Icon(Icons.calendar_today),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Adım 3: Seviye ve Stil Belirleme
  Widget _buildLevelAndStyleSelection() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Sana en uygun planı oluşturmamız için...',
            style: AppTheme.headingStyle,
          ),
          const SizedBox(height: 24),
          // Matematik Net
          const Text(
            'Genel TYT Matematik netin nedir?',
            style: AppTheme.subheadingStyle,
          ),
          const SizedBox(height: 8),
          Slider(
            value: _mathNetScore,
            min: 0,
            max: 40,
            divisions: 40,
            label: _mathNetScore.toStringAsFixed(1),
            onChanged: (value) {
              setState(() {
                _mathNetScore = value;
              });
            },
          ),
          Text(
            '${_mathNetScore.toStringAsFixed(1)} / 40',
            style: AppTheme.bodyStyle,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          // Öğrenme Stili
          const Text(
            'Nasıl öğrenmeyi seversin?',
            style: AppTheme.subheadingStyle,
          ),
          const SizedBox(height: 16),
          // Öğrenme stili seçimi
          Column(
            children: AppConstants.learningStyles.map((style) {
              return RadioListTile<String>(
                title: Text(style),
                value: style,
                groupValue: _learningStyle,
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _learningStyle = value;
                    });
                  }
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}