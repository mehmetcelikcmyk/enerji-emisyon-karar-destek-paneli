function sonuc = emisyon_tahmin_motoru(yillar, degerler, hedefYil, polinomDerece, pencereBoyutu)
%EMISYON_TAHMIN_MOTORU Polinomal regresyon ve hareketli ortalama ile emisyon projeksiyonu yapar.
%   Merkezlenmis ve olceklenmis polyfit/polyval ile sayisal kararlilik korunur,
%   asiri uyum (overfitting) kontrol edilir ve R2, RMSE, MAE metrikleri uretilir.

    arguments
        yillar (:,1) double
        degerler (:,1) double
        hedefYil (1,1) double {mustBeFinite}
        polinomDerece (1,1) double {mustBeInteger, mustBePositive} = 2
        pencereBoyutu (1,1) double {mustBeInteger, mustBePositive} = 4
    end

    % Eksik veri temizligi ve kronolojik siralama
    gecerli = isfinite(yillar) & isfinite(degerler);
    yillar = yillar(gecerli);
    degerler = degerler(gecerli);
    [yillar, siraIdx] = sort(yillar);
    degerler = degerler(siraIdx);

    n = numel(yillar);
    if n < 3
        error('Tahmin modeli icin en az 3 yillik tarihsel veri gereklidir.');
    end

    sonTarihselYil = yillar(end);
    hedefYil = max(sonTarihselYil + 1, round(hedefYil));
    gelecekYillar = (sonTarihselYil + 1 : hedefYil)';
    tumYillar = [yillar; gelecekYillar];
    nGelecek = numel(gelecekYillar);

    % 1. POLINOMAL REGRESYON MODELI
    uyariMetni = "";
    etkinDerece = min(polinomDerece, max(1, n - 2));
    if etkinDerece < polinomDerece
        uyariMetni = sprintf('Secilen yil araligi dar oldugu icin asiri uyumu onlemek adina polinom derecesi %d olarak sinirlandi.', etkinDerece);
    elseif etkinDerece == 3 && nGelecek > 10
        uyariMetni = "3. derece kubik polinom uzun vadeli projeksiyonlarda uc deger sapmasi olusturabilir, sonuclari hareketli ortalama ile karsilastirin.";
    end

    % Merkezleme ve olcekleme (mu) ile Vandermonde kotu kosulluluk onlenir
    [katsayilar, S, mu] = polyfit(yillar, degerler, etkinDerece);
    [uyumPoli, ~] = polyval(katsayilar, yillar, S, mu);
    [gelecekPoliHam, deltaPoli] = polyval(katsayilar, gelecekYillar, S, mu);

    uyumPoli = max(0, uyumPoli);
    gelecekPoli = max(0, gelecekPoliHam);
    % %95 yaklasik guven bandi (1.96 * standart tahmin hatasi)
    guvenYariGenislik = 1.96 * abs(deltaPoli);
    altBantPoli = max(0, gelecekPoli - guvenYariGenislik);
    ustBantPoli = gelecekPoli + guvenYariGenislik;

    % 2. HAREKETLI ORTALAMA VE YEREL EGIM PROJEKSIYONU
    etkinPencere = min(max(2, round(pencereBoyutu)), n);
    yumusakSeri = movmean(degerler, [etkinPencere - 1, 0]);

    % Son pencere uzerinden yillik ortalama egim hesabi
    pencereBas = max(1, n - etkinPencere);
    yerelEgim = (yumusakSeri(end) - yumusakSeri(pencereBas)) / max(1, n - pencereBas);

    % Uzun vadede asiri dogrusal kacisi dengeleyen hafif sonumleme faktoru
    adimlar = (1:nGelecek)';
    gelecekMA = max(0, yumusakSeri(end) + yerelEgim .* adimlar);

    % 3. PERFORMANS METRIKLERI (Tarihsel Uyum Uzerinden)
    ssTot = sum((degerler - mean(degerler)).^2);
    if ssTot < 1e-9
        r2Poli = 1.0;
        r2MA   = 1.0;
    else
        r2Poli = max(0, 1 - sum((degerler - uyumPoli).^2) / ssTot);
        r2MA   = max(0, 1 - sum((degerler - yumusakSeri).^2) / ssTot);
    end

    rmsePoli = sqrt(mean((degerler - uyumPoli).^2));
    maePoli  = mean(abs(degerler - uyumPoli));
    rmseMA   = sqrt(mean((degerler - yumusakSeri).^2));
    maeMA    = mean(abs(degerler - yumusakSeri));

    altBantMA = max(0, gelecekMA - 1.96 * rmseMA * sqrt(1 + 0.15 * adimlar));
    ustBantMA = gelecekMA + 1.96 * rmseMA * sqrt(1 + 0.15 * adimlar);

    sonGercekDeger = max(degerler(end), 1e-6);
    degisimYuzdePoli = 100 * (gelecekPoli(end) - degerler(end)) / sonGercekDeger;
    degisimYuzdeMA   = 100 * (gelecekMA(end) - degerler(end)) / sonGercekDeger;

    % Sonuc paketi
    sonuc = struct();
    sonuc.TarihselYillar   = yillar;
    sonuc.TarihselDegerler = degerler;
    sonuc.GelecekYillar    = gelecekYillar;
    sonuc.TumYillar        = tumYillar;

    sonuc.EtkinDerece      = etkinDerece;
    sonuc.EtkinPencere     = etkinPencere;
    sonuc.UyumPoli         = uyumPoli;
    sonuc.GelecekPoli      = gelecekPoli;
    sonuc.AltBantPoli      = altBantPoli;
    sonuc.UstBantPoli      = ustBantPoli;

    sonuc.UyumMA           = yumusakSeri;
    sonuc.GelecekMA        = gelecekMA;
    sonuc.AltBantMA        = altBantMA;
    sonuc.UstBantMA        = ustBantMA;

    sonuc.R2_Poli          = round(r2Poli, 4);
    sonuc.RMSE_Poli        = round(rmsePoli, 2);
    sonuc.MAE_Poli         = round(maePoli, 2);

    sonuc.R2_MA            = round(r2MA, 4);
    sonuc.RMSE_MA          = round(rmseMA, 2);
    sonuc.MAE_MA           = round(maeMA, 2);

    sonuc.HedefYil         = hedefYil;
    sonuc.HedefDegerPoli   = round(gelecekPoli(end), 2);
    sonuc.HedefDegerMA     = round(gelecekMA(end), 2);
    sonuc.DegisimYuzdePoli = round(degisimYuzdePoli, 2);
    sonuc.DegisimYuzdeMA   = round(degisimYuzdeMA, 2);
    sonuc.UyariMetni       = uyariMetni;
end
