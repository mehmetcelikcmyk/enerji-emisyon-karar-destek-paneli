classdef EnerjiKararDestekApp < matlab.apps.AppBase
%ENERJIKARARDESTEKAPP Iki Bagimsiz Modullu Web Portal Mimarisi
%   Sayfa 0: Giris ve Kayit
%   Sayfa 1: Ana Menu (Modul Secimi)
%   --- MODUL A: ULKE ENERJI VE EMISYON ANALIZI ---
%   Sayfa 2: Analiz Kurulumu
%   Sayfa 3: Adim 1 - Mevcut Durum ve Kiyaslama
%   Sayfa 4: Adim 2 - Gelecek Emisyon Tahmini
%   Sayfa 5: Adim 3 - Yatirim ve Donusum Plani
%   Sayfa 6: Adim 4 - Karar Ozeti ve PDF Rapor
%   --- MODUL B: COP31 DENEYIM VE KISISEL AYAK IZI ---
%   Sayfa 7: COP31 1926-2100 Atmosfer Kabinleri
%   Sayfa 8: Kisisel Karbon ve Su Ayak Izi Hesaplayici

    properties (Access = public)
        UIFigure            matlab.ui.Figure
        AnaIzgara           matlab.ui.container.GridLayout

        % 1. Sabit Ust Marka Basligi (Her sayfada Organik Logo + Proje Adi)
        UstMarkaPanel       matlab.ui.container.Panel
        ImgLogo             matlab.ui.control.Image
        LblProjeTamAdi      matlab.ui.control.Label
        LblAktifKullanici   matlab.ui.control.Label
        BtnCikis            matlab.ui.control.Button

        % 2. Baglama Gore Degisen Ust Menu Alani (Analiz Menusu veya COP31 Menusu)
        MenuSahnePanel      matlab.ui.container.Panel
        PnlMenuAnaliz       matlab.ui.container.Panel
        PnlMenuCop          matlab.ui.container.Panel

        BtnAnalizGeri       matlab.ui.control.Button
        BtnMenuKurulum      matlab.ui.control.Button
        BtnMenu1            matlab.ui.control.Button
        BtnMenu2            matlab.ui.control.Button
        BtnMenu3            matlab.ui.control.Button
        BtnMenu4            matlab.ui.control.Button

        BtnCopGeri          matlab.ui.control.Button
        BtnCopKabin         matlab.ui.control.Button
        BtnCopAyakIzi       matlab.ui.control.Button

        % 3. Gecis Animasyon Seridi
        GecisDisPanel       matlab.ui.container.Panel
        GecisIzgara         matlab.ui.container.GridLayout
        GecisDolgu          matlab.ui.container.Panel

        % 4. Sayfa Sahnesi (9 Bagimsiz Ekran)
        SahneIzgara         matlab.ui.container.GridLayout
        PnlGiris            matlab.ui.container.Panel
        PnlAnaMenu          matlab.ui.container.Panel
        PnlBaslat           matlab.ui.container.Panel
        PnlAdim1            matlab.ui.container.Panel
        PnlAdim2            matlab.ui.container.Panel
        PnlAdim3            matlab.ui.container.Panel
        PnlAdim4Rapor       matlab.ui.container.Panel
        PnlCopKabin         matlab.ui.container.Panel
        PnlCopAyakIzi       matlab.ui.container.Panel

        % 5. Alt Sirali Adim Cubugu (Yalnizca Ulke Analizi adimlarinda)
        AltBarPanel         matlab.ui.container.Panel
        BtnOnceki           matlab.ui.control.Button
        LblAdimDurumu       matlab.ui.control.Label
        BtnSonraki          matlab.ui.control.Button

        % Alt Ekran Modulleri
        ModGiris            struct
        ModAnaMenu          struct
        ModBaslat           struct
        ModAdim1            struct
        ModAdim2            struct
        ModAdim3            struct
        ModRapor            struct
        ModCopKabin         struct
        ModAyakIzi          struct
    end

    properties (Access = private)
        Tema                struct
        VeriPaketi          struct
        AktifOturum         struct
        AktifAyarlar        struct
        SonTeshis           struct
        SonTahmin           struct
        SonSimulasyon       struct
        AktifSayfa          double = 0
        AnalizHazirMi       logical = false
    end

    methods (Access = public)

        function app = EnerjiKararDestekApp()
            srcDizin = fileparts(mfilename('fullpath'));
            addpath(genpath(srcDizin));
            app.Tema        = tema_ve_logo_hazirla(false);
            app.VeriPaketi  = veri_katmani_olustur(false);
            app.AktifOturum = struct('KullaniciAdi', "", 'AdSoyad', "");

            kabuguKur(app);
            registerApp(app, app.UIFigure);

            sayfayaGit(app, 0, false);
            movegui(app.UIFigure, 'center');
            app.UIFigure.Visible = 'on';

            if nargout == 0
                clear app
            end
        end

        function sayfayaGit(app, sayfaNo, animasyonluMu)
            if nargin < 3
                animasyonluMu = true;
            end
            if sayfaNo >= 3 && sayfaNo <= 6 && ~app.AnalizHazirMi
                sayfaNo = 2;
            end

            % COP31 kabin sayfasindan cikilirken zamanlayiciyi durdur
            if ~isempty(app.ModCopKabin) && isfield(app.ModCopKabin, 'AnimasyonuDurdur') && sayfaNo ~= 7
                app.ModCopKabin.AnimasyonuDurdur();
            end

            app.AktifSayfa = sayfaNo;

            if animasyonluMu && strcmp(app.UIFigure.Visible, 'on')
                gecisAnimasyonu(app);
            end

            paneller = {app.PnlGiris, app.PnlAnaMenu, app.PnlBaslat, app.PnlAdim1, ...
                        app.PnlAdim2, app.PnlAdim3, app.PnlAdim4Rapor, app.PnlCopKabin, app.PnlCopAyakIzi};
            for i = 1:numel(paneller)
                if (i - 1) == sayfaNo
                    paneller{i}.Visible = 'on';
                else
                    paneller{i}.Visible = 'off';
                end
            end

            % Ust kullanici durumu
            if sayfaNo == 0
                app.LblAktifKullanici.Text = '';
                app.BtnCikis.Visible = 'off';
            else
                app.LblAktifKullanici.Text = char(app.AktifOturum.AdSoyad);
                app.BtnCikis.Visible = 'on';
            end

            % Menu ve alt cubuk duzeni (Ana Menu ve Giris'te alt menu gizli)
            if sayfaNo <= 1
                app.MenuSahnePanel.Visible = 'off';
                app.PnlMenuAnaliz.Visible  = 'off';
                app.PnlMenuCop.Visible     = 'off';
                app.AltBarPanel.Visible    = 'off';
                app.AnaIzgara.RowHeight    = {68, 0, 3, '1x', 0};

            elseif sayfaNo >= 2 && sayfaNo <= 6
                % MODUL A: ULKE ANALIZI MENUSU
                app.MenuSahnePanel.Visible = 'on';
                app.PnlMenuAnaliz.Visible  = 'on';
                app.PnlMenuCop.Visible     = 'off';

                analizDugmeleri = {app.BtnMenuKurulum, app.BtnMenu1, app.BtnMenu2, app.BtnMenu3, app.BtnMenu4};
                analizSayfalari = [2, 3, 4, 5, 6];
                for m = 1:numel(analizDugmeleri)
                    if m >= 2 && ~app.AnalizHazirMi
                        analizDugmeleri{m}.Enable = 'off';
                    else
                        analizDugmeleri{m}.Enable = 'on';
                    end
                    if analizSayfalari(m) == sayfaNo
                        analizDugmeleri{m}.BackgroundColor = app.Tema.MaviVurgu;
                        analizDugmeleri{m}.FontColor = [1, 1, 1];
                    else
                        analizDugmeleri{m}.BackgroundColor = [0.92, 0.96, 0.99];
                        analizDugmeleri{m}.FontColor = app.Tema.MetinKoyu;
                    end
                end

                if sayfaNo >= 3
                    app.AnaIzgara.RowHeight = {68, 54, 3, '1x', 58};
                    app.AltBarPanel.Visible = 'on';
                    adimBasliklar = {
                        'Adım 1 / 4   •   Mevcut Durum', ...
                        'Adım 2 / 4   •   Emisyon Tahmini', ...
                        'Adım 3 / 4   •   Yatırım Planı', ...
                        'Adım 4 / 4   •   Karar Özeti'
                    };
                    ileriYazilar = {
                        'Emisyon Tahmini  →', ...
                        'Yatırım Planı  →', ...
                        'Karar Özeti  →', ...
                        'Yeni Analiz'
                    };
                    idx = sayfaNo - 2;
                    app.LblAdimDurumu.Text = sprintf('%s   —   %s', adimBasliklar{idx}, app.AktifAyarlar.Ulke);
                    app.BtnSonraki.Text = ileriYazilar{idx};
                    if idx == 1
                        app.BtnOnceki.Text = '←  Kurulum';
                    else
                        app.BtnOnceki.Text = '←  Önceki';
                    end
                else
                    app.AltBarPanel.Visible = 'off';
                    app.AnaIzgara.RowHeight = {68, 54, 3, '1x', 0};
                end

            else
                % MODUL B: COP31 DENEYIM VE KISISEL AYAK IZI MENUSU
                app.MenuSahnePanel.Visible = 'on';
                app.PnlMenuAnaliz.Visible  = 'off';
                app.PnlMenuCop.Visible     = 'on';
                app.AltBarPanel.Visible    = 'off';
                app.AnaIzgara.RowHeight    = {68, 54, 3, '1x', 0};

                if sayfaNo == 7
                    app.BtnCopKabin.BackgroundColor   = app.Tema.TurkuazVurgu;
                    app.BtnCopKabin.FontColor         = [1, 1, 1];
                    app.BtnCopAyakIzi.BackgroundColor = [0.92, 0.96, 0.99];
                    app.BtnCopAyakIzi.FontColor       = app.Tema.MetinKoyu;
                else
                    app.BtnCopAyakIzi.BackgroundColor = app.Tema.YesilVurgu;
                    app.BtnCopAyakIzi.FontColor       = [1, 1, 1];
                    app.BtnCopKabin.BackgroundColor   = [0.92, 0.96, 0.99];
                    app.BtnCopKabin.FontColor         = app.Tema.MetinKoyu;
                end
            end

            if sayfaNo == 7 && ~isempty(app.ModCopKabin)
                app.ModCopKabin.AnimasyonuBaslat();
            end
        end

        function delete(app)
            if ~isempty(app.ModCopKabin) && isfield(app.ModCopKabin, 'TemizleTimer')
                app.ModCopKabin.TemizleTimer();
            end
            if isvalid(app.UIFigure)
                delete(app.UIFigure);
            end
        end
    end

    methods (Access = private)

        function kabuguKur(app)
            T = app.Tema;
            app.UIFigure = uifigure('Visible', 'off');
            app.UIFigure.Name = T.ProjeAdi;
            app.UIFigure.Position = [55, 40, 1380, 820];
            app.UIFigure.Color = T.ZeminAcik;

            app.AnaIzgara = uigridlayout(app.UIFigure, [5, 1]);
            app.AnaIzgara.RowHeight = {68, 0, 3, '1x', 0};
            app.AnaIzgara.ColumnWidth = {'1x'};
            app.AnaIzgara.Padding = [0, 0, 0, 0];
            app.AnaIzgara.RowSpacing = 0;
            app.AnaIzgara.BackgroundColor = T.ZeminAcik;

            % --- 1. CANLI OKYANUS-ZUMRUT GECISLI UST MARKA CUBUGU ---
            app.UstMarkaPanel = uipanel(app.AnaIzgara, 'BorderType', 'none', 'BackgroundColor', [0.043, 0.165, 0.285]);
            ust = uigridlayout(app.UstMarkaPanel, [3, 9]);
            ust.ColumnWidth = {24, 52, 14, '1x', 14, 200, 14, 96, 24};
            ust.RowHeight = {9, '1x', 9};
            ust.Padding = [0, 0, 0, 0];
            ust.ColumnSpacing = 0;
            ust.RowSpacing = 0;
            ust.BackgroundColor = [0.043, 0.165, 0.285];

            if exist(T.UstBarYolu, 'file')
                imgUst = uiimage(ust, 'ImageSource', T.UstBarYolu, 'ScaleMethod', 'fill');
                imgUst.Layout.Row = [1, 3];
                imgUst.Layout.Column = [1, 9];
            end

            app.ImgLogo = uiimage(ust, 'ImageSource', T.LogoYolu, 'ScaleMethod', 'fit');
            app.ImgLogo.Layout.Row = 2; app.ImgLogo.Layout.Column = 2;

            app.LblProjeTamAdi = uilabel(ust, 'Text', T.ProjeAdi, ...
                'FontName', T.YaziTipi, 'FontSize', 18, 'FontWeight', 'bold', 'FontColor', [1, 1, 1]);
            app.LblProjeTamAdi.Layout.Row = 2; app.LblProjeTamAdi.Layout.Column = 4;

            app.LblAktifKullanici = uilabel(ust, 'Text', '', 'FontName', T.YaziTipi, ...
                'FontSize', 14.5, 'FontWeight', 'bold', 'FontColor', [0.76, 0.98, 0.92], 'HorizontalAlignment', 'right');
            app.LblAktifKullanici.Layout.Row = 2; app.LblAktifKullanici.Layout.Column = 6;

            app.BtnCikis = uibutton(ust, 'push', 'Text', 'Çıkış', 'FontName', T.YaziTipi, ...
                'FontSize', 13.5, 'FontWeight', 'bold', 'BackgroundColor', [0.07, 0.28, 0.38], ...
                'FontColor', [1, 1, 1], 'ButtonPushedFcn', @(~,~) oturumuKapat(app));
            app.BtnCikis.Layout.Row = 2; app.BtnCikis.Layout.Column = 8;

            % --- 2. BELIRGIN VE YUKSEK KONTRASTLI UST MENU ALANI ---
            app.MenuSahnePanel = uipanel(app.AnaIzgara, 'BorderType', 'none', 'BackgroundColor', [1, 1, 1], 'Visible', 'off');
            menuSahne = uigridlayout(app.MenuSahnePanel, [1, 1], 'Padding', [0, 0, 0, 0], 'BackgroundColor', [1, 1, 1]);

            % 2A: Ulke Analizi Menusu
            app.PnlMenuAnaliz = sahnePaneli(menuSahne, [1, 1, 1]);
            mA = uigridlayout(app.PnlMenuAnaliz, [1, 6], 'ColumnWidth', {168, '0.9x', '1x', '1x', '1x', '1x'}, ...
                'RowHeight', {40}, 'Padding', [28, 7, 28, 7], 'ColumnSpacing', 12, 'BackgroundColor', [1, 1, 1]);
            app.BtnAnalizGeri  = anaMenuDonDugmesi(app, mA);
            app.BtnMenuKurulum = menuElemani(app, mA, 'Kurulum', 2);
            app.BtnMenu1       = menuElemani(app, mA, '1. Mevcut Durum', 3);
            app.BtnMenu2       = menuElemani(app, mA, '2. Emisyon Tahmini', 4);
            app.BtnMenu3       = menuElemani(app, mA, '3. Yatırım Planı', 5);
            app.BtnMenu4       = menuElemani(app, mA, '4. Karar Özeti', 6);

            % 2B: COP31 Deneyim ve Ayak Izi Menusu
            app.PnlMenuCop = sahnePaneli(menuSahne, [1, 1, 1]);
            mC = uigridlayout(app.PnlMenuCop, [1, 4], 'ColumnWidth', {168, 330, 330, '1x'}, ...
                'RowHeight', {40}, 'Padding', [28, 7, 28, 7], 'ColumnSpacing', 14, 'BackgroundColor', [1, 1, 1]);
            app.BtnCopGeri    = anaMenuDonDugmesi(app, mC);
            app.BtnCopKabin   = menuElemani(app, mC, '1926 – 2100 Atmosfer Kabinleri', 7);
            app.BtnCopAyakIzi = menuElemani(app, mC, 'Kişisel Karbon ve Su Ayak İzi', 8);
            uilabel(mC, 'Text', '');

            % --- 3. GECIS ANIMASYON SERIDI ---
            app.GecisDisPanel = uipanel(app.AnaIzgara, 'BorderType', 'none', 'BackgroundColor', T.KenarGri);
            app.GecisIzgara = uigridlayout(app.GecisDisPanel, [1, 2], 'ColumnWidth', {0, '1x'}, ...
                'Padding', [0, 0, 0, 0], 'ColumnSpacing', 0, 'BackgroundColor', T.KenarGri);
            app.GecisDolgu = uipanel(app.GecisIzgara, 'BorderType', 'none', 'BackgroundColor', T.YesilVurgu);
            uipanel(app.GecisIzgara, 'BorderType', 'none', 'BackgroundColor', T.KenarGri);

            % --- 4. ORTA SAYFA SAHNESI ---
            app.SahneIzgara = uigridlayout(app.AnaIzgara, [1, 1], 'Padding', [0, 0, 0, 0], 'BackgroundColor', T.ZeminAcik);
            app.PnlGiris      = sahnePaneli(app.SahneIzgara, T.ZeminAcik);
            app.PnlAnaMenu    = sahnePaneli(app.SahneIzgara, T.ZeminAcik);
            app.PnlBaslat     = sahnePaneli(app.SahneIzgara, T.ZeminAcik);
            app.PnlAdim1      = sahnePaneli(app.SahneIzgara, T.ZeminAcik);
            app.PnlAdim2      = sahnePaneli(app.SahneIzgara, T.ZeminAcik);
            app.PnlAdim3      = sahnePaneli(app.SahneIzgara, T.ZeminAcik);
            app.PnlAdim4Rapor = sahnePaneli(app.SahneIzgara, T.ZeminAcik);
            app.PnlCopKabin   = sahnePaneli(app.SahneIzgara, T.ZeminAcik);
            app.PnlCopAyakIzi = sahnePaneli(app.SahneIzgara, T.ZeminAcik);

            app.ModGiris    = ekran_giris_kayit(app.PnlGiris, T, @(uye) oturumAcildi(app, uye));
            app.ModAnaMenu  = ekran_ana_menu(app.PnlAnaMenu, T, @() sayfayaGit(app, 2, true), @() sayfayaGit(app, 7, true));
            app.ModBaslat   = ekran_analiz_baslat(app.PnlBaslat, T, app.VeriPaketi, ...
                @(ayar) analiziBaslat(app, ayar), @(ad, brm) profilGuncellendi(app, ad, brm));
            app.ModAdim1    = ekran_mevcut_durum(app.PnlAdim1, T, app.VeriPaketi);
            app.ModAdim2    = ekran_emisyon_tahmini(app.PnlAdim2, T, app.VeriPaketi, @() altHesaplariYenile(app));
            app.ModAdim3    = ekran_simulasyon(app.PnlAdim3, T, app.VeriPaketi, @() raporuYenile(app));
            app.ModRapor    = ekran_karar_raporu(app.PnlAdim4Rapor, T, ...
                @(rapor) senaryoKaydetVeIndir(app, rapor), @(rapor) pdfRaporOlustur(app, rapor));
            app.ModCopKabin = ekran_cop31_mavi_alan(app.PnlCopKabin, T, app.VeriPaketi);
            app.ModAyakIzi  = ekran_ayak_izi(app.PnlCopAyakIzi, T, @(veri) ayakIziKaydet(app, veri));

            % --- 5. ALT SIRALI ILERLEME CUBUGU ---
            app.AltBarPanel = uipanel(app.AnaIzgara, 'BorderType', 'none', 'BackgroundColor', T.KartBeyaz, 'Visible', 'off');
            altDis = uigridlayout(app.AltBarPanel, [2, 1], 'RowHeight', {1, '1x'}, ...
                'Padding', [0, 0, 0, 0], 'RowSpacing', 0, 'BackgroundColor', T.KartBeyaz);
            uipanel(altDis, 'BorderType', 'none', 'BackgroundColor', T.KenarGri);

            altIzg = uigridlayout(altDis, [1, 3], 'ColumnWidth', {180, '1x', 240}, ...
                'Padding', [30, 8, 30, 8], 'BackgroundColor', T.KartBeyaz);

            app.BtnOnceki = uibutton(altIzg, 'push', 'Text', '←  Önceki', ...
                'FontName', T.YaziTipi, 'FontSize', 14, 'FontWeight', 'bold', ...
                'BackgroundColor', [0.94, 0.96, 0.99], 'FontColor', T.MetinKoyu, ...
                'ButtonPushedFcn', @(~,~) adimGeri(app));

            app.LblAdimDurumu = uilabel(altIzg, 'Text', '', 'FontName', T.YaziTipi, ...
                'FontSize', 14, 'FontWeight', 'bold', 'FontColor', T.MetinOrta, 'HorizontalAlignment', 'center');

            app.BtnSonraki = uibutton(altIzg, 'push', 'Text', 'Sonraki  →', ...
                'FontName', T.YaziTipi, 'FontSize', 14, 'FontWeight', 'bold', ...
                'BackgroundColor', T.MaviVurgu, 'FontColor', [1, 1, 1], ...
                'ButtonPushedFcn', @(~,~) adimIleri(app));
        end

        function btn = anaMenuDonDugmesi(app, ebeveyn)
            btn = uibutton(ebeveyn, 'push', 'Text', '←  Ana Menü', ...
                'FontName', app.Tema.YaziTipi, 'FontSize', 14, 'FontWeight', 'bold', ...
                'BackgroundColor', [0.06, 0.16, 0.28], 'FontColor', [1, 1, 1], ...
                'ButtonPushedFcn', @(~,~) sayfayaGit(app, 1, true));
        end

        function btn = menuElemani(app, ebeveyn, metin, hedefSayfa)
            btn = uibutton(ebeveyn, 'push', 'Text', metin, ...
                'FontName', app.Tema.YaziTipi, 'FontSize', 14, 'FontWeight', 'bold', ...
                'BackgroundColor', [0.92, 0.96, 0.99], 'FontColor', app.Tema.MetinKoyu, ...
                'ButtonPushedFcn', @(~,~) sayfayaGit(app, hedefSayfa, true));
        end

        function gecisAnimasyonu(app)
            try
                for r = [0.25, 0.60, 0.90, 1.00]
                    app.GecisIzgara.ColumnWidth = {sprintf('%.2fx', r), sprintf('%.2fx', max(0.02, 1 - r))};
                    drawnow limitrate;
                    pause(0.022);
                end
                pause(0.03);
                app.GecisIzgara.ColumnWidth = {0, '1x'};
                drawnow limitrate;
            catch
            end
        end

        function oturumAcildi(app, uyeBilgi)
            app.AktifOturum = uyeBilgi;
            app.ModBaslat.GecmisiYenile(uyeBilgi.KullaniciAdi, uyeBilgi.AdSoyad);
            sayfayaGit(app, 1, true);
        end

        function oturumuKapat(app)
            if ~isempty(app.ModCopKabin)
                app.ModCopKabin.AnimasyonuDurdur();
            end
            app.AktifOturum = struct('KullaniciAdi', "", 'AdSoyad', "");
            app.AnalizHazirMi = false;
            sayfayaGit(app, 0, true);
        end

        function analiziBaslat(app, ayarlar)
            app.AktifAyarlar  = ayarlar;
            app.AnalizHazirMi = true;

            dlg = [];
            if strcmp(app.UIFigure.Visible, 'on')
                try
                    dlg = uiprogressdlg(app.UIFigure, 'Title', 'Analiz Başlatılıyor', ...
                        'Message', sprintf('%s verileri hazırlanıyor...', ayarlar.Ulke), 'Value', 0.25);
                    pause(0.16);
                catch
                    dlg = [];
                end
            end

            altTablo = seciliAltTablo(app);
            app.SonTeshis = app.ModAdim1.Guncelle(altTablo, ayarlar);

            if ~isempty(dlg) && isvalid(dlg)
                dlg.Value = 0.65;
                dlg.Message = 'Tahmin ve yatırım modelleri hesaplanıyor...';
                pause(0.16);
            end

            app.SonTahmin     = app.ModAdim2.Guncelle(altTablo, ayarlar);
            app.SonSimulasyon = app.ModAdim3.Guncelle(altTablo, ayarlar);
            app.ModRapor.Guncelle(ayarlar, app.SonTeshis, app.SonTahmin, app.SonSimulasyon);

            if ~isempty(dlg) && isvalid(dlg)
                dlg.Value = 1.0;
                pause(0.10);
                close(dlg);
            end

            app.ModAdim1.AltGrafikSec(1);
            sayfayaGit(app, 3, true);

            if strcmp(app.UIFigure.Visible, 'on')
                app.ModAdim1.CanliTrendCiz();
            end
        end

        function altHesaplariYenile(app)
            if ~app.AnalizHazirMi, return; end
            altTablo = seciliAltTablo(app);
            app.SonTahmin = app.ModAdim2.Guncelle(altTablo, app.AktifAyarlar);
            app.ModRapor.Guncelle(app.AktifAyarlar, app.SonTeshis, app.SonTahmin, app.SonSimulasyon);
        end

        function raporuYenile(app)
            if ~app.AnalizHazirMi, return; end
            altTablo = seciliAltTablo(app);
            app.SonSimulasyon = app.ModAdim3.Guncelle(altTablo, app.AktifAyarlar);
            app.ModRapor.Guncelle(app.AktifAyarlar, app.SonTeshis, app.SonTahmin, app.SonSimulasyon);
        end

        function altTablo = seciliAltTablo(app)
            T = app.VeriPaketi.Tablo;
            A = app.AktifAyarlar;
            altTablo = T((T.Ulke == string(A.Ulke)) & (T.Yil >= A.BasYil) & (T.Yil <= A.BitYil), :);
        end

        function adimGeri(app)
            if app.AktifSayfa > 2 && app.AktifSayfa <= 6
                sayfayaGit(app, app.AktifSayfa - 1, true);
            end
        end

        function adimIleri(app)
            if app.AktifSayfa >= 3 && app.AktifSayfa <= 5
                sayfayaGit(app, app.AktifSayfa + 1, true);
            elseif app.AktifSayfa == 6
                app.ModBaslat.GecmisiYenile(app.AktifOturum.KullaniciAdi, app.AktifOturum.AdSoyad);
                sayfayaGit(app, 2, true);
            end
        end

        function tamYol = senaryoKaydetVeIndir(app, rapor)
            rapor.KullaniciAdi = app.AktifOturum.KullaniciAdi;
            kullanici_yonetimi('analiz_kaydet', rapor);
            app.ModBaslat.GecmisiYenile(app.AktifOturum.KullaniciAdi, app.AktifOturum.AdSoyad);

            yollar = proje_yollari();
            temizUlke = regexprep(rapor.Ulke, '[^a-zA-Z0-9]', '_');
            dosyaAdi = sprintf('Karar_Ozeti_%s_%d.csv', temizUlke, rapor.HedefYil);
            tamYol = fullfile(yollar.DataProcessed, dosyaAdi);
            writetable(rapor.Tablo, tamYol, 'Encoding', 'UTF-8');
        end

        function pdfYolu = pdfRaporOlustur(app, rapor)
            yollar = proje_yollari();
            temizUlke = regexprep(rapor.Ulke, '[^a-zA-Z0-9]', '_');
            dosyaAdi = sprintf('Karar_Destek_Raporu_%s_%d.pdf', temizUlke, rapor.HedefYil);
            pdfYolu = fullfile(yollar.DocsRaporlar, dosyaAdi);
            rapor.KullaniciAdSoyad = app.AktifOturum.AdSoyad;
            rapor.Kaynaklar = app.VeriPaketi.Kaynaklar;
            pdf_rapor_sablonu_olustur(rapor, app.Tema, pdfYolu);
        end

        function ayakIziKaydet(app, veri)
            veri.KullaniciAdi = app.AktifOturum.KullaniciAdi;
            kullanici_yonetimi('ayak_izi_kaydet', veri);
        end

        function profilGuncellendi(app, yeniAd, yeniBirim)
            app.AktifOturum.AdSoyad = yeniAd;
            app.AktifOturum.Birim   = yeniBirim;
            app.LblAktifKullanici.Text = char(yeniAd);
        end
    end
end

function pnl = sahnePaneli(ebeveyn, arkaRenk)
    pnl = uipanel(ebeveyn, 'BorderType', 'none', 'BackgroundColor', arkaRenk, 'Visible', 'off');
    pnl.Layout.Row = 1;
    pnl.Layout.Column = 1;
end
