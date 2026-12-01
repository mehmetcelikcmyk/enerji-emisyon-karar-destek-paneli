function bilesen = ekran_mevcut_durum(ebeveyn, tema, veriPaketi)
%EKRAN_MEVCUT_DURUM Adim 1: Sade Turkce terimler, canli cizim ve iki ulke yan yana kiyaslama.

    dis = kart_yardimcisi('sayfa_zemini', ebeveyn, tema, [30, 12, 30, 14]);

    [~, govde, lblSagBilgi] = kart_yardimcisi('ana_kart', dis, tema, ...
        'Mevcut Durum Analizi', '', tema.MaviVurgu);

    ic = uigridlayout(govde, [3, 1]);
    ic.RowHeight = {92, 44, '1x'};
    ic.Padding = [24, 14, 24, 14];
    ic.RowSpacing = 14;
    ic.BackgroundColor = tema.KartBeyaz;

    % 1. Ust 3 Sade Gosterge
    ustMetrik = uigridlayout(ic, [1, 3], 'Padding', [0, 0, 0, 0], 'ColumnSpacing', 18, 'BackgroundColor', tema.KartBeyaz);
    [lblEmDeger, lblEmAlt]   = kart_yardimcisi('metrik_kutusu', ustMetrik, tema, 'Yıllık Karbon Salımı', [0.99, 0.96, 0.96], tema.KirmiziUyari);
    [lblEnDeger, lblEnAlt]   = kart_yardimcisi('metrik_kutusu', ustMetrik, tema, 'Toplam Enerji Tüketimi', [0.95, 0.97, 1.00], tema.MaviVurgu);
    [lblDarDeger, lblDarAlt] = kart_yardimcisi('metrik_kutusu', ustMetrik, tema, 'En Çok Kirleten Alan', [0.99, 0.97, 0.93], tema.TuruncuVurgu);

    % 2. Grafik Secici + Ikinci Ulke Kiyaslama Menusu
    secici = uigridlayout(ic, [1, 5], 'ColumnWidth', {200, 200, 205, '1x', 225}, ...
        'Padding', [0, 0, 0, 0], 'ColumnSpacing', 12, 'BackgroundColor', tema.KartBeyaz);
    btnG1 = uibutton(secici, 'push', 'Text', 'Salım Gidişatı', 'FontName', tema.YaziTipi, 'FontSize', 14, 'FontWeight', 'bold');
    btnG2 = uibutton(secici, 'push', 'Text', 'Kaynak Payları', 'FontName', tema.YaziTipi, 'FontSize', 14, 'FontWeight', 'bold');
    btnG3 = uibutton(secici, 'push', 'Text', 'Sektör Tüketimi', 'FontName', tema.YaziTipi, 'FontSize', 14, 'FontWeight', 'bold');
    uilabel(secici, 'Text', 'Kıyasla', 'FontName', tema.YaziTipi, 'FontSize', 13.5, ...
        'FontWeight', 'bold', 'FontColor', tema.MetinOrta, 'HorizontalAlignment', 'right');
    ddKiyas = uidropdown(secici, 'Items', [{'Kıyaslama Yok'}, veriPaketi.Ulkeler], ...
        'Value', 'Kıyaslama Yok', 'FontName', tema.YaziTipi, 'FontSize', 13.5, ...
        'BackgroundColor', tema.InputZemin, 'ValueChangedFcn', @(~,~) kiyasDegisti());

    % 3. Tam Boy Tekil Grafik Sahnesi
    sahne = uigridlayout(ic, [1, 1], 'Padding', [0, 0, 0, 0], 'BackgroundColor', tema.KartBeyaz);

    pnl1 = uipanel(sahne, 'BorderType', 'none', 'BackgroundColor', tema.KartBeyaz);
    pnl1.Layout.Row = 1; pnl1.Layout.Column = 1;
    izg1 = uigridlayout(pnl1, [1, 1], 'Padding', [10, 6, 16, 6], 'BackgroundColor', tema.KartBeyaz);
    axTrend = uiaxes(izg1);
    kart_yardimcisi('eksen_stili', axTrend, tema);

    pnl2 = uipanel(sahne, 'BorderType', 'none', 'BackgroundColor', tema.KartBeyaz, 'Visible', 'off');
    pnl2.Layout.Row = 1; pnl2.Layout.Column = 1;
    izg2 = uigridlayout(pnl2, [1, 1], 'Padding', [16, 8, 16, 8], 'BackgroundColor', tema.KartBeyaz);
    donutAktif = false;
    donutH = [];
    axPieYedek = [];
    if exist('donutchart', 'file')
        try
            donutH = donutchart(izg2, ones(1, 7), string(veriPaketi.Kaynaklar));
            donutH.ColorOrder = tema.KaynakRenkleri;
            donutH.InnerRadius = 0.58;
            donutH.LegendVisible = 'on';
            donutH.FontName = tema.YaziTipi;
            donutH.FontSize = 12.5;
            donutAktif = true;
        catch
            donutAktif = false;
        end
    end
    if ~donutAktif
        axPieYedek = uiaxes(izg2);
        kart_yardimcisi('eksen_stili', axPieYedek, tema);
    end

    pnl3 = uipanel(sahne, 'BorderType', 'none', 'BackgroundColor', tema.KartBeyaz, 'Visible', 'off');
    pnl3.Layout.Row = 1; pnl3.Layout.Column = 1;
    izg3 = uigridlayout(pnl3, [1, 1], 'Padding', [12, 6, 26, 6], 'BackgroundColor', tema.KartBeyaz);
    axSektor = uiaxes(izg3);
    kart_yardimcisi('eksen_stili', axSektor, tema);

    sonAltTablo = table();
    sonAyarlar  = struct();
    sonYillar   = [];
    sonEmSeri   = [];
    sonRenk     = tema.KirmiziUyari;

    btnG1.ButtonPushedFcn = @(~,~) altGrafikSec(1);
    btnG2.ButtonPushedFcn = @(~,~) altGrafikSec(2);
    btnG3.ButtonPushedFcn = @(~,~) altGrafikSec(3);
    altGrafikSec(1);

    function altGrafikSec(no)
        paneller = {pnl1, pnl2, pnl3};
        butonlar = {btnG1, btnG2, btnG3};
        for i = 1:3
            if i == no
                paneller{i}.Visible = 'on';
                butonlar{i}.BackgroundColor = tema.MaviVurgu;
                butonlar{i}.FontColor = [1, 1, 1];
            else
                paneller{i}.Visible = 'off';
                butonlar{i}.BackgroundColor = [0.94, 0.96, 0.99];
                butonlar{i}.FontColor = tema.MetinOrta;
            end
        end
    end

    function kiyasDegisti()
        if ~isempty(sonAltTablo)
            guncelle(sonAltTablo, sonAyarlar);
        end
    end

    function canliTrendCiz()
        if isempty(sonYillar) || ~isvalid(axTrend) || ~strcmp(ddKiyas.Value, 'Kıyaslama Yok')
            return;
        end
        altY = max(0, min(sonEmSeri) * 0.88);
        ustY = max(1, max(sonEmSeri) * 1.12);
        if ustY <= altY, ustY = altY + 1; end

        cla(axTrend);
        xlim(axTrend, [sonYillar(1) - 0.3, sonYillar(end) + 0.3]);
        ylim(axTrend, [altY, ustY]);
        xlabel(axTrend, 'Yıl', 'FontWeight', 'bold');
        ylabel(axTrend, 'Milyon Ton Karbon', 'FontWeight', 'bold');
        grid(axTrend, 'on');

        hold(axTrend, 'on');
        hCizgi = plot(axTrend, sonYillar(1), sonEmSeri(1), '-o', 'Color', sonRenk, ...
            'LineWidth', 2.8, 'MarkerSize', 6.5, 'MarkerFaceColor', [1, 1, 1], 'MarkerEdgeColor', sonRenk);
        n = numel(sonYillar);
        adim = max(1, floor(n / 10));
        for k = 2:adim:n
            hCizgi.XData = sonYillar(1:k);
            hCizgi.YData = sonEmSeri(1:k);
            drawnow limitrate;
            pause(0.02);
        end
        hCizgi.XData = sonYillar;
        hCizgi.YData = sonEmSeri;
        fill(axTrend, [sonYillar; flipud(sonYillar)], [repmat(altY, n, 1); flipud(sonEmSeri)], ...
            sonRenk, 'FaceAlpha', 0.09, 'EdgeColor', 'none');
        uistack(hCizgi, 'top');
        hold(axTrend, 'off');
        drawnow;
    end

    function teshis = guncelle(altTablo, ayarlar)
        sonAltTablo = altTablo;
        sonAyarlar  = ayarlar;

        ulke = ayarlar.Ulke;
        kIdx = ayarlar.KaynakIdx;
        kAdi = ayarlar.KaynakAdi;
        basY = ayarlar.BasYil;
        bitY = ayarlar.BitYil;

        kiyasUlke = ddKiyas.Value;
        kiyasAktif = ~strcmp(kiyasUlke, 'Kıyaslama Yok') && ~strcmp(kiyasUlke, ulke);

        if kiyasAktif
            T = veriPaketi.Tablo;
            kiyasTablo = T((T.Ulke == string(kiyasUlke)) & (T.Yil >= basY) & (T.Yil <= bitY), :);
            lblSagBilgi.Text = sprintf('%s  ve  %s   •   %d–%d', ulke, kiyasUlke, basY, bitY);
        else
            kiyasTablo = table();
            lblSagBilgi.Text = sprintf('%s   •   %d–%d', ulke, basY, bitY);
        end

        if kIdx == 0
            emSeri = altTablo.Toplam_Emisyon_MtCO2;
            enSeri = altTablo.Toplam_Enerji_TWh;
            renk   = tema.KirmiziUyari;
        else
            emSeri = altTablo.(veriPaketi.EmisyonSutunlari{kIdx});
            enSeri = altTablo.(veriPaketi.TuketimSutunlari{kIdx});
            renk   = tema.KaynakRenkleri(kIdx, :);
        end

        sonYillar = altTablo.Yil;
        sonEmSeri = emSeri;
        sonRenk   = renk;

        sonEmKaynaklar  = zeros(1, 7);
        sonTukKaynaklar = zeros(1, 7);
        for k = 1:7
            sonEmKaynaklar(k)  = altTablo.(veriPaketi.EmisyonSutunlari{k})(end);
            sonTukKaynaklar(k) = altTablo.(veriPaketi.TuketimSutunlari{k})(end);
        end
        [~, kirliIdx] = max(sonEmKaynaklar);
        kirliKaynak = veriPaketi.Kaynaklar{kirliIdx};

        sektorSon = zeros(1, 5);
        for s = 1:5
            sektorSon(s) = altTablo.(veriPaketi.SektorSutunlari{s})(end);
        end
        [~, baskinSektorIdx] = max(sektorSon);
        baskinSektor = veriPaketi.Sektorler{baskinSektorIdx};

        sonEm = emSeri(end);
        degisim = 100 * (sonEm - emSeri(1)) / max(emSeri(1), 1e-6);
        lblEmDeger.Text = sprintf('%.1f Milyon Ton', sonEm);
        if emSeri(1) < 1e-3 && sonEm < 1e-3
            lblEmAlt.Text = 'Kullanım yok';
        elseif degisim >= 0
            lblEmAlt.Text = sprintf('+%%%.1f artış', degisim);
            lblEmAlt.FontColor = tema.KirmiziUyari;
        else
            lblEmAlt.Text = sprintf('%%%.1f azalış', degisim);
            lblEmAlt.FontColor = tema.YesilVurgu;
        end

        lblEnDeger.Text = sprintf('%.0f TWh', enSeri(end));
        if kiyasAktif
            lblEnAlt.Text = sprintf('Yenilenebilir %%%.1f  |  %s %%%.1f', ...
                altTablo.Yenilenebilir_Pay_Yuzde(end), kiyasUlke, kiyasTablo.Yenilenebilir_Pay_Yuzde(end));
        else
            lblEnAlt.Text = sprintf('Yenilenebilir %%%.1f', altTablo.Yenilenebilir_Pay_Yuzde(end));
        end

        lblDarDeger.Text = sprintf('%s ve %s', kirliKaynak, baskinSektor);
        lblDarAlt.Text   = kAdi;

        % Grafik 1: Salım Gidişatı (Tek ülke veya iki ülke yan yana)
        cla(axTrend);
        hold(axTrend, 'on');
        if kiyasAktif
            if kIdx == 0
                emSeri2 = kiyasTablo.Toplam_Emisyon_MtCO2;
            else
                emSeri2 = kiyasTablo.(veriPaketi.EmisyonSutunlari{kIdx});
            end
            p1 = plot(axTrend, sonYillar, emSeri, '-o', 'Color', renk, 'LineWidth', 2.8, ...
                'MarkerSize', 6, 'MarkerFaceColor', [1, 1, 1], 'MarkerEdgeColor', renk);
            p2 = plot(axTrend, kiyasTablo.Yil, emSeri2, '-s', 'Color', tema.MaviVurgu, 'LineWidth', 2.6, ...
                'MarkerSize', 6, 'MarkerFaceColor', [1, 1, 1], 'MarkerEdgeColor', tema.MaviVurgu);
            tumV = [emSeri(:); emSeri2(:)];
            altY = max(0, min(tumV) * 0.85);
            ustY = max(1, max(tumV) * 1.14);
            lg = legend(axTrend, [p1, p2], {ulke, kiyasUlke}, 'Location', 'northwest');
            lg.Box = 'off';
        else
            altY = max(0, min(emSeri) * 0.88);
            ustY = max(1, max(emSeri) * 1.12);
            if ustY <= altY, ustY = altY + 1; end
            fill(axTrend, [sonYillar; flipud(sonYillar)], [repmat(altY, numel(sonYillar), 1); flipud(emSeri)], ...
                renk, 'FaceAlpha', 0.09, 'EdgeColor', 'none');
            plot(axTrend, sonYillar, emSeri, '-o', 'Color', renk, 'LineWidth', 2.8, ...
                'MarkerSize', 6.5, 'MarkerFaceColor', [1, 1, 1], 'MarkerEdgeColor', renk);
            legend(axTrend, 'off');
        end
        hold(axTrend, 'off');
        xlim(axTrend, [basY - 0.3, bitY + 0.3]);
        ylim(axTrend, [altY, ustY]);
        xlabel(axTrend, 'Yıl', 'FontWeight', 'bold');
        ylabel(axTrend, 'Milyon Ton Karbon', 'FontWeight', 'bold');
        grid(axTrend, 'on');

        % Grafik 2: DonutChart
        paylar = 100 * sonTukKaynaklar / max(sum(sonTukKaynaklar), 1e-6);
        isimler = strings(1, 7);
        dilimYazi = strings(1, 7);
        for k = 1:7
            isimler(k) = sprintf('%s  %%%.1f', veriPaketi.Kaynaklar{k}, paylar(k));
            if paylar(k) >= 7
                dilimYazi(k) = sprintf('%%%.0f', paylar(k));
            else
                dilimYazi(k) = "";
            end
        end
        if donutAktif && isvalid(donutH)
            if sum(sonTukKaynaklar) <= 0
                donutH.Data = ones(1, 7);
            else
                donutH.Data = sonTukKaynaklar;
            end
            donutH.Names = isimler;
            donutH.Labels = dilimYazi;
            if kIdx > 0, donutH.ExplodedWedges = kIdx; else, donutH.ExplodedWedges = []; end
        elseif ~isempty(axPieYedek) && isvalid(axPieYedek)
            cla(axPieYedek);
            poz = sonTukKaynaklar > 0;
            if any(poz), pie(axPieYedek, sonTukKaynaklar(poz), cellstr(isimler(poz))); end
        end

        % Grafik 3: Sektorel barh (Tek ulke veya iki ulke yan yana)
        if kIdx == 0
            sekVeri = sektorSon;
        else
            oran = veriPaketi.BazSektorAgirlik(kIdx, :);
            sekVeri = round(sonTukKaynaklar(kIdx) * (oran / sum(oran)), 1);
        end
        [siraliSek, sIdx] = sort(sekVeri, 'ascend');
        siraliAd = veriPaketi.Sektorler(sIdx);
        topSek = max(sum(siraliSek), 1e-6);

        cla(axSektor);
        if kiyasAktif
            sekVeri2 = zeros(1, 5);
            for s = 1:5
                sekVeri2(s) = kiyasTablo.(veriPaketi.SektorSutunlari{s})(end);
            end
            siraliSek2 = sekVeri2(sIdx);
            bH = barh(axSektor, 1:5, [siraliSek(:), siraliSek2(:)], 'grouped');
            bH(1).FaceColor = tema.KirmiziUyari;
            bH(1).EdgeColor = 'none';
            bH(2).FaceColor = tema.MaviVurgu;
            bH(2).EdgeColor = 'none';
            xlim(axSektor, [0, max(1, max([siraliSek(:); siraliSek2(:)]) * 1.18)]);
            lgS = legend(axSektor, {ulke, kiyasUlke}, 'Location', 'southeast');
            lgS.Box = 'off';
        else
            bH = barh(axSektor, 1:5, siraliSek, 0.54);
            bH.FaceColor = tema.MaviVurgu;
            bH.EdgeColor = 'none';
            xlim(axSektor, [0, max(1, max(siraliSek) * 1.25)]);
            legend(axSektor, 'off');
            hold(axSektor, 'on');
            kayma = max(0.02, max(siraliSek) * 0.02);
            for s = 1:5
                text(axSektor, siraliSek(s) + kayma, s, ...
                    sprintf('%.0f TWh  (%%%.0f)', siraliSek(s), 100 * siraliSek(s) / topSek), ...
                    'VerticalAlignment', 'middle', 'FontName', tema.YaziTipi, 'FontSize', 12, 'FontWeight', 'bold');
            end
            hold(axSektor, 'off');
        end
        yticks(axSektor, 1:5);
        yticklabels(axSektor, siraliAd);
        ylim(axSektor, [0.4, 5.6]);
        xlabel(axSektor, 'Enerji Tüketimi (TWh)', 'FontWeight', 'bold');
        grid(axSektor, 'on');

        teshis = struct('KirliKaynak', kirliKaynak, 'BaskinSektor', baskinSektor, ...
            'SonEmisyon', sonEm, 'SonEnerji', enSeri(end), 'SonYenilenebilirPay', altTablo.Yenilenebilir_Pay_Yuzde(end));
    end

    bilesen = struct('Guncelle', @guncelle, 'AltGrafikSec', @altGrafikSec, ...
        'CanliTrendCiz', @canliTrendCiz, 'DdKiyas', ddKiyas);
end
