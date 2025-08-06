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
  String? _selectedAytField;
  String _targetUniversity = '';
  String _targetDepartment = '';
  DateTime _examDate = DateTime.now().add(const Duration(days: 180));
  final Map<String, double> _tytNetScores = {};
  final Map<String, double> _aytNetScores = {};
  String _learningStyle = AppConstants.learningStyles.first;

  @override
  void initState() {
    super.initState();
    _loadUserName();
    // Başlangıçta net skorlarını sıfırla
    for (var subject in AppConstants.tybSubjects) {
      _tytNetScores[subject] = 0.0;
    }
    AppConstants.aytSubjects.forEach((field, subjects) {
      for (var subject in subjects) {
        _aytNetScores[subject] = 0.0;
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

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

  Future<void> _saveProfileData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final userId = _supabaseService.getCurrentUserId();
      if (userId != null) {
        await _supabaseService.updateUserProfile(userId, {
          'exam_type': _selectedExamType,
          'ayt_field': _selectedAytField,
          'target_university': _targetUniversity,
          'target_department': _targetDepartment,
          'exam_date': _examDate.toIso8601String(),
          'tyt_net_scores': _tytNetScores,
          'ayt_net_scores': _aytNetScores,
          'learning_style': _learningStyle,
          'onboarding_completed': true,
        });
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(AppConstants.prefOnboardingCompleted, true);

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

  void _nextPage() {
    if (_selectedExamType == 'YKS' && _currentPage == 1 && _selectedAytField == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen AYT alanınızı seçin.')),
      );
      return;
    }

    int totalPages = _calculateTotalPages();
    if (_currentPage < totalPages - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _saveProfileData();
    }
  }

  void _previousPage() {
    _pageController.previousPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  int _calculateTotalPages() {
    if (_selectedExamType == 'YKS') {
      if (_selectedAytField != null) {
        return 5; // Hoşgeldin, Alan, TYT, AYT, Hedef
      }
      return 2; // Hoşgeldin, Alan
    }
    return 3; // Hoşgeldin, Hedef, Öğrenme Stili (Diğer sınavlar için)
  }

  List<Widget> _buildPages() {
    List<Widget> pages = [];
    pages.add(_buildWelcomeAndExamSelection());

    if (_selectedExamType == 'YKS') {
      pages.add(_buildAytFieldSelection());
      if (_selectedAytField != null) {
        pages.add(_buildNetScoreInputPage('TYT', AppConstants.tybSubjects, _tytNetScores));
        pages.add(_buildNetScoreInputPage('AYT', AppConstants.aytSubjects[_selectedAytField]!, _aytNetScores));
        pages.add(_buildTargetAndLearningStyle());
      }
    } else {
      // Diğer sınavlar için basit akış
      pages.add(_buildTargetAndLearningStyle());
      pages.add(_buildLearningStyleSelectionOnly());
    }
    return pages;
  }

  @override
  Widget build(BuildContext context) {
    final totalPages = _calculateTotalPages();
    final pages = _buildPages();

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Profil Kurulumu'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
              child: Row(
                children: List.generate(
                  totalPages,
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
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (page) {
                  setState(() {
                    _currentPage = page;
                  });
                },
                physics: const NeverScrollableScrollPhysics(),
                children: pages,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _currentPage > 0
                      ? TextButton(
                          onPressed: _previousPage,
                          child: const Text('Geri'),
                        )
                      : const SizedBox(width: 80),
                  SizedBox(
                    width: 120,
                    child: ElevatedButton(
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
                          : Text(_currentPage < totalPages - 1
                              ? 'İleri'
                              : 'Tamamla'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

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
                  _selectedAytField = null; // Sınav değişince AYT alanını sıfırla
                  _currentPage = 0; // Sayfayı başa al
                  _pageController.jumpToPage(0);
                });
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAytFieldSelection() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Alanını seç',
            style: AppTheme.headingStyle,
          ),
          const SizedBox(height: 16),
          const Text(
            'AYT için hangi alandan hazırlanıyorsun?',
            style: AppTheme.subheadingStyle,
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _selectedAytField,
            decoration: const InputDecoration(
              labelText: 'AYT Alanı',
              border: OutlineInputBorder(),
            ),
            hint: const Text('Alan seçin'),
            items: AppConstants.aytFields
                .map((field) => DropdownMenuItem(
                      value: field,
                      child: Text(field),
                    ))
                .toList(),
            onChanged: (value) {
              setState(() {
                _selectedAytField = value;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildNetScoreInputPage(String title, List<String> subjects, Map<String, double> netScoresMap) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$title Ortalama Netlerin',
            style: AppTheme.headingStyle,
          ),
          const SizedBox(height: 8),
          const Text(
            'Denemelerdeki ortalama netlerini girerek başla. Bu bilgiyi daha sonra güncelleyebilirsin.',
            style: AppTheme.bodyStyle,
          ),
          const SizedBox(height: 24),
          ...subjects.map((subject) {
            final questionCount = AppConstants.yksQuestionCounts[subject] ?? 0;
            return _buildNetSlider(
              subject,
              questionCount,
              netScoresMap,
            );
          }),
        ],
      ),
    );
  }

  Widget _buildNetSlider(String subject, int maxNet, Map<String, double> netScoresMap) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(subject, style: AppTheme.subheadingStyle),
        Slider(
          value: netScoresMap[subject] ?? 0.0,
          min: 0,
          max: maxNet.toDouble(),
          divisions: maxNet * 4, // 0.25'lik artışlar için
          label: (netScoresMap[subject] ?? 0.0).toStringAsFixed(2),
          onChanged: (value) {
            setState(() {
              // Değeri 0.25'in katlarına yuvarla
              netScoresMap[subject] = (value * 4).round() / 4;
            });
          },
        ),
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            '${(netScoresMap[subject] ?? 0.0).toStringAsFixed(2)} / $maxNet',
            style: AppTheme.bodyStyle,
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildTargetAndLearningStyle() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Hedeflerin ve Öğrenme Stilin',
            style: AppTheme.headingStyle,
          ),
          const SizedBox(height: 24),
          TextFormField(
            decoration: const InputDecoration(
              labelText: 'Hedef Üniversite (İsteğe bağlı)',
              border: OutlineInputBorder(),
            ),
            onChanged: (value) {
              _targetUniversity = value;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            decoration: const InputDecoration(
              labelText: 'Hedef Bölüm (İsteğe bağlı)',
              border: OutlineInputBorder(),
            ),
            onChanged: (value) {
              _targetDepartment = value;
            },
          ),
          const SizedBox(height: 24),
          const Text(
            'Sana en uygun öğrenme stilini seç.',
            style: AppTheme.subheadingStyle,
          ),
          const SizedBox(height: 16),
          ...AppConstants.learningStyles.map((style) {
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
          }),
        ],
      ),
    );
  }

  Widget _buildLearningStyleSelectionOnly() {
     return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Nasıl öğrenirsin?',
            style: AppTheme.headingStyle,
          ),
          const SizedBox(height: 24),
          const Text(
            'Sana en uygun öğrenme stilini seç.',
            style: AppTheme.subheadingStyle,
          ),
          const SizedBox(height: 16),
          ...AppConstants.learningStyles.map((style) {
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
          }),
        ],
      ),
    );
  }
}