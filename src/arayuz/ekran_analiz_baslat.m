function bilesen = ekran_analiz_baslat(ebeveyn, tema, veriPaketi, baslatCallback, profilCallback)
%EKRAN_ANALIZ_BASLAT Sade, buyuk fontlu analiz baslatma ve SQLite gecmis yonetimi ekrani.

    if nargin < 5
        profilCallback = [];
    end

    disIzg = uigridlayout(ebeveyn, [3, 3]);
    disIzg.RowHeight = {'0.6x', 490, '0.8x'};
    disIzg.ColumnWidth = {'1x', 780, '1x'};
    disIzg.Padding = [0, 0, 0, 0];
    disIzg.RowSpacing = 0;
    disIzg.ColumnSpacing = 0;
    disIzg.BackgroundColor = tema.ZeminAcik;

    % Giris ekraniyla ayni aurora zemini
    if isfield(tema, 'SayfaZeminYolu') && exist(tema.SayfaZeminYolu, 'file')
        imgArka = uiimage(disIzg, 'ImageSource', tema.SayfaZeminYolu, 'ScaleMethod', 'fill');
        imgArka.Layout.Row = [1, 3];
        imgArka.Layout.Column = [1, 3];
    end

    [kartDis, kartGovde, lblSagKullanici] = kart_yardimcisi('ana_kart', disIzg, tema, ...
        'Analiz Kurulumu', '', tema.YesilVurgu);
    kartDis.Layout.Row = 2;
    kartDis.Layout.Column = 2;

    ic = uigridlayout(kartGovde, [3, 1]);
    ic.RowHeight = {215, 54, '1x'};
    ic.Padding = [30, 20, 30, 18];
    ic.RowSpacing = 18;
    ic.BackgroundColor = tema.KartBeyaz;

    form = uigridlayout(ic, [4, 2]);
    form.RowHeight = {24, 42, 24, 56};
    form.ColumnWidth = {'1x', '1x'};
    form.Padding = [8, 0, 8, 0];
    form.ColumnSpacing = 32;
    form.RowSpacing = 10;
    form.BackgroundColor = tema.KartBeyaz;

    uilabel(form, 'Text', 'Ülke Seçimi', 'FontName', tema.YaziTipi, ...
        'FontSize', 14, 'FontWeight', 'bold', 'FontColor', tema.MetinKoyu);
    uilabel(form, 'Text', 'Enerji Kaynağı', 'FontName', tema.YaziTipi, ...
        'FontSize', 14, 'FontWeight', 'bold', 'FontColor', tema.MetinKoyu);

    ddUlke = uidropdown(form, 'Items', veriPaketi.Ulkeler, 'Value', 'Türkiye', ...
        'FontName', tema.YaziTipi, 'FontSize', 14, 'BackgroundColor', tema.InputZemin);
    ddKaynak = uidropdown(form, 'Items', [{'Tüm Kaynaklar'}, veriPaketi.Kaynaklar], ...
        'Value', 'Tüm Kaynaklar', 'FontName', tema.YaziTipi, 'FontSize', 14, 'BackgroundColor', tema.InputZemin);

    lblYil = uilabel(form, 'Text', 'Yıl Aralığı   2000 – 2024', ...
        'FontName', tema.YaziTipi, 'FontSize', 14, 'FontWeight', 'bold', 'FontColor', tema.MaviVurgu);
    uilabel(form, 'Text', 'Karbon Vergisi Seviyesi', 'FontName', tema.YaziTipi, ...
        'FontSize', 14, 'FontWeight', 'bold', 'FontColor', tema.MetinKoyu);

    rangeAktif = true;
    try
        sldYil = uislider(form, 'range', 'Limits', [2000, 2024], 'Value', [2000, 2024], ...
            'MajorTicks', [2000, 2008, 2016, 2024], 'MinorTicks', [], ...
            'FontName', tema.YaziTipi, 'FontSize', 11.5, 'ValueChangedFcn', @(~,~) yilGuncelle());
    catch
        rangeAktif = false;
        sldYil = uislider(form, 'Limits', [2000, 2022], 'Value', 2000, 'ValueChangedFcn', @(~,~) yilGuncelle());
    end

    ddVergi = uidropdown(form, ...
        'Items', {'Düşük — 50 $ / ton', 'Orta — 85 $ / ton', 'Yüksek — 130 $ / ton'}, ...
        'ItemsData', [50, 85, 130], 'Value', 85, ...
        'FontName', tema.YaziTipi, 'FontSize', 14, 'BackgroundColor', tema.InputZemin);

    btnBaslat = uibutton(ic, 'push', 'Text', 'Analizi Başlat', ...
        'FontName', tema.YaziTipi, 'FontSize', 16, 'FontWeight', 'bold', ...
        'BackgroundColor', tema.YesilVurgu, 'FontColor', [1, 1, 1], ...
        'ButtonPushedFcn', @(~,~) baslatCallback(mevcutSecimiAl()));

    altIzg = uigridlayout(ic, [2, 1], 'RowHeight', {28, '1x'}, 'Padding', [0, 2, 0, 0], 'RowSpacing', 6, 'BackgroundColor', tema.KartBeyaz);
    gecmisBas = uigridlayout(altIzg, [1, 3], 'ColumnWidth', {'1x', 135, 135}, ...
        'Padding', [0, 0, 0, 0], 'ColumnSpacing', 8, 'BackgroundColor', tema.KartBeyaz);
    uilabel(gecmisBas, 'Text', 'Son Kayıtlı Analizler (SQLite)', ...
        'FontName', tema.YaziTipi, 'FontSize', 13, 'FontWeight', 'bold', 'FontColor', tema.MetinOrta);
    uibutton(gecmisBas, 'push', 'Text', 'Profili Güncelle', ...
        'FontName', tema.YaziTipi, 'FontSize', 11.5, 'FontWeight', 'bold', ...
        'BackgroundColor', [0.92, 0.96, 0.99], 'FontColor', tema.MaviVurgu, ...
        'ButtonPushedFcn', @(~,~) profilGuncelleAc());
    uibutton(gecmisBas, 'push', 'Text', 'Seçili Kaydı Sil', ...
        'FontName', tema.YaziTipi, 'FontSize', 11.5, 'FontWeight', 'bold', ...
        'BackgroundColor', [0.99, 0.93, 0.93], 'FontColor', tema.KirmiziUyari, ...
        'ButtonPushedFcn', @(~,~) seciliKaydiSil());

    tblGecmis = uitable(altIzg, 'FontName', tema.YaziTipi, 'FontSize', 12.5, 'RowStriping', 'on', ...
        'SelectionType', 'row', 'CellSelectionCallback', @(~, e) satirSecildi(e));

    aktifKullanici = "";
    aktifAdSoyad   = "";
    kayitIdleri    = [];
    seciliSatirIdx = 1;

    function satirSecildi(ev)
        if ~isempty(ev.Indices)
            seciliSatirIdx = ev.Indices(1, 1);
        end
    end

    function seciliKaydiSil()
        if isempty(kayitIdleri) || seciliSatirIdx < 1 || seciliSatirIdx > numel(kayitIdleri)
            return;
        end
        kullanici_yonetimi('analiz_sil', kayitIdleri(seciliSatirIdx));
        gecmisiYenile(aktifKullanici, aktifAdSoyad);
    end

    function profilGuncelleAc()
        if strlength(aktifKullanici) == 0, return; end
        cevap = inputdlg({'Ad Soyad', 'Bölüm / Birim'}, 'SQLite Profil Güncelle', [1, 40; 1, 40], ...
            {char(aktifAdSoyad), 'Bilgisayar Mühendisliği'});
        if isempty(cevap), return; end
        yeniAd    = strtrim(string(cevap{1}));
        yeniBirim = strtrim(string(cevap{2}));
        if strlength(yeniAd) >= 2
            kullanici_yonetimi('profil_guncelle', aktifKullanici, yeniAd, yeniBirim);
            aktifAdSoyad = yeniAd;
            lblSagKullanici.Text = char(yeniAd);
            if ~isempty(profilCallback)
                profilCallback(yeniAd, yeniBirim);
            end
        end
    end

    function yilGuncelle()
        if rangeAktif
            v = round(sldYil.Value);
            if v(2) - v(1) < 2
                if v(2) <= 2022, v(2) = v(1) + 2; else, v(1) = v(2) - 2; end
            end
            sldYil.Value = v;
            lblYil.Text = sprintf('Dönem   %d – %d', v(1), v(2));
        else
            b1 = round(sldYil.Value);
            sldYil.Value = b1;
            lblYil.Text = sprintf('Dönem   %d – 2024', b1);
        end
    end

    function ayarlar = mevcutSecimiAl()
        ayarlar = struct();
        ayarlar.Ulke = ddUlke.Value;
        if strcmp(ddKaynak.Value, 'Tüm Kaynaklar')
            ayarlar.KaynakIdx = 0;
            ayarlar.KaynakAdi = 'Tüm Kaynaklar';
        else
            ayarlar.KaynakIdx = find(strcmp(veriPaketi.Kaynaklar, ddKaynak.Value), 1);
            ayarlar.KaynakAdi = ddKaynak.Value;
        end
        if rangeAktif
            v = round(sldYil.Value);
            ayarlar.BasYil = v(1);
            ayarlar.BitYil = v(2);
        else
            ayarlar.BasYil = round(sldYil.Value);
            ayarlar.BitYil = 2024;
        end
        ayarlar.KarbonVergisiUSD = ddVergi.Value;
    end

    function gecmisiYenile(kullaniciAdi, adSoyad)
        aktifKullanici = string(kullaniciAdi);
        aktifAdSoyad   = string(adSoyad);
        lblSagKullanici.Text = char(adSoyad);
        T = kullanici_yonetimi('gecmis_getir', kullaniciAdi);
        if isempty(T) || height(T) == 0
            kayitIdleri = [];
            bos = table("Kayıt yok", "-", "-", "-", "-", ...
                'VariableNames', {'Tarih', 'Bolge', 'HedefYil', 'PlanEmisyon', 'Yatirim'});
            tblGecmis.Data = bos;
            tblGecmis.ColumnName = {'Tarih', 'Bölge', 'Hedef Yıl', 'Hedef Emisyon', 'Yatırım'};
        else
            nGoster = min(4, height(T));
            kayitIdleri = double(T.id(1:nGoster));
            seciliSatirIdx = 1;
            T = T(1:nGoster, {'Tarih', 'Bolge', 'HedefYil', 'PlanEmisyon_Mt', 'Yatirim_MilyarUSD'});
            tblGecmis.Data = T;
            tblGecmis.ColumnName = {'Tarih', 'Bölge', 'Hedef Yıl', 'Emisyon (Mt)', 'Yatırım ($)'};
        end
    end

    bilesen = struct('BtnBaslat', btnBaslat, 'GecmisiYenile', @gecmisiYenile);
end
