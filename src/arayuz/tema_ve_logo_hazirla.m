function tema = tema_ve_logo_hazirla(yenidenCiz)
%TEMA_VE_LOGO_HAZIRLA Sik Century Gothic tipografisi, buyuk fontlar ve organik yaprak-dunya logosu uretir.

    if nargin < 1
        yenidenCiz = false;
    end

    yollar      = proje_yollari();
    gorselDizin = yollar.DocsGorseller;
    logoYolu    = fullfile(gorselDizin, 'proje_logo.png');
    ustBarYolu  = fullfile(gorselDizin, 'ust_bar_zemin.png');

    if ~exist(logoYolu, 'file') || yenidenCiz
        organikLogoUret(logoYolu);
    end
    if ~exist(ustBarYolu, 'file') || yenidenCiz
        ustBarGradientUret(ustBarYolu);
    end
    kartBaslikYolu = fullfile(gorselDizin, 'kart_baslik_zemin.png');
    if ~exist(kartBaslikYolu, 'file') || yenidenCiz
        kartBaslikGradientUret(kartBaslikYolu);
    end

    tema = struct();
    tema.ProjeAdi       = 'İnteraktif Enerji Tüketimi ve Karbon Emisyonu Karar Destek Paneli';
    tema.LogoYolu       = logoYolu;
    tema.UstBarYolu     = ustBarYolu;
    tema.KartBaslikYolu = kartBaslikYolu;
    tema.SayfaZeminYolu = fullfile(gorselDizin, 'giris_arka_plan.jpg');
    tema.YaziTipi     = 'Century Gothic';

    % Ferah Acik Web Renk Sistemi (Cip gorunumunden uzak, temiz kurumsal palet)
    tema.ZeminAcik    = [0.953, 0.969, 0.980]; % #F3F7FA Ferah acik sayfa zemini
    tema.KartBeyaz    = [1.000, 1.000, 1.000]; % #FFFFFF Saf beyaz
    tema.UstBarBeyaz  = [1.000, 1.000, 1.000]; % #FFFFFF Aydinlik ust baslik
    tema.MenuSerit    = [0.969, 0.980, 0.992]; % #F7FAFC Yumusak menu seridi
    tema.KenarGri     = [0.886, 0.914, 0.941]; % #E2E9F0 Yumusak kart siniri
    tema.InputZemin   = [0.976, 0.984, 0.996]; % #F9FBFE Form kutusu zemini

    tema.MaviVurgu    = [0.086, 0.400, 0.780]; % #1666C7 Okyanus mavisi
    tema.YesilVurgu   = [0.055, 0.580, 0.431]; % #0E946E Dogal zumrut yesili
    tema.TurkuazVurgu = [0.039, 0.545, 0.659]; % #0A8BA8 COP Mavi Alan turkuazi
    tema.KirmiziUyari = [0.835, 0.220, 0.278]; % #D53847 Mercan kirmizisi
    tema.TuruncuVurgu = [0.898, 0.467, 0.110]; % #E5771C Sicak kehribar

    tema.MetinKoyu    = [0.075, 0.118, 0.192]; % #131E31 Koyu lacivert-antrasit yazi
    tema.MetinOrta    = [0.290, 0.353, 0.439]; % #4A5A70 Dengeli govde yazisi
    tema.MetinSoluk   = [0.486, 0.549, 0.631]; % #7C8CA1 Yumusak etiket yazisi

    tema.KaynakRenkleri = [
        0.27, 0.32, 0.40; % Komur
        0.14, 0.52, 0.84; % Dogalgaz
        0.88, 0.40, 0.25; % Petrol
        0.08, 0.66, 0.86; % Hidroelektrik
        0.07, 0.70, 0.49; % Ruzgar
        0.95, 0.65, 0.10; % Gunes
        0.54, 0.39, 0.88  % Nukleer
    ];
end

function organikLogoUret(dosyaYolu)
    % Okyanus-zumrut ust bar uzerinde parlayan beyaz cerceveli dairesel yaprak amblemi
    S = 512;
    [X, Y] = meshgrid(linspace(-1.08, 1.08, S), linspace(1.08, -1.08, S));
    % Ust bar sol kose rengiyle tam uyumlu zemin
    R_img = 0.043 * ones(S, S);
    G_img = 0.165 * ones(S, S);
    B_img = 0.285 * ones(S, S);

    r = sqrt(X.^2 + Y.^2);

    % Dis zarif beyaz halka
    halkaDis = (r <= 0.96) & (r > 0.88);
    R_img(halkaDis) = 0.95;
    G_img(halkaDis) = 0.99;
    B_img(halkaDis) = 1.00;

    % Ic canli zumrut-turkuaz kure
    kureMaske = r <= 0.88;
    grad = min(1, max(0, (X - Y + 1.4) / 2.8));
    kureR = (1 - grad) * 0.05 + grad * 0.08;
    kureG = (1 - grad) * 0.72 + grad * 0.50;
    kureB = (1 - grad) * 0.52 + grad * 0.86;

    R_img(kureMaske) = kureR(kureMaske);
    G_img(kureMaske) = kureG(kureMaske);
    B_img(kureMaske) = kureB(kureMaske);

    % Organik beyaz yaprak silueti
    c1 = sqrt((X - 0.22).^2 + (Y + 0.16).^2);
    c2 = sqrt((X + 0.22).^2 + (Y - 0.16).^2);
    yaprak = (c1 <= 0.62) & (c2 <= 0.62);
    damarEgrisi = abs((Y + 0.02) - (0.88 * X + 0.14 * X.^2)) < 0.036 & (X > -0.30 & X < 0.28);
    yaprakNet = yaprak & ~damarEgrisi;

    dalgaY = -0.42 + 0.10 * sin(2.6 * X + 0.4);
    dalga = (abs(Y - dalgaY) < 0.052) & (r <= 0.74);

    beyazKatman = yaprakNet | dalga;
    R_img(beyazKatman) = 1.0;
    G_img(beyazKatman) = 1.0;
    B_img(beyazKatman) = 1.0;

    R2 = 0.25 * (R_img(1:2:end, 1:2:end) + R_img(2:2:end, 1:2:end) + R_img(1:2:end, 2:2:end) + R_img(2:2:end, 2:2:end));
    G2 = 0.25 * (G_img(1:2:end, 1:2:end) + G_img(2:2:end, 1:2:end) + G_img(1:2:end, 2:2:end) + G_img(2:2:end, 2:2:end));
    B2 = 0.25 * (B_img(1:2:end, 1:2:end) + B_img(2:2:end, 1:2:end) + B_img(1:2:end, 2:2:end) + B_img(2:2:end, 2:2:end));

    img = uint8(min(255, max(0, cat(3, R2, G2, B2) * 255)));
    imwrite(img, dosyaYolu, 'png');
end

function ustBarGradientUret(dosyaYolu)
    % Okyanus lacivertinden parlak turkuaz ve zumrut yesiline akan canli ust baslik seridi
    W = 1400;
    H = 72;
    [X, Y] = meshgrid(linspace(0, 1, W), linspace(0, 1, H));

    % Ana yatay gecis: Koyu Okyanus -> Turkuaz -> Zumrut
    R = (1 - X) * 0.043 + X .* (0.045 + 0.020 * (1 - Y));
    G = (1 - X) * 0.165 + X .* (0.440 + 0.080 * sin(pi * X));
    B = (1 - X) * 0.285 + X .* (0.420 + 0.140 * sin(pi * X));

    % Ust kisimda yumusak aurora isik dalgasi
    dalga = exp(-((Y - (0.35 + 0.22 * sin(2.4 * pi * X))).^2) / 0.16) .* (0.12 * sin(pi * X));
    R = min(1, max(0, R + 0.20 * dalga));
    G = min(1, max(0, G + 0.95 * dalga));
    B = min(1, max(0, B + 0.78 * dalga));

    img = uint8(cat(3, R, G, B) * 255);
    imwrite(img, dosyaYolu, 'png');
end

function kartBaslikGradientUret(dosyaYolu)
    % Kart basliklari icin ust seritle ayni renk ailesinde, biraz daha acik tonlu gecis
    W = 1200;
    H = 56;
    [X, Y] = meshgrid(linspace(0, 1, W), linspace(0, 1, H));

    R = (1 - X) * 0.055 + X * 0.050;
    G = (1 - X) * 0.200 + X * 0.500;
    B = (1 - X) * 0.330 + X * 0.470;

    % Ust kenarda ince isik parlamasi
    parlama = exp(-(Y / 0.35).^2) * 0.06;
    R = min(1, R + parlama);
    G = min(1, G + parlama);
    B = min(1, B + parlama);

    img = uint8(cat(3, R, G, B) * 255);
    imwrite(img, dosyaYolu, 'png');
end
