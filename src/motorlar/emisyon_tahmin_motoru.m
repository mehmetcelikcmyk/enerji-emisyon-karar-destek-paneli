function sonuc = emisyon_tahmin_motoru(yillar, degerler, hedefYil, algoritmaAdi, polinomDerece)
%EMISYON_TAHMIN_MOTORU Makine ogrenmesi (SVR, GPR, Rastgele Orman) ve polinomal baz ile emisyon tahmini yapar.
%   Statistics and Machine Learning Toolbox uzerinden fitrsvm, fitrgp ve fitrensemble modellerini egitir,
%   K-Fold capraz dogrulama ile CV-RMSE, R2 ve MAE performans metriklerini karsilastirir.

    arguments
        yillar (:,1) double
        degerler (:,1) double
        hedefYil (1,1) double {mustBeFinite}
        algoritmaAdi (1,1) string = "Destek Vektör Regresyonu (SVR)"
        polinomDerece (1,1) double {mustBeInteger, mustBePositive} = 2
    end

    gecerli  = isfinite(yillar) & isfinite(degerler);
    yillar   = yillar(gecerli);
    degerler = degerler(gecerli);
    [yillar, siraIdx] = sort(yillar);
    degerler = degerler(siraIdx);

    n = numel(yillar);
    if n < 5
        error('Makine ogrenmesi modeli icin en az 5 yillik tarihsel veri gereklidir.');
    end

    sonTarihselYil = yillar(end);
    hedefYil       = max(sonTarihselYil + 1, round(hedefYil));
    gelecekYillar  = (sonTarihselYil + 1 : hedefYil)';
    tumYillar      = [yillar; gelecekYillar];
    nGelecek       = numel(gelecekYillar);

    % Ozellik muhendisligi: olceklenmis zaman + karesel zaman bileseni
    tBas = yillar(1);
    tOlcek = max(1, sonTarihselYil - tBas);
    X_egitim  = [(yillar - tBas) / tOlcek, ((yillar - tBas) / tOlcek).^2];
    X_gelecek = [(gelecekYillar - tBas) / tOlcek, ((gelecekYillar - tBas) / tOlcek).^2];

    kFoldSayisi = min(5, max(2, floor(n / 3)));
    ssTot = max(sum((degerler - mean(degerler)).^2), 1e-9);

    % --- 1. DESTEK VEKTOR REGRESYONU (SVR - fitrsvm) ---
    % Y degerleri yuzlerce Mt olceginde oldugu icin BoxConstraint veri yayilimina gore olceklenir
    svrC = max(25, std(degerler) * 3);
    mdlSVR = fitrsvm(X_egitim(:,1), degerler, ...
        'KernelFunction', 'linear', 'Standardize', true, 'BoxConstraint', svrC);
    uyumSVR    = max(0, predict(mdlSVR, X_egitim(:,1)));
    gelecekSVR = max(0, predict(mdlSVR, X_gelecek(:,1)));
    cvSVR      = crossval(mdlSVR, 'KFold', kFoldSayisi);
    cvRmseSVR  = sqrt(kfoldLoss(cvSVR));
    rmseSVR    = sqrt(mean((degerler - uyumSVR).^2));
    maeSVR     = mean(abs(degerler - uyumSVR));
    r2SVR      = max(0, 1 - sum((degerler - uyumSVR).^2) / ssTot);
    adimlar    = (1:nGelecek)';
    altBantSVR = max(0, gelecekSVR - 1.96 * max(cvRmseSVR, rmseSVR) * sqrt(1 + 0.08 * adimlar));
    ustBantSVR = gelecekSVR + 1.96 * max(cvRmseSVR, rmseSVR) * sqrt(1 + 0.08 * adimlar);

    % --- 2. GAUSS SURECI REGRESYONU (GPR - fitrgp) ---
    mdlGPR = fitrgp(X_egitim(:,1), degerler, ...
        'BasisFunction', 'linear', 'KernelFunction', 'squaredexponential', 'Standardize', true);
    uyumGPR = max(0, predict(mdlGPR, X_egitim(:,1)));
    [gelecekGPRHam, ysdGPR] = predict(mdlGPR, X_gelecek(:,1));
    gelecekGPR = max(0, gelecekGPRHam);
    cvGPR      = crossval(mdlGPR, 'KFold', kFoldSayisi);
    cvRmseGPR  = sqrt(kfoldLoss(cvGPR));
    rmseGPR    = sqrt(mean((degerler - uyumGPR).^2));
    maeGPR     = mean(abs(degerler - uyumGPR));
    r2GPR      = max(0, 1 - sum((degerler - uyumGPR).^2) / ssTot);
    altBantGPR = max(0, gelecekGPR - 1.96 * ysdGPR);
    ustBantGPR = gelecekGPR + 1.96 * ysdGPR;

    % --- 3. RASTGELE ORMAN (Random Forest - fitrensemble Bag) ---
    % Agac modelleri dispolasyonda sabit kaldigindan dogrusal egilim uzerindeki
    % dogrusal olmayan artiklar Rastgele Orman ile ogrenilir (Hibrit Trend + RF).
    [pBaz, ~, muBaz] = polyfit(yillar, degerler, 1);
    bazEgitim  = polyval(pBaz, yillar, [], muBaz);
    bazGelecek = polyval(pBaz, gelecekYillar, [], muBaz);
    artiklar   = degerler - bazEgitim;

    rng(42, 'twister');
    mdlRF = fitrensemble(X_egitim, artiklar, ...
        'Method', 'Bag', 'NumLearningCycles', 50, ...
        'Learners', templateTree('MinLeafSize', 2));
    uyumRF    = max(0, bazEgitim + predict(mdlRF, X_egitim));
    gelecekRF = max(0, bazGelecek + predict(mdlRF, X_gelecek));
    cvRF      = crossval(mdlRF, 'KFold', kFoldSayisi);
    cvRmseRF  = sqrt(kfoldLoss(cvRF));
    rmseRF    = sqrt(mean((degerler - uyumRF).^2));
    maeRF     = mean(abs(degerler - uyumRF));
    r2RF      = max(0, 1 - sum((degerler - uyumRF).^2) / ssTot);
    altBantRF = max(0, gelecekRF - 1.96 * max(cvRmseRF, rmseRF) * sqrt(1 + 0.10 * adimlar));
    ustBantRF = gelecekRF + 1.96 * max(cvRmseRF, rmseRF) * sqrt(1 + 0.10 * adimlar);

    % --- 4. POLINOMAL REGRESYON (Baz Karsilastirma) ---
    etkinDerece = min(polinomDerece, max(1, n - 2));
    [katsayilar, S, mu] = polyfit(yillar, degerler, etkinDerece);
    [uyumPoli, ~] = polyval(katsayilar, yillar, S, mu);
    [gelecekPoliHam, deltaPoli] = polyval(katsayilar, gelecekYillar, S, mu);
    uyumPoli    = max(0, uyumPoli);
    gelecekPoli = max(0, gelecekPoliHam);
    altBantPoli = max(0, gelecekPoli - 1.96 * abs(deltaPoli));
    ustBantPoli = gelecekPoli + 1.96 * abs(deltaPoli);
    rmsePoli    = sqrt(mean((degerler - uyumPoli).^2));
    maePoli     = mean(abs(degerler - uyumPoli));
    r2Poli      = max(0, 1 - sum((degerler - uyumPoli).^2) / ssTot);

    % Secili aktif algoritma paketlemesi
    algKucuk = lower(strtrim(algoritmaAdi));
    if contains(algKucuk, "gpr") || contains(algKucuk, "gauss")
        seciliAd = "Gauss Süreci (GPR)";
        secUyum = uyumGPR; secGel = gelecekGPR; secAlt = altBantGPR; secUst = ustBantGPR;
        secR2 = r2GPR; secRMSE = rmseGPR; secMAE = maeGPR; secCV = cvRmseGPR;
    elseif contains(algKucuk, "orman") || contains(algKucuk, "rf")
        seciliAd = "Rastgele Orman (RF)";
        secUyum = uyumRF; secGel = gelecekRF; secAlt = altBantRF; secUst = ustBantRF;
        secR2 = r2RF; secRMSE = rmseRF; secMAE = maeRF; secCV = cvRmseRF;
    elseif contains(algKucuk, "polinom")
        seciliAd = "Polinomal Regresyon";
        secUyum = uyumPoli; secGel = gelecekPoli; secAlt = altBantPoli; secUst = ustBantPoli;
        secR2 = r2Poli; secRMSE = rmsePoli; secMAE = maePoli; secCV = rmsePoli;
    else
        seciliAd = "Destek Vektör Regresyonu (SVR)";
        secUyum = uyumSVR; secGel = gelecekSVR; secAlt = altBantSVR; secUst = ustBantSVR;
        secR2 = r2SVR; secRMSE = rmseSVR; secMAE = maeSVR; secCV = cvRmseSVR;
    end

    sonGercek = max(degerler(end), 1e-6);

    % Sonuc paketi
    sonuc = struct();
    sonuc.TarihselYillar   = yillar;
    sonuc.TarihselDegerler = degerler;
    sonuc.GelecekYillar    = gelecekYillar;
    sonuc.TumYillar        = tumYillar;
    sonuc.HedefYil         = hedefYil;
    sonuc.KFoldSayisi      = kFoldSayisi;

    % Aktif secili ML modeli
    sonuc.Algoritma         = seciliAd;
    sonuc.SeciliUyum        = secUyum;
    sonuc.SeciliGelecek     = secGel;
    sonuc.SeciliAltBant     = secAlt;
    sonuc.SeciliUstBant     = secUst;
    sonuc.SeciliHedefDeger  = round(secGel(end), 2);
    sonuc.SeciliR2          = round(secR2, 4);
    sonuc.SeciliRMSE        = round(secRMSE, 2);
    sonuc.SeciliMAE         = round(secMAE, 2);
    sonuc.SeciliCV_RMSE     = round(secCV, 2);
    sonuc.SeciliDegisim     = round(100 * (secGel(end) - degerler(end)) / sonGercek, 2);

    % Tum modellerin ayrintili ciktisi (karsilastirma ve grafik icin)
    sonuc.UyumSVR     = uyumSVR;     sonuc.GelecekSVR  = gelecekSVR;  sonuc.HedefSVR  = round(gelecekSVR(end), 2);
    sonuc.R2_SVR      = round(r2SVR, 4); sonuc.RMSE_SVR = round(rmseSVR, 2); sonuc.CV_SVR = round(cvRmseSVR, 2);

    sonuc.UyumGPR     = uyumGPR;     sonuc.GelecekGPR  = gelecekGPR;  sonuc.HedefGPR  = round(gelecekGPR(end), 2);
    sonuc.R2_GPR      = round(r2GPR, 4); sonuc.RMSE_GPR = round(rmseGPR, 2); sonuc.CV_GPR = round(cvRmseGPR, 2);

    sonuc.UyumRF      = uyumRF;      sonuc.GelecekRF   = gelecekRF;   sonuc.HedefRF   = round(gelecekRF(end), 2);
    sonuc.R2_RF       = round(r2RF, 4);  sonuc.RMSE_RF  = round(rmseRF, 2);  sonuc.CV_RF  = round(cvRmseRF, 2);

    % Geriye donuk uyumluluk (karar raporu ve gecmis tablolari icin aktif modeli yansitir)
    sonuc.UyumPoli          = uyumPoli;
    sonuc.GelecekPoli       = gelecekPoli;
    sonuc.HedefDegerPoli    = sonuc.SeciliHedefDeger;
    sonuc.R2_Poli           = sonuc.SeciliR2;
    sonuc.DegisimYuzdePoli  = sonuc.SeciliDegisim;
end
