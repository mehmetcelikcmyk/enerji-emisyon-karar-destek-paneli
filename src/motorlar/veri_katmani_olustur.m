function veriPaketi = veri_katmani_olustur(yenidenUret)
%VERI_KATMANI_OLUSTUR Ulke, kaynak ve sektor bazli tutarli enerji-emisyon verisi uretir veya yukler.
%   IPCC birincil enerji emisyon katsayilari esas alinarak 2000-2024 yillari
%   arasinda 7 bolge, 7 enerji kaynagi ve 5 tuketim sektoru icin fiziksel
%   denklikleri koruyan veri tablosu olusturulur.

    if nargin < 1
        yenidenUret = false;
    end

    yollar = proje_yollari();
    csvYolu = fullfile(yollar.DataRaw, 'enerji_emisyon_verisi.csv');

    kaynaklar = {'Kömür', 'Doğalgaz', 'Petrol', 'Hidroelektrik', 'Rüzgar', 'Güneş', 'Nükleer'};
    % IPCC yasam dongusu ve yanma emisyon faktorleri (MtCO2 / TWh birincil enerji)
    emisyonFaktorleri = [0.341, 0.202, 0.264, 0.008, 0.004, 0.009, 0.004];
    yenilenebilirMaske = [false, false, false, true, true, true, false];
    dusukKarbonMaske   = [false, false, false, true, true, true, true];

    sektorler = {'Sanayi', 'Ulaşım', 'Konut', 'Ticaret ve Hizmet', 'Tarım'};
    ulkeler   = {'Türkiye', 'Almanya', 'ABD', 'Çin', 'Hindistan', 'Avrupa Birliği', 'Dünya Geneli'};
    yillar    = (2000:2024)';

    if ~yenidenUret
        try
            anaTablo = veritabani_yonetimi('enerji_oku');
            if ~isempty(anaTablo) && height(anaTablo) == numel(ulkeler) * numel(yillar)
                veriPaketi = paketle(anaTablo, ulkeler, yillar, kaynaklar, ...
                    emisyonFaktorleri, yenilenebilirMaske, dusukKarbonMaske, sektorler, csvYolu);
                return;
            end
        catch
            % SQLite bos veya bozuksa yeniden uretilip veritabanina yazilir
        end
    end

    % Tekrarlanabilir deterministik dalgalanma tohumu
    rng(2026, 'twister');

    % Her ulke icin [2000 baslangic TWh; 2024 bitis TWh] kaynak matrisi
    % Sira: Komur, Dogalgaz, Petrol, Hidro, Ruzgar, Gunes, Nukleer
    ulkeSinirlari = struct();
    ulkeSinirlari.TR  = [260 485; 155 510; 365 555;  85 162;   1  78;   0.5  68;    0    0];
    ulkeSinirlari.DE  = [980 410; 880 775; 1520 1015; 58  56;  25 385;   1.5 218;  480    0];
    ulkeSinirlari.US  = [6300 2240; 6500 9450; 10800 10050; 750 685; 18 1260; 5 830; 2200 2160];
    ulkeSinirlari.CN  = [8200 26100; 280 4150; 2600 8550; 620 3450; 3 2520; 1 2180; 45 1160];
    ulkeSinirlari.IN  = [1950 6350; 290 685; 1250 2960; 210 445; 5 245; 1 365; 45 142];
    ulkeSinirlari.EU  = [3800 1540; 4100 3340; 7800 5880; 950 885; 60 1460; 5 930; 2450 1760];
    ulkeSinirlari.WLD = [27500 45400; 24800 41200; 43000 54400; 7300 11250; 90 6850; 15 5450; 7200 7620];

    alanAdlari = {'TR', 'DE', 'US', 'CN', 'IN', 'EU', 'WLD'};
    nYil = numel(yillar);
    nUlke = numel(ulkeler);
    toplamSatir = nUlke * nYil;

    ulkeSutun  = strings(toplamSatir, 1);
    yilSutun   = zeros(toplamSatir, 1);
    kaynakMat  = zeros(toplamSatir, 7);
    emisyonMat = zeros(toplamSatir, 7);
    sektorMat  = zeros(toplamSatir, 5);

    % Kaynaklarin baz sektorel dagilim agirliklari (7 kaynak x 5 sektor)
    % Sektor sirasi: Sanayi, Ulasim, Konut, Ticaret ve Hizmet, Tarim
    bazSektorAgirlik = [
        0.58, 0.02, 0.22, 0.16, 0.02; % Komur
        0.34, 0.04, 0.36, 0.22, 0.04; % Dogalgaz
        0.16, 0.68, 0.04, 0.04, 0.08; % Petrol
        0.42, 0.04, 0.28, 0.22, 0.04; % Hidroelektrik
        0.41, 0.06, 0.27, 0.22, 0.04; % Ruzgar
        0.36, 0.05, 0.32, 0.22, 0.05; % Gunes
        0.44, 0.05, 0.27, 0.21, 0.03  % Nukleer
    ];

    % Ulke bazli sektorel yapisal carpanlar
    ulkeSektorCarpan = [
        1.05, 0.98, 1.00, 0.95, 1.08; % Turkiye
        1.02, 0.95, 1.05, 1.02, 0.80; % Almanya
        0.88, 1.18, 0.96, 1.08, 0.85; % ABD
        1.32, 0.82, 0.85, 0.82, 1.10; % Cin
        1.15, 0.88, 0.98, 0.85, 1.35; % Hindistan
        0.96, 1.02, 1.04, 1.04, 0.88; % Avrupa Birligi
        1.06, 1.00, 0.96, 0.96, 1.02  % Dunya Geneli
    ];

    tNorm = linspace(0, 1, nYil)';
    satirSayaci = 0;

    for u = 1:nUlke
        sinir = ulkeSinirlari.(alanAdlari{u});
        for yIdx = 1:nYil
            satirSayaci = satirSayaci + 1;
            yil = yillar(yIdx);
            t = tNorm(yIdx);

            % Makroekonomik tarihsel soklar (2009 krizi ve 2020 pandemi etkisi)
            sokFosil = 1.0;
            sokPetrol = 1.0;
            if yil == 2009
                sokFosil = 0.955;
                sokPetrol = 0.965;
            elseif yil == 2020
                sokFosil = 0.935;
                sokPetrol = 0.885;
            elseif yil == 2021
                sokFosil = 0.985;
                sokPetrol = 0.955;
            end

            tuketim = zeros(1, 7);
            % Fosil kaynaklar yumusak gecis + kucuk dogal varyasyon
            for k = 1:3
                bazDeger = sinir(k, 1) + (sinir(k, 2) - sinir(k, 1)) * (t ^ 0.92);
                dalga = 1 + 0.018 * randn();
                if k == 3
                    tuketim(k) = max(0, bazDeger * sokPetrol * dalga);
                else
                    tuketim(k) = max(0, bazDeger * sokFosil * dalga);
                end
            end

            % Hidroelektrik (yagis rejimi dalgalanmasi ile)
            bazHidro = sinir(4, 1) + (sinir(4, 2) - sinir(4, 1)) * t;
            tuketim(4) = max(1, bazHidro * (1 + 0.055 * randn()));

            % Ruzgar ve Gunes ustel ivmeli buyume egrisi (2012 sonrasi hizlanma)
            tuketim(5) = max(0.2, sinir(5, 1) + (sinir(5, 2) - sinir(5, 1)) * (t ^ 2.15) * (1 + 0.025 * randn()));
            tuketim(6) = max(0.1, sinir(6, 1) + (sinir(6, 2) - sinir(6, 1)) * (t ^ 2.75) * (1 + 0.025 * randn()));

            % Nukleer ozel durumlar (Almanya 2023 kapanis, Turkiye henuz devreye girmedi)
            if strcmp(alanAdlari{u}, 'DE')
                if yil >= 2023
                    tuketim(7) = 0;
                elseif yil >= 2011
                    oranNuk = (2023 - yil) / (2023 - 2010);
                    tuketim(7) = max(0, 320 * oranNuk * (1 + 0.015 * randn()));
                else
                    tuketim(7) = max(0, sinir(7, 1) * (1 - 0.12 * t) * (1 + 0.015 * randn()));
                end
            elseif sinir(7, 2) == 0
                tuketim(7) = 0;
            else
                bazNuk = sinir(7, 1) + (sinir(7, 2) - sinir(7, 1)) * (t ^ 1.25);
                tuketim(7) = max(0, bazNuk * (1 + 0.015 * randn()));
            end

            tuketim = round(tuketim, 2);
            kaynakEmisyon = round(tuketim .* emisyonFaktorleri, 3);

            % Sektorel tuketim dagilimi (toplami tam olarak toplam enerjiye esitlenir)
            sektorHam = zeros(1, 5);
            for k = 1:7
                agirlik = bazSektorAgirlik(k, :) .* ulkeSektorCarpan(u, :);
                % Yillarla ulasimda elektrifikasyon artisi
                if k >= 4
                    agirlik(2) = agirlik(2) * (1 + 0.8 * t);
                end
                agirlik = agirlik / sum(agirlik);
                sektorHam = sektorHam + tuketim(k) * agirlik;
            end
            toplamEnerji = sum(tuketim);
            if sum(sektorHam) > 0
                sektorDengeli = round(sektorHam * (toplamEnerji / sum(sektorHam)), 2);
                % Yuvarlama farkini en buyuk sektore ekleyerek tam esitlik sagla
                fark = round(toplamEnerji - sum(sektorDengeli), 2);
                [~, enBuyukIdx] = max(sektorDengeli);
                sektorDengeli(enBuyukIdx) = round(sektorDengeli(enBuyukIdx) + fark, 2);
            else
                sektorDengeli = zeros(1, 5);
            end

            ulkeSutun(satirSayaci)     = string(ulkeler{u});
            yilSutun(satirSayaci)      = yil;
            kaynakMat(satirSayaci, :)  = tuketim;
            emisyonMat(satirSayaci, :) = kaynakEmisyon;
            sektorMat(satirSayaci, :)  = sektorDengeli;
        end
    end

    toplamEnerjiSutun  = round(sum(kaynakMat, 2), 2);
    toplamEmisyonSutun = round(sum(emisyonMat, 2), 2);
    yenilenebilirPay   = round(100 * sum(kaynakMat(:, yenilenebilirMaske), 2) ./ max(toplamEnerjiSutun, 1e-6), 2);
    dusukKarbonPay     = round(100 * sum(kaynakMat(:, dusukKarbonMaske), 2) ./ max(toplamEnerjiSutun, 1e-6), 2);
    karbonYogunlugu    = round((toplamEmisyonSutun ./ max(toplamEnerjiSutun, 1e-6)) * 1000, 2); % ktCO2/TWh = kgCO2/MWh

    anaTablo = table(ulkeSutun, yilSutun, ...
        kaynakMat(:,1), kaynakMat(:,2), kaynakMat(:,3), kaynakMat(:,4), kaynakMat(:,5), kaynakMat(:,6), kaynakMat(:,7), ...
        emisyonMat(:,1), emisyonMat(:,2), emisyonMat(:,3), emisyonMat(:,4), emisyonMat(:,5), emisyonMat(:,6), emisyonMat(:,7), ...
        sektorMat(:,1), sektorMat(:,2), sektorMat(:,3), sektorMat(:,4), sektorMat(:,5), ...
        toplamEnerjiSutun, toplamEmisyonSutun, yenilenebilirPay, dusukKarbonPay, karbonYogunlugu, ...
        'VariableNames', {'Ulke', 'Yil', ...
        'Tuketim_Komur_TWh', 'Tuketim_Dogalgaz_TWh', 'Tuketim_Petrol_TWh', ...
        'Tuketim_Hidro_TWh', 'Tuketim_Ruzgar_TWh', 'Tuketim_Gunes_TWh', 'Tuketim_Nukleer_TWh', ...
        'Emisyon_Komur_Mt', 'Emisyon_Dogalgaz_Mt', 'Emisyon_Petrol_Mt', ...
        'Emisyon_Hidro_Mt', 'Emisyon_Ruzgar_Mt', 'Emisyon_Gunes_Mt', 'Emisyon_Nukleer_Mt', ...
        'Sektor_Sanayi_TWh', 'Sektor_Ulasim_TWh', 'Sektor_Konut_TWh', 'Sektor_Ticaret_TWh', 'Sektor_Tarim_TWh', ...
        'Toplam_Enerji_TWh', 'Toplam_Emisyon_MtCO2', 'Yenilenebilir_Pay_Yuzde', 'DusukKarbon_Pay_Yuzde', 'Karbon_Yogunlugu_kgMWh'});

    try
        veritabani_yonetimi('enerji_yaz', anaTablo);
        writetable(anaTablo, csvYolu, 'Encoding', 'UTF-8');
    catch
        % Salt okunur dizin durumunda bellek ici tabloyla devam edilir
    end

    veriPaketi = paketle(anaTablo, ulkeler, yillar, kaynaklar, ...
        emisyonFaktorleri, yenilenebilirMaske, dusukKarbonMaske, sektorler, csvYolu);
end

function paket = paketle(tablo, ulkeler, yillar, kaynaklar, faktorler, yenMaske, dkMaske, sektorler, csvYolu)
    paket = struct();
    paket.Tablo = tablo;
    paket.Ulkeler = ulkeler;
    paket.Yillar = yillar;
    paket.Kaynaklar = kaynaklar;
    paket.TuketimSutunlari = {'Tuketim_Komur_TWh', 'Tuketim_Dogalgaz_TWh', 'Tuketim_Petrol_TWh', ...
                              'Tuketim_Hidro_TWh', 'Tuketim_Ruzgar_TWh', 'Tuketim_Gunes_TWh', 'Tuketim_Nukleer_TWh'};
    paket.EmisyonSutunlari = {'Emisyon_Komur_Mt', 'Emisyon_Dogalgaz_Mt', 'Emisyon_Petrol_Mt', ...
                              'Emisyon_Hidro_Mt', 'Emisyon_Ruzgar_Mt', 'Emisyon_Gunes_Mt', 'Emisyon_Nukleer_Mt'};
    paket.SektorSutunlari  = {'Sektor_Sanayi_TWh', 'Sektor_Ulasim_TWh', 'Sektor_Konut_TWh', ...
                              'Sektor_Ticaret_TWh', 'Sektor_Tarim_TWh'};
    paket.EmisyonFaktorleri = faktorler;
    paket.YenilenebilirMaske = yenMaske;
    paket.DusukKarbonMaske = dkMaske;
    paket.Sektorler = sektorler;
    paket.CsvYolu = csvYolu;

    % Kaynak bazli sektorel pay matrisi (tekil kaynak secildiginde tutarli sektor dagilimi icin)
    paket.BazSektorAgirlik = [
        0.58, 0.02, 0.22, 0.16, 0.02;
        0.34, 0.04, 0.36, 0.22, 0.04;
        0.16, 0.68, 0.04, 0.04, 0.08;
        0.42, 0.04, 0.28, 0.22, 0.04;
        0.41, 0.06, 0.27, 0.22, 0.04;
        0.36, 0.05, 0.32, 0.22, 0.05;
        0.44, 0.05, 0.27, 0.21, 0.03
    ];
end
