function sonuc = veritabani_yonetimi(islem, varargin)
%VERITABANI_YONETIMI MATLAB native sqlite() ile tek merkezden SQLite CRUD islemlerini yonetir.
%   Veri tabani: data/enerji_karar_destek.db
%   Tablolar: kullanicilar, enerji_verileri, analiz_gecmisi, ayak_izi_kayitlari

    yollar = proje_yollari();
    dbYolu = yollar.VeriTabaniYolu;

    % Ilk kurulumda .db dosyasini ve 4 tabloyu olustur
    if ~exist(dbYolu, 'file')
        conn = sqlite(dbYolu, "create");
        temizle = onCleanup(@() close(conn));
        tablolariKur(conn);
        varsayilanUyeleriEkle(conn);
        clear temizle
    end

    conn = sqlite(dbYolu);
    temizle = onCleanup(@() close(conn));

    switch lower(islem)
        case 'hazirla'
            tablolariKur(conn);
            varsayilanUyeleriEkle(conn);
            eskiSifreleriHashle(conn);
            sonuc = dbYolu;

        case 'enerji_oku'
            tablolariKur(conn);
            sonuc = fetch(conn, [ ...
                'SELECT Ulke, Yil, ' ...
                'Tuketim_Komur_TWh, Tuketim_Dogalgaz_TWh, Tuketim_Petrol_TWh, ' ...
                'Tuketim_Hidro_TWh, Tuketim_Ruzgar_TWh, Tuketim_Gunes_TWh, Tuketim_Nukleer_TWh, ' ...
                'Emisyon_Komur_Mt, Emisyon_Dogalgaz_Mt, Emisyon_Petrol_Mt, ' ...
                'Emisyon_Hidro_Mt, Emisyon_Ruzgar_Mt, Emisyon_Gunes_Mt, Emisyon_Nukleer_Mt, ' ...
                'Sektor_Sanayi_TWh, Sektor_Ulasim_TWh, Sektor_Konut_TWh, Sektor_Ticaret_TWh, Sektor_Tarim_TWh, ' ...
                'Toplam_Enerji_TWh, Toplam_Emisyon_MtCO2, Yenilenebilir_Pay_Yuzde, DusukKarbon_Pay_Yuzde, Karbon_Yogunlugu_kgMWh ' ...
                'FROM enerji_verileri ORDER BY Ulke, Yil']);
            if ~isempty(sonuc) && height(sonuc) > 0
                sonuc.Ulke = string(sonuc.Ulke);
            end

        case 'enerji_yaz'
            tablo = varargin{1};
            tablolariKur(conn);
            execute(conn, 'DELETE FROM enerji_verileri');
            sqlwrite(conn, 'enerji_verileri', tablo);
            sonuc = height(tablo);

        case 'kullanici_dogrula'
            kAdi  = sqlTemizle(lower(strtrim(string(varargin{1}))));
            sifre = sqlTemizle(strtrim(string(varargin{2})));
            sorgu = sprintf("SELECT KullaniciAdi, Sifre, AdSoyad, Birim FROM kullanicilar WHERE lower(KullaniciAdi) = '%s' AND Sifre = '%s' LIMIT 1", kAdi, sifre);
            sonuc = fetch(conn, char(sorgu));

        case 'kullanici_var_mi'
            kAdi = sqlTemizle(lower(strtrim(string(varargin{1}))));
            sorgu = sprintf("SELECT COUNT(*) AS Sayi FROM kullanicilar WHERE lower(KullaniciAdi) = '%s'", kAdi);
            T = fetch(conn, char(sorgu));
            sonuc = double(T.Sayi(1)) > 0;

        case 'kullanici_ekle'
            yeniSatir = varargin{1};
            sqlwrite(conn, 'kullanicilar', yeniSatir);
            sonuc = true;

        case 'kullanici_guncelle'
            kAdi    = sqlTemizle(lower(strtrim(string(varargin{1}))));
            adSoyad = sqlTemizle(strtrim(string(varargin{2})));
            birim   = sqlTemizle(strtrim(string(varargin{3})));
            sorgu = sprintf("UPDATE kullanicilar SET AdSoyad = '%s', Birim = '%s' WHERE lower(KullaniciAdi) = '%s'", ...
                adSoyad, birim, kAdi);
            execute(conn, char(sorgu));
            sonuc = true;

        case 'analiz_ekle'
            yeniKayit = varargin{1};
            tablolariKur(conn);
            sqlwrite(conn, 'analiz_gecmisi', yeniKayit);
            sonuc = dbYolu;

        case 'analiz_sil'
            kayitId = round(double(varargin{1}));
            tablolariKur(conn);
            execute(conn, sprintf('DELETE FROM analiz_gecmisi WHERE id = %d', kayitId));
            sonuc = true;

        case 'analiz_getir'
            kAdi = sqlTemizle(lower(strtrim(string(varargin{1}))));
            tablolariKur(conn);
            sorgu = sprintf([ ...
                'SELECT id, Kullanici, Tarih, Bolge, HedefYil, BazEmisyon_Mt, PlanEmisyon_Mt, ' ...
                'Yatirim_MilyarUSD, Amortisman_Yil, Algoritma ' ...
                'FROM analiz_gecmisi WHERE lower(Kullanici) = ''%s'' ORDER BY id DESC'], char(kAdi));
            sonuc = fetch(conn, sorgu);
            if ~isempty(sonuc) && height(sonuc) > 0
                sonuc.Kullanici = string(sonuc.Kullanici);
                sonuc.Tarih     = string(sonuc.Tarih);
                sonuc.Bolge     = string(sonuc.Bolge);
                sonuc.Algoritma = string(sonuc.Algoritma);
            end

        case 'ayak_izi_ekle'
            yeniKayit = varargin{1};
            tablolariKur(conn);
            sqlwrite(conn, 'ayak_izi_kayitlari', yeniKayit);
            sonuc = dbYolu;

        case 'ayak_izi_getir'
            kAdi = sqlTemizle(lower(strtrim(string(varargin{1}))));
            tablolariKur(conn);
            sorgu = sprintf([ ...
                'SELECT Tarih, KarbonTon, SuLitre, DunyaSayisi, AgacSayisi, Durum ' ...
                'FROM ayak_izi_kayitlari WHERE lower(Kullanici) = ''%s'' ORDER BY id DESC'], char(kAdi));
            sonuc = fetch(conn, sorgu);
    end
end

function tablolariKur(conn)
    execute(conn, [ ...
        'CREATE TABLE IF NOT EXISTS kullanicilar (' ...
        'id INTEGER PRIMARY KEY AUTOINCREMENT, ' ...
        'KullaniciAdi TEXT UNIQUE NOT NULL, ' ...
        'Sifre TEXT NOT NULL, ' ...
        'AdSoyad TEXT NOT NULL, ' ...
        'Birim TEXT, ' ...
        'KayitTarihi TEXT)']);

    execute(conn, [ ...
        'CREATE TABLE IF NOT EXISTS enerji_verileri (' ...
        'id INTEGER PRIMARY KEY AUTOINCREMENT, ' ...
        'Ulke TEXT NOT NULL, ' ...
        'Yil INTEGER NOT NULL, ' ...
        'Tuketim_Komur_TWh REAL, Tuketim_Dogalgaz_TWh REAL, Tuketim_Petrol_TWh REAL, ' ...
        'Tuketim_Hidro_TWh REAL, Tuketim_Ruzgar_TWh REAL, Tuketim_Gunes_TWh REAL, Tuketim_Nukleer_TWh REAL, ' ...
        'Emisyon_Komur_Mt REAL, Emisyon_Dogalgaz_Mt REAL, Emisyon_Petrol_Mt REAL, ' ...
        'Emisyon_Hidro_Mt REAL, Emisyon_Ruzgar_Mt REAL, Emisyon_Gunes_Mt REAL, Emisyon_Nukleer_Mt REAL, ' ...
        'Sektor_Sanayi_TWh REAL, Sektor_Ulasim_TWh REAL, Sektor_Konut_TWh REAL, Sektor_Ticaret_TWh REAL, Sektor_Tarim_TWh REAL, ' ...
        'Toplam_Enerji_TWh REAL, Toplam_Emisyon_MtCO2 REAL, ' ...
        'Yenilenebilir_Pay_Yuzde REAL, DusukKarbon_Pay_Yuzde REAL, Karbon_Yogunlugu_kgMWh REAL)']);

    execute(conn, [ ...
        'CREATE TABLE IF NOT EXISTS analiz_gecmisi (' ...
        'id INTEGER PRIMARY KEY AUTOINCREMENT, ' ...
        'Kullanici TEXT NOT NULL, ' ...
        'Tarih TEXT NOT NULL, ' ...
        'Bolge TEXT NOT NULL, ' ...
        'HedefYil INTEGER, ' ...
        'BazEmisyon_Mt REAL, ' ...
        'PlanEmisyon_Mt REAL, ' ...
        'Yatirim_MilyarUSD REAL, ' ...
        'Amortisman_Yil REAL, ' ...
        'Algoritma TEXT)']);

    execute(conn, [ ...
        'CREATE TABLE IF NOT EXISTS ayak_izi_kayitlari (' ...
        'id INTEGER PRIMARY KEY AUTOINCREMENT, ' ...
        'Kullanici TEXT NOT NULL, ' ...
        'Tarih TEXT NOT NULL, ' ...
        'KarbonTon REAL, ' ...
        'SuLitre REAL, ' ...
        'DunyaSayisi REAL, ' ...
        'AgacSayisi INTEGER, ' ...
        'Durum TEXT)']);
end

function varsayilanUyeleriEkle(conn)
    T = fetch(conn, 'SELECT COUNT(*) AS Sayi FROM kullanicilar');
    if double(T.Sayi(1)) == 0
        simdi = string(datetime('now', 'Format', 'yyyy-MM-dd HH:mm'));
        h1234 = sha256Hex("1234");
        varsayilanUyeler = table( ...
            ["mehmet"; "misafir"], ...
            [h1234; h1234], ...
            ["Mehmet Çelik"; "Misafir Araştırmacı"], ...
            ["Bilgisayar Mühendisliği"; "Enerji Politikaları"], ...
            [simdi; simdi], ...
            'VariableNames', {'KullaniciAdi', 'Sifre', 'AdSoyad', 'Birim', 'KayitTarihi'});
        sqlwrite(conn, 'kullanicilar', varsayilanUyeler);
    end
end

function eskiSifreleriHashle(conn)
    % Mevcut duz metin sifreleri otomatik olarak SHA-256 ozetine donusturur
    T = fetch(conn, 'SELECT id, Sifre FROM kullanicilar');
    for i = 1:height(T)
        s = string(T.Sifre(i));
        if strlength(s) ~= 64
            h = sha256Hex(s);
            execute(conn, sprintf("UPDATE kullanicilar SET Sifre = '%s' WHERE id = %d", h, double(T.id(i))));
        end
    end
end

function ozet = sha256Hex(metin)
    md = java.security.MessageDigest.getInstance('SHA-256');
    baytlar = typecast(md.digest(uint8(char(string(metin)))), 'uint8');
    ozet = string(lower(reshape(dec2hex(baytlar, 2)', 1, [])));
end

function temiz = sqlTemizle(metin)
    temiz = replace(string(metin), "'", "''");
end
