function bilesen = ekran_emisyon_tahmini(ebeveyn, tema, veriPaketi, degisimCallback)
%EKRAN_EMISYON_TAHMINI Adim 2: Makine ogrenmesi (SVR, GPR, Rastgele Orman) ile emisyon tahmini ekrani.

    dis = kart_yardimcisi('sayfa_zemini', ebeveyn, tema, [30, 12, 30, 14]);

    [~, govde, lblSagBilgi] = kart_yardimcisi('ana_kart', dis, tema, ...
        'Makine Öğrenmesi ile Emisyon Tahmini', '', tema.MaviVurgu);

    ic = uigridlayout(govde, [3, 1]);
    ic.RowHeight = {86, '1x', 92};
    ic.Padding = [24, 10, 24, 14];
    ic.RowSpacing = 12;
    ic.BackgroundColor = tema.KartBeyaz;

    ayar = uigridlayout(ic, [3, 3]);
    ayar.RowHeight = {22, 16, 44};
    ayar.ColumnWidth = {'1.25x', '0.95x', '1.15x'};
    ayar.Padding = [6, 0, 6, 0];
    ayar.ColumnSpacing = 24;
    ayar.RowSpacing = 2;
    ayar.BackgroundColor = tema.KartBeyaz;

    uilabel(ayar, 'Text', 'Makine Öğrenmesi Algoritması', 'FontName', tema.YaziTipi, 'FontSize', 13.5, 'FontWeight', 'bold');
    uilabel(ayar, 'Text', 'Grafik Görünümü', 'FontName', tema.YaziTipi, 'FontSize', 13.5, 'FontWeight', 'bold');
    lblHedef = uilabel(ayar, 'Text', 'Hedef Yıl   2035', ...
        'FontName', tema.YaziTipi, 'FontSize', 13.5, 'FontWeight', 'bold', 'FontColor', tema.MaviVurgu);

    uilabel(ayar, 'Text', '4 öznitelikli fitrgp, fitrsvm ve fitrensemble eğitimi', ...
        'FontName', tema.YaziTipi, 'FontSize', 10.5, 'FontColor', tema.MetinSoluk);
    uilabel(ayar, 'Text', 'Tek model veya üç ML algoritmasını yan yana izle', ...
        'FontName', tema.YaziTipi, 'FontSize', 10.5, 'FontColor', tema.MetinSoluk);
    uilabel(ayar, 'Text', 'İleriye dönük projeksiyon ve vergi riski yılı', ...
        'FontName', tema.YaziTipi, 'FontSize', 10.5, 'FontColor', tema.MetinSoluk);

    ddAlgoritma = uidropdown(ayar, ...
        'Items', {'Gauss Süreci (GPR)', 'Destek Vektör Regresyonu (SVR)', 'Rastgele Orman (RF)'}, ...
        'Value', 'Gauss Süreci (GPR)', 'FontName', tema.YaziTipi, 'FontSize', 13, ...
        'BackgroundColor', tema.InputZemin, 'ValueChangedFcn', @(~,~) parametreDegisti());

    ddGorunum = uidropdown(ayar, ...
        'Items', {'Üç ML Modelini Kıyasla', 'Sadece Seçili ML Modeli'}, ...
        'Value', 'Üç ML Modelini Kıyasla', 'FontName', tema.YaziTipi, 'FontSize', 13, ...
        'BackgroundColor', tema.InputZemin, 'ValueChangedFcn', @(~,~) parametreDegisti());

    sldHedef = uislider(ayar, 'Limits', [2026, 2040], 'Value', 2035, ...
        'MajorTicks', [2026, 2030, 2035, 2040], 'MinorTicks', [], ...
        'FontName', tema.YaziTipi, 'FontSize', 11, 'ValueChangedFcn', @(~,~) parametreDegisti());

    grafIzg = uigridlayout(ic, [1, 1], 'Padding', [8, 2, 14, 2], 'BackgroundColor', tema.KartBeyaz);
    axTahmin = uiaxes(grafIzg);
    kart_yardimcisi('eksen_stili', axTahmin, tema);

    alt = uigridlayout(ic, [1, 4], 'Padding', [0, 0, 0, 0], 'ColumnSpacing', 16, 'BackgroundColor', tema.KartBeyaz);
    [lblTahminDeger, lblTahminAlt] = kart_yardimcisi('metrik_kutusu', alt, tema, 'Seçili ML Tahmini', [0.99, 0.96, 0.96], tema.KirmiziUyari);
    [lblSkorDeger, lblSkorAlt]     = kart_yardimcisi('metrik_kutusu', alt, tema, 'Model Başarımı (R²)', [0.94, 0.99, 0.96], tema.YesilVurgu);
    [lblEnIyiDeger, lblEnIyiAlt]   = kart_yardimcisi('metrik_kutusu', alt, tema, 'En Düşük CV Hatası', [0.94, 0.97, 1.00], tema.MaviVurgu);
    [lblVergiDeger, lblVergiAlt]   = kart_yardimcisi('metrik_kutusu', alt, tema, 'Yıllık Karbon Vergisi', [0.99, 0.97, 0.93], tema.TuruncuVurgu);

    sonAltTablo = table();
    sonAyarlar  = struct();

    function parametreDegisti()
        h = round(sldHedef.Value);
        sldHedef.Value = h;
        lblHedef.Text = sprintf('Hedef Yıl   %d', h);
        if ~isempty(sonAltTablo)
            guncelle(sonAltTablo, sonAyarlar);
            degisimCallback();
        end
    end

    function tahminCikti = guncelle(altTablo, ayarlar)
        sonAltTablo = altTablo;
        sonAyarlar  = ayarlar;

        hedefYil  = round(sldHedef.Value);
        algSecim  = string(ddAlgoritma.Value);
        kiyasModu = strcmp(ddGorunum.Value, 'Üç ML Modelini Kıyasla');

        if ayarlar.KaynakIdx == 0
            seri = altTablo.Toplam_Emisyon_MtCO2;
        else
            seri = altTablo.(veriPaketi.EmisyonSutunlari{ayarlar.KaynakIdx});
        end

        lblSagBilgi.Text = sprintf('%s   •   %d Çok Değişkenli ML', ayarlar.Ulke, hedefYil);
        sanayiPayi = 100 * altTablo.Sektor_Sanayi_TWh ./ max(altTablo.Toplam_Enerji_TWh, 1e-6);
        ekOzellik  = [altTablo.Toplam_Enerji_TWh, altTablo.Yenilenebilir_Pay_Yuzde, sanayiPayi];
        tahmin = emisyon_tahmin_motoru(altTablo.Yil, seri, hedefYil, algSecim, 2, ekOzellik);

        cla(axTahmin);
        hold(axTahmin, 'on');

        hList  = gobjects(0);
        adList = {};

        % Secili modelin %95 guven araligi
        hBant = fill(axTahmin, [tahmin.GelecekYillar; flipud(tahmin.GelecekYillar)], ...
            [tahmin.SeciliAltBant; flipud(tahmin.SeciliUstBant)], tema.MaviVurgu, ...
            'FaceAlpha', 0.11, 'EdgeColor', 'none');
        hList(end+1)  = hBant;
        adList{end+1} = '%95 Güven Bandı';

        % Gerceklesen tarihsel veri
        hGercek = plot(axTahmin, tahmin.TarihselYillar, tahmin.TarihselDegerler, '-o', ...
            'Color', tema.MetinKoyu, 'LineWidth', 2.4, 'MarkerSize', 5.5, 'MarkerFaceColor', tema.MetinKoyu);
        hList(end+1)  = hGercek;
        adList{end+1} = 'Gerçekleşen Veri';

        if kiyasModu
            hSVR = plot(axTahmin, [tahmin.TarihselYillar(end); tahmin.GelecekYillar], ...
                [tahmin.UyumSVR(end); tahmin.GelecekSVR], '--o', 'Color', tema.KirmiziUyari, ...
                'LineWidth', 2.3, 'MarkerSize', 5, 'MarkerFaceColor', [1, 1, 1]);
            hGPR = plot(axTahmin, [tahmin.TarihselYillar(end); tahmin.GelecekYillar], ...
                [tahmin.UyumGPR(end); tahmin.GelecekGPR], '-.s', 'Color', tema.MaviVurgu, ...
                'LineWidth', 2.3, 'MarkerSize', 5, 'MarkerFaceColor', [1, 1, 1]);
            hRF  = plot(axTahmin, [tahmin.TarihselYillar(end); tahmin.GelecekYillar], ...
                [tahmin.UyumRF(end); tahmin.GelecekRF], ':^', 'Color', tema.YesilVurgu, ...
                'LineWidth', 2.4, 'MarkerSize', 5.5, 'MarkerFaceColor', [1, 1, 1]);
            hList  = [hList, hSVR, hGPR, hRF];
            adList = [adList, { ...
                sprintf('SVR  (%.1f Mt)', tahmin.HedefSVR), ...
                sprintf('GPR  (%.1f Mt)', tahmin.HedefGPR), ...
                sprintf('Rastgele Orman  (%.1f Mt)', tahmin.HedefRF)}];
        else
            plot(axTahmin, tahmin.TarihselYillar, tahmin.SeciliUyum, '-', 'Color', tema.MaviVurgu, 'LineWidth', 2.0);
            hSec = plot(axTahmin, [tahmin.TarihselYillar(end); tahmin.GelecekYillar], ...
                [tahmin.SeciliUyum(end); tahmin.SeciliGelecek], '--o', 'Color', tema.KirmiziUyari, ...
                'LineWidth', 2.6, 'MarkerSize', 5.5, 'MarkerFaceColor', [1, 1, 1]);
            hList(end+1)  = hSec;
            adList{end+1} = char(tahmin.Algoritma);
        end

        xline(axTahmin, ayarlar.BitYil, ':', 'LineWidth', 1.6, 'Color', tema.MetinSoluk);
        xlim(axTahmin, [tahmin.TarihselYillar(1) - 0.5, hedefYil + 0.5]);
        xlabel(axTahmin, 'Yıl', 'FontWeight', 'bold');
        ylabel(axTahmin, 'Milyon Ton Karbon', 'FontWeight', 'bold');
        title(axTahmin, sprintf('%s — Makine Öğrenmesi Karbon Salımı Projeksiyonu (%d)', ayarlar.Ulke, hedefYil), ...
            'FontSize', 13, 'FontWeight', 'bold', 'Color', tema.MetinKoyu);
        lg = legend(axTahmin, hList, adList, 'Location', 'northwest');
        lg.Box = 'off';
        grid(axTahmin, 'on');
        hold(axTahmin, 'off');

        % En iyi capraz dogrulama modelini belirle
        cvDegerler = [tahmin.CV_SVR, tahmin.CV_GPR, tahmin.CV_RF];
        cvAdlar    = {'SVR (fitrsvm)', 'GPR (fitrgp)', 'Rastgele Orman'};
        [minCV, enIyiIdx] = min(cvDegerler);

        yillikVergiRiskiMilyar = (tahmin.SeciliHedefDeger * ayarlar.KarbonVergisiUSD) / 1000;

        lblTahminDeger.Text = sprintf('%.1f Milyon Ton', tahmin.SeciliHedefDeger);
        lblTahminAlt.Text   = sprintf('%s  •  %%%+.1f', char(tahmin.Algoritma), tahmin.SeciliDegisim);

        lblSkorDeger.Text = sprintf('%%%.1f', tahmin.SeciliR2 * 100);
        lblSkorAlt.Text   = sprintf('%d-Kat CV-RMSE %.1f Mt  •  MAE %.1f', tahmin.KFoldSayisi, tahmin.SeciliCV_RMSE, tahmin.SeciliMAE);

        lblEnIyiDeger.Text = cvAdlar{enIyiIdx};
        lblEnIyiAlt.Text   = sprintf('En düşük çapraz doğrulama hatası %.1f Mt', minCV);

        lblVergiDeger.Text = sprintf('%.2f Milyar $', yillikVergiRiskiMilyar);
        lblVergiAlt.Text   = sprintf('Ton başına %d $ vergi riski', ayarlar.KarbonVergisiUSD);

        tahminCikti = tahmin;
        tahminCikti.VergiRiskiMilyar = round(yillikVergiRiskiMilyar, 2);
    end

    bilesen = struct('Guncelle', @guncelle);
end
