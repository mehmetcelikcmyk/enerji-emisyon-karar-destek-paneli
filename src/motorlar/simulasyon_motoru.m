function sim = simulasyon_motoru(mevcutTuketim, emisyonFaktorleri, komurDonusumYuzde, petrolGazDonusumYuzde, verimlilikYuzde, hedefAzaltimYuzde, karbonVergisiUSD)
%SIMULASYON_MOTORU Yenilenebilir donusumun emisyon, GW kapasite, yatirim maliyeti ve amortisman etkisini hesaplar.
%   Kaynak sirasi: 1-Komur, 2-Dogalgaz, 3-Petrol, 4-Hidro, 5-Ruzgar, 6-Gunes, 7-Nukleer
%   Uluslararasi ortalama referans katsayilar (IRENA / IEA ortalama degerleri):
%   - Gunes kapasite faktoru %20 (~1.75 TWh / GW-yil), birim kurulum ~0.85 Milyar $ / GW
%   - Ruzgar kapasite faktoru %34 (~2.98 TWh / GW-yil), birim kurulum ~1.25 Milyar $ / GW
%   - Enerji verimliligi yatirim maliyeti ~0.035 Milyar $ / tasarruf edilen TWh
%   - Yillik yakit isletme tasarrufu ~0.028 Milyar $ / ikame edilen fosil TWh

    if nargin < 7 || isempty(karbonVergisiUSD)
        karbonVergisiUSD = 85; % AB SKDM referans $/ton CO2
    end

    eskiTuketim = max(0, mevcutTuketim(:)');
    eskiEmisyon = eskiTuketim .* emisyonFaktorleri(:)';
    eskiToplamEnerji  = sum(eskiTuketim);
    eskiToplamEmisyon = sum(eskiEmisyon);

    % 1. Enerji verimliligi ile talep tasarrufu
    tasarrufEdilenTWh = eskiToplamEnerji * (verimlilikYuzde / 100);
    yeniTuketim = eskiTuketim * (1 - verimlilikYuzde / 100);

    % 2. Fosil kaynaklardan Gunes ve Ruzgara kapasite aktarimi
    komurAzaltim  = yeniTuketim(1) * (komurDonusumYuzde / 100);
    gazAzaltim    = yeniTuketim(2) * (petrolGazDonusumYuzde / 100);
    petrolAzaltim = yeniTuketim(3) * (petrolGazDonusumYuzde / 100);

    yeniTuketim(1) = yeniTuketim(1) - komurAzaltim;
    yeniTuketim(2) = yeniTuketim(2) - gazAzaltim;
    yeniTuketim(3) = yeniTuketim(3) - petrolAzaltim;

    toplamTemizAktarimTWh = komurAzaltim + gazAzaltim + petrolAzaltim;
    ekRuzgarTWh = 0.48 * toplamTemizAktarimTWh;
    ekGunesTWh  = 0.52 * toplamTemizAktarimTWh;

    yeniTuketim(5) = yeniTuketim(5) + ekRuzgarTWh;
    yeniTuketim(6) = yeniTuketim(6) + ekGunesTWh;

    yeniEmisyon = yeniTuketim .* emisyonFaktorleri(:)';
    yeniToplamEnerji  = sum(yeniTuketim);
    yeniToplamEmisyon = sum(yeniEmisyon);

    engellenenEmisyon = max(0, eskiToplamEmisyon - yeniToplamEmisyon);
    gerceklesenAzaltimYuzde = 100 * engellenenEmisyon / max(eskiToplamEmisyon, 1e-6);

    % 3. Muhendislik Kapasite ve Ekonomik Yatirim Hesabi
    gerekenRuzgarGW = ekRuzgarTWh / 2.98;
    gerekenGunesGW  = ekGunesTWh / 1.75;
    toplamEkKapasiteGW = gerekenRuzgarGW + gerekenGunesGW;

    yatirimRuzgarMilyar = gerekenRuzgarGW * 1.25;
    yatirimGunesMilyar  = gerekenGunesGW * 0.85;
    % Enerji verimliligi marjinal maliyeti oran arttikca yukselir (derin bina ve sanayi yenilemesi)
    verimBirimMaliyet   = 0.12 + 0.008 * verimlilikYuzde;
    yatirimVerimMilyar  = tasarrufEdilenTWh * verimBirimMaliyet;
    toplamYatirimMilyar = yatirimRuzgarMilyar + yatirimGunesMilyar + yatirimVerimMilyar;

    % Karbon vergisi avantaji (1 MtCO2 = 1 Milyon ton -> $/ton ile carpinca Milyon $, /1000 ile Milyar $)
    eskiVergiMilyar = (eskiToplamEmisyon * karbonVergisiUSD) / 1000;
    yeniVergiMilyar = (yeniToplamEmisyon * karbonVergisiUSD) / 1000;
    vergiTasarrufuMilyar = max(0, eskiVergiMilyar - yeniVergiMilyar);
    yakitTasarrufuMilyar = (toplamTemizAktarimTWh + tasarrufEdilenTWh) * 0.028;
    yillikToplamKazancMilyar = vergiTasarrufuMilyar + yakitTasarrufuMilyar;

    if yillikToplamKazancMilyar > 1e-4
        geriDonusYil = toplamYatirimMilyar / yillikToplamKazancMilyar;
    else
        geriDonusYil = 0;
    end

    yenMaske = [false, false, false, true, true, true, false];
    eskiYenPay = 100 * sum(eskiTuketim(yenMaske)) / max(eskiToplamEnerji, 1e-6);
    yeniYenPay = 100 * sum(yeniTuketim(yenMaske)) / max(yeniToplamEnerji, 1e-6);

    hedefEmisyonSiniri = eskiToplamEmisyon * (1 - hedefAzaltimYuzde / 100);
    hedefSaglandi = yeniToplamEmisyon <= (hedefEmisyonSiniri + 1e-6);
    hedefAcigi = max(0, yeniToplamEmisyon - hedefEmisyonSiniri);

    if hedefSaglandi
        durumBaslik = "HEDEF SAĞLANDI";
        politikaNotu = sprintf(['Seçilen plan ile emisyon %%%.1f azaltılarak %.1f MtCO2 seviyesine indi. ' ...
            'Toplam %.1f GW yeni güneş ve rüzgar santrali kurulumu gerekiyor. ' ...
            'Yıllık karbon vergisi ve yakıt tasarrufu sayesinde yatırım kendini %.1f yılda amorti ediyor.'], ...
            gerceklesenAzaltimYuzde, yeniToplamEmisyon, toplamEkKapasiteGW, geriDonusYil);
    else
        durumBaslik = "HEDEFİN GERİSİNDE";
        politikaNotu = sprintf(['Mevcut ayarlar %%%.1f azaltım sağladı ancak %%%.0f hedefine ulaşmak için ' ...
            '%.1f MtCO2 daha düşüş gerekiyor. Kömür dönüşümünü veya enerji verimliliğini artırabilir ya da ' ...
            'Hedefe Uygun Oranı Öner düğmesini kullanabilirsiniz.'], ...
            gerceklesenAzaltimYuzde, hedefAzaltimYuzde, hedefAcigi);
    end

    sim = struct();
    sim.EskiTuketim = round(eskiTuketim, 2);
    sim.YeniTuketim = round(yeniTuketim, 2);
    sim.EskiEmisyon = round(eskiEmisyon, 2);
    sim.YeniEmisyon = round(yeniEmisyon, 2);

    sim.EskiToplamEnerji  = round(eskiToplamEnerji, 1);
    sim.YeniToplamEnerji  = round(yeniToplamEnerji, 1);
    sim.EskiToplamEmisyon = round(eskiToplamEmisyon, 1);
    sim.YeniToplamEmisyon = round(yeniToplamEmisyon, 1);

    sim.EngellenenEmisyon       = round(engellenenEmisyon, 1);
    sim.GerceklesenAzaltimYuzde = round(gerceklesenAzaltimYuzde, 1);
    sim.EskiYenilenebilirPay    = round(eskiYenPay, 1);
    sim.YeniYenilenebilirPay    = round(yeniYenPay, 1);

    sim.GerekenGunesGW          = round(gerekenGunesGW, 1);
    sim.GerekenRuzgarGW         = round(gerekenRuzgarGW, 1);
    sim.ToplamEkKapasiteGW      = round(toplamEkKapasiteGW, 1);
    sim.ToplamYatirimMilyar     = round(toplamYatirimMilyar, 2);
    sim.EskiVergiMilyar         = round(eskiVergiMilyar, 2);
    sim.YeniVergiMilyar         = round(yeniVergiMilyar, 2);
    sim.VergiTasarrufuMilyar    = round(vergiTasarrufuMilyar, 2);
    sim.YillikToplamKazancMilyar= round(yillikToplamKazancMilyar, 2);
    sim.GeriDonusYil            = round(geriDonusYil, 1);

    sim.HedefSaglandi           = hedefSaglandi;
    sim.HedefAcigi              = round(hedefAcigi, 1);
    sim.DurumBaslik             = durumBaslik;
    sim.PolitikaNotu            = politikaNotu;
end
