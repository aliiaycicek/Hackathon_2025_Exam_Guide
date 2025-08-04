import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:exam_guide/core/constants/app_constants.dart';
import 'package:exam_guide/core/theme/app_theme.dart';
import 'package:exam_guide/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:exam_guide/features/auth/presentation/bloc/auth_event.dart';
import 'package:exam_guide/features/auth/presentation/screens/login_screen.dart';
import 'package:exam_guide/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:exam_guide/features/profile/presentation/bloc/profile_event.dart';
import 'package:exam_guide/features/profile/presentation/bloc/profile_state.dart';
import 'package:intl/intl.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  String? _selectedExamType;
  String? _selectedLearningStyle;
  final _targetUniversityController = TextEditingController();
  final _targetDepartmentController = TextEditingController();
  DateTime? _examDate;
  final _mathNetScoreController = TextEditingController();
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    context.read<ProfileBloc>().add(LoadProfile());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _targetUniversityController.dispose();
    _targetDepartmentController.dispose();
    _mathNetScoreController.dispose();
    super.dispose();
  }

  void _loadProfileData(Map<String, dynamic> profile) {
    _nameController.text = profile['name'] ?? '';
    _emailController.text = profile['email'] ?? '';
    _selectedExamType = profile['exam_type'];
    _selectedLearningStyle = profile['learning_style'];
    _targetUniversityController.text = profile['target_university'] ?? '';
    _targetDepartmentController.text = profile['target_department'] ?? '';
    _examDate = profile['exam_date'] != null
        ? DateTime.parse(profile['exam_date'])
        : null;
    _mathNetScoreController.text =
        profile['math_net_score']?.toString() ?? '';
  }

  void _toggleEditMode() {
    setState(() {
      _isEditing = !_isEditing;
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _examDate ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primaryColor,
              onPrimary: Colors.white,
              onSurface: AppTheme.textColor,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _examDate) {
      setState(() {
        _examDate = picked;
      });
    }
  }

  void _saveProfile() {
    if (_formKey.currentState!.validate()) {
      final updatedProfile = {
        'name': _nameController.text,
        'email': _emailController.text,
        'exam_type': _selectedExamType,
        'learning_style': _selectedLearningStyle,
        'target_university': _targetUniversityController.text,
        'target_department': _targetDepartmentController.text,
        'exam_date': _examDate?.toIso8601String(),
        'math_net_score': _mathNetScoreController.text.isNotEmpty
            ? double.parse(_mathNetScoreController.text)
            : null,
      };

      context.read<ProfileBloc>().add(UpdateProfile(profile: updatedProfile));
      _toggleEditMode();
    }
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Çıkış Yap'),
        content: const Text('Hesabınızdan çıkış yapmak istediğinize emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<AuthBloc>().add(LogoutRequested());
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => const LoginScreen()),
                (route) => false,
              );
            },
            child: const Text('Çıkış Yap'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        if (state is ProfileLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is ProfileLoaded) {
          if (!_isEditing) {
            _loadProfileData(state.profile);
          }
          return _buildProfileContent(state.profile);
        } else if (state is ProfileError) {
          return Center(child: Text('Hata: ${state.message}'));
        }
        return const Center(child: CircularProgressIndicator());
      },
    );
  }

  Widget _buildProfileContent(Map<String, dynamic> profile) {
    final remainingDays = _examDate?.difference(DateTime.now()).inDays;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Başlık ve Düzenle/Kaydet butonu
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Profil',
                  style: AppTheme.headingStyle,
                ),
                Row(
                  children: [
                    // Düzenle/Kaydet butonu
                    TextButton.icon(
                      onPressed: _isEditing ? _saveProfile : _toggleEditMode,
                      icon: Icon(_isEditing ? Icons.save : Icons.edit),
                      label: Text(_isEditing ? 'Kaydet' : 'Düzenle'),
                    ),
                    // Çıkış butonu
                    IconButton(
                      onPressed: _logout,
                      icon: const Icon(Icons.logout),
                      tooltip: 'Çıkış Yap',
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Profil formu
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Profil resmi ve isim
                  Center(
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.2),
                          child: Text(
                            _nameController.text.isNotEmpty
                                ? _nameController.text[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                              fontSize: 40,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (!_isEditing)
                          Text(
                            _nameController.text,
                            style: AppTheme.titleStyle,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Sınav bilgileri kartı
                  if (!_isEditing && _selectedExamType != null)
                    _buildInfoCard(
                      title: 'Sınav Bilgileri',
                      icon: Icons.school,
                      content: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildInfoRow('Sınav Tipi', _selectedExamType!),
                          if (_examDate != null) ...[  
                            const Divider(),
                            _buildInfoRow(
                              'Sınav Tarihi',
                              DateFormat('dd.MM.yyyy').format(_examDate!),
                            ),
                            const Divider(),
                            _buildInfoRow(
                              'Kalan Gün',
                              '$remainingDays gün',
                            ),
                          ],
                          if (_targetUniversityController.text.isNotEmpty) ...[  
                            const Divider(),
                            _buildInfoRow(
                              'Hedef Üniversite',
                              _targetUniversityController.text,
                            ),
                          ],
                          if (_targetDepartmentController.text.isNotEmpty) ...[  
                            const Divider(),
                            _buildInfoRow(
                              'Hedef Bölüm',
                              _targetDepartmentController.text,
                            ),
                          ],
                        ],
                      ),
                    ),

                  // Kişisel bilgiler kartı
                  if (!_isEditing)
                    _buildInfoCard(
                      title: 'Kişisel Bilgiler',
                      icon: Icons.person,
                      content: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildInfoRow('E-posta', _emailController.text),
                          if (_selectedLearningStyle != null) ...[  
                            const Divider(),
                            _buildInfoRow(
                              'Öğrenme Stili',
                              _selectedLearningStyle!,
                            ),
                          ],
                          if (_mathNetScoreController.text.isNotEmpty) ...[  
                            const Divider(),
                            _buildInfoRow(
                              'Matematik Net',
                              '${_mathNetScoreController.text} net',
                            ),
                          ],
                        ],
                      ),
                    ),

                  // Düzenleme formu
                  if (_isEditing) ...[  
                    const Text(
                      'Kişisel Bilgiler',
                      style: AppTheme.subtitleStyle,
                    ),
                    const SizedBox(height: 16),
                    // İsim
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'İsim',
                        prefixIcon: Icon(Icons.person),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Lütfen isminizi girin';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    // E-posta
                    TextFormField(
                      controller: _emailController,
                      decoration: const InputDecoration(
                        labelText: 'E-posta',
                        prefixIcon: Icon(Icons.email),
                      ),
                      enabled: false, // E-posta değiştirilemez
                    ),
                    const SizedBox(height: 16),
                    // Öğrenme stili
                    DropdownButtonFormField<String>(
                      value: _selectedLearningStyle,
                      decoration: const InputDecoration(
                        labelText: 'Öğrenme Stili',
                        prefixIcon: Icon(Icons.psychology),
                      ),
                      items: AppConstants.learningStyles
                          .map((style) => DropdownMenuItem(
                                value: style,
                                child: Text(style),
                              ))
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedLearningStyle = value;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Lütfen öğrenme stilinizi seçin';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Sınav Bilgileri',
                      style: AppTheme.subtitleStyle,
                    ),
                    const SizedBox(height: 16),
                    // Sınav tipi
                    DropdownButtonFormField<String>(
                      value: _selectedExamType,
                      decoration: const InputDecoration(
                        labelText: 'Sınav Tipi',
                        prefixIcon: Icon(Icons.school),
                      ),
                      items: AppConstants.examTypes
                          .map((type) => DropdownMenuItem(
                                value: type,
                                child: Text(type),
                              ))
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedExamType = value;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Lütfen sınav tipini seçin';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    // Hedef üniversite
                    TextFormField(
                      controller: _targetUniversityController,
                      decoration: const InputDecoration(
                        labelText: 'Hedef Üniversite',
                        prefixIcon: Icon(Icons.account_balance),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Hedef bölüm
                    TextFormField(
                      controller: _targetDepartmentController,
                      decoration: const InputDecoration(
                        labelText: 'Hedef Bölüm',
                        prefixIcon: Icon(Icons.business),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Sınav tarihi
                    InkWell(
                      onTap: () => _selectDate(context),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Sınav Tarihi',
                          prefixIcon: Icon(Icons.calendar_today),
                        ),
                        child: Text(
                          _examDate != null
                              ? DateFormat('dd.MM.yyyy').format(_examDate!)
                              : 'Tarih Seçin',
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Matematik net skoru
                    TextFormField(
                      controller: _mathNetScoreController,
                      decoration: const InputDecoration(
                        labelText: 'Matematik Net Skoru',
                        prefixIcon: Icon(Icons.functions),
                        suffixText: 'net',
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value != null && value.isNotEmpty) {
                          try {
                            final score = double.parse(value);
                            if (score < 0 || score > 40) {
                              return 'Net skor 0-40 arasında olmalıdır';
                            }
                          } catch (e) {
                            return 'Geçerli bir sayı girin';
                          }
                        }
                        return null;
                      },
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required String title,
    required IconData icon,
    required Widget content,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Kart başlığı
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ],
            ),
          ),
          // Kart içeriği
          Padding(
            padding: const EdgeInsets.all(16),
            child: content,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppTheme.secondaryTextColor,
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}