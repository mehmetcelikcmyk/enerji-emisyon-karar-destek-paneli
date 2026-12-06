function bilesen = ekran_karar_raporu(ebeveyn, tema, kaydetCallback, pdfCallback)
%EKRAN_KARAR_RAPORU Son Adim: Tablo karmasasindan uzak, gorsel karar ozeti ve A4 PDF rapor ciktisi.

    dis = kart_yardimcisi('sayfa_zemini', ebeveyn, tema, [30, 12, 30, 14]);

    [~, govde, lblSagBilgi] = kart_yardimcisi('ana_kart', dis, tema, ...
        'Karar Özeti ve Eylem Planı', '', tema.YesilVurgu);

    ic = uigridlayout(govde, [3, 1]);
    ic.RowHeight = {92, '1x', 48};
    ic.Padding = [24, 14, 24, 14];
    ic.RowSpacing = 14;
    ic.BackgroundColor = tema.KartBeyaz;

    % --- 1. UST DORT ANA SONUC KARTI ---
    ustKartlar = uigridlayout(ic, [1, 4], 'Padding', [0, 0, 0, 0], 'ColumnSpacing', 16, 'BackgroundColor', tema.KartBeyaz);
    [lblDusus, lblDususAlt]     = kart_yardimcisi('metrik_kutusu', ustKartlar, tema, 'Karbon Düşüşü', [0.93, 0.99, 0.95], tema.YesilVurgu);
    [lblVergi, lblVergiAlt]     = kart_yardimcisi('metrik_kutusu', ustKartlar, tema, 'Yıllık Vergi Kazancı', [0.94, 0.97, 1.00], tema.MaviVurgu);
    [lblYatirim, lblYatirimAlt] = kart_yardimcisi('metrik_kutusu', ustKartlar, tema, 'Toplam Yatırım', [0.99, 0.96, 0.92], tema.TuruncuVurgu);
    [lblAmorti, lblAmortiAlt]   = kart_yardimcisi('metrik_kutusu', ustKartlar, tema, 'Kendini Ödeme', [0.96, 0.95, 1.00], [0.49, 0.23, 0.93]);

    % --- 2. ORTA BOLUM: SOLDA KIYASLAMA GRAFIGI, SAGDA 3 NET OZET BLOKU ---
    orta = uigridlayout(ic, [1, 2], 'ColumnWidth', {'1.15x', '1x'}, ...
        'Padding', [0, 0, 0, 0], 'ColumnSpacing', 22, 'BackgroundColor', tema.KartBeyaz);

    % Sol: Yatay cubuk grafigi (Mevcut vs Risk vs Plan)
    solPnl = uipanel(orta, 'BorderType', 'none', 'BackgroundColor', [0.975, 0.985, 0.995]);
    solIzg = uigridlayout(solPnl, [1, 1], 'Padding', [14, 12, 16, 12], 'BackgroundColor', [0.975, 0.985, 0.995]);
    axOzet = uiaxes(solIzg);
    kart_yardimcisi('eksen_stili', axOzet, tema);
    axOzet.BackgroundColor = [0.975, 0.985, 0.995];
    axOzet.Color = [0.975, 0.985, 0.995];

    % Sag: 3 net eylem ve karsilik blogu
    sagIzg = uigridlayout(orta, [3, 1], 'RowHeight', {'1x', '1x', '1x'}, ...
        'Padding', [0, 0, 0, 0], 'RowSpacing', 12, 'BackgroundColor', tema.KartBeyaz);

    [lblBlok1Bas, lblBlok1Deger, lblBlok1Alt] = ozetBlokuOlustur(sagIzg, tema, [0.94, 0.98, 0.96], tema.YesilVurgu);
    [lblBlok2Bas, lblBlok2Deger, lblBlok2Alt] = ozetBlokuOlustur(sagIzg, tema, [0.95, 0.97, 1.00], tema.MaviVurgu);
    [lblBlok3Bas, lblBlok3Deger, lblBlok3Alt] = ozetBlokuOlustur(sagIzg, tema, [0.99, 0.97, 0.93], tema.TuruncuVurgu);

    lblBlok1Bas.Text = 'TEMİZ ENERJİ PAYI VE SANTRAL PLANI';
    lblBlok2Bas.Text = 'YILLIK KARBON VERGİSİ ETKİSİ';
    lblBlok3Bas.Text = 'GÜNLÜK HAYAT KARŞILIĞI';

    % --- 3. ALT DUGME SERIDI ---
    altIzg = uigridlayout(ic, [1, 3], 'ColumnWidth', {'1x', 240, 220}, ...
        'Padding', [0, 0, 0, 0], 'ColumnSpacing', 14, 'BackgroundColor', tema.KartBeyaz);
    lblKayitBilgi = uilabel(altIzg, 'Text', '', 'FontName', tema.YaziTipi, ...
        'FontSize', 13, 'FontWeight', 'bold', 'FontColor', tema.YesilVurgu);

    btnPdf = uibutton(altIzg, 'push', 'Text', 'A4 PDF Rapor İndir', ...
        'FontName', tema.YaziTipi, 'FontSize', 14, 'FontWeight', 'bold', ...
        'BackgroundColor', tema.MaviVurgu, 'FontColor', [1, 1, 1], ...
        'Tooltip', 'Analiz sonuçlarını düzenli bir A4 yönetici raporu şablonuna basar', ...
        'ButtonPushedFcn', @(~,~) pdfIndir());

    btnKaydet = uibutton(altIzg, 'push', 'Text', 'Kaydet ve CSV İndir', ...
        'FontName', tema.YaziTipi, 'FontSize', 14, 'FontWeight', 'bold', ...
        'BackgroundColor', tema.YesilVurgu, 'FontColor', [1, 1, 1], ...
        'ButtonPushedFcn', @(~,~) raporuKaydet());

    sonRaporPaketi = struct();

    function guncelle(ayarlar, ~, tahmin, sim)
        lblSagBilgi.Text = sprintf('%s   •   Hedef %d', ayarlar.Ulke, tahmin.HedefYil);

        aracMilyon  = sim.EngellenenEmisyon * 0.217;
        agacMilyar  = (sim.EngellenenEmisyon * 45.5) / 1000;
        evMilyon    = sim.ToplamEkKapasiteGW * 0.55;
        vergiKazanc = max(0, sim.EskiVergiMilyar - sim.YeniVergiMilyar);

        % 1. Ust 4 metrik karti
        lblDusus.Text    = sprintf('-%.1f Milyon Ton', sim.EngellenenEmisyon);
        lblDususAlt.Text = sprintf('%%%.0f salım azalması sağlandı', sim.GerceklesenAzaltimYuzde);

        lblVergi.Text    = sprintf('%.1f Milyar $', vergiKazanc);
        lblVergiAlt.Text = sprintf('Yıllık toplam %.1f Milyar $ kazanç', sim.YillikToplamKazancMilyar);

        lblYatirim.Text    = sprintf('%.1f Milyar $', sim.ToplamYatirimMilyar);
        lblYatirimAlt.Text = sprintf('%.1f GW Güneş  +  %.1f GW Rüzgar', sim.GerekenGunesGW, sim.GerekenRuzgarGW);

        if sim.GeriDonusYil > 0
            lblAmorti.Text = sprintf('%.1f Yıl', sim.GeriDonusYil);
        else
            lblAmorti.Text = '-';
        end
        lblAmortiAlt.Text = char(sim.DurumBaslik);
        if sim.HedefSaglandi
            lblAmortiAlt.FontColor = tema.YesilVurgu;
        else
            lblAmortiAlt.FontColor = tema.KirmiziUyari;
        end

        % 2. Sol yatay kiyaslama grafigi
        cla(axOzet);
        degerler = [sim.YeniToplamEmisyon, tahmin.HedefDegerPoli, sim.EskiToplamEmisyon];
        etiketler = {'Önerilen Plan', sprintf('%d Riski', tahmin.HedefYil), sprintf('Mevcut (%d)', ayarlar.BitYil)};
        b = barh(axOzet, 1:3, degerler, 0.54);
        b.FaceColor = 'flat';
        b.EdgeColor = 'none';
        b.CData = [tema.YesilVurgu; tema.KirmiziUyari; tema.MaviVurgu];
        yticks(axOzet, 1:3);
        yticklabels(axOzet, etiketler);
        xlim(axOzet, [0, max(degerler) * 1.28]);
        xlabel(axOzet, 'Yıllık Karbon Salımı (Milyon Ton)', 'FontWeight', 'bold');
        title(axOzet, sprintf('%s Emisyon Senaryosu Karşılaştırması', ayarlar.Ulke), ...
            'FontSize', 13.5, 'FontWeight', 'bold', 'Color', tema.MetinKoyu);
        for i = 1:3
            text(axOzet, degerler(i) + max(degerler) * 0.025, i, sprintf('%.1f Mt', degerler(i)), ...
                'FontName', tema.YaziTipi, 'FontSize', 12, 'FontWeight', 'bold', 'Color', tema.MetinKoyu);
        end

        % 3. Sag 3 ozet bloku
        lblBlok1Deger.Text = sprintf('%%%.1f   →   %%%.1f', sim.EskiYenilenebilirPay, sim.YeniYenilenebilirPay);
        lblBlok1Alt.Text   = sprintf('Toplam %.1f GW yeni santral ile %.0f Milyon ev elektriğine denk üretim', ...
            sim.ToplamEkKapasiteGW, evMilyon);

        lblBlok2Deger.Text = sprintf('%.1f Milyar $   →   %.1f Milyar $', sim.EskiVergiMilyar, sim.YeniVergiMilyar);
        lblBlok2Alt.Text   = sprintf('Önlem alınmazsa %d yılında vergi yükü %.1f Milyar $ seviyesine çıkar', ...
            tahmin.HedefYil, tahmin.VergiRiskiMilyar);

        lblBlok3Deger.Text = sprintf('%.1f Milyon Araç  •  %.1f Milyar Ağaç', aracMilyon, agacMilyar);
        lblBlok3Alt.Text   = sprintf('%s için engellenen yıllık karbonun günlük hayattaki karşılığı', ayarlar.Ulke);

        % 4. CSV ve A4 PDF sablonu icin eksiksiz veri paketi
        gostergeler = [
            "Yıllık Karbon Salımı";
            "Toplam Enerji Tüketimi";
            "Yenilenebilir Enerji Payı";
            "Yıllık Karbon Vergisi";
            "Yeni Santral Gücü";
            "Toplam Yatırım Bütçesi";
            "Yatırım Geri Dönüşü";
            "Günlük Hayat Eşdeğeri"
        ];
        mevcutSutun = [
            string(sprintf('%.1f Milyon Ton', sim.EskiToplamEmisyon));
            string(sprintf('%.0f TWh', sim.EskiToplamEnerji));
            string(sprintf('%%%.1f', sim.EskiYenilenebilirPay));
            string(sprintf('%.2f Milyar $', sim.EskiVergiMilyar));
            "0 GW"; "0 Milyar $"; "-"; "Baz Durum"
        ];
        riskSutun = [
            string(sprintf('%.1f Milyon Ton', tahmin.HedefDegerPoli));
            "Artışta"; "Sınırlı";
            string(sprintf('%.2f Milyar $', tahmin.VergiRiskiMilyar));
            "-"; "-"; "-"; "Yüksek Maliyet Riski"
        ];
        planSutun = [
            string(sprintf('%.1f Milyon Ton (-%%%.0f)', sim.YeniToplamEmisyon, sim.GerceklesenAzaltimYuzde));
            string(sprintf('%.0f TWh', sim.YeniToplamEnerji));
            string(sprintf('%%%.1f', sim.YeniYenilenebilirPay));
            string(sprintf('%.2f Milyar $', sim.YeniVergiMilyar));
            string(sprintf('%.1f GW', sim.ToplamEkKapasiteGW));
            string(sprintf('%.1f Milyar $', sim.ToplamYatirimMilyar));
            string(sprintf('%.1f Yıl', sim.GeriDonusYil));
            string(sprintf('%.1f Milyon Araç / %.1f Mrd Ağaç', aracMilyon, agacMilyar))
        ];
        tabloVeri = table(gostergeler, mevcutSutun, riskSutun, planSutun, ...
            'VariableNames', {'Gosterge', 'Mevcut', 'Risk', 'Plan'});

        sonRaporPaketi = struct( ...
            'Tablo', tabloVeri, ...
            'Ulke', ayarlar.Ulke, ...
            'Algoritma', tahmin.Algoritma, ...
            'BasYil', ayarlar.BasYil, ...
            'BitYil', ayarlar.BitYil, ...
            'HedefYil', tahmin.HedefYil, ...
            'EskiToplamEmisyon', sim.EskiToplamEmisyon, ...
            'RiskEmisyon', tahmin.HedefDegerPoli, ...
            'PlanEmisyon', sim.YeniToplamEmisyon, ...
            'EngellenenEmisyon', sim.EngellenenEmisyon, ...
            'AzaltimYuzde', sim.GerceklesenAzaltimYuzde, ...
            'EskiYenPay', sim.EskiYenilenebilirPay, ...
            'YeniYenPay', sim.YeniYenilenebilirPay, ...
            'EskiVergi', sim.EskiVergiMilyar, ...
            'RiskVergi', tahmin.VergiRiskiMilyar, ...
            'YeniVergi', sim.YeniVergiMilyar, ...
            'GunesGW', sim.GerekenGunesGW, ...
            'RuzgarGW', sim.GerekenRuzgarGW, ...
            'ToplamGW', sim.ToplamEkKapasiteGW, ...
            'YatirimMilyar', sim.ToplamYatirimMilyar, ...
            'YatirimMilyarDolar', sim.ToplamYatirimMilyar, ...
            'YillikKazanc', sim.YillikToplamKazancMilyar, ...
            'GeriDonusYil', sim.GeriDonusYil, ...
            'HedefSaglandi', sim.HedefSaglandi, ...
            'EskiEmisyon', sim.EskiEmisyon, ...
            'YeniEmisyon', sim.YeniEmisyon);
        lblKayitBilgi.Text = '';
    end

    function raporuKaydet()
        if isempty(fieldnames(sonRaporPaketi)), return; end
        kaydetCallback(sonRaporPaketi);
        lblKayitBilgi.Text = '✔ Senaryo SQLite veri tabanına kaydedildi ve CSV indirildi';
    end

    function pdfIndir()
        if isempty(fieldnames(sonRaporPaketi)), return; end
        pdfYolu = pdfCallback(sonRaporPaketi);
        [~, ad, uz] = fileparts(pdfYolu);
        lblKayitBilgi.Text = sprintf('✔ A4 PDF rapor kaydedildi — %s%s', ad, uz);
    end

    bilesen = struct('Guncelle', @guncelle, 'BtnKaydet', btnKaydet, 'BtnPdf', btnPdf);
end

function [lblBas, lblDeger, lblAlt] = ozetBlokuOlustur(ebeveyn, tema, arkaRenk, vurguRenk)
    pnl = uipanel(ebeveyn, 'BorderType', 'none', 'BackgroundColor', arkaRenk);
    izg = uigridlayout(pnl, [1, 2], 'ColumnWidth', {5, '1x'}, ...
        'Padding', [0, 0, 0, 0], 'ColumnSpacing', 0, 'BackgroundColor', arkaRenk);
    uipanel(izg, 'BorderType', 'none', 'BackgroundColor', vurguRenk);

    ic = uigridlayout(izg, [3, 1], 'RowHeight', {18, 30, '1x'}, ...
        'Padding', [16, 10, 16, 10], 'RowSpacing', 2, 'BackgroundColor', arkaRenk);
    lblBas = uilabel(ic, 'Text', '', 'FontName', tema.YaziTipi, ...
        'FontSize', 10.5, 'FontWeight', 'bold', 'FontColor', vurguRenk);
    lblDeger = uilabel(ic, 'Text', '-', 'FontName', tema.YaziTipi, ...
        'FontSize', 18.5, 'FontWeight', 'bold', 'FontColor', tema.MetinKoyu);
    lblAlt = uilabel(ic, 'Text', '', 'FontName', tema.YaziTipi, ...
        'FontSize', 12, 'FontColor', tema.MetinOrta, 'WordWrap', 'on');
end
