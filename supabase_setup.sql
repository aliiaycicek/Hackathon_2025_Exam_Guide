-- Önce fonksiyonları ve tetikleyicileri kaldırın
DROP FUNCTION IF EXISTS public.handle_new_user() CASCADE;
DROP FUNCTION IF EXISTS get_daily_study_hours(UUID, DATE) CASCADE;
DROP FUNCTION IF EXISTS get_daily_questions_solved(UUID, DATE) CASCADE;
DROP FUNCTION IF EXISTS get_daily_correct_answers(UUID, DATE) CASCADE;
DROP FUNCTION IF EXISTS create_verification_code(UUID, TEXT) CASCADE;
DROP FUNCTION IF EXISTS verify_email_code(UUID, TEXT) CASCADE;

-- Sonra tabloları kaldırın (sıralama önemli - ilişkiler nedeniyle)
DROP TABLE IF EXISTS subject_progress;
DROP TABLE IF EXISTS daily_goals;
DROP TABLE IF EXISTS study_logs;
DROP TABLE IF EXISTS email_verification_codes;
DROP TABLE IF EXISTS profiles;

-- Supabase Tablo Yapılandırması

-- Profiller Tablosu
CREATE TABLE profiles (
  id UUID REFERENCES auth.users ON DELETE CASCADE PRIMARY KEY,
  name TEXT,
  email TEXT UNIQUE,
  avatar_url TEXT,
  exam_type TEXT,
  learning_style TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- RLS (Row Level Security) Politikaları - Profiller
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Kullanıcılar kendi profillerini görebilir."
  ON profiles FOR SELECT
  USING (auth.uid() = id);

CREATE POLICY "Kullanıcılar kendi profillerini düzenleyebilir."
  ON profiles FOR UPDATE
  USING (auth.uid() = id);

-- Yeni kullanıcı kaydı olduğunda otomatik profil oluşturma
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, email)
  VALUES (new.id, new.email);
  RETURN new;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- E-posta Doğrulama Kodları Tablosu
CREATE TABLE email_verification_codes (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users ON DELETE CASCADE,
  email TEXT NOT NULL,
  code TEXT NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  expires_at TIMESTAMP WITH TIME ZONE DEFAULT (NOW() + INTERVAL '1 hour'),
  is_used BOOLEAN DEFAULT FALSE
);

-- RLS Politikaları - E-posta Doğrulama Kodları
ALTER TABLE email_verification_codes ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Kullanıcılar kendi doğrulama kodlarını görebilir."
  ON email_verification_codes FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Sistem doğrulama kodlarını ekleyebilir."
  ON email_verification_codes FOR INSERT
  WITH CHECK (true);

CREATE POLICY "Sistem doğrulama kodlarını güncelleyebilir."
  ON email_verification_codes FOR UPDATE
  USING (true);

-- Doğrulama kodu oluşturma fonksiyonu
CREATE OR REPLACE FUNCTION create_verification_code(user_uuid UUID, user_email TEXT)
RETURNS TEXT AS $$
DECLARE
  verification_code TEXT;
BEGIN
  -- 6 haneli rastgele kod oluştur
  verification_code := LPAD(FLOOR(RANDOM() * 1000000)::TEXT, 6, '0');
  
  -- Eski kodları kullanıldı olarak işaretle
  UPDATE email_verification_codes
  SET is_used = TRUE
  WHERE user_id = user_uuid AND is_used = FALSE;
  
  -- Yeni kod ekle
  INSERT INTO email_verification_codes (user_id, email, code)
  VALUES (user_uuid, user_email, verification_code);
  
  RETURN verification_code;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Doğrulama kodunu kontrol etme fonksiyonu
CREATE OR REPLACE FUNCTION verify_email_code(user_uuid UUID, verification_code TEXT)
RETURNS BOOLEAN AS $$
DECLARE
  code_exists BOOLEAN;
  code_valid BOOLEAN;
BEGIN
  SELECT EXISTS (
    SELECT 1 FROM email_verification_codes
    WHERE user_id = user_uuid
    AND code = verification_code
    AND is_used = FALSE
    AND expires_at > NOW()
  ) INTO code_valid;
  
  IF code_valid THEN
    -- Kodu kullanıldı olarak işaretle
    UPDATE email_verification_codes
    SET is_used = TRUE
    WHERE user_id = user_uuid AND code = verification_code;
    
    -- Kullanıcının e-posta doğrulama durumunu güncelle
    UPDATE auth.users
    SET email_confirmed_at = NOW()
    WHERE id = user_uuid;
    
    RETURN TRUE;
  ELSE
    RETURN FALSE;
  END IF;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Çalışma Logları Tablosu
CREATE TABLE study_logs (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  date DATE DEFAULT CURRENT_DATE,
  study_hours NUMERIC(5,2) DEFAULT 0,
  questions_solved NUMERIC(5,2) DEFAULT 0,
  correct_answers NUMERIC(5,2) DEFAULT 0,
  subject TEXT,
  notes TEXT,
  practice_test BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- RLS Politikaları - Çalışma Logları
ALTER TABLE study_logs ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Kullanıcılar kendi çalışma loglarını görebilir."
  ON study_logs FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Kullanıcılar kendi çalışma loglarını ekleyebilir."
  ON study_logs FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Kullanıcılar kendi çalışma loglarını düzenleyebilir."
  ON study_logs FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "Kullanıcılar kendi çalışma loglarını silebilir."
  ON study_logs FOR DELETE
  USING (auth.uid() = user_id);

-- Günlük Hedefler Tablosu
CREATE TABLE daily_goals (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE UNIQUE,
  study_hours_target NUMERIC(5,2) DEFAULT 3,
  questions_solved_target NUMERIC(5,2) DEFAULT 50,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- RLS Politikaları - Günlük Hedefler
ALTER TABLE daily_goals ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Kullanıcılar kendi günlük hedeflerini görebilir."
  ON daily_goals FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Kullanıcılar kendi günlük hedeflerini ekleyebilir."
  ON daily_goals FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Kullanıcılar kendi günlük hedeflerini düzenleyebilir."
  ON daily_goals FOR UPDATE
  USING (auth.uid() = user_id);

-- Konu İlerlemesi Tablosu
CREATE TABLE subject_progress (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  subject TEXT NOT NULL,
  completion_percentage NUMERIC(5,2) DEFAULT 0,
  last_study_date DATE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- RLS Politikaları - Konu İlerlemesi
ALTER TABLE subject_progress ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Kullanıcılar kendi konu ilerlemelerini görebilir."
  ON subject_progress FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Kullanıcılar kendi konu ilerlemelerini ekleyebilir."
  ON subject_progress FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Kullanıcılar kendi konu ilerlemelerini düzenleyebilir."
  ON subject_progress FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "Kullanıcılar kendi konu ilerlemelerini silebilir."
  ON subject_progress FOR DELETE
  USING (auth.uid() = user_id);

-- Yardımcı Fonksiyonlar

-- Günlük çalışma saatlerini getiren fonksiyon
CREATE OR REPLACE FUNCTION get_daily_study_hours(user_uuid UUID, target_date DATE)
RETURNS NUMERIC AS $$
BEGIN
  RETURN COALESCE(
    (SELECT SUM(study_hours) 
     FROM study_logs 
     WHERE user_id = user_uuid AND date = target_date),
    0
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Günlük çözülen soru sayısını getiren fonksiyon
CREATE OR REPLACE FUNCTION get_daily_questions_solved(user_uuid UUID, target_date DATE)
RETURNS NUMERIC AS $$
BEGIN
  RETURN COALESCE(
    (SELECT SUM(questions_solved) 
     FROM study_logs 
     WHERE user_id = user_uuid AND date = target_date),
    0
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Günlük doğru cevap sayısını getiren fonksiyon
CREATE OR REPLACE FUNCTION get_daily_correct_answers(user_uuid UUID, target_date DATE)
RETURNS NUMERIC AS $$
BEGIN
  RETURN COALESCE(
    (SELECT SUM(correct_answers) 
     FROM study_logs 
     WHERE user_id = user_uuid AND date = target_date),
    0
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- İndeksler (Performans için)
CREATE INDEX idx_study_logs_user_date ON study_logs(user_id, date);
CREATE INDEX idx_email_verification_codes_user_id ON email_verification_codes(user_id);
CREATE INDEX idx_email_verification_codes_code ON email_verification_codes(code);
CREATE INDEX idx_subject_progress_user_id ON subject_progress(user_id);

-- Temizlik işlemi için fonksiyon (Eski doğrulama kodlarını temizler)
CREATE OR REPLACE FUNCTION cleanup_expired_verification_codes()
RETURNS void AS $$
BEGIN
  DELETE FROM email_verification_codes 
  WHERE expires_at < NOW() - INTERVAL '24 hours';
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Otomatik temizlik için cron job (Supabase'de manuel olarak ayarlanmalı)
-- SELECT cron.schedule('cleanup-verification-codes', '0 2 * * *', 'SELECT cleanup_expired_verification_codes();');