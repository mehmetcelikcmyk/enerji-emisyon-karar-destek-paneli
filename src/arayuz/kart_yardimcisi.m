function varargout = kart_yardimcisi(tip, varargin)
%KART_YARDIMCISI Sik Century Gothic tipografisi, buyuk yazi boyutu ve sade kart modelini uygular.

    switch lower(tip)
        case 'ana_kart'
            % [disPnl, govdePnl, lblSagBilgi] = kart_yardimcisi('ana_kart', ebeveyn, tema, baslik, sagBilgi, vurguRenk)
            ebeveyn   = varargin{1};
            tema      = varargin{2};
            baslik    = varargin{3};
            sagBilgi  = varargin{4};
            vurguRenk = varargin{5};

            disPnl = uipanel(ebeveyn, 'BorderType', 'none', 'BackgroundColor', tema.KenarGri);
            % Sayfa zemini izgarasina eklenen kart otomatik olarak orta hucreye yerlesir
            if isequal(ebeveyn.UserData, 'sayfa_zemini')
                disPnl.Layout.Row = 2;
                disPnl.Layout.Column = 2;
            end
            cerceve = uigridlayout(disPnl, [2, 1], 'RowHeight', {4, '1x'}, ...
                'Padding', [0, 0, 0, 0], 'RowSpacing', 0, 'BackgroundColor', tema.KenarGri);

            uipanel(cerceve, 'BorderType', 'none', 'BackgroundColor', vurguRenk);

            ic = uipanel(cerceve, 'BorderType', 'none', 'BackgroundColor', tema.KartBeyaz);
            izg = uigridlayout(ic, [2, 1], 'RowHeight', {52, '1x'}, ...
                'Padding', [0, 0, 0, 0], 'RowSpacing', 0, 'BackgroundColor', tema.KartBeyaz);

            % Ust seritle ayni renk ailesinden gecisli kart basligi.
            % Izgaranin kendi boslugu sifirdir, gorsel kenardan kenara yayilir,
            % yazilar ise iki yandaki 24 piksellik sutunlarla iceri alinir.
            basIzg = uigridlayout(izg, [1, 4], 'ColumnWidth', {24, '1x', 'fit', 24}, ...
                'Padding', [0, 0, 0, 0], 'ColumnSpacing', 0, 'BackgroundColor', [0.055, 0.25, 0.36]);
            if isfield(tema, 'KartBaslikYolu') && exist(tema.KartBaslikYolu, 'file')
                imgBas = uiimage(basIzg, 'ImageSource', tema.KartBaslikYolu, 'ScaleMethod', 'stretch');
                imgBas.Layout.Row = 1;
                imgBas.Layout.Column = [1, 4];
            end
            lblBaslik = uilabel(basIzg, 'Text', baslik, 'FontName', tema.YaziTipi, ...
                'FontSize', 18, 'FontWeight', 'bold', 'FontColor', [1, 1, 1]);
            lblBaslik.Layout.Row = 1; lblBaslik.Layout.Column = 2;
            lblSagBilgi = uilabel(basIzg, 'Text', sagBilgi, 'FontName', tema.YaziTipi, ...
                'FontSize', 13.5, 'FontWeight', 'bold', 'FontColor', kart_yardimcisi('acik_ton', vurguRenk), ...
                'HorizontalAlignment', 'right');
            lblSagBilgi.Layout.Row = 1; lblSagBilgi.Layout.Column = 3;

            govdePnl = uipanel(izg, 'BorderType', 'none', 'BackgroundColor', tema.KartBeyaz);

            varargout = {disPnl, govdePnl, lblSagBilgi};

        case 'sayfa_zemini'
            % dis = kart_yardimcisi('sayfa_zemini', ebeveyn, tema, [sol alt sag ust])
            % Aurora gorselini tum sayfaya yayar, kenar boslugu kadar alan birakir.
            % Bu izgaraya eklenen ana kart otomatik olarak ortadaki hucreye oturur.
            ebeveyn = varargin{1};
            tema    = varargin{2};
            bosluk  = varargin{3};

            dis = uigridlayout(ebeveyn, [3, 3]);
            dis.ColumnWidth = {bosluk(1), '1x', bosluk(3)};
            dis.RowHeight   = {bosluk(4), '1x', bosluk(2)};
            dis.Padding = [0, 0, 0, 0];
            dis.RowSpacing = 0;
            dis.ColumnSpacing = 0;
            dis.BackgroundColor = [0.10, 0.40, 0.52];
            dis.UserData = 'sayfa_zemini';

            if isfield(tema, 'SayfaZeminYolu') && exist(tema.SayfaZeminYolu, 'file')
                img = uiimage(dis, 'ImageSource', tema.SayfaZeminYolu, 'ScaleMethod', 'fill');
                img.Layout.Row = [1, 3];
                img.Layout.Column = [1, 3];
            end
            varargout = {dis};

        case 'acik_ton'
            % Koyu kart basligi uzerinde okunabilmesi icin rengi beyaza dogru acar
            renk = varargin{1};
            varargout = {renk * 0.35 + 0.65};

        case 'metrik_kutusu'
            % Cercevesiz, cip gorunumunden uzak, yumusak zeminli ve buyuk fontlu gosterge alani
            ebeveyn   = varargin{1};
            tema      = varargin{2};
            ustEtiket = varargin{3};
            arkaRenk  = varargin{4};
            vurguRenk = varargin{5};

            ic = uipanel(ebeveyn, 'BorderType', 'none', 'BackgroundColor', arkaRenk);
            izg = uigridlayout(ic, [3, 1], 'RowHeight', {22, 34, 20}, ...
                'Padding', [18, 10, 18, 8], 'RowSpacing', 2, 'BackgroundColor', arkaRenk);

            uilabel(izg, 'Text', ustEtiket, 'FontName', tema.YaziTipi, ...
                'FontSize', 13, 'FontWeight', 'bold', 'FontColor', tema.MetinOrta);
            lblDeger = uilabel(izg, 'Text', '-', 'FontName', tema.YaziTipi, ...
                'FontSize', 23, 'FontWeight', 'bold', 'FontColor', tema.MetinKoyu);
            lblAlt = uilabel(izg, 'Text', '', 'FontName', tema.YaziTipi, ...
                'FontSize', 12.5, 'FontWeight', 'bold', 'FontColor', vurguRenk);

            varargout = {lblDeger, lblAlt};

        case 'eksen_stili'
            ax   = varargin{1};
            tema = varargin{2};
            ax.FontName = tema.YaziTipi;
            ax.FontSize = 12.5;
            ax.Box = 'off';
            ax.TickDir = 'out';
            ax.BackgroundColor = tema.KartBeyaz;
            ax.Color = tema.KartBeyaz;
            ax.XColor = [0.30, 0.36, 0.45];
            ax.YColor = [0.30, 0.36, 0.45];
            ax.GridColor = [0.89, 0.92, 0.95];
            ax.GridAlpha = 0.85;
            grid(ax, 'on');
            varargout = {};
    end
end
