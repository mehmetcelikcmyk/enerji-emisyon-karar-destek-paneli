function sonuc = kullanici_yonetimi(islem, varargin)
%KULLANICI_YONETIMI Giris dogrulama, yeni uyelik kaydi ve analiz gecmisi islemlerini yonetir.
%   Islemler: 'hazirla', 'giris', 'kayit', 'analiz_kaydet', 'gecmis_getir'

    yollar      = proje_yollari();
    uyeDosyasi  = fullfile(yollar.DataProcessed, 'kullanicilar.csv');
    kayitDosyasi= fullfile(yollar.DataProcessed, 'analiz_gecmisi.csv');

    if ~exist(uyeDosyasi, 'file')
        varsayilanUyeler = table( ...
            ["mehmet"; "misafir"], ...
            ["1234"; "1234"], ...
            ["Mehmet Çelik"; "Misafir Araştırmacı"], ...
            ["Bilgisayar Mühendisliği"; "Enerji Politikaları"], ...
            'VariableNames', {'KullaniciAdi', 'Sifre', 'AdSoyad', 'Birim'});
        writetable(varsayilanUyeler, uyeDosyasi, 'Encoding', 'UTF-8');
    end

    switch lower(islem)
        case 'hazirla'
            sonuc = true;

        case 'giris'
            kAdi  = lower(strtrim(string(varargin{1})));
            sifre = strtrim(string(varargin{2}));
            T = readtable(uyeDosyasi, 'Encoding', 'UTF-8', 'TextType', 'string');
            T.KullaniciAdi = string(T.KullaniciAdi);
            T.Sifre        = string(T.Sifre);
            T.AdSoyad      = string(T.AdSoyad);
            T.Birim        = string(T.Birim);
            idx = find(lower(T.KullaniciAdi) == kAdi & T.Sifre == sifre, 1);

            sonuc = struct('Basarili', false, 'Mesaj', "", 'AdSoyad', "", 'KullaniciAdi', "", 'Birim', "");
            if isempty(idx)
                sonuc.Mesaj = "Kullanıcı adı veya şifre hatalı.";
            else
                sonuc.Basarili     = true;
                sonuc.KullaniciAdi = T.KullaniciAdi(idx);
                sonuc.AdSoyad      = T.AdSoyad(idx);
                sonuc.Birim        = T.Birim(idx);
                sonuc.Mesaj        = "Giriş başarılı.";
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

            T = readtable(uyeDosyasi, 'Encoding', 'UTF-8', 'TextType', 'string');
            T.KullaniciAdi = string(T.KullaniciAdi);
            T.Sifre        = string(T.Sifre);
            T.AdSoyad      = string(T.AdSoyad);
            T.Birim        = string(T.Birim);
            if any(lower(T.KullaniciAdi) == kAdi)
                sonuc.Mesaj = "Bu kullanıcı adı zaten kayıtlı, lütfen farklı bir ad seçin.";
                return;
            end

            if strlength(birim) == 0
                birim = "Genel Kullanıcı";
            end

            yeniSatir = table(kAdi, sifre, adSoyad, birim, ...
                'VariableNames', {'KullaniciAdi', 'Sifre', 'AdSoyad', 'Birim'});
            T = [T; yeniSatir];
            writetable(T, uyeDosyasi, 'Encoding', 'UTF-8');

            sonuc.Basarili = true;
            sonuc.Birim    = birim;
            sonuc.Mesaj    = "Hesabınız oluşturuldu.";

        case 'analiz_kaydet'
            veri = varargin{1};
            yeniKayit = table( ...
                string(veri.KullaniciAdi), ...
                string(datestr(now, 'yyyy-mm-dd HH:MM')), ...
                string(veri.Ulke), ...
                veri.HedefYil, ...
                round(veri.RiskEmisyon, 1), ...
                round(veri.PlanEmisyon, 1), ...
                round(veri.YatirimMilyarDolar, 2), ...
                round(veri.GeriDonusYil, 1), ...
                'VariableNames', {'Kullanici', 'Tarih', 'Bolge', 'HedefYil', ...
                'BazEmisyon_Mt', 'PlanEmisyon_Mt', 'Yatirim_MilyarUSD', 'Amortisman_Yil'});

            if exist(kayitDosyasi, 'file')
                eski = readtable(kayitDosyasi, 'Encoding', 'UTF-8', 'TextType', 'string');
                eski.Kullanici = string(eski.Kullanici);
                eski.Tarih     = string(eski.Tarih);
                eski.Bolge     = string(eski.Bolge);
                guncel = [yeniKayit; eski];
            else
                guncel = yeniKayit;
            end
            writetable(guncel, kayitDosyasi, 'Encoding', 'UTF-8');
            sonuc = kayitDosyasi;

        case 'gecmis_getir'
            kAdi = lower(strtrim(string(varargin{1})));
            if exist(kayitDosyasi, 'file')
                T = readtable(kayitDosyasi, 'Encoding', 'UTF-8', 'TextType', 'string');
                T.Kullanici = string(T.Kullanici);
                T.Tarih     = string(T.Tarih);
                T.Bolge     = string(T.Bolge);
                maske = lower(T.Kullanici) == kAdi;
                sonuc = T(maske, :);
            else
                sonuc = table();
            end
    end
end
