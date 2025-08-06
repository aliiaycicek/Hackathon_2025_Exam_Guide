# Supabase Kurulum Rehberi

## 1. Supabase Hesabı Oluşturma

1. [Supabase](https://supabase.com/) web sitesine gidin ve bir hesap oluşturun.
2. Yeni bir proje oluşturun ve projenize bir isim verin (örn. "exam-guide").
3. Bölge olarak size en yakın veri merkezini seçin.
4. Güçlü bir şifre belirleyin ve "Create new project" butonuna tıklayın.

## 2. Veritabanı Tablolarını Oluşturma

1. Supabase projenizin kontrol panelinde, sol menüden "SQL Editor" seçeneğine tıklayın.
2. "New Query" butonuna tıklayın.
3. Bu projede bulunan `supabase_setup.sql` dosyasının içeriğini kopyalayıp, SQL editörüne yapıştırın.
4. "Run" butonuna tıklayarak SQL sorgularını çalıştırın.

## 3. API Anahtarlarını Alma

1. Sol menüden "Project Settings" seçeneğine tıklayın.
2. "API" sekmesine gidin.
3. "Project URL" ve "anon public" anahtarını kopyalayın.

## 4. Uygulama Yapılandırması

1. Projenizin kök dizininde bulunan `.env` dosyasını açın.
2. Aşağıdaki değerleri güncelleyin:

```
# Supabase Configuration
SUPABASE_URL=kopyaladığınız_proje_url
SUPABASE_ANON_KEY=kopyaladığınız_anon_key

# Google Gemini API Configuration
GEMINI_API_KEY=your_gemini_api_key
```

## 5. E-posta Doğrulama Ayarları (Opsiyonel)

1. Sol menüden "Authentication" seçeneğine tıklayın.
2. "Providers" sekmesine gidin.
3. "Email" sağlayıcısını yapılandırın:
   - "Enable Email Signup" seçeneğini etkinleştirin.
   - Geliştirme aşamasında "Enable Email Confirmations" seçeneğini devre dışı bırakabilirsiniz.

## 6. Uygulamayı Çalıştırma

1. Projenizin kök dizininde terminal açın.
2. Aşağıdaki komutu çalıştırın:

```bash
flutter run
```

## 7. Veritabanı Yapısı

Uygulama aşağıdaki tabloları kullanmaktadır:

### profiles
- Kullanıcı profil bilgilerini saklar
- Her kullanıcı kaydı olduğunda otomatik olarak oluşturulur

### study_logs
- Kullanıcının çalışma kayıtlarını tutar
- Çalışma saatleri, çözülen sorular, doğru cevaplar vb. bilgileri içerir

### daily_goals
- Kullanıcının günlük hedeflerini saklar
- Çalışma saati hedefi ve çözülecek soru sayısı hedefi

### subject_progress
- Kullanıcının her bir dersteki ilerleme durumunu tutar
- Tamamlanma yüzdesi ve son çalışma tarihi bilgilerini içerir

## 8. Güvenlik Politikaları

Tüm tablolar için Row Level Security (RLS) politikaları uygulanmıştır. Bu sayede:

- Kullanıcılar yalnızca kendi verilerini görebilir, düzenleyebilir ve silebilir
- Başka kullanıcıların verilerine erişemezler

## 9. Sorun Giderme

Eğer bağlantı sorunları yaşıyorsanız:

1. `.env` dosyasındaki URL ve API anahtarının doğru olduğundan emin olun
2. Supabase projenizin aktif olduğunu kontrol edin
3. İnternet bağlantınızı kontrol edin
4. Uygulamayı yeniden başlatın

---

Bu rehber, Exam Guide uygulamasının Supabase backend'ini kurmanıza yardımcı olacaktır. Herhangi bir sorunla karşılaşırsanız, Supabase dokümantasyonuna başvurabilir veya destek ekibimizle iletişime geçebilirsiniz.