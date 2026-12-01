function app = projeyi_baslat()
%PROJEYI_BASLAT Enerji Tuketimi ve Karbon Emisyonu Karar Destek Panelini baslatir.
%   Alt modulleri calisma yoluna ekler, veri tablosunu hazirlar ve App Designer
%   arayuzunu ekrana getirir.

    projeDizini = fileparts(mfilename('fullpath'));
    if ~isempty(projeDizini)
        addpath(projeDizini);
        addpath(genpath(fullfile(projeDizini, 'src')));
    end

    % Veri dosyasini dogrula veya olustur
    veri_katmani_olustur(false);

    % Uygulamayi baslat
    uygulama = EnerjiKararDestekApp();

    if nargout > 0
        app = uygulama;
    end
end
