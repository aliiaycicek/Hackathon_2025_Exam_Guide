class AppConstants {
  // Uygulama Adı
  static const String appName = 'Exam Guide';
  
  // Supabase Tablo İsimleri
  static const String profilesTable = 'profiles';
  static const String studyLogsTable = 'study_logs';
  static const String dailyGoalsTable = 'daily_goals';
  static const String subjectProgressTable = 'subject_progress';
  
  // Sınav Tipleri
  static const List<String> examTypes = ['YKS', 'LGS', 'KPSS', 'ALES'];
  
  // Öğrenme Stilleri
  static const List<String> learningStyles = [
    'Görsel',
    'İşitsel',
    'Okuyarak',
    'Uygulayarak',
    'Karma'
  ];
  
  // YKS Alanları
  static const List<String> aytFields = ['Sayısal', 'Sözel', 'Eşit Ağırlık', 'Dil'];

  // YKS Dersleri
  static const List<String> tybSubjects = [
    'Türkçe',
    'Sosyal Bilimler',
    'Temel Matematik',
    'Fen Bilimleri'
  ];

  static const Map<String, List<String>> aytSubjects = {
    'Sayısal': ['Matematik', 'Fizik', 'Kimya', 'Biyoloji'],
    'Sözel': [
      'Türk Dili ve Edebiyatı-Sosyal Bilimler-1',
      'Sosyal Bilimler-2'
    ],
    'Eşit Ağırlık': ['Türk Dili ve Edebiyatı-Sosyal Bilimler-1', 'Matematik'],
    'Dil': ['Yabancı Dil']
  };

  static const Map<String, int> yksQuestionCounts = {
    // TYT
    'Türkçe': 40,
    'Sosyal Bilimler': 20,
    'Temel Matematik': 40,
    'Fen Bilimleri': 20,
    // AYT
    'Matematik': 40,
    'Fizik': 14,
    'Kimya': 13,
    'Biyoloji': 13,
    'Türk Dili ve Edebiyatı-Sosyal Bilimler-1': 40,
    'Sosyal Bilimler-2': 40,
    'Yabancı Dil': 80,
  };
  
  // Motivasyon Mesajları
  static const List<String> motivationalQuotes = [
    'Başarı, her gün küçük adımlar atarak başlar. Bugün atacağın adım, yarının zaferidir.',
    'Zorluklar, başarının değerini artıran unsurlardır.',
    'Hedeflerine ulaşmak için her gün bir adım at.',
    'Başarı bir yolculuktur, bir varış noktası değil.',
    'Bugün yapamadığın şeyi yarına bırakma.',
    'Çalışmak, başarmanın en kesin yoludur.',
    'Hayallerine ulaşmak için çalışmaktan asla vazgeçme.',
    'Başarı, düştükten sonra bir kez daha ayağa kalkmaktır.',
    'Kendine inan, yapabilirsin!',
    'Zorluklar seni yıldırmasın, onlar seni güçlendirir.'
  ];
  
  // Çalışma İpuçları
  static const List<String> studyTips = [
    'Günlük çalışma rutini oluşturmak başarıyı artırır!',
    'Pomodoro tekniğini deneyin: 25 dakika çalış, 5 dakika dinlen.',
    'Çalışma ortamınızı dikkat dağıtıcı unsurlardan arındırın.',
    'Öğrendiklerinizi başkalarına anlatmak, konuyu pekiştirir.',
    'Düzenli tekrar yapmak, bilgilerin kalıcı olmasını sağlar.',
    'Kendinize gerçekçi hedefler koyun ve ödüllendirin.',
    'Farklı çalışma teknikleri deneyin ve size en uygun olanı bulun.',
    'Yeterli uyku ve beslenme, öğrenme kapasitesini artırır.',
    'Zor konuları sabah saatlerinde çalışmak daha verimlidir.',
    'Düzenli egzersiz yapmak, zihinsel performansı artırır.'
  ];
  
  // Hata Mesajları
  static const String networkErrorMessage = 'İnternet bağlantınızı kontrol edin.';
  static const String generalErrorMessage = 'Bir hata oluştu. Lütfen tekrar deneyin.';
  static const String authErrorMessage = 'Giriş yapılamadı. Bilgilerinizi kontrol edin.';
  static const String emptyFieldError = 'Bu alan boş bırakılamaz.';
  static const String invalidEmailError = 'Geçerli bir e-posta adresi girin.';
  static const String passwordLengthError = 'Şifre en az 6 karakter olmalıdır.';
  
  // Shared Preferences Anahtarları
  static const String userTokenKey = 'user_token';
  static const String userIdKey = 'user_id';
  static const String userNameKey = 'user_name';
  static const String userEmailKey = 'user_email';
  static const String examTypeKey = 'exam_type';
  static const String prefOnboardingCompleted = 'onboarding_completed';
  static const String darkModeKey = 'dark_mode';
}