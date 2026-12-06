function yollar = proje_yollari()
%PROJE_YOLLARI Tum proje alt klasorlerinin yollarini tek merkezden dondurur.

    buDosya = fileparts(mfilename('fullpath'));         % .../src/motorlar
    srcDizin = fileparts(buDosya);                      % .../src
    kokDizin = fileparts(srcDizin);                     % .../Proje2_Enerji_Emisyon_Paneli

    yollar = struct();
    yollar.Kok           = kokDizin;
    yollar.Src           = srcDizin;
    yollar.DataRaw        = fullfile(kokDizin, 'data', 'raw');
    yollar.DataProcessed  = fullfile(kokDizin, 'data', 'processed');
    yollar.VeriTabaniYolu = fullfile(kokDizin, 'data', 'enerji_karar_destek.db');
    yollar.DocsGorseller  = fullfile(kokDizin, 'docs', 'gorseller');
    yollar.DocsRaporlar  = fullfile(kokDizin, 'docs', 'raporlar_ve_taslaklar');
    yollar.DocsSunumlar  = fullfile(kokDizin, 'docs', 'sunumlar');

    alanlar = {'DataRaw', 'DataProcessed', 'DocsGorseller', 'DocsRaporlar', 'DocsSunumlar'};
    for i = 1:numel(alanlar)
        d = yollar.(alanlar{i});
        if ~exist(d, 'dir')
            mkdir(d);
        end
    end
end
