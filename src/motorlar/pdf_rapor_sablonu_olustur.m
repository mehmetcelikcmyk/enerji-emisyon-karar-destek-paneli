function pdfYolu = pdf_rapor_sablonu_olustur(rapor, tema, pdfYolu)
%PDF_RAPOR_SABLONU_OLUSTUR Analiz sonuclarini A4 formatinda duzenli bir yonetici PDF raporuna donusturur.
%   Uygulama ekran goruntusu almak yerine gercek bir rapor sablonu uretir.

    fig = figure('Visible', 'off', 'Color', [1, 1, 1], ...
        'Units', 'pixels', 'Position', [80, 60, 794, 1123], ...
        'PaperUnits', 'centimeters', 'PaperSize', [21.0, 29.7], ...
        'PaperPosition', [0, 0, 21.0, 29.7]);
    temizle = onCleanup(@() delete(fig));

    fontAd = tema.YaziTipi;

    % --- TUM SAYFA ARKA PLAN TUVALI (0..1 normalize koordinat) ---
    axBg = axes(fig, 'Position', [0, 0, 1, 1], 'XLim', [0, 1], 'YLim', [0, 1], 'Visible', 'off');
    hold(axBg, 'on');

    % 1. Ust kurumsal okyanus-zumrut baslik seridi
    if isfield(tema, 'UstBarYolu') && exist(tema.UstBarYolu, 'file')
        ustImg = imread(tema.UstBarYolu);
        image(axBg, [0, 1], [1, 0.895], ustImg);
    else
        rectangle(axBg, 'Position', [0, 0.895, 1, 0.105], 'FaceColor', [0.05, 0.25, 0.36], 'EdgeColor', 'none');
    end

    % Logo (sol ust, tam kare oran)
    if isfield(tema, 'LogoYolu') && exist(tema.LogoYolu, 'file')
        logoImg = imread(tema.LogoYolu);
        image(axBg, [0.045, 0.115], [0.972, 0.9225], logoImg);
    end

    % Baslik ve alt bilgi
    text(axBg, 0.135, 0.962, 'ENERJİ VE KARBON EMİSYONU KARAR RAPORU', ...
        'FontName', fontAd, 'FontSize', 15, 'FontWeight', 'bold', 'Color', [1, 1, 1]);
    text(axBg, 0.135, 0.930, sprintf('%s   •   %d–%d Veri Dönemi   •   Hedef Yıl %d', ...
        rapor.Ulke, rapor.BasYil, rapor.BitYil, rapor.HedefYil), ...
        'FontName', fontAd, 'FontSize', 10.5, 'Color', [0.80, 0.98, 0.92]);

    tarihMetin = char(datetime('now', 'Format', 'dd.MM.yyyy HH:mm'));
    hazirlayan = char(rapor.KullaniciAdSoyad);
    if isempty(strtrim(hazirlayan))
        hazirlayan = 'Analiz Kullanıcısı';
    end
    text(axBg, 0.955, 0.960, hazirlayan, 'FontName', fontAd, 'FontSize', 10, ...
        'FontWeight', 'bold', 'Color', [1, 1, 1], 'HorizontalAlignment', 'right');
    text(axBg, 0.955, 0.932, tarihMetin, 'FontName', fontAd, 'FontSize', 9, ...
        'Color', [0.82, 0.95, 0.92], 'HorizontalAlignment', 'right');

    % 2. Yonetici Ozeti Kutusu
    aracMilyon = rapor.EngellenenEmisyon * 0.217;
    agacMilyar = (rapor.EngellenenEmisyon * 45.5) / 1000;
    evMilyon   = rapor.ToplamGW * 0.55;

    rectangle(axBg, 'Position', [0.045, 0.805, 0.91, 0.072], ...
        'FaceColor', [0.94, 0.98, 0.96], 'EdgeColor', [0.76, 0.90, 0.84], 'LineWidth', 1.0, 'Curvature', [0.02, 0.15]);
    rectangle(axBg, 'Position', [0.045, 0.805, 0.008, 0.072], ...
        'FaceColor', tema.YesilVurgu, 'EdgeColor', 'none');

    if rapor.ToplamGW > 0.05
        ozetSatir1 = sprintf('%s için %.1f GW güneş ve %.1f GW rüzgar yatırımı ile yıllık %.1f Milyon Ton karbon engellenir.', ...
            rapor.Ulke, rapor.GunesGW, rapor.RuzgarGW, rapor.EngellenenEmisyon);
        ozetSatir2 = sprintf('Bu etki %.1f Milyon aracın trafikten çıkmasına, %.1f Milyar ağacın emilimine ve %.0f Milyon evin elektriğine denktir.', ...
            aracMilyon, agacMilyar, evMilyon);
    elseif rapor.EngellenenEmisyon > 0.05
        ozetSatir1 = sprintf('%s için enerji verimliliği ve tasarruf önlemleriyle yıllık %.1f Milyon Ton karbon engellenir.', ...
            rapor.Ulke, rapor.EngellenenEmisyon);
        ozetSatir2 = sprintf('Bu etki %.1f Milyon aracın trafikten çıkmasına ve %.1f Milyar ağacın yıllık emilimine denktir.', ...
            aracMilyon, agacMilyar);
    else
        ozetSatir1 = sprintf('%s için henüz dönüşüm veya tasarruf oranı seçilmediği için ek salım azaltımı oluşmadı.', rapor.Ulke);
        ozetSatir2 = 'Yatırım Planı ekranından güneş, rüzgar ve enerji tasarrufu oranlarını artırarak yeni senaryo üretebilirsiniz.';
    end

    text(axBg, 0.068, 0.856, 'YÖNETİCİ ÖZETİ', 'FontName', fontAd, 'FontSize', 9.5, ...
        'FontWeight', 'bold', 'Color', tema.YesilVurgu);
    text(axBg, 0.068, 0.836, ozetSatir1, 'FontName', fontAd, 'FontSize', 10, ...
        'FontWeight', 'bold', 'Color', tema.MetinKoyu);
    text(axBg, 0.068, 0.818, ozetSatir2, 'FontName', fontAd, 'FontSize', 9.5, ...
        'Color', tema.MetinOrta);

    % 3. Dort Ana Metrik Karti
    vergiKazanc = max(0, rapor.EskiVergi - rapor.YeniVergi);
    if rapor.HedefSaglandi
        durumMetin = 'Hedef Sağlandı';
        durumRenk  = tema.YesilVurgu;
    else
        durumMetin = 'Hedef Altında';
        durumRenk  = tema.KirmiziUyari;
    end

    kartVeri = {
        'KARBON DÜŞÜŞÜ',        sprintf('-%.1f Mt', rapor.EngellenenEmisyon), sprintf('%%%.0f salım azalması', rapor.AzaltimYuzde), [0.93, 0.99, 0.95], tema.YesilVurgu;
        'VERGİ TASARRUFU',      sprintf('%.1f Milyar $', vergiKazanc),        'Yıllık karbon vergisi kazancı',                          [0.94, 0.97, 1.00], tema.MaviVurgu;
        'TOPLAM YATIRIM',       sprintf('%.1f Milyar $', rapor.YatirimMilyar), sprintf('%.1f GW yeni temiz güç', rapor.ToplamGW),         [0.99, 0.96, 0.92], tema.TuruncuVurgu;
        'KENDİNİ ÖDEME',        sprintf('%.1f Yıl', rapor.GeriDonusYil),       durumMetin,                                               [0.96, 0.95, 1.00], durumRenk
    };

    kW = 0.214;
    kGap = 0.018;
    for k = 1:4
        kx = 0.045 + (k - 1) * (kW + kGap);
        rectangle(axBg, 'Position', [kx, 0.700, kW, 0.088], ...
            'FaceColor', kartVeri{k, 4}, 'EdgeColor', [0.88, 0.91, 0.94], 'LineWidth', 0.8, 'Curvature', [0.06, 0.14]);
        rectangle(axBg, 'Position', [kx, 0.783, kW, 0.005], ...
            'FaceColor', kartVeri{k, 5}, 'EdgeColor', 'none');
        text(axBg, kx + 0.012, 0.768, kartVeri{k, 1}, 'FontName', fontAd, 'FontSize', 8.2, ...
            'FontWeight', 'bold', 'Color', tema.MetinOrta);
        text(axBg, kx + 0.012, 0.738, kartVeri{k, 2}, 'FontName', fontAd, 'FontSize', 14.5, ...
            'FontWeight', 'bold', 'Color', tema.MetinKoyu);
        text(axBg, kx + 0.012, 0.714, kartVeri{k, 3}, 'FontName', fontAd, 'FontSize', 8.3, ...
            'FontWeight', 'bold', 'Color', kartVeri{k, 5});
    end

    % 4. Bolum Basliklari (Grafikler)
    text(axBg, 0.045, 0.672, 'SENARYO KARŞILAŞTIRMASI', 'FontName', fontAd, 'FontSize', 10, ...
        'FontWeight', 'bold', 'Color', [0.05, 0.25, 0.36]);
    text(axBg, 0.515, 0.672, 'KAYNAKLARA GÖRE DÖNÜŞÜM ETKİSİ', 'FontName', fontAd, 'FontSize', 10, ...
        'FontWeight', 'bold', 'Color', [0.05, 0.25, 0.36]);

    % 5. Duzenli Vektorel Karsilastirma Tablosu (Alt orta bolge)
    text(axBg, 0.045, 0.392, 'TEMEL GÖSTERGELER VE MALİYET ÖZETİ', 'FontName', fontAd, 'FontSize', 10, ...
        'FontWeight', 'bold', 'Color', [0.05, 0.25, 0.36]);

    satirlar = {
        'Yıllık Karbon Salımı',      sprintf('%.1f Milyon Ton', rapor.EskiToplamEmisyon), sprintf('%.1f Milyon Ton', rapor.RiskEmisyon), sprintf('%.1f Milyon Ton (-%%%.0f)', rapor.PlanEmisyon, rapor.AzaltimYuzde);
        'Yenilenebilir Enerji Payı', sprintf('%%%.1f', rapor.EskiYenPay),                  'Sınırlı Artış',                               sprintf('%%%.1f', rapor.YeniYenPay);
        'Yıllık Karbon Vergisi',     sprintf('%.2f Milyar $', rapor.EskiVergi),            sprintf('%.2f Milyar $', rapor.RiskVergi),     sprintf('%.2f Milyar $', rapor.YeniVergi);
        'Kurulacak Yeni Güç',        '0 GW',                                               'Ek Yatırım Yok',                              sprintf('%.1f GW (%.1f Güneş, %.1f Rüzgar)', rapor.ToplamGW, rapor.GunesGW, rapor.RuzgarGW);
        'Toplam Yatırım ve Kazanç',  'Baz Durum',                                          'Artan Vergi Riski',                           sprintf('%.1f Mrd $ / Yıllık %.1f Mrd $ Kazanç', rapor.YatirimMilyar, rapor.YillikKazanc);
        'Günlük Hayat Karşılığı',    'Referans Yıl',                                       'Yüksek Emisyon Yükü',                         sprintf('%.1f Milyon Araç / %.1f Mrd Ağaç', aracMilyon, agacMilyar)
    };

    colX = [0.045, 0.315, 0.480, 0.640, 0.955];
    yTop = 0.376;
    basH = 0.030;
    satH = 0.036;

    % Tablo baslik satiri
    rectangle(axBg, 'Position', [colX(1), yTop - basH, colX(5) - colX(1), basH], ...
        'FaceColor', [0.055, 0.23, 0.35], 'EdgeColor', 'none');
    basliklar = {'Gösterge', sprintf('Mevcut (%d)', rapor.BitYil), sprintf('%d Riski', rapor.HedefYil), 'Önerilen Plan'};
    for c = 1:4
        text(axBg, colX(c) + 0.010, yTop - basH/2, basliklar{c}, 'FontName', fontAd, ...
            'FontSize', 9, 'FontWeight', 'bold', 'Color', [1, 1, 1], 'VerticalAlignment', 'middle');
    end

    for r = 1:size(satirlar, 1)
        yRow = yTop - basH - r * satH;
        if mod(r, 2) == 1
            bgR = [0.975, 0.985, 0.995];
        else
            bgR = [1, 1, 1];
        end
        rectangle(axBg, 'Position', [colX(1), yRow, colX(5) - colX(1), satH], ...
            'FaceColor', bgR, 'EdgeColor', [0.90, 0.93, 0.96], 'LineWidth', 0.5);
        for c = 1:4
            if c == 1
                fW = 'bold'; fC = tema.MetinKoyu;
            elseif c == 4
                fW = 'bold'; fC = tema.YesilVurgu;
            else
                fW = 'normal'; fC = tema.MetinOrta;
            end
            text(axBg, colX(c) + 0.010, yRow + satH/2, satirlar{r, c}, 'FontName', fontAd, ...
                'FontSize', 8.7, 'FontWeight', fW, 'Color', fC, 'VerticalAlignment', 'middle');
        end
    end

    % 6. Alt Bilgi Cizgisi ve Dipnot
    line(axBg, [0.045, 0.955], [0.068, 0.068], 'Color', [0.82, 0.87, 0.92], 'LineWidth', 0.8);
    text(axBg, 0.045, 0.046, 'İnteraktif Enerji Tüketimi ve Karbon Emisyonu Karar Destek Paneli — Otomatik Üretilmiş Analiz Raporu', ...
        'FontName', fontAd, 'FontSize', 8.2, 'Color', tema.MetinSoluk);
    text(axBg, 0.955, 0.046, 'Sayfa 1 / 1', 'FontName', fontAd, 'FontSize', 8.2, ...
        'FontWeight', 'bold', 'Color', tema.MetinOrta, 'HorizontalAlignment', 'right');

    % --- GRAFIK 1: SOL (Mevcut vs Risk vs Plan Yatay Cubuk) ---
    ax1 = axes(fig, 'Position', [0.155, 0.445, 0.315, 0.205], 'Color', [1, 1, 1]);
    degerler1 = [rapor.PlanEmisyon, rapor.RiskEmisyon, rapor.EskiToplamEmisyon];
    etiket1   = {'Önerilen Plan', sprintf('%d Riski', rapor.HedefYil), sprintf('Mevcut (%d)', rapor.BitYil)};
    b1 = barh(ax1, 1:3, degerler1, 0.56);
    b1.FaceColor = 'flat';
    b1.EdgeColor = 'none';
    b1.CData = [tema.YesilVurgu; tema.KirmiziUyari; tema.MaviVurgu];
    ax1.YTick = 1:3;
    ax1.YTickLabel = etiket1;
    ax1.FontName = fontAd;
    ax1.FontSize = 8.5;
    ax1.Box = 'off';
    ax1.XLim = [0, max(degerler1) * 1.28];
    xlabel(ax1, 'Milyon Ton CO2', 'FontName', fontAd, 'FontSize', 8.5, 'FontWeight', 'bold');
    grid(ax1, 'on');
    for i = 1:3
        text(ax1, degerler1(i) + max(degerler1)*0.03, i, sprintf('%.1f Mt', degerler1(i)), ...
            'FontName', fontAd, 'FontSize', 8.5, 'FontWeight', 'bold', 'Color', tema.MetinKoyu);
    end

    % --- GRAFIK 2: SAG (Fosil Kaynaklarda Donusum Oncesi vs Sonrasi) ---
    ax2 = axes(fig, 'Position', [0.555, 0.445, 0.395, 0.205], 'Color', [1, 1, 1]);
    b2 = bar(ax2, 1:3, [rapor.EskiEmisyon(1:3)', rapor.YeniEmisyon(1:3)'], 'grouped');
    b2(1).FaceColor = tema.KirmiziUyari;
    b2(1).EdgeColor = 'none';
    b2(2).FaceColor = tema.YesilVurgu;
    b2(2).EdgeColor = 'none';
    ax2.XTick = 1:3;
    ax2.XTickLabel = rapor.Kaynaklar(1:3);
    ax2.FontName = fontAd;
    ax2.FontSize = 8.5;
    ax2.Box = 'off';
    ylabel(ax2, 'Milyon Ton CO2', 'FontName', fontAd, 'FontSize', 8.5, 'FontWeight', 'bold');
    lg2 = legend(ax2, {'Mevcut', 'Plan Sonrası'}, 'Location', 'northeast', 'FontName', fontAd, 'FontSize', 8);
    lg2.Box = 'off';
    grid(ax2, 'on');

    % Vektorel A4 PDF olarak kaydet
    exportgraphics(fig, pdfYolu, 'ContentType', 'vector');
end
