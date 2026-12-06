function sonuc = kullanici_yonetimi(islem, varargin)
%KULLANICI_YONETIMI SHA-256 sifre ozeti ve tam SQLite CRUD ile oturum, profil ve gecmis yonetimi.
%   Islemler: 'hazirla', 'giris', 'kayit', 'profil_guncelle', 'analiz_kaydet', 'analiz_sil',
%             'gecmis_getir', 'ayak_izi_kaydet', 'ayak_izi_getir'

    veritabani_yonetimi('hazirla');

    switch lower(islem)
        case 'hazirla'
            sonuc = true;

        case 'giris'
            kAdi      = lower(strtrim(string(varargin{1})));
            sifreHash = sifreSha256(strtrim(string(varargin{2})));
            T = veritabani_yonetimi('kullanici_dogrula', kAdi, sifreHash);

            sonuc = struct('Basarili', false, 'Mesaj', "", 'AdSoyad', "", 'KullaniciAdi', "", 'Birim', "");
            if isempty(T) || height(T) == 0
                sonuc.Mesaj = "Kullanıcı adı veya şifre hatalı.";
            else
                sonuc.Basarili     = true;
                sonuc.KullaniciAdi = string(T.KullaniciAdi(1));
                sonuc.AdSoyad      = string(T.AdSoyad(1));
                sonuc.Birim        = string(T.Birim(1));
                sonuc.Mesaj        = "SQLite ve SHA-256 doğrulaması başarılı.";
            end

        case 'kayit'
            adSoyad = strtrim(string(varargin{1}));
            kAdi    = lower(strtrim(string(varargin{2})));
            birim   = strtrim(string(varargin{3}));
            sifre   = strtrim(string(varargin{4}));

            sonuc = struct('Basarili', false, 'Mesaj', "", 'AdSoyad', adSoyad, 'KullaniciAdi', kAdi, 'Birim', birim);

            if strlength(adSoyad) < 2 || strlength(kAdi) < 3 || strlength(sifre) < 3
                sonuc.Mesaj = "Lütfen ad soyad, kullanıcı adı ve en az 3 karakterli şifre girin.";
                return;
            end

            if veritabani_yonetimi('kullanici_var_mi', kAdi)
                sonuc.Mesaj = "Bu kullanıcı adı zaten kayıtlı, lütfen farklı bir ad seçin.";
                return;
            end

            if strlength(birim) == 0
                birim = "Genel Kullanıcı";
            end

            simdi = string(datetime('now', 'Format', 'yyyy-MM-dd HH:mm'));
            yeniSatir = table(kAdi, sifreSha256(sifre), adSoyad, birim, simdi, ...
                'VariableNames', {'KullaniciAdi', 'Sifre', 'AdSoyad', 'Birim', 'KayitTarihi'});
            veritabani_yonetimi('kullanici_ekle', yeniSatir);

            sonuc.Basarili = true;
            sonuc.Birim    = birim;
            sonuc.Mesaj    = "Hesabınız SHA-256 şifreleme ile SQLite veri tabanına kaydedildi.";

        case 'profil_guncelle'
            kAdi    = lower(strtrim(string(varargin{1})));
            adSoyad = strtrim(string(varargin{2}));
            birim   = strtrim(string(varargin{3}));
            if strlength(adSoyad) < 2
                sonuc = false;
                return;
            end
            sonuc = veritabani_yonetimi('kullanici_guncelle', kAdi, adSoyad, birim);

        case 'analiz_kaydet'
            veri = varargin{1};
            algoritma = "GPR + SVR + RF";
            if isfield(veri, 'Algoritma') && strlength(string(veri.Algoritma)) > 0
                algoritma = string(veri.Algoritma);
            end
            yeniKayit = table( ...
                string(veri.KullaniciAdi), ...
                string(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')), ...
                string(veri.Ulke), ...
                double(veri.HedefYil), ...
                round(double(veri.RiskEmisyon), 1), ...
                round(double(veri.PlanEmisyon), 1), ...
                round(double(veri.YatirimMilyarDolar), 2), ...
                round(double(veri.GeriDonusYil), 1), ...
                algoritma, ...
                'VariableNames', {'Kullanici', 'Tarih', 'Bolge', 'HedefYil', ...
                'BazEmisyon_Mt', 'PlanEmisyon_Mt', 'Yatirim_MilyarUSD', 'Amortisman_Yil', 'Algoritma'});

            sonuc = veritabani_yonetimi('analiz_ekle', yeniKayit);

        case 'analiz_sil'
            kayitId = varargin{1};
            sonuc = veritabani_yonetimi('analiz_sil', kayitId);

        case 'gecmis_getir'
            kAdi = lower(strtrim(string(varargin{1})));
            sonuc = veritabani_yonetimi('analiz_getir', kAdi);

        case 'ayak_izi_kaydet'
            veri = varargin{1};
            yeniKayit = table( ...
                string(veri.KullaniciAdi), ...
                string(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')), ...
                round(double(veri.KarbonTon), 2), ...
                round(double(veri.SuLitre), 0), ...
                round(double(veri.DunyaSayisi), 2), ...
                round(double(veri.AgacSayisi), 0), ...
                string(veri.Durum), ...
                'VariableNames', {'Kullanici', 'Tarih', 'KarbonTon', 'SuLitre', 'DunyaSayisi', 'AgacSayisi', 'Durum'});
            sonuc = veritabani_yonetimi('ayak_izi_ekle', yeniKayit);

        case 'ayak_izi_getir'
            kAdi = lower(strtrim(string(varargin{1})));
            sonuc = veritabani_yonetimi('ayak_izi_getir', kAdi);
    end
end

function ozet = sifreSha256(metin)
    md = java.security.MessageDigest.getInstance('SHA-256');
    baytlar = typecast(md.digest(uint8(char(string(metin)))), 'uint8');
    ozet = string(lower(reshape(dec2hex(baytlar, 2)', 1, [])));
end
