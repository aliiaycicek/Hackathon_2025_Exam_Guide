import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:exam_guide/core/constants/app_constants.dart';
import 'package:exam_guide/core/network/supabase_service.dart';
import 'package:exam_guide/core/network/gemini_service.dart';
import 'package:exam_guide/core/theme/app_theme.dart';
import 'package:exam_guide/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:exam_guide/features/home/presentation/bloc/home_bloc.dart';
import 'package:exam_guide/features/study/presentation/bloc/study_bloc.dart';
import 'package:exam_guide/features/resources/presentation/bloc/resources_bloc.dart';
import 'package:exam_guide/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:exam_guide/features/auth/presentation/screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Ekran yönünü dikey olarak sabitleme
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  // .env dosyasını yükleme
  await dotenv.load();
  
  // Supabase servisini başlatma
  await SupabaseService.initialize();
  
  // Gemini servisini başlatma
  await GeminiService.initialize();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (context) => AuthBloc(),
        ),
        BlocProvider<HomeBloc>(
          create: (context) => HomeBloc(),
        ),
        BlocProvider<StudyBloc>(
          create: (context) => StudyBloc(
            supabaseService: SupabaseService(),
            geminiService: GeminiService(),
          ),
        ),
        BlocProvider<ResourcesBloc>(
          create: (context) => ResourcesBloc(),
        ),
        BlocProvider<ProfileBloc>(
          create: (context) => ProfileBloc(
            supabaseService: SupabaseService(),
          ),
        ),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const SplashScreen(),
      ),
    );
  }
}
