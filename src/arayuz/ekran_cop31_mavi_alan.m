function bilesen = ekran_cop31_mavi_alan(ebeveyn, tema, ~)
%EKRAN_COP31_MAVI_ALAN 1926-2100 interaktif iklim zaman yolculugu, atmosfer kesiti ve senaryo kesif ekrani.

    dis = kart_yardimcisi('sayfa_zemini', ebeveyn, tema, [28, 12, 28, 12]);

    [~, govde, lblSagDurum] = kart_yardimcisi('ana_kart', dis, tema, ...
        'COP31 Mavi Alan — 1926 ve 2100 Atmosfer Yolculuğu', ...
        '2026 Güncel', tema.TurkuazVurgu);

    ic = uigridlayout(govde, [4, 1]);
    ic.RowHeight = {42, 66, '1x', 88};
    ic.Padding = [22, 10, 22, 12];
    ic.RowSpacing = 10;
    ic.BackgroundColor = tema.KartBeyaz;

    % 1. Ust Hizli Kabin Secimi ve Senaryo Anahtari
    ustBar = uigridlayout(ic, [1, 5], 'ColumnWidth', {165, 165, 185, '1x', 245}, ...
        'Padding', [0, 0, 0, 0], 'ColumnSpacing', 10, 'BackgroundColor', tema.KartBeyaz);

    btn1926 = uibutton(ustBar, 'push', 'Text', '1926 Kabini', 'FontName', tema.YaziTipi, ...
        'FontSize', 13.5, 'FontWeight', 'bold', 'ButtonPushedFcn', @(~,~) yilaGit(1926));
    btn2026 = uibutton(ustBar, 'push', 'Text', '2026 Bugün', 'FontName', tema.YaziTipi, ...
        'FontSize', 13.5, 'FontWeight', 'bold', 'ButtonPushedFcn', @(~,~) yilaGit(2026));
    btn2100 = uibutton(ustBar, 'push', 'Text', '2100 Stres Kabini', 'FontName', tema.YaziTipi, ...
        'FontSize', 13.5, 'FontWeight', 'bold', 'ButtonPushedFcn', @(~,~) yilaGit(2100));

    uilabel(ustBar, 'Text', 'Senaryo', 'FontName', tema.YaziTipi, 'FontSize', 13.5, ...
        'FontWeight', 'bold', 'FontColor', tema.MetinOrta, 'HorizontalAlignment', 'right');
    ddSenaryo = uidropdown(ustBar, ...
        'Items', {'Önlemsiz 2100 (1135 ppm)', 'Paris 1.5 °C Yeşil Yol'}, ...
        'ItemsData', [1, 2], 'Value', 1, 'FontName', tema.YaziTipi, 'FontSize', 13, ...
        'BackgroundColor', tema.InputZemin, 'ValueChangedFcn', @(~,~) guncelleGorunum());

    % 2. Interaktif Zaman Yolculugu Kaydiricisi (1926 - 2100)
    zamanIzg = uigridlayout(ic, [2, 2], 'RowHeight', {20, 42}, 'ColumnWidth', {'1x', 130}, ...
        'Padding', [6, 0, 6, 0], 'ColumnSpacing', 16, 'RowSpacing', 2, 'BackgroundColor', tema.KartBeyaz);
    lblYilBaslik = uilabel(zamanIzg, 'Text', 'Zaman Yolculuğu   •   Seçili Yıl: 2026', ...
        'FontName', tema.YaziTipi, 'FontSize', 13.5, 'FontWeight', 'bold', 'FontColor', tema.TurkuazVurgu);
    btnOynat = uibutton(zamanIzg, 'push', 'Text', 'Zamanı Oynat ▶', ...
        'FontName', tema.YaziTipi, 'FontSize', 12.5, 'FontWeight', 'bold', ...
        'BackgroundColor', tema.TurkuazVurgu, 'FontColor', [1, 1, 1], ...
        'ButtonPushedFcn', @(~,~) zamaniOynatDurdur());
    btnOynat.Layout.Row = [1, 2];
    btnOynat.Layout.Column = 2;

    sldYil = uislider(zamanIzg, 'Limits', [1926, 2100], 'Value', 2026, ...
        'MajorTicks', [1926, 1950, 1980, 2000, 2026, 2050, 2075, 2100], 'MinorTicks', [], ...
        'FontName', tema.YaziTipi, 'FontSize', 11, 'ValueChangedFcn', @(~,~) guncelleGorunum());
    sldYil.Layout.Row = 2;
    sldYil.Layout.Column = 1;

    % 3. Orta Ikili Kesif Sahnesi (Sol: Canli Dunya & Atmosfer Kesiti | Sag: 1926-2100 Zaman Egrisi)
    orta = uigridlayout(ic, [1, 2], 'ColumnWidth', {'1.25x', '1x'}, ...
        'Padding', [0, 0, 0, 0], 'ColumnSpacing', 16, 'BackgroundColor', tema.KartBeyaz);

    % --- SOL PANEL: DUNYA VE ATMOSFER KESITI ---
    sahneDis = uipanel(orta, 'BorderType', 'none', 'BackgroundColor', [0.06, 0.16, 0.30]);
    sahneIzg = uigridlayout(sahneDis, [1, 1], 'Padding', [4, 4, 4, 4], 'BackgroundColor', [0.06, 0.16, 0.30]);
    axKesit = uiaxes(sahneIzg);
    axKesit.XColor = 'none';
    axKesit.YColor = 'none';
    axKesit.Box = 'off';
    axKesit.XLim = [0, 100];
    axKesit.YLim = [0, 100];
    disableDefaultInteractivity(axKesit);
    try, axKesit.Toolbar.Visible = 'off'; catch, end

    hold(axKesit, 'on');
    % Sera gazi isi kalkan bandi (kalinligi ve rengi ppm'e gore degisir)
    hSeraBandi = fill(axKesit, [0, 100, 100, 0], [72, 72, 86, 86], [0.95, 0.35, 0.25], ...
        'FaceAlpha', 0.25, 'EdgeColor', 'none');
    plot(axKesit, [2, 98], [72, 72], '--', 'Color', [0.85, 0.90, 0.96], 'LineWidth', 1.0);

    % Deniz / Okyanus tabani (seviyesi yukselir)
    hDeniz = fill(axKesit, [32, 68, 68, 32], [0, 0, 18, 18], [0.04, 0.44, 0.68], 'EdgeColor', 'none');

    % Buzul kutlesi (sicaklik arttikca eriyip kuculur!)
    hBuzul = fill(axKesit, [40, 45, 50, 56, 61], [18, 34, 40, 31, 18], [0.88, 0.96, 1.00], ...
        'EdgeColor', [0.65, 0.85, 0.95], 'LineWidth', 1.2);

    % Sol: Sanayi & Sehir zemini + bacalar
    fill(axKesit, [0, 34, 34, 0], [0, 0, 16, 16], [0.16, 0.19, 0.25], 'EdgeColor', 'none');
    fill(axKesit, [6, 13, 13, 6], [16, 16, 30, 30], [0.24, 0.28, 0.35], 'EdgeColor', 'none');
    fill(axKesit, [15, 21, 21, 15], [16, 16, 26, 26], [0.28, 0.32, 0.40], 'EdgeColor', 'none');
    fill(axKesit, [23, 27, 27, 23], [16, 16, 34, 34], [0.32, 0.36, 0.44], 'EdgeColor', 'none');

    % Sag: Orman ve Yesil Yutak zemini + agac siluetleri
    fill(axKesit, [66, 100, 100, 66], [0, 0, 16, 16], [0.06, 0.34, 0.24], 'EdgeColor', 'none');
    agacXler = [73, 81, 89, 95];
    for aX = agacXler
        fill(axKesit, [aX-1, aX+1, aX+1, aX-1], [16, 16, 22, 22], [0.35, 0.24, 0.16], 'EdgeColor', 'none');
        fill(axKesit, [aX-4.2, aX, aX+4.2], [21, 33, 21], [0.08, 0.62, 0.42], 'EdgeColor', 'none');
    end

    % Sera etkisi geri yansiyan isi ok sembolleri
    hIsiYansima = plot(axKesit, [46, 50, 54], [70, 55, 70], '-v', 'Color', [1.0, 0.72, 0.22], 'LineWidth', 2.0, 'MarkerSize', 6);

    % Yukselen CO2 duman tanecikleri ve ormana emilen tanecikler
    nPar = 55;
    dumanX = 8 + 20 * rand(1, nPar);
    dumanY = 34 + 38 * rand(1, nPar);
    hDuman = scatter(axKesit, dumanX, dumanY, 46, [0.98, 0.38, 0.32], 'filled', 'MarkerFaceAlpha', 0.80);

    emilX = 72 + 22 * rand(1, 24);
    emilY = 34 + 36 * rand(1, 24);
    hEmil = scatter(axKesit, emilX, emilY, 36, [0.22, 0.92, 0.74], 'filled', 'MarkerFaceAlpha', 0.75);

    % Aciklayici bolge etiketleri (kisa ve net)
    text(axKesit, 17, 7, 'SANAYİ SALIMI', 'Color', [0.96, 0.74, 0.72], 'FontName', tema.YaziTipi, 'FontSize', 10.5, 'FontWeight', 'bold', 'HorizontalAlignment', 'center');
    text(axKesit, 50, 7, 'BUZUL VE DENİZ', 'Color', [0.80, 0.94, 1.0], 'FontName', tema.YaziTipi, 'FontSize', 10.5, 'FontWeight', 'bold', 'HorizontalAlignment', 'center');
    text(axKesit, 83, 7, 'ORMAN YUTAĞI', 'Color', [0.64, 0.96, 0.84], 'FontName', tema.YaziTipi, 'FontSize', 10.5, 'FontWeight', 'bold', 'HorizontalAlignment', 'center');
    txtSeraEtiket = text(axKesit, 50, 79, 'SERA GAZI KATMANI', 'Color', [1, 1, 1], 'FontName', tema.YaziTipi, 'FontSize', 11, 'FontWeight', 'bold', 'HorizontalAlignment', 'center');
    txtKabinBaslik = text(axKesit, 50, 93, '2026  •  425 ppm CO2  •  +1.48 °C', 'Color', [1, 1, 1], 'FontName', tema.YaziTipi, 'FontSize', 15, 'FontWeight', 'bold', 'HorizontalAlignment', 'center');
    hold(axKesit, 'off');

    % --- SAG PANEL: 1926-2100 CO2 ZAMAN EGRISI ---
    grafIzg = uigridlayout(orta, [1, 1], 'Padding', [8, 4, 12, 4], 'BackgroundColor', tema.KartBeyaz);
    axZaman = uiaxes(grafIzg);
    kart_yardimcisi('eksen_stili', axZaman, tema);

    % 1926-2100 bilimsel referans egrileri (1926: 305, 2026: 425, 2100 Stres: 1135, 2100 Paris: 390)
    tumYillar = (1926:2100)';
    ppmStres  = zeros(size(tumYillar));
    ppmParis  = zeros(size(tumYillar));
    for i = 1:numel(tumYillar)
        y = tumYillar(i);
        if y <= 2026
            t = (y - 1926) / 100;
            v = 305 + 120 * (t ^ 2.05);
            ppmStres(i) = v;
            ppmParis(i) = v;
        else
            t = (y - 2026) / 74;
            ppmStres(i) = 425 + 710 * (t ^ 1.55);
            ppmParis(i) = 425 + 32 * sin(pi * min(1, t * 1.4)) - 42 * (t ^ 1.2);
        end
    end

    hold(axZaman, 'on');
    plot(axZaman, tumYillar, ppmStres, '-', 'Color', tema.KirmiziUyari, 'LineWidth', 2.4);
    plot(axZaman, tumYillar, ppmParis, '--', 'Color', tema.YesilVurgu, 'LineWidth', 2.2);
    hDikey = xline(axZaman, 2026, ':', 'LineWidth', 1.6, 'Color', tema.MetinKoyu);
    hNokta = plot(axZaman, 2026, 425, 'o', 'MarkerSize', 10, 'MarkerFaceColor', tema.TurkuazVurgu, 'MarkerEdgeColor', [1, 1, 1], 'LineWidth', 1.8);
    hold(axZaman, 'off');

    xlim(axZaman, [1924, 2102]);
    ylim(axZaman, [260, 1220]);
    xlabel(axZaman, 'Yıl (1926 – 2100)', 'FontWeight', 'bold');
    ylabel(axZaman, 'CO2 Yoğunluğu (ppm)', 'FontWeight', 'bold');
    title(axZaman, 'Atmosferik CO2 Yolculuğu', 'FontName', tema.YaziTipi, 'FontSize', 13.5);
    lg = legend(axZaman, {'Önlemsiz 2100 (1135 ppm)', 'Paris 1.5 °C Yolu'}, 'Location', 'northwest');
    lg.Box = 'off';

    % 4. Alt 4 Anlasilir Kesif Karti
    alt = uigridlayout(ic, [1, 4], 'Padding', [0, 0, 0, 0], 'ColumnSpacing', 14, 'BackgroundColor', tema.KartBeyaz);
    [lblPpm, lblPpmAlt]      = kart_yardimcisi('metrik_kutusu', alt, tema, 'Karbondioksit', [0.94, 0.97, 1.00], tema.TurkuazVurgu);
    [lblSicaklik, lblSicAlt] = kart_yardimcisi('metrik_kutusu', alt, tema, 'Sıcaklık Artışı', [0.99, 0.96, 0.95], tema.TuruncuVurgu);
    [lblBuzul, lblBuzulAlt]  = kart_yardimcisi('metrik_kutusu', alt, tema, 'Buzul ve Deniz', [0.94, 0.98, 1.00], tema.MaviVurgu);
    [lblHis, lblHisAlt]      = kart_yardimcisi('metrik_kutusu', alt, tema, 'Kabin Hava Hissi', [0.93, 0.99, 0.96], tema.YesilVurgu);

    aktifDumanSayisi = 24;
    dumanHiz = 1.2;
    zamanOynuyor = false;

    animTimer = timer('ExecutionMode', 'fixedSpacing', 'Period', 0.08, ...
        'BusyMode', 'drop', 'TimerFcn', @(~,~) canliKare());

    function yilaGit(hedefYil)
        sldYil.Value = hedefYil;
        guncelleGorunum();
    end

    function zamaniOynatDurdur()
        zamanOynuyor = ~zamanOynuyor;
        if zamanOynuyor
            if round(sldYil.Value) >= 2098
                sldYil.Value = 1926;
            end
            btnOynat.Text = 'Durdur ❚❚';
            btnOynat.BackgroundColor = tema.KirmiziUyari;
        else
            btnOynat.Text = 'Zamanı Oynat ▶';
            btnOynat.BackgroundColor = tema.TurkuazVurgu;
        end
    end

    function guncelleGorunum()
        yil = round(sldYil.Value);
        sldYil.Value = yil;
        idx = find(tumYillar == yil, 1);

        if ddSenaryo.Value == 1
            ppm = ppmStres(idx);
        else
            ppm = ppmParis(idx);
        end

        % Fiziksel eslestirmeler (305 ppm -> 1135 ppm)
        stresOran = min(1, max(0, (ppm - 305) / (1135 - 305)));
        sicaklik  = 0.10 + 4.10 * (stresOran ^ 0.82);
        buzulKalan = round(100 - 72 * (stresOran ^ 0.9));
        denizArtisCm = round(98 * (stresOran ^ 1.05));

        lblYilBaslik.Text = sprintf('Zaman Yolculuğu   •   Seçili Yıl: %d', yil);
        lblSagDurum.Text  = sprintf('%d Yılı', yil);

        % Ust 3 buton vurgusu
        butonlar = {btn1926, btn2026, btn2100};
        referans = [1926, 2026, 2100];
        renkler  = {tema.YesilVurgu, tema.TurkuazVurgu, tema.KirmiziUyari};
        for b = 1:3
            if abs(yil - referans(b)) <= 2
                butonlar{b}.BackgroundColor = renkler{b};
                butonlar{b}.FontColor = [1, 1, 1];
            else
                butonlar{b}.BackgroundColor = [0.94, 0.96, 0.99];
                butonlar{b}.FontColor = tema.MetinKoyu;
            end
        end

        % Gokyuzu rengini serin maviden sicak kizila gecir
        gokR = (1 - stresOran) * 0.07 + stresOran * 0.30;
        gokG = (1 - stresOran) * 0.25 + stresOran * 0.08;
        gokB = (1 - stresOran) * 0.45 + stresOran * 0.09;
        sahneDis.BackgroundColor = [gokR, gokG, gokB];
        sahneIzg.BackgroundColor = [gokR, gokG, gokB];
        axKesit.Color            = [gokR, gokG, gokB];
        axKesit.BackgroundColor  = [gokR, gokG, gokB];

        % Sera katmani kalinligi ve saydamligi
        seraAlt = 78 - 14 * stresOran;
        hSeraBandi.YData = [seraAlt, seraAlt, 86, 86];
        hSeraBandi.FaceAlpha = 0.12 + 0.42 * stresOran;
        txtSeraEtiket.Position(2) = (seraAlt + 86) / 2;
        if stresOran < 0.15
            txtSeraEtiket.String = 'İNCE DOĞAL ATMOSFER';
            hIsiYansima.Visible = 'off';
        elseif stresOran < 0.45
            txtSeraEtiket.String = 'ARTAN SERA GAZI KATMANI';
            hIsiYansima.Visible = 'on';
        else
            txtSeraEtiket.String = 'YOĞUN ISI TUTAN SERA KALKANI';
            hIsiYansima.Visible = 'on';
        end

        % Buzul erimesi ve deniz seviyesi yukselisi
        denizUst = 16 + 7 * stresOran;
        hDeniz.YData = [0, 0, denizUst, denizUst];
        buzulBoy = 0.28 + 0.72 * (1 - stresOran);
        hBuzul.XData = 50 + [-10, -5, 0, 6, 11] * buzulBoy;
        hBuzul.YData = denizUst + [0, 16, 22, 13, 0] * buzulBoy;

        % Sag zaman egrisindeki canli isaretciyi guncelle
        hDikey.Value = yil;
        hNokta.XData = yil;
        hNokta.YData = ppm;

        % Metin etiketleri
        if ppm <= 350
            his = 'Ferah ve Serin';
            hisAlt = '1926 temiz hava seviyesi';
            hisRenk = tema.YesilVurgu;
        elseif ppm <= 460
            his = 'Ilık ve Dengede';
            hisAlt = '1.5 °C sınırına yakın';
            hisRenk = tema.TurkuazVurgu;
        elseif ppm <= 750
            his = 'Sıcak ve Ağır';
            hisAlt = 'Sıcak hava dalgaları artar';
            hisRenk = tema.TuruncuVurgu;
        else
            his = 'Bunaltıcı ve Sıcak';
            hisAlt = 'Yüksek nem ve nefes zorluğu';
            hisRenk = tema.KirmiziUyari;
        end

        txtKabinBaslik.String = sprintf('%d Yılı   •   %.0f ppm CO2   •   +%.2f °C', yil, ppm, sicaklik);

        lblPpm.Text = sprintf('%.0f ppm', ppm);
        lblPpmAlt.Text = sprintf('1926 bazına göre +%d ppm', round(ppm - 305));

        lblSicaklik.Text = sprintf('+%.2f °C', sicaklik);
        if sicaklik <= 1.50
            lblSicAlt.Text = '1.5 °C hedefi korundu';
            lblSicAlt.FontColor = tema.YesilVurgu;
        else
            lblSicAlt.Text = '1.5 °C kritik sınır aşıldı';
            lblSicAlt.FontColor = tema.KirmiziUyari;
        end

        lblBuzul.Text    = sprintf('Buzul %%%d', buzulKalan);
        lblBuzulAlt.Text = sprintf('Deniz seviyesi +%d cm', denizArtisCm);

        lblHis.Text      = his;
        lblHisAlt.Text   = hisAlt;
        lblHisAlt.FontColor = hisRenk;

        aktifDumanSayisi = max(6, min(nPar, round(6 + (nPar - 6) * stresOran)));
        dumanHiz = 0.7 + 1.5 * stresOran;
        hDuman.XData = dumanX(1:aktifDumanSayisi);
        hDuman.YData = dumanY(1:aktifDumanSayisi);
    end

    function canliKare()
        try
            if ~isvalid(axKesit), return; end

            dumanY = dumanY + dumanHiz;
            dumanX = dumanX + 0.25 * sin(dumanY / 5);
            ust = dumanY > 72;
            dumanY(ust) = 33 + 3 * rand(1, sum(ust));
            dumanX(ust) = 8 + 20 * rand(1, sum(ust));
            hDuman.XData = dumanX(1:aktifDumanSayisi);
            hDuman.YData = dumanY(1:aktifDumanSayisi);

            emilY = emilY - 1.0;
            altE = emilY < 32;
            emilY(altE) = 70 - 3 * rand(1, sum(altE));
            hEmil.XData = emilX;
            hEmil.YData = emilY;

            if zamanOynuyor
                yeniYil = round(sldYil.Value) + 2;
                if yeniYil >= 2100
                    sldYil.Value = 2100;
                    zamaniOynatDurdur();
                else
                    sldYil.Value = yeniYil;
                end
                guncelleGorunum();
            end
            drawnow limitrate;
        catch
        end
    end

    function animasyonuBaslat()
        if isvalid(animTimer) && strcmp(animTimer.Running, 'off')
            start(animTimer);
        end
    end

    function animasyonuDurdur()
        zamanOynuyor = false;
        btnOynat.Text = 'Zamanı Oynat ▶';
        btnOynat.BackgroundColor = tema.TurkuazVurgu;
        if isvalid(animTimer) && strcmp(animTimer.Running, 'on')
            stop(animTimer);
        end
    end

    function temizleTimer()
        try
            if isvalid(animTimer)
                stop(animTimer);
                delete(animTimer);
            end
        catch
        end
    end

    guncelleGorunum();

    bilesen = struct( ...
        'KabinSec', @yilaGit, ...
        'AnimasyonuBaslat', @animasyonuBaslat, ...
        'AnimasyonuDurdur', @animasyonuDurdur, ...
        'TemizleTimer', @temizleTimer);
end
