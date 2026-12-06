function bilesen = ekran_simulasyon(ebeveyn, tema, veriPaketi, degisimCallback)
%EKRAN_SIMULASYON Adim 3: Buyuk fontlu, sade yatirim ve donusum optimizasyonu ekrani.

    dis = kart_yardimcisi('sayfa_zemini', ebeveyn, tema, [30, 12, 30, 14]);

    [~, govde, lblSagBilgi] = kart_yardimcisi('ana_kart', dis, tema, ...
        'Yatırım ve Dönüşüm Simülasyonu', '', tema.YesilVurgu);

    ic = uigridlayout(govde, [3, 1]);
    ic.RowHeight = {96, '1x', 92};
    ic.Padding = [24, 10, 24, 14];
    ic.RowSpacing = 12;
    ic.BackgroundColor = tema.KartBeyaz;

    ayar = uigridlayout(ic, [3, 4]);
    ayar.RowHeight = {22, 16, 46};
    ayar.ColumnWidth = {'1.18x', '1.08x', '0.88x', 205};
    ayar.Padding = [6, 0, 6, 0];
    ayar.ColumnSpacing = 20;
    ayar.RowSpacing = 3;
    ayar.BackgroundColor = tema.KartBeyaz;

    lblYen = uilabel(ayar, 'Text', 'Güneş ve Rüzgara Geçiş   %35', ...
        'FontName', tema.YaziTipi, 'FontSize', 13.5, 'FontWeight', 'bold', 'FontColor', tema.YesilVurgu);
    lblVer = uilabel(ayar, 'Text', 'Enerji Tasarrufu   %10', ...
        'FontName', tema.YaziTipi, 'FontSize', 13.5, 'FontWeight', 'bold', 'FontColor', tema.MaviVurgu);
    uilabel(ayar, 'Text', 'Karbon Azaltım Hedefi', 'FontName', tema.YaziTipi, 'FontSize', 13.5, 'FontWeight', 'bold');
    uilabel(ayar, 'Text', 'Otomatik Planla', 'FontName', tema.YaziTipi, 'FontSize', 13.5, 'FontWeight', 'bold');

    uilabel(ayar, 'Text', 'Fosil yakıtlardan temiz enerjiye aktarılan pay', ...
        'FontName', tema.YaziTipi, 'FontSize', 10.5, 'FontColor', tema.MetinSoluk);
    uilabel(ayar, 'Text', 'Yalıtım ve verimlilikle önlenen tüketim israfı', ...
        'FontName', tema.YaziTipi, 'FontSize', 10.5, 'FontColor', tema.MetinSoluk);
    uilabel(ayar, 'Text', 'Ulaşılmak istenen toplam salım düşüşü', ...
        'FontName', tema.YaziTipi, 'FontSize', 10.5, 'FontColor', tema.MetinSoluk);
    uilabel(ayar, 'Text', 'Hedefi en düşük bütçeyle tutturur', ...
        'FontName', tema.YaziTipi, 'FontSize', 10.5, 'FontColor', tema.MetinSoluk);

    sldYen = uislider(ayar, 'Limits', [0, 80], 'Value', 35, 'MajorTicks', [0, 20, 40, 60, 80], ...
        'MinorTicks', [], 'FontName', tema.YaziTipi, 'FontSize', 11, ...
        'Tooltip', 'Kömür, doğalgaz ve petrolden eksiltilip güneş ve rüzgarla karşılanacak oran', ...
        'ValueChangedFcn', @(~,~) ayarDegisti());

    sldVer = uislider(ayar, 'Limits', [0, 30], 'Value', 10, 'MajorTicks', [0, 10, 20, 30], ...
        'MinorTicks', [], 'FontName', tema.YaziTipi, 'FontSize', 11, ...
        'Tooltip', 'Bina yalıtımı ve sanayi verimliliğiyle doğrudan azaltılan enerji tüketimi', ...
        'ValueChangedFcn', @(~,~) ayarDegisti());

    ddHedef = uidropdown(ayar, ...
        'Items', {'%20 Karbon Düşüşü', '%30 Karbon Düşüşü', '%45 Karbon Düşüşü'}, ...
        'ItemsData', [20, 30, 45], 'Value', 30, ...
        'FontName', tema.YaziTipi, 'FontSize', 13, 'BackgroundColor', tema.InputZemin, ...
        'Tooltip', 'Ülkenin tutturmak istediği karbon azaltım eşiği', ...
        'ValueChangedFcn', @(~,~) ayarDegisti());

    uibutton(ayar, 'push', 'Text', 'En Ucuz Planı Bul', ...
        'FontName', tema.YaziTipi, 'FontSize', 13.5, 'FontWeight', 'bold', ...
        'BackgroundColor', tema.MaviVurgu, 'FontColor', [1, 1, 1], ...
        'Tooltip', 'Seçili karbon düşüş hedefini en az maliyetle sağlayan geçiş oranlarını otomatik seçer', ...
        'ButtonPushedFcn', @(~,~) enUygunOraniBul());

    grafIzg = uigridlayout(ic, [1, 1], 'Padding', [8, 2, 14, 2], 'BackgroundColor', tema.KartBeyaz);
    axSim = uiaxes(grafIzg);
    kart_yardimcisi('eksen_stili', axSim, tema);

    alt = uigridlayout(ic, [1, 4], 'Padding', [0, 0, 0, 0], 'ColumnSpacing', 16, 'BackgroundColor', tema.KartBeyaz);
    [lblKazanc, lblKazancAlt]   = kart_yardimcisi('metrik_kutusu', alt, tema, 'Azaltılan Karbon', [0.93, 0.99, 0.95], tema.YesilVurgu);
    [lblKapasite, lblKapAlt]    = kart_yardimcisi('metrik_kutusu', alt, tema, 'Gereken Yeni Santral', [0.95, 0.97, 1.00], tema.MaviVurgu);
    [lblYatirim, lblYatirimAlt] = kart_yardimcisi('metrik_kutusu', alt, tema, 'Toplam Yatırım', [0.99, 0.97, 0.93], tema.TuruncuVurgu);
    [lblAmorti, lblAmortiAlt]   = kart_yardimcisi('metrik_kutusu', alt, tema, 'Kendini Ödeme Süresi', [0.96, 0.95, 1.00], [0.49, 0.23, 0.93]);

    sonAltTablo = table();
    sonAyarlar  = struct();

    function ayarDegisti()
        y = round(sldYen.Value);
        v = round(sldVer.Value);
        sldYen.Value = y;
        sldVer.Value = v;
        lblYen.Text = sprintf('Güneş ve Rüzgara Geçiş   %%%d', y);
        lblVer.Text = sprintf('Enerji Tasarrufu   %%%d', v);
        if ~isempty(sonAltTablo)
            guncelle(sonAltTablo, sonAyarlar);
            degisimCallback();
        end
    end

    function enUygunOraniBul()
        if isempty(sonAltTablo), return; end
        mevcut = sonSatirTuketimAl(sonAltTablo);
        hedef  = ddHedef.Value;
        enIyiMaliyet = inf;
        enIyiY = round(sldYen.Value);
        enIyiV = round(sldVer.Value);

        % Dengeli donusum: sadece verimlilige yuklenmeden gercekci yenilenebilir + tasarruf karmasi aranir
        for vAday = 4:2:18
            for yAday = 12:2:80
                adaySim = simulasyon_motoru(mevcut, veriPaketi.EmisyonFaktorleri, ...
                    yAday, yAday * 0.80, vAday, hedef, sonAyarlar.KarbonVergisiUSD);
                if adaySim.HedefSaglandi && adaySim.ToplamYatirimMilyar < enIyiMaliyet
                    enIyiMaliyet = adaySim.ToplamYatirimMilyar;
                    enIyiY = yAday;
                    enIyiV = vAday;
                end
            end
        end
        sldYen.Value = enIyiY;
        sldVer.Value = enIyiV;
        ayarDegisti();
    end

    function mevcut = sonSatirTuketimAl(altTablo)
        mevcut = zeros(1, 7);
        for k = 1:7
            mevcut(k) = altTablo.(veriPaketi.TuketimSutunlari{k})(end);
        end
    end

    function simCikti = guncelle(altTablo, ayarlar)
        sonAltTablo = altTablo;
        sonAyarlar  = ayarlar;

        mevcut = sonSatirTuketimAl(altTablo);
        yOran  = round(sldYen.Value);
        vOran  = round(sldVer.Value);
        hedef  = ddHedef.Value;

        simCikti = simulasyon_motoru(mevcut, veriPaketi.EmisyonFaktorleri, ...
            yOran, yOran * 0.80, vOran, hedef, ayarlar.KarbonVergisiUSD);
        simCikti.SeciliYenOran = yOran;
        simCikti.SeciliVerOran = vOran;
        simCikti.SeciliHedef   = hedef;

        lblSagBilgi.Text = sprintf('%s   •   %d Bazlı', ayarlar.Ulke, ayarlar.BitYil);

        cla(axSim);
        b = bar(axSim, 1:7, [simCikti.EskiEmisyon(:), simCikti.YeniEmisyon(:)], 'grouped');
        b(1).FaceColor = tema.KirmiziUyari;
        b(1).EdgeColor = 'none';
        b(2).FaceColor = tema.YesilVurgu;
        b(2).EdgeColor = 'none';
        xticks(axSim, 1:7);
        xticklabels(axSim, veriPaketi.Kaynaklar);
        ylabel(axSim, 'Milyon Ton Karbon', 'FontWeight', 'bold');
        title(axSim, 'Kaynaklara Göre Karbon Salımı — Dönüşüm Öncesi ve Sonrası', 'FontSize', 13, 'FontWeight', 'bold', 'Color', tema.MetinKoyu);
        lg = legend(axSim, {'Mevcut Salım', 'Dönüşüm Sonrası'}, 'Location', 'northeast');
        lg.Box = 'off';
        grid(axSim, 'on');

        % Gunluk hayat esdegerlikleri (1 MtCO2 ~ 0.217 Milyon arac yillik salimi; 1 GW ~ 0.55 Milyon ev)
        aracMilyon = simCikti.EngellenenEmisyon * 0.217;
        evMilyon   = simCikti.ToplamEkKapasiteGW * 0.55;

        lblKazanc.Text    = sprintf('-%.1f Milyon Ton', simCikti.EngellenenEmisyon);
        lblKazancAlt.Text = sprintf('%.1f Milyon araç trafikten çıkmış gibi', aracMilyon);

        lblKapasite.Text  = sprintf('%.1f GW Santral', simCikti.ToplamEkKapasiteGW);
        lblKapAlt.Text    = sprintf('%.0f Milyon ev elektriğine denk', evMilyon);

        lblYatirim.Text    = sprintf('%.1f Milyar $', simCikti.ToplamYatirimMilyar);
        lblYatirimAlt.Text = sprintf('Yıllık %.1f Milyar $ tasarruf', simCikti.YillikToplamKazancMilyar);

        if simCikti.GeriDonusYil > 0
            lblAmorti.Text = sprintf('%.1f Yıl', simCikti.GeriDonusYil);
        else
            lblAmorti.Text = '-';
        end
        lblAmortiAlt.Text = char(simCikti.DurumBaslik);
        if simCikti.HedefSaglandi
            lblAmortiAlt.FontColor = tema.YesilVurgu;
        else
            lblAmortiAlt.FontColor = tema.KirmiziUyari;
        end
    end

    bilesen = struct('Guncelle', @guncelle, 'YenOranAl', @() round(sldYen.Value));
end
