# Exam Guide - Sınav Rehberi Uygulaması

## 📱 Uygulama Hakkında

Exam Guide, öğrencilerin sınav hazırlık süreçlerini optimize etmelerine yardımcı olan kapsamlı bir mobil uygulamadır. Uygulama, kişiselleştirilmiş öğrenme planları, AI destekli içerik önerileri ve detaylı ilerleme takibi sunarak öğrencilerin başarılarını artırmayı hedefler.

## ✨ Özellikler

### 🔐 Kimlik Doğrulama
- Güvenli kullanıcı kaydı ve girişi
- E-posta doğrulama sistemi
- Supabase tabanlı kimlik yönetimi
- Otomatik oturum yönetimi

### 📚 Kişiselleştirilmiş Öğrenme
- **Öğrenme Stili Tespiti**: Görsel, İşitsel, Kinestetik, Okuma/Yazma
- **Sınav Türü Seçimi**: YKS, KPSS, ALES, DGS ve daha fazlası
- **Hedef Belirleme**: Kişiselleştirilmiş sınav tarihi ve hedef puanı
- **Ders Seçimi**: Matematik, Türkçe, Fen Bilimleri, Sosyal Bilimler

### 🤖 AI Destekli İçerik
- Google Gemini AI entegrasyonu
- Öğrenme stiline uygun içerik önerileri
- Akıllı konu analizi ve öncelik belirleme
- Kişiselleştirilmiş çalışma planları

### 📊 İlerleme Takibi
- Detaylı performans analizi
- Ders bazında ilerleme grafikleri
- Başarı oranları ve istatistikler
- Zaman yönetimi analizi

### 📖 Kaynak Yönetimi
- Ders notları ve materyaller
- Video içerikleri
- Pratik sorular ve testler
- Kaynak kategorilendirme

## 🏗️ Teknik Mimari

### Frontend
- **Framework**: Flutter 3.x
- **State Management**: BLoC Pattern
- **UI/UX**: Material Design 3
- **Responsive Design**: Tüm ekran boyutları için optimize

### Backend
- **Database**: Supabase (PostgreSQL)
- **Authentication**: Supabase Auth
- **Real-time**: Supabase Realtime
- **Storage**: Supabase Storage

### AI Entegrasyonu
- **AI Provider**: Google Gemini AI
- **Kullanım Alanları**: İçerik önerileri, konu analizi, çalışma planı oluşturma

### Proje Yapısı
```
lib/
├── core/
│   ├── constants/     # Uygulama sabitleri
│   ├── errors/        # Hata yönetimi
│   ├── network/       # Ağ katmanı
│   ├── theme/         # UI tema ve stiller
│   └── utils/         # Yardımcı fonksiyonlar
├── features/
│   ├── auth/          # Kimlik doğrulama
│   ├── home/          # Ana sayfa
│   ├── profile/       # Kullanıcı profili
│   ├── resources/     # Kaynak yönetimi
│   └── study/         # Çalışma modülleri
└── main.dart          # Uygulama giriş noktası
```

## 🚀 Kurulum ve Çalıştırma

### Gereksinimler
- Flutter SDK (3.0+)
- Dart SDK (3.0+)
- Android Studio / VS Code
- Git

### Kurulum Adımları

1. **Projeyi klonlayın**
```bash
git clone https://github.com/[username]/exam_guide.git
cd exam_guide
```

2. **Bağımlılıkları yükleyin**
```bash
flutter pub get
```

3. **Ortam değişkenlerini ayarlayın**
```bash
cp .env.example .env
# .env dosyasını düzenleyerek API anahtarlarınızı ekleyin
```

4. **Supabase kurulumu**
- `SUPABASE_SETUP.md` dosyasındaki adımları takip edin
- `supabase_setup.sql` dosyasını Supabase'de çalıştırın

5. **Uygulamayı çalıştırın**
```bash
flutter run
```

## 🔧 Konfigürasyon

### Ortam Değişkenleri (.env)
```env
SUPABASE_URL=your_supabase_url
SUPABASE_ANON_KEY=your_supabase_anon_key
GEMINI_API_KEY=your_gemini_api_key
```

### Supabase Tabloları
- `users`: Kullanıcı bilgileri
- `user_profiles`: Kullanıcı profil detayları
- `subjects`: Ders bilgileri
- `topics`: Konu başlıkları
- `user_progress`: Kullanıcı ilerlemesi
- `resources`: Eğitim kaynakları
- `study_sessions`: Çalışma oturumları

## 📱 Ekran Görüntüleri

### Ana Özellikler
- **Splash Screen**: Uygulama başlangıç ekranı
- **Login/Register**: Güvenli giriş sistemi
- **Onboarding**: Kişiselleştirme süreci
- **Home Dashboard**: Ana kontrol paneli
- **Study Screen**: Çalışma modülü
- **Progress Tracking**: İlerleme takibi
- **Resources**: Kaynak kütüphanesi
- **Profile**: Kullanıcı profil yönetimi

## 🧪 Test

```bash
# Unit testleri çalıştır
flutter test

# Widget testleri
flutter test test/widget_test.dart

# Kod analizi
flutter analyze
```

## 📦 Build

### Android
```bash
flutter build apk --release
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

## 🤝 Katkıda Bulunma

1. Fork yapın
2. Feature branch oluşturun (`git checkout -b feature/amazing-feature`)
3. Değişikliklerinizi commit edin (`git commit -m 'Add amazing feature'`)
4. Branch'inizi push edin (`git push origin feature/amazing-feature`)
5. Pull Request oluşturun

## 📄 Lisans

Bu proje MIT lisansı altında lisanslanmıştır. Detaylar için `LICENSE` dosyasına bakın.

## 👥 Geliştirici

**Ali Ayçiçek**
- GitHub: [@aliaycicek](https://github.com/aliaycicek)
- Email: ali@example.com

## 🙏 Teşekkürler

- Flutter ekibine harika framework için
- Supabase ekibine backend hizmetleri için
- Google'a Gemini AI için
- Açık kaynak topluluğuna katkıları için

## 📞 İletişim

Sorularınız veya önerileriniz için:
- Issue açın: [GitHub Issues](https://github.com/[username]/exam_guide/issues)
- Email: support@examguide.com

---

**Not**: Bu uygulama eğitim amaçlı geliştirilmiştir ve sürekli olarak geliştirilmektedir. Geri bildirimleriniz çok değerlidir!
