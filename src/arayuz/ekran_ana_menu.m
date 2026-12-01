function bilesen = ekran_ana_menu(ebeveyn, tema, analizSecCallback, cop31SecCallback)
%EKRAN_ANA_MENU Giris sonrasinda iki bagimsiz modulu ayiran ana portal.
%   Giris ekraniyla ayni aurora zemini kullanir. Her modul karti, konusunu
%   anlatan ve MATLAB icinde uretilen renkli bir kapak gorseline sahiptir.

    yollar       = proje_yollari();
    arkaPlanYolu = fullfile(yollar.DocsGorseller, 'giris_arka_plan.jpg');
    kapakAnaliz  = fullfile(yollar.DocsGorseller, 'kapak_analiz.png');
    kapakCop     = fullfile(yollar.DocsGorseller, 'kapak_cop.png');

    if ~exist(kapakAnaliz, 'file')
        kapakAnalizUret(kapakAnaliz);
    end
    if ~exist(kapakCop, 'file')
        kapakCopUret(kapakCop);
    end

    % Kartlar dogrudan zemin izgarasina yerlesir, boylece aradaki bosluktan
    % aurora gorseli gorunur. Kart genisligi 474 piksel, kapak yuksekligi 184 piksel.
    dis = uigridlayout(ebeveyn, [5, 5]);
    dis.RowHeight = {'0.8x', 44, 18, 470, '1x'};
    dis.ColumnWidth = {'1x', 474, 32, 474, '1x'};
    dis.Padding = [0, 0, 0, 0];
    dis.RowSpacing = 0;
    dis.ColumnSpacing = 0;
    dis.BackgroundColor = [0.06, 0.24, 0.38];

    % Tam ekran aurora zemini
    if exist(arkaPlanYolu, 'file')
        imgArka = uiimage(dis, 'ImageSource', arkaPlanYolu, 'ScaleMethod', 'fill');
        imgArka.Layout.Row = [1, 5];
        imgArka.Layout.Column = [1, 5];
    end

    % Karsilama basligi
    lblBaslik = uilabel(dis, 'Text', 'Bugün hangi alanda çalışmak istersin', ...
        'FontName', tema.YaziTipi, 'FontSize', 26, 'FontWeight', 'bold', ...
        'FontColor', [1, 1, 1], 'HorizontalAlignment', 'center');
    lblBaslik.Layout.Row = 2;
    lblBaslik.Layout.Column = [2, 4];

    kartlarIzg = dis;

    btnAnaliz = modulKartiOlustur(kartlarIzg, tema, kapakAnaliz, ...
        'MAKRO KARAR DESTEK', 'Ülke Enerji ve Emisyon Analizi', ...
        {'Tarihsel emisyon trendi ve iki ülke kıyaslaması', ...
         'Gelecek emisyon ve karbon vergisi tahmini', ...
         'Güneş ve rüzgar yatırım bütçesi ile PDF rapor'}, ...
        'Ülke Analizini Başlat  →', tema.MaviVurgu, analizSecCallback, 2);

    btnCop = modulKartiOlustur(kartlarIzg, tema, kapakCop, ...
        'BİREYSEL SİMÜLASYON', 'COP31 Deneyim ve Ayak İzi', ...
        {'1926 ve 2100 yılları arasında iklim kabinleri', ...
         'Kişisel yıllık karbon ayak izi hesaplayıcısı', ...
         'Günlük su ayak izi ve 1.5 °C hedef kıyaslaması'}, ...
        'COP31 Alanına Gir  →', tema.TurkuazVurgu, cop31SecCallback, 4);

    bilesen = struct('BtnAnaliz', btnAnaliz, 'BtnCop', btnCop);
end

function btn = modulKartiOlustur(ebeveyn, tema, kapakYolu, etiket, baslik, maddeler, butonYazisi, vurguRengi, callback, sutun)
    % Kapak gorselli, beyaz govdeli modul karti
    kart = uipanel(ebeveyn, 'BorderType', 'none', 'BackgroundColor', [1, 1, 1]);
    kart.Layout.Row = 4;
    kart.Layout.Column = sutun;

    izg = uigridlayout(kart, [6, 3]);
    izg.RowHeight = {18, 22, '1x', 34, 16, 286};
    izg.ColumnWidth = {26, '1x', 26};
    izg.Padding = [0, 0, 0, 0];
    izg.RowSpacing = 0;
    izg.ColumnSpacing = 0;
    izg.BackgroundColor = [1, 1, 1];

    % Kapak gorseli ilk bes satiri kaplar, yazilar uzerine biner
    kapak = uiimage(izg, 'ImageSource', kapakYolu, 'ScaleMethod', 'fill');
    kapak.Layout.Row = [1, 5];
    kapak.Layout.Column = [1, 3];

    lblEtiket = uilabel(izg, 'Text', etiket, 'FontName', tema.YaziTipi, ...
        'FontSize', 11.5, 'FontWeight', 'bold', 'FontColor', [0.80, 0.97, 0.93]);
    lblEtiket.Layout.Row = 2;
    lblEtiket.Layout.Column = 2;

    lblBaslik = uilabel(izg, 'Text', baslik, 'FontName', tema.YaziTipi, ...
        'FontSize', 21, 'FontWeight', 'bold', 'FontColor', [1, 1, 1]);
    lblBaslik.Layout.Row = 4;
    lblBaslik.Layout.Column = 2;

    % Govde, maddeler ve buton
    govde = uigridlayout(izg, [5, 2]);
    govde.Layout.Row = 6;
    govde.Layout.Column = [1, 3];
    govde.RowHeight = {34, 34, 34, '1x', 52};
    govde.ColumnWidth = {20, '1x'};
    govde.Padding = [28, 22, 28, 26];
    govde.RowSpacing = 8;
    govde.ColumnSpacing = 8;
    govde.BackgroundColor = [1, 1, 1];

    for i = 1:numel(maddeler)
        nokta = uilabel(govde, 'Text', '●', 'FontSize', 13, 'FontColor', vurguRengi, ...
            'HorizontalAlignment', 'center');
        nokta.Layout.Row = i;
        nokta.Layout.Column = 1;

        yazi = uilabel(govde, 'Text', maddeler{i}, 'FontName', tema.YaziTipi, ...
            'FontSize', 14.5, 'FontColor', tema.MetinKoyu);
        yazi.Layout.Row = i;
        yazi.Layout.Column = 2;
    end

    btn = uibutton(govde, 'push', 'Text', butonYazisi, ...
        'FontName', tema.YaziTipi, 'FontSize', 15.5, 'FontWeight', 'bold', ...
        'BackgroundColor', vurguRengi, 'FontColor', [1, 1, 1], ...
        'ButtonPushedFcn', @(~,~) callback());
    btn.Layout.Row = 5;
    btn.Layout.Column = [1, 2];
end

function img = katmanEkle(img, maske, renk, opaklik)
    % Verilen maskeyi istenen renk ve opaklikla gorselin uzerine harmanlar
    a = double(maske) * opaklik;
    for k = 1:3
        img(:, :, k) = img(:, :, k) .* (1 - a) + renk(k) .* a;
    end
end

function kapakAnalizUret(dosyaYolu)
    % Okyanus mavisi zemin uzerinde yukselen emisyon cubuklari ve trend cizgisi.
    % Gorsel kart kapagiyla ayni 474x184 oraninda, iki kat cozunurlukte uretilir.
    % Grafik sag ustte toplanir, sol alt bolge baslik yazisina birakilir.
    W = 948; H = 368;
    [X, Y] = meshgrid(linspace(0, 1, W), linspace(0, 1, H));
    oran = H / W;

    img = zeros(H, W, 3);
    img(:, :, 1) = (1 - X) * 0.035 + X * 0.090;
    img(:, :, 2) = (1 - X) * 0.150 + X * 0.420;
    img(:, :, 3) = (1 - X) * 0.300 + X * 0.800;

    % Yumusak isik halesi
    hale = exp(-((X - 0.80).^2 / 0.05 + (Y - 0.20).^2 / 0.08));
    img = katmanEkle(img, hale, [0.55, 0.85, 1.00], 0.35);

    % Ince yatay kilavuz cizgileri
    for gy = [0.16, 0.31, 0.46, 0.62]
        img = katmanEkle(img, abs(Y - gy) < 0.003 & X > 0.50 & X < 0.96, [1, 1, 1], 0.14);
    end

    % Emisyon cubuklari, once yukselip sonra azalan senaryo
    yukseklikler = [0.16, 0.21, 0.25, 0.31, 0.36, 0.41, 0.45, 0.42, 0.37, 0.32];
    n = numel(yukseklikler);
    x0 = 0.52; bosluk = 0.044; genislik = 0.028; taban = 0.62;
    tepeX = zeros(1, n); tepeY = zeros(1, n);
    for i = 1:n
        sol = x0 + (i - 1) * bosluk;
        ust = taban - yukseklikler(i);
        maske = X >= sol & X <= sol + genislik & Y >= ust & Y <= taban;
        if i <= 7
            img = katmanEkle(img, maske, [1, 1, 1], 0.24);
        else
            img = katmanEkle(img, maske, [0.40, 0.95, 0.75], 0.55);
        end
        tepeX(i) = sol + genislik / 2;
        tepeY(i) = ust - 0.045;
    end

    % Cubuk tepelerinden gecen trend cizgisi ve noktalar
    egri = interp1(tepeX, tepeY, X, 'pchip', NaN);
    img = katmanEkle(img, abs(Y - egri) < 0.009 & ~isnan(egri), [1, 1, 1], 0.90);
    for i = 1:n
        nokta = ((X - tepeX(i)) / oran).^2 + (Y - tepeY(i)).^2 < 0.026^2;
        img = katmanEkle(img, nokta, [1, 1, 1], 1.0);
    end

    % Alt kisimda yazi okunurlugu icin hafif koyulasma
    golge = max(0, (Y - 0.55) / 0.45);
    img = katmanEkle(img, golge, [0.02, 0.08, 0.20], 0.50);

    imwrite(uint8(min(1, max(0, img)) * 255), dosyaYolu, 'png');
end

function kapakCopUret(dosyaYolu)
    % Turkuaz-zumrut zemin, isinan atmosferli dunya ve 1926 dan 2100 e yukselen sicaklik egrisi.
    % Dunya sag ustte durur, sol alt bolge baslik yazisina birakilir.
    W = 948; H = 368;
    [X, Y] = meshgrid(linspace(0, 1, W), linspace(0, 1, H));
    oran = H / W;

    img = zeros(H, W, 3);
    img(:, :, 1) = (1 - X) * 0.020 + X * 0.050;
    img(:, :, 2) = (1 - X) * 0.250 + X * 0.560;
    img(:, :, 3) = (1 - X) * 0.330 + X * 0.450;

    % Dunya merkezi ve yaricapi, yaricap dikey eksen biriminde
    cx = 0.83; cy = 0.36; r = 0.27;
    uzaklik = sqrt(((X - cx) / oran).^2 + (Y - cy).^2);

    % Sicak atmosfer halkasi
    atmosfer = exp(-((uzaklik - r) .^ 2) / 0.0025) .* (uzaklik > r * 0.95);
    img = katmanEkle(img, atmosfer, [1.00, 0.62, 0.30], 0.80);

    % Okyanus diski
    disk = uzaklik <= r;
    img = katmanEkle(img, disk, [0.10, 0.45, 0.85], 1.0);

    % Kitalar icin kure icinde yerel koordinatla uretilen dalgali lekeler
    u = (X - cx) / (r * oran);
    v = (Y - cy) / r;
    desen = sin(4.2 * u + 1.6 * sin(3.1 * v)) + cos(3.6 * v + 1.3 * sin(2.7 * u + 0.8));
    kita = disk & desen > 0.85;
    img = katmanEkle(img, kita, [0.20, 0.72, 0.42], 0.95);

    % Kutuplardaki buz ortuleri
    buz = disk & (v < -0.80 | v > 0.84);
    img = katmanEkle(img, buz, [0.96, 0.99, 1.00], 0.95);

    % Isik vurgusu ile kureye derinlik
    parlak = disk .* exp(-((u + 0.35).^2 + (v + 0.40).^2) / 0.25);
    img = katmanEkle(img, parlak, [1, 1, 1], 0.35);

    % 1926 dan 2100 e yukselen sicaklik egrisi
    xBas = 0.40; xSon = 0.68;
    t = max(0, min(1, (X - xBas) / (xSon - xBas)));
    egriY = 0.60 - 0.44 * t.^2.2;
    egriMaske = abs(Y - egriY) < 0.010 & X >= xBas & X <= xSon;
    img = katmanEkle(img, egriMaske, [1.00, 0.85, 0.55], 0.95);
    bas = ((X - xBas) / oran).^2 + (Y - 0.60).^2 < 0.022^2;
    img = katmanEkle(img, bas, [0.75, 0.95, 1.00], 1.0);
    uc = ((X - xSon) / oran).^2 + (Y - 0.16).^2 < 0.030^2;
    img = katmanEkle(img, uc, [1.00, 0.50, 0.28], 1.0);

    % Alt kisimda yazi okunurlugu icin hafif koyulasma
    golge = max(0, (Y - 0.55) / 0.45);
    img = katmanEkle(img, golge, [0.01, 0.10, 0.12], 0.50);

    imwrite(uint8(min(1, max(0, img)) * 255), dosyaYolu, 'png');
end
