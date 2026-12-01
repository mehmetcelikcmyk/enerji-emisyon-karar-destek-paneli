function arka_planda_ac()
%ARKA_PLANDA_AC MATLAB masaustunu acmadan sadece Karar Destek Panelini ekranda acar.

    projeDizini = fileparts(mfilename('fullpath'));
    if ~isempty(projeDizini)
        addpath(projeDizini);
        addpath(genpath(fullfile(projeDizini, 'src')));
    end

    app = projeyi_baslat();
    drawnow;
    try
        focus(app.UIFigure);
    catch
    end

    % Pencere acik kaldigi surece arka plan motorunu canli tut
    waitfor(app.UIFigure);
    exit;
end
