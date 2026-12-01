function bilesen = ekran_giris_kayit(ebeveyn, tema, girisBasariliCallback)
%EKRAN_GIRIS_KAYIT Buyuk fontlu, sade ve sik web giris / kayit ekrani.

    kullanici_yonetimi('hazirla');

    disIzg = uigridlayout(ebeveyn, [3, 3]);
    disIzg.RowHeight = {'1x', 475, '1.1x'};
    disIzg.ColumnWidth = {'1x', 470, '1x'};
    disIzg.Padding = [0, 0, 0, 0];
    disIzg.RowSpacing = 0;
    disIzg.ColumnSpacing = 0;
    disIzg.BackgroundColor = tema.ZeminAcik;

    % Tam ekran canli temiz enerji arka plan gorseli
    yollar = proje_yollari();
    arkaPlanYolu = fullfile(yollar.DocsGorseller, 'giris_arka_plan.jpg');
    if exist(arkaPlanYolu, 'file')
        imgArka = uiimage(disIzg, 'ImageSource', arkaPlanYolu, 'ScaleMethod', 'fill');
        imgArka.Layout.Row = [1, 3];
        imgArka.Layout.Column = [1, 3];
    end

    [kartDis, kartGovde, ~] = kart_yardimcisi('ana_kart', disIzg, tema, ...
        'Hoş Geldiniz', 'Üye Girişi', tema.MaviVurgu);
    kartDis.Layout.Row = 2;
    kartDis.Layout.Column = 2;

    ana = uigridlayout(kartGovde, [3, 1]);
    ana.RowHeight = {46, '1x', 26};
    ana.Padding = [30, 20, 30, 16];
    ana.RowSpacing = 14;
    ana.BackgroundColor = tema.KartBeyaz;

    % Sade Sekme Gecisi
    sekmeCubuk = uigridlayout(ana, [1, 2], 'Padding', [0, 0, 0, 0], 'ColumnSpacing', 12, 'BackgroundColor', tema.KartBeyaz);
    btnModGiris = uibutton(sekmeCubuk, 'push', 'Text', 'Giriş Yap', ...
        'FontName', tema.YaziTipi, 'FontSize', 14, 'FontWeight', 'bold', ...
        'BackgroundColor', tema.MaviVurgu, 'FontColor', [1, 1, 1]);
    btnModKayit = uibutton(sekmeCubuk, 'push', 'Text', 'Yeni Kayıt', ...
        'FontName', tema.YaziTipi, 'FontSize', 14, 'FontWeight', 'bold', ...
        'BackgroundColor', [0.94, 0.96, 0.99], 'FontColor', tema.MetinOrta);

    formSahne = uigridlayout(ana, [1, 1], 'Padding', [0, 0, 0, 0], 'BackgroundColor', tema.KartBeyaz);

    % --- GIRIS FORMU ---
    pnlGiris = uipanel(formSahne, 'BorderType', 'none', 'BackgroundColor', tema.KartBeyaz);
    pnlGiris.Layout.Row = 1; pnlGiris.Layout.Column = 1;
    gIzg = uigridlayout(pnlGiris, [6, 1], 'RowHeight', {24, 42, 24, 42, '1x', 48}, ...
        'Padding', [0, 8, 0, 0], 'RowSpacing', 10, 'BackgroundColor', tema.KartBeyaz);

    uilabel(gIzg, 'Text', 'Kullanıcı Adı', 'FontName', tema.YaziTipi, 'FontSize', 14, 'FontWeight', 'bold', 'FontColor', tema.MetinKoyu);
    edtGirisAd = uieditfield(gIzg, 'text', 'Value', 'mehmet', 'FontName', tema.YaziTipi, 'FontSize', 14.5, 'BackgroundColor', tema.InputZemin);

    uilabel(gIzg, 'Text', 'Şifre', 'FontName', tema.YaziTipi, 'FontSize', 14, 'FontWeight', 'bold', 'FontColor', tema.MetinKoyu);
    edtGirisSifre = uieditfield(gIzg, 'text', 'Value', '1234', 'FontName', tema.YaziTipi, 'FontSize', 14.5, 'BackgroundColor', tema.InputZemin);

    uilabel(gIzg, 'Text', '');

    btnGirisYap = uibutton(gIzg, 'push', 'Text', 'Giriş Yap', ...
        'FontName', tema.YaziTipi, 'FontSize', 15, 'FontWeight', 'bold', ...
        'BackgroundColor', tema.YesilVurgu, 'FontColor', [1, 1, 1]);

    % --- KAYIT FORMU ---
    pnlKayit = uipanel(formSahne, 'BorderType', 'none', 'BackgroundColor', tema.KartBeyaz, 'Visible', 'off');
    pnlKayit.Layout.Row = 1; pnlKayit.Layout.Column = 1;
    kIzg = uigridlayout(pnlKayit, [5, 2], 'RowHeight', {22, 38, 22, 38, 48}, ...
        'ColumnWidth', {'1x', '1x'}, 'Padding', [0, 8, 0, 0], 'RowSpacing', 10, 'ColumnSpacing', 14, 'BackgroundColor', tema.KartBeyaz);

    uilabel(kIzg, 'Text', 'Ad Soyad', 'FontName', tema.YaziTipi, 'FontSize', 13.5, 'FontWeight', 'bold');
    uilabel(kIzg, 'Text', 'Kullanıcı Adı', 'FontName', tema.YaziTipi, 'FontSize', 13.5, 'FontWeight', 'bold');
    edtKayitAdSoyad = uieditfield(kIzg, 'text', 'Value', '', 'FontName', tema.YaziTipi, 'FontSize', 14, 'BackgroundColor', tema.InputZemin);
    edtKayitKullanici = uieditfield(kIzg, 'text', 'Value', '', 'FontName', tema.YaziTipi, 'FontSize', 14, 'BackgroundColor', tema.InputZemin);

    uilabel(kIzg, 'Text', 'Bölüm', 'FontName', tema.YaziTipi, 'FontSize', 13.5, 'FontWeight', 'bold');
    uilabel(kIzg, 'Text', 'Şifre', 'FontName', tema.YaziTipi, 'FontSize', 13.5, 'FontWeight', 'bold');
    edtKayitBirim = uieditfield(kIzg, 'text', 'Value', 'Bilgisayar Müh.', 'FontName', tema.YaziTipi, 'FontSize', 14, 'BackgroundColor', tema.InputZemin);
    edtKayitSifre = uieditfield(kIzg, 'text', 'Value', '', 'FontName', tema.YaziTipi, 'FontSize', 14, 'BackgroundColor', tema.InputZemin);

    btnKayitOl = uibutton(kIzg, 'push', 'Text', 'Kayıt Ol ve Başla', ...
        'FontName', tema.YaziTipi, 'FontSize', 15, 'FontWeight', 'bold', ...
        'BackgroundColor', tema.YesilVurgu, 'FontColor', [1, 1, 1]);
    btnKayitOl.Layout.Row = 5;
    btnKayitOl.Layout.Column = [1, 2];

    lblMesaj = uilabel(ana, 'Text', '', 'FontName', tema.YaziTipi, 'FontSize', 13, ...
        'FontWeight', 'bold', 'HorizontalAlignment', 'center', 'FontColor', tema.KirmiziUyari);

    btnModGiris.ButtonPushedFcn = @(~,~) modDegistir(true);
    btnModKayit.ButtonPushedFcn = @(~,~) modDegistir(false);
    btnGirisYap.ButtonPushedFcn = @(~,~) girisDene();
    btnKayitOl.ButtonPushedFcn  = @(~,~) kayitDene();

    function modDegistir(girisMi)
        lblMesaj.Text = '';
        if girisMi
            pnlGiris.Visible = 'on';
            pnlKayit.Visible = 'off';
            btnModGiris.BackgroundColor = tema.MaviVurgu;
            btnModGiris.FontColor = [1, 1, 1];
            btnModKayit.BackgroundColor = [0.94, 0.96, 0.99];
            btnModKayit.FontColor = tema.MetinOrta;
        else
            pnlGiris.Visible = 'off';
            pnlKayit.Visible = 'on';
            btnModKayit.BackgroundColor = tema.YesilVurgu;
            btnModKayit.FontColor = [1, 1, 1];
            btnModGiris.BackgroundColor = [0.94, 0.96, 0.99];
            btnModGiris.FontColor = tema.MetinOrta;
        end
    end

    function girisDene()
        yanit = kullanici_yonetimi('giris', edtGirisAd.Value, edtGirisSifre.Value);
        if yanit.Basarili
            lblMesaj.Text = '';
            girisBasariliCallback(yanit);
        else
            lblMesaj.Text = char(yanit.Mesaj);
        end
    end

    function kayitDene()
        yanit = kullanici_yonetimi('kayit', edtKayitAdSoyad.Value, edtKayitKullanici.Value, edtKayitBirim.Value, edtKayitSifre.Value);
        if yanit.Basarili
            lblMesaj.Text = '';
            girisBasariliCallback(yanit);
        else
            lblMesaj.Text = char(yanit.Mesaj);
        end
    end

    bilesen = struct('BtnGirisYap', btnGirisYap);
end
