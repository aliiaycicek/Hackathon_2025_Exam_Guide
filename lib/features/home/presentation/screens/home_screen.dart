import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:exam_guide/core/theme/app_theme.dart';
import 'package:exam_guide/features/home/presentation/bloc/home_bloc.dart';
import 'package:exam_guide/features/home/presentation/bloc/home_event.dart';
import 'package:exam_guide/features/home/presentation/bloc/home_state.dart';
import 'package:exam_guide/features/home/presentation/widgets/progress_card.dart';
import 'package:exam_guide/features/home/presentation/widgets/stat_card.dart';
import 'package:exam_guide/features/profile/presentation/screens/profile_screen.dart';
import 'package:exam_guide/features/resources/presentation/screens/resources_screen.dart';
import 'package:exam_guide/features/study/presentation/screens/study_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final List<Widget> _screens = [
    const _HomeContent(),
    const ResourcesScreen(),
    const StudyScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppTheme.cardColor,
        selectedItemColor: AppTheme.accentColor,
        unselectedItemColor: AppTheme.secondaryTextColor,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Ana Sayfa',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.book_outlined),
            activeIcon: Icon(Icons.book),
            label: 'Kaynaklar',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.school_outlined),
            activeIcon: Icon(Icons.school),
            label: 'Çalışma',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

class _HomeContent extends StatefulWidget {
  const _HomeContent();

  @override
  State<_HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<_HomeContent> {
  @override
  void initState() {
    super.initState();
    context.read<HomeBloc>().add(LoadHomeData());
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => HomeBloc(),
      child: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) {
          if (state is HomeLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is HomeLoaded) {
            return _buildHomeContent(state);
          } else if (state is HomeError) {
            return Center(child: Text('Hata: ${state.message}'));
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }

  Widget _buildHomeContent(HomeLoaded state) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Selamlama
            Text(
              'Merhaba, ${state.userName}!',
              style: AppTheme.headingStyle,
            ),
            const SizedBox(height: 24),
            
            // Bugünkü Durum
            const Text(
              'Bugünkü Durum',
              style: AppTheme.subheadingStyle,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    title: 'Çalışma Süresi',
                    value: '${state.dailyStudyHours}s',
                    icon: Icons.access_time,
                    color: AppTheme.primaryColor,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: StatCard(
                    title: 'Çözülen Soru',
                    value: state.dailyQuestionsSolved.toString(),
                    icon: Icons.question_answer,
                    color: AppTheme.accentColor,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: StatCard(
                    title: 'Başarı Yüzdesi',
                    value: '%${state.dailySuccessRate}',
                    icon: Icons.trending_up,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            
            // Hedeflerim
            const Text(
              'Hedeflerim',
              style: AppTheme.subheadingStyle,
            ),
            const SizedBox(height: 16),
            ProgressCard(
              title: 'Günlük Çalışma',
              current: state.dailyStudyHours.toDouble(),
              target: state.dailyStudyHoursTarget.toDouble(),
              unit: 'saat',
              color: AppTheme.primaryColor,
            ),
            const SizedBox(height: 12),
            ProgressCard(
              title: 'Soru Çözümü',
              current: state.dailyQuestionsSolved.toDouble(),
              target: state.dailyQuestionsSolvedTarget.toDouble(),
              unit: 'soru',
              color: AppTheme.accentColor,
            ),
            const SizedBox(height: 24),
            
            // Genel İstatistikler
            const Text(
              'Genel İstatistikler',
              style: AppTheme.subheadingStyle,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.cardColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  _buildStatRow(
                    'Toplam Çalışma',
                    '${state.totalStudyHours} saat',
                    Icons.access_time,
                  ),
                  const Divider(),
                  _buildStatRow(
                    'Toplam Soru',
                    state.totalQuestionsSolved.toString(),
                    Icons.question_answer,
                  ),
                  const Divider(),
                  _buildStatRow(
                    'Genel Başarı Oranı',
                    '%${state.overallSuccessRate}',
                    Icons.trending_up,
                  ),
                  const Divider(),
                  _buildStatRow(
                    'Deneme Sınavı Sayısı',
                    state.totalPracticeTests.toString(),
                    Icons.assignment,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(String title, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primaryColor),
          const SizedBox(width: 12),
          Text(title, style: AppTheme.bodyStyle),
          const Spacer(),
          Text(
            value,
            style: AppTheme.bodyBoldStyle,
          ),
        ],
      ),
    );
  }
}