function sonuc = emisyon_tahmin_motoru(yillar, degerler, hedefYil, algoritmaAdi, polinomDerece, ekOzellikMat)
%EMISYON_TAHMIN_MOTORU Cok degiskenli makine ogrenmesi (GPR, SVR, Rastgele Orman) ile emisyon tahmini yapar.
%   4 oznitelik kullanir: [Olcekli Yil, Toplam Enerji TWh, Yenilenebilir Pay %, Sanayi Enerji Payi %].
%   Statistics and Machine Learning Toolbox uzerinden fitrgp, fitrsvm ve fitrensemble modellerini egitir,
%   K-Kat capraz dogrulama ile CV-RMSE, R2 ve MAE performans metriklerini karsilastirir.

    arguments
        yillar (:,1) double
        degerler (:,1) double
        hedefYil (1,1) double {mustBeFinite}
        algoritmaAdi (1,1) string = "Gauss Süreci (GPR)"
        polinomDerece (1,1) double {mustBeInteger, mustBePositive} = 2
        ekOzellikMat double = []
    end

    gecerli  = isfinite(yillar) & isfinite(degerler);
    yillar   = yillar(gecerli);
    degerler = degerler(gecerli);
    if ~isempty(ekOzellikMat) && size(ekOzellikMat, 1) == numel(gecerli)
        ekOzellikMat = ekOzellikMat(gecerli, :);
    end
    [yillar, siraIdx] = sort(yillar);
    degerler = degerler(siraIdx);
    if ~isempty(ekOzellikMat) && size(ekOzellikMat, 1) == numel(siraIdx)
        ekOzellikMat = ekOzellikMat(siraIdx, :);
    end

    n = numel(yillar);
    if n < 5
        error('Makine ogrenmesi modeli icin en az 5 yillik tarihsel veri gereklidir.');
    end

    sonTarihselYil = yillar(end);
    hedefYil       = max(sonTarihselYil + 1, round(hedefYil));
    gelecekYillar  = (sonTarihselYil + 1 : hedefYil)';
    tumYillar      = [yillar; gelecekYillar];
    nGelecek       = numel(gelecekYillar);

    % Cok degiskenli oznitelik matrisi: [Yil, Enerji, Yenilenebilir Pay, Sanayi Payi]
    tBas = yillar(1);
    tOlcek = max(1, sonTarihselYil - tBas);
    tEgitim  = (yillar - tBas) / tOlcek;
    tGelecek = (gelecekYillar - tBas) / tOlcek;

    if ~isempty(ekOzellikMat) && size(ekOzellikMat, 1) == n
        nEk = size(ekOzellikMat, 2);
        ekGelecek = zeros(nGelecek, nEk);
        for j = 1:nEk
            sut = ekOzellikMat(:, j);
            % Her makro ozniteligin gelecek egilimini dogrusal trendle projekte et
            [pOz, ~, muOz] = polyfit(yillar, sut, 1);
            proj = polyval(pOz, gelecekYillar, [], muOz);
            ekGelecek(:, j) = max(0, proj);
        end
        X_egitim  = [tEgitim, ekOzellikMat];
        X_gelecek = [tGelecek, ekGelecek];
        oznitelikSayisi = 1 + nEk;
    else
        X_egitim  = [tEgitim, tEgitim.^2];
        X_gelecek = [tGelecek, tGelecek.^2];
        oznitelikSayisi = 2;
    end

    kFoldSayisi = min(5, max(2, floor(n / 3)));
    ssTot = max(sum((degerler - mean(degerler)).^2), 1e-9);
    adimlar = (1:nGelecek)';

    % --- 1. DESTEK VEKTOR REGRESYONU (SVR - fitrsvm) ---
    svrC = max(25, std(degerler) * 3);
    mdlSVR = fitrsvm(X_egitim, degerler, ...
        'KernelFunction', 'linear', 'Standardize', true, 'BoxConstraint', svrC);
    uyumSVR    = max(0, predict(mdlSVR, X_egitim));
    gelecekSVR = max(0, predict(mdlSVR, X_gelecek));
    cvSVR      = crossval(mdlSVR, 'KFold', kFoldSayisi);
    cvRmseSVR  = sqrt(kfoldLoss(cvSVR));
    rmseSVR    = sqrt(mean((degerler - uyumSVR).^2));
    maeSVR     = mean(abs(degerler - uyumSVR));
    r2SVR      = max(0, 1 - sum((degerler - uyumSVR).^2) / ssTot);
    altBantSVR = max(0, gelecekSVR - 1.96 * max(cvRmseSVR, rmseSVR) * sqrt(1 + 0.08 * adimlar));
    ustBantSVR = gelecekSVR + 1.96 * max(cvRmseSVR, rmseSVR) * sqrt(1 + 0.08 * adimlar);

    % --- 2. GAUSS SURECI REGRESYONU (GPR - fitrgp) ---
    mdlGPR = fitrgp(X_egitim, degerler, ...
        'BasisFunction', 'linear', 'KernelFunction', 'squaredexponential', 'Standardize', true);
    uyumGPR = max(0, predict(mdlGPR, X_egitim));
    [gelecekGPRHam, ysdGPR] = predict(mdlGPR, X_gelecek);
    gelecekGPR = max(0, gelecekGPRHam);
    cvGPR      = crossval(mdlGPR, 'KFold', kFoldSayisi);
    cvRmseGPR  = sqrt(kfoldLoss(cvGPR));
    rmseGPR    = sqrt(mean((degerler - uyumGPR).^2));
    maeGPR     = mean(abs(degerler - uyumGPR));
    r2GPR      = max(0, 1 - sum((degerler - uyumGPR).^2) / ssTot);
    altBantGPR = max(0, gelecekGPR - 1.96 * ysdGPR);
    ustBantGPR = gelecekGPR + 1.96 * ysdGPR;

    % --- 3. RASTGELE ORMAN (Random Forest - fitrensemble Bag) ---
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

    % --- 4. POLINOMAL BAZ ---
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

    algKucuk = lower(strtrim(algoritmaAdi));
    if contains(algKucuk, "svr") || contains(algKucuk, "vektör")
        seciliAd = "Destek Vektör Regresyonu (SVR)";
        secUyum = uyumSVR; secGel = gelecekSVR; secAlt = altBantSVR; secUst = ustBantSVR;
        secR2 = r2SVR; secRMSE = rmseSVR; secMAE = maeSVR; secCV = cvRmseSVR;
    elseif contains(algKucuk, "orman") || contains(algKucuk, "rf")
        seciliAd = "Rastgele Orman (RF)";
        secUyum = uyumRF; secGel = gelecekRF; secAlt = altBantRF; secUst = ustBantRF;
        secR2 = r2RF; secRMSE = rmseRF; secMAE = maeRF; secCV = cvRmseRF;
    elseif contains(algKucuk, "polinom")
        seciliAd = "Polinomal Regresyon";
        secUyum = uyumPoli; secGel = gelecekPoli; secAlt = altBantPoli; secUst = ustBantPoli;
        secR2 = r2Poli; secRMSE = rmsePoli; secMAE = maePoli; secCV = rmsePoli;
    else
        seciliAd = "Gauss Süreci (GPR)";
        secUyum = uyumGPR; secGel = gelecekGPR; secAlt = altBantGPR; secUst = ustBantGPR;
        secR2 = r2GPR; secRMSE = rmseGPR; secMAE = maeGPR; secCV = cvRmseGPR;
    end

    sonGercek = max(degerler(end), 1e-6);

    sonuc = struct();
    sonuc.TarihselYillar   = yillar;
    sonuc.TarihselDegerler = degerler;
    sonuc.GelecekYillar    = gelecekYillar;
    sonuc.TumYillar        = tumYillar;
    sonuc.HedefYil         = hedefYil;
    sonuc.KFoldSayisi      = kFoldSayisi;
    sonuc.OznitelikSayisi  = oznitelikSayisi;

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

    sonuc.UyumSVR     = uyumSVR;     sonuc.GelecekSVR  = gelecekSVR;  sonuc.HedefSVR  = round(gelecekSVR(end), 2);
    sonuc.R2_SVR      = round(r2SVR, 4); sonuc.RMSE_SVR = round(rmseSVR, 2); sonuc.CV_SVR = round(cvRmseSVR, 2);

    sonuc.UyumGPR     = uyumGPR;     sonuc.GelecekGPR  = gelecekGPR;  sonuc.HedefGPR  = round(gelecekGPR(end), 2);
    sonuc.R2_GPR      = round(r2GPR, 4); sonuc.RMSE_GPR = round(rmseGPR, 2); sonuc.CV_GPR = round(cvRmseGPR, 2);

    sonuc.UyumRF      = uyumRF;      sonuc.GelecekRF   = gelecekRF;   sonuc.HedefRF   = round(gelecekRF(end), 2);
    sonuc.R2_RF       = round(r2RF, 4);  sonuc.RMSE_RF  = round(rmseRF, 2);  sonuc.CV_RF  = round(cvRmseRF, 2);

    sonuc.UyumPoli          = uyumPoli;
    sonuc.GelecekPoli       = gelecekPoli;
    sonuc.HedefDegerPoli    = sonuc.SeciliHedefDeger;
    sonuc.R2_Poli           = sonuc.SeciliR2;
    sonuc.DegisimYuzdePoli  = sonuc.SeciliDegisim;
end
