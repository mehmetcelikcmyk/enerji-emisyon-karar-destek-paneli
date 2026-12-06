function bilesen = ekran_ayak_izi(ebeveyn, tema, kaydetCallback)
%EKRAN_AYAK_IZI COP31 tarzi 6 soruda kisisel karbon ve su ayak izi hesaplayicisi.

    if nargin < 3
        kaydetCallback = [];
    end

    dis = kart_yardimcisi('sayfa_zemini', ebeveyn, tema, [30, 14, 30, 14]);

    [~, govde, lblSagDurum] = kart_yardimcisi('ana_kart', dis, tema, ...
        'Kişisel Karbon ve Su Ayak İzi Hesaplayıcı', '1.5 °C Hedef Kıyaslaması', tema.YesilVurgu);

    ic = uigridlayout(govde, [3, 1]);
    ic.RowHeight = {'1x', 96, 40};
    ic.Padding = [24, 12, 24, 12];
    ic.RowSpacing = 12;
    ic.BackgroundColor = tema.KartBeyaz;

    % Ust Alan: Sol 6 Soru Formu + Sag Kiyaslama Grafigi
    orta = uigridlayout(ic, [1, 2]);
    orta.ColumnWidth = {470, '1x'};
    orta.Padding = [0, 0, 0, 0];
    orta.ColumnSpacing = 26;
    orta.BackgroundColor = tema.KartBeyaz;

    % Sol 6 Soru
    soruIzg = uigridlayout(orta, [6, 2]);
    soruIzg.ColumnWidth = {195, '1x'};
    soruIzg.RowHeight = {'1x', '1x', '1x', '1x', '1x', '1x'};
    soruIzg.Padding = [6, 4, 6, 4];
    soruIzg.RowSpacing = 10;
    soruIzg.ColumnSpacing = 12;
    soruIzg.BackgroundColor = tema.KartBeyaz;

    ddUlasim    = soruSatiri(soruIzg, tema, '1. Günlük Ulaşım', ...
        {'Yürüyüş / Toplu Taşıma', 'Bireysel Araç', 'Sık Araç + Uçak'}, [0.8, 2.6, 5.2]);
    ddEnerji    = soruSatiri(soruIzg, tema, '2. Ev Enerjisi', ...
        {'Tasarruflu / Yenilenebilir', 'Doğalgaz Standart', 'Kömür / Yüksek Tüketim'}, [0.7, 1.8, 3.4]);
    ddBeslenme  = soruSatiri(soruIzg, tema, '3. Beslenme', ...
        {'Bitkisel Ağırlıklı', 'Dengeli Beslenme', 'Yoğun Kırmızı Et'}, [1.1, 2.0, 3.6]);
    ddSu        = soruSatiri(soruIzg, tema, '4. Günlük Su Kullanımı', ...
        {'Kısa Duş / Tasarruflu', 'Orta Tüketim', 'Uzun Duş / Yüksek Su'}, [1, 2, 3]);
    ddAlisveris = soruSatiri(soruIzg, tema, '5. Alışveriş Sıklığı', ...
        {'Sadece İhtiyaç', 'Orta Düzey', 'Sık Giyim / Elektronik'}, [0.4, 1.1, 2.4]);
    ddAtik      = soruSatiri(soruIzg, tema, '6. Geri Dönüşüm', ...
        {'Düzenli Ayırırım', 'Bazen Ayırırım', 'Yapmıyorum'}, [-0.4, 0.0, 0.5]);

    ddList = {ddUlasim, ddEnerji, ddBeslenme, ddSu, ddAlisveris, ddAtik};
    for i = 1:numel(ddList)
        ddList{i}.ValueChangedFcn = @(~,~) hesapla();
    end

    % Sag Kiyaslama Grafigi (Senin Ayak Izin vs 1.5C Hedefi vs Dunya Ortalamasi)
    grafIzg = uigridlayout(orta, [1, 1], 'Padding', [10, 6, 20, 6], 'BackgroundColor', tema.KartBeyaz);
    axKiyas = uiaxes(grafIzg);
    kart_yardimcisi('eksen_stili', axKiyas, tema);

    % Alt 4 Sade Sonuc Gostergesi
    alt = uigridlayout(ic, [1, 4], 'Padding', [0, 0, 0, 0], 'ColumnSpacing', 16, 'BackgroundColor', tema.KartBeyaz);
    [lblKarbon, lblKarbonAlt] = kart_yardimcisi('metrik_kutusu', alt, tema, 'Yıllık Karbon Ayak İzin', [0.99, 0.96, 0.96], tema.KirmiziUyari);
    [lblSu, lblSuAlt]         = kart_yardimcisi('metrik_kutusu', alt, tema, 'Günlük Su Ayak İzin', [0.94, 0.98, 1.00], tema.TurkuazVurgu);
    [lblDunya, lblDunyaAlt]   = kart_yardimcisi('metrik_kutusu', alt, tema, 'Gereken Dünya Sayısı', [0.99, 0.97, 0.93], tema.TuruncuVurgu);
    [lblAgac, lblAgacAlt]     = kart_yardimcisi('metrik_kutusu', alt, tema, 'Dengelemek İçin Ağaç', [0.93, 0.99, 0.95], tema.YesilVurgu);

    % SQLite kayit cubugu
    kayitIzg = uigridlayout(ic, [1, 2], 'ColumnWidth', {'1x', 240}, ...
        'Padding', [0, 0, 0, 0], 'ColumnSpacing', 14, 'BackgroundColor', tema.KartBeyaz);
    lblKayitBilgi = uilabel(kayitIzg, 'Text', '', 'FontName', tema.YaziTipi, ...
        'FontSize', 12.5, 'FontWeight', 'bold', 'FontColor', tema.YesilVurgu);
    uibutton(kayitIzg, 'push', 'Text', 'Sonucu SQLite''a Kaydet', ...
        'FontName', tema.YaziTipi, 'FontSize', 13.5, 'FontWeight', 'bold', ...
        'BackgroundColor', tema.TurkuazVurgu, 'FontColor', [1, 1, 1], ...
        'ButtonPushedFcn', @(~,~) sonucuKaydet());

    sonSonuc = struct('KarbonTon', 0, 'SuLitre', 0, 'DunyaSayisi', 0, 'AgacSayisi', 0, 'Durum', "");

    function sonucuKaydet()
        if ~isempty(kaydetCallback)
            kaydetCallback(sonSonuc);
            lblKayitBilgi.Text = '✔ Kişisel ayak izi sonucu SQLite veri tabanına kaydedildi';
        end
    end

    function hesapla()
        lblKayitBilgi.Text = '';
        % Yillik kisisel karbon ayak izi (Ton CO2 / yil)
        karbonTon = max(1.0, ddUlasim.Value + ddEnerji.Value + ddBeslenme.Value + ...
                             ddAlisveris.Value + ddAtik.Value + 0.15 * ddSu.Value);

        % Gunluk kisisel su ayak izi (Dogrudan evsel su + beslenme ve giyim gizli su ayak izi, Litre / gun)
        dogrudanSu = [95, 165, 280];
        beslenmeSuMap = [1800, 2900, 4400];
        alisverisSuMap = [250, 650, 1250];

        suIdx  = ddSu.Value;
        besIdx = find([1.1, 2.0, 3.6] == ddBeslenme.Value, 1);
        alIdx  = find([0.4, 1.1, 2.4] == ddAlisveris.Value, 1);
        gunlukSuLitre = dogrudanSu(suIdx) + beslenmeSuMap(besIdx) + alisverisSuMap(alIdx);
        yillikSuM3    = (gunlukSuLitre * 365) / 1000;

        dunyaOrt = 4.7;
        hedef15  = 2.3;
        dunyaSayisi = karbonTon / hedef15;
        gerekenAgac = round((karbonTon * 1000) / 22); % 1 olgun agac ~22 kg CO2/yil

        % Alt metrikleri guncelle
        lblKarbon.Text = sprintf('%.1f Ton / yıl', karbonTon);
        % Sag ustteki durum yazisi koyu kart basligi uzerinde durdugu icin acik tonlar kullanilir
        if karbonTon <= hedef15
            lblKarbonAlt.Text = '1.5 °C hedefine uygun';
            lblKarbonAlt.FontColor = tema.YesilVurgu;
            lblSagDurum.Text = 'Düşük Etki';
            lblSagDurum.FontColor = [0.55, 1.00, 0.80];
        elseif karbonTon <= dunyaOrt
            lblKarbonAlt.Text = 'Dünya ortalamasının altında';
            lblKarbonAlt.FontColor = tema.MaviVurgu;
            lblSagDurum.Text = 'Orta Etki';
            lblSagDurum.FontColor = [0.72, 0.88, 1.00];
        else
            lblKarbonAlt.Text = 'Dünya ortalamasının üstünde';
            lblKarbonAlt.FontColor = tema.KirmiziUyari;
            lblSagDurum.Text = 'Yüksek Etki';
            lblSagDurum.FontColor = [1.00, 0.64, 0.62];
        end

        lblSu.Text    = sprintf('%.0f Litre / gün', gunlukSuLitre);
        lblSuAlt.Text = sprintf('Yılda %.0f m³ toplam su', yillikSuM3);

        lblDunya.Text    = sprintf('%.1f Dünya', dunyaSayisi);
        lblDunyaAlt.Text = 'Herkes böyle yaşasa';

        lblAgac.Text    = sprintf('%d Ağaç', gerekenAgac);
        lblAgacAlt.Text = 'Yıllık salımı dengeler';

        % Sag kiyaslama yatay bar grafigi
        cla(axKiyas);
        degerler = [hedef15, dunyaOrt, karbonTon];
        etiketler = {'1.5 °C Hedefi', 'Dünya Ortalaması', 'Senin Sonucun'};

        b = barh(axKiyas, 1:3, degerler, 0.50);
        b.FaceColor = 'flat';
        b.EdgeColor = 'none';
        if karbonTon <= hedef15
            senRenk = tema.YesilVurgu;
        elseif karbonTon <= dunyaOrt
            senRenk = tema.TuruncuVurgu;
        else
            senRenk = tema.KirmiziUyari;
        end
        b.CData = [
            tema.YesilVurgu;
            tema.MaviVurgu;
            senRenk
        ];

        yticks(axKiyas, 1:3);
        yticklabels(axKiyas, etiketler);
        ylim(axKiyas, [0.4, 3.6]);
        xlim(axKiyas, [0, max(6.5, max(degerler) * 1.28)]);
        xlabel(axKiyas, 'Yıllık Karbon Ayak İzi (Ton CO2)', 'FontWeight', 'bold');
        title(axKiyas, 'Kişisel Karbon Ayak İzi Kıyaslaması', 'FontName', tema.YaziTipi, 'FontSize', 14);
        grid(axKiyas, 'on');

        hold(axKiyas, 'on');
        kayma = max(0.12, max(degerler) * 0.03);
        for k = 1:3
            text(axKiyas, degerler(k) + kayma, k, sprintf('%.1f Ton', degerler(k)), ...
                'VerticalAlignment', 'middle', 'FontName', tema.YaziTipi, 'FontSize', 13, 'FontWeight', 'bold');
        end
        hold(axKiyas, 'off');

        sonSonuc = struct('KarbonTon', karbonTon, 'SuLitre', gunlukSuLitre, ...
            'DunyaSayisi', dunyaSayisi, 'AgacSayisi', gerekenAgac, 'Durum', string(lblSagDurum.Text));
    end

    hesapla();
    bilesen = struct('Hesapla', @hesapla, 'DdUlasim', ddUlasim);
end

function dd = soruSatiri(ebeveyn, tema, baslik, secenekler, veriler)
    uilabel(ebeveyn, 'Text', baslik, 'FontName', tema.YaziTipi, ...
        'FontSize', 13.5, 'FontWeight', 'bold', 'FontColor', tema.MetinKoyu);
    dd = uidropdown(ebeveyn, 'Items', secenekler, 'ItemsData', veriler, ...
        'Value', veriler(2), 'FontName', tema.YaziTipi, 'FontSize', 13, ...
        'BackgroundColor', tema.InputZemin);
end
