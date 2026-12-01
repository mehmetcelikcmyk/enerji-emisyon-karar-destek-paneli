function bilesen = ekran_emisyon_tahmini(ebeveyn, tema, veriPaketi, degisimCallback)
%EKRAN_EMISYON_TAHMINI Adim 2: Buyuk fontlu, sade gelecek emisyon ve vergi tahmini ekrani.

    dis = kart_yardimcisi('sayfa_zemini', ebeveyn, tema, [30, 12, 30, 14]);

    [~, govde, lblSagBilgi] = kart_yardimcisi('ana_kart', dis, tema, ...
        'Gelecek Emisyon Tahmini', '', tema.MaviVurgu);

    ic = uigridlayout(govde, [3, 1]);
    ic.RowHeight = {78, '1x', 92};
    ic.Padding = [24, 12, 24, 14];
    ic.RowSpacing = 14;
    ic.BackgroundColor = tema.KartBeyaz;

    ayar = uigridlayout(ic, [2, 3]);
    ayar.RowHeight = {24, 48};
    ayar.ColumnWidth = {'1x', '0.9x', '1.2x'};
    ayar.Padding = [6, 0, 6, 0];
    ayar.ColumnSpacing = 28;
    ayar.RowSpacing = 4;
    ayar.BackgroundColor = tema.KartBeyaz;

    uilabel(ayar, 'Text', 'Tahmin Modeli', 'FontName', tema.YaziTipi, 'FontSize', 13.5, 'FontWeight', 'bold');
    uilabel(ayar, 'Text', 'Polinom Derecesi', 'FontName', tema.YaziTipi, 'FontSize', 13.5, 'FontWeight', 'bold');
    lblHedef = uilabel(ayar, 'Text', 'Hedef Yıl   2035', ...
        'FontName', tema.YaziTipi, 'FontSize', 13.5, 'FontWeight', 'bold', 'FontColor', tema.MaviVurgu);

    ddYontem = uidropdown(ayar, 'Items', {'Her İki Model', 'Polinomal Regresyon', 'Hareketli Ortalama'}, ...
        'Value', 'Her İki Model', 'FontName', tema.YaziTipi, 'FontSize', 13.5, ...
        'BackgroundColor', tema.InputZemin, 'ValueChangedFcn', @(~,~) parametreDegisti());

    ddDerece = uidropdown(ayar, 'Items', {'1. Derece', '2. Derece', '3. Derece'}, ...
        'ItemsData', [1, 2, 3], 'Value', 2, 'FontName', tema.YaziTipi, 'FontSize', 13.5, ...
        'BackgroundColor', tema.InputZemin, 'ValueChangedFcn', @(~,~) parametreDegisti());

    sldHedef = uislider(ayar, 'Limits', [2026, 2040], 'Value', 2035, ...
        'MajorTicks', [2026, 2030, 2035, 2040], 'MinorTicks', [], ...
        'FontName', tema.YaziTipi, 'FontSize', 11, 'ValueChangedFcn', @(~,~) parametreDegisti());

    grafIzg = uigridlayout(ic, [1, 1], 'Padding', [8, 4, 14, 4], 'BackgroundColor', tema.KartBeyaz);
    axTahmin = uiaxes(grafIzg);
    kart_yardimcisi('eksen_stili', axTahmin, tema);

    alt = uigridlayout(ic, [1, 3], 'Padding', [0, 0, 0, 0], 'ColumnSpacing', 18, 'BackgroundColor', tema.KartBeyaz);
    [lblPoliDeger, lblPoliAlt]   = kart_yardimcisi('metrik_kutusu', alt, tema, 'Polinomal Tahmin', [0.99, 0.96, 0.96], tema.KirmiziUyari);
    [lblMADeger, lblMAAlt]       = kart_yardimcisi('metrik_kutusu', alt, tema, 'Hareketli Ortalama', [0.94, 0.99, 0.96], tema.YesilVurgu);
    [lblVergiDeger, lblVergiAlt] = kart_yardimcisi('metrik_kutusu', alt, tema, 'Yıllık Karbon Vergisi', [0.99, 0.97, 0.93], tema.TuruncuVurgu);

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

        hedefYil = round(sldHedef.Value);
        derece   = ddDerece.Value;
        gorunum  = ddYontem.Value;

        if ayarlar.KaynakIdx == 0
            seri = altTablo.Toplam_Emisyon_MtCO2;
        else
            seri = altTablo.(veriPaketi.EmisyonSutunlari{ayarlar.KaynakIdx});
        end

        lblSagBilgi.Text = sprintf('%s   •   %d Projeksiyonu', ayarlar.Ulke, hedefYil);
        tahmin = emisyon_tahmin_motoru(altTablo.Yil, seri, hedefYil, derece, 4);

        cla(axTahmin);
        hold(axTahmin, 'on');

        poliGoster = ~strcmp(gorunum, 'Hareketli Ortalama');
        maGoster   = ~strcmp(gorunum, 'Polinomal Regresyon');

        hList = gobjects(0);
        adList = {};

        if poliGoster
            hBant = fill(axTahmin, [tahmin.GelecekYillar; flipud(tahmin.GelecekYillar)], ...
                [tahmin.AltBantPoli; flipud(tahmin.UstBantPoli)], tema.KirmiziUyari, ...
                'FaceAlpha', 0.10, 'EdgeColor', 'none');
            hList(end+1) = hBant;
            adList{end+1} = '%95 Güven Aralığı';
        end

        hGercek = plot(axTahmin, tahmin.TarihselYillar, tahmin.TarihselDegerler, '-o', ...
            'Color', tema.MetinKoyu, 'LineWidth', 2.4, 'MarkerSize', 5.5, 'MarkerFaceColor', tema.MetinKoyu);
        hList(end+1) = hGercek;
        adList{end+1} = 'Gerçekleşen';

        if poliGoster
            plot(axTahmin, tahmin.TarihselYillar, tahmin.UyumPoli, '-', 'Color', tema.KirmiziUyari, 'LineWidth', 2.0);
            hP = plot(axTahmin, [tahmin.TarihselYillar(end); tahmin.GelecekYillar], ...
                [tahmin.UyumPoli(end); tahmin.GelecekPoli], '--o', 'Color', tema.KirmiziUyari, ...
                'LineWidth', 2.6, 'MarkerSize', 5.5, 'MarkerFaceColor', [1, 1, 1]);
            hList(end+1) = hP;
            adList{end+1} = 'Polinomal Tahmin';
        end

        if maGoster
            plot(axTahmin, tahmin.TarihselYillar, tahmin.UyumMA, '-', 'Color', tema.YesilVurgu, 'LineWidth', 2.0);
            hM = plot(axTahmin, [tahmin.TarihselYillar(end); tahmin.GelecekYillar], ...
                [tahmin.UyumMA(end); tahmin.GelecekMA], '-.s', 'Color', tema.YesilVurgu, ...
                'LineWidth', 2.6, 'MarkerSize', 5.5, 'MarkerFaceColor', [1, 1, 1]);
            hList(end+1) = hM;
            adList{end+1} = 'Hareketli Ortalama';
        end

        xline(axTahmin, ayarlar.BitYil, ':', 'LineWidth', 1.6, 'Color', tema.MetinSoluk);
        xlim(axTahmin, [tahmin.TarihselYillar(1) - 0.5, hedefYil + 0.5]);
        xlabel(axTahmin, 'Yıl', 'FontWeight', 'bold');
        ylabel(axTahmin, 'Milyon Ton Karbon', 'FontWeight', 'bold');
        lg = legend(axTahmin, hList, adList, 'Location', 'northwest');
        lg.Box = 'off';
        grid(axTahmin, 'on');
        hold(axTahmin, 'off');

        yillikVergiRiskiMilyar = (tahmin.HedefDegerPoli * ayarlar.KarbonVergisiUSD) / 1000;

        lblPoliDeger.Text = sprintf('%.1f Milyon Ton', tahmin.HedefDegerPoli);
        lblPoliAlt.Text   = sprintf('Model Uyumu %%%.0f  •  %%%+.1f', tahmin.R2_Poli * 100, tahmin.DegisimYuzdePoli);

        lblMADeger.Text   = sprintf('%.1f Milyon Ton', tahmin.HedefDegerMA);
        lblMAAlt.Text     = sprintf('Model Uyumu %%%.0f  •  %%%+.1f', tahmin.R2_MA * 100, tahmin.DegisimYuzdeMA);

        lblVergiDeger.Text = sprintf('%.2f Milyar $', yillikVergiRiskiMilyar);
        lblVergiAlt.Text   = sprintf('Ton başına %d $ vergi riski', ayarlar.KarbonVergisiUSD);

        tahminCikti = tahmin;
        tahminCikti.VergiRiskiMilyar = round(yillikVergiRiskiMilyar, 2);
    end

    bilesen = struct('Guncelle', @guncelle);
end
