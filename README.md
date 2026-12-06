# SQLite Veri Tabanı ve Makine Öğrenmesi Destekli İnteraktif Enerji Tüketimi ve Karbon Emisyonu Karar Destek Paneli

Bu proje MATLAB GUI Uygulamaları dersi Proje-VT ödevi kapsamında App Designer arayüzü, yerleşik SQLite veri tabanı ve Statistics and Machine Learning Toolbox makine öğrenmesi algoritmalarını bir araya getiren modüler bir karar destek uygulamasıdır.

## Proje Bilgileri

- Öğrenci Mehmet Çelik 230007028
- Ders MATLAB GUI Uygulamaları Proje-VT
- Ders Sorumlusu Dr. Öğr. Üyesi Mehmet Sait Vural
- Geliştirme Ortamı MATLAB R2023b App Designer, Database Toolbox SQLite, Statistics and Machine Learning Toolbox

## Kullanılan Teknolojiler ve Ödev Şartları

- **App Designer Arayüzü** iki bağımsız modül ve 9 etkileşimli ekrandan oluşan tek pencere mimarisi
- **SQLite Veri Tabanı** `data/enerji_karar_destek.db` içinde `kullanicilar`, `enerji_verileri`, `analiz_gecmisi` ve `ayak_izi_kayitlari` tablolarıyla tam SQL okuma ve yazma desteği
- **Makine Öğrenmesi Algoritmaları** `fitrsvm` Destek Vektör Regresyonu, `fitrgp` Gauss Süreci Regresyonu ve `fitrensemble` Rastgele Orman modelleri ile K-Kat çapraz doğrulama, `R2`, `CV-RMSE` ve `MAE` kıyaslaması

## Klasör Yapısı

```
Proje2_Enerji_Emisyon_Paneli/
├── Paneli_Ac.bat                 Masaüstünden tek tıkla başlatıcı
├── projeyi_baslat.m              MATLAB komut satırından başlatıcı
├── arka_planda_ac.m              Sadece pencereyi açan arka plan başlatıcı
├── data/
│   ├── enerji_karar_destek.db    Yerleşik SQLite veri tabanı
│   ├── raw/                      Ham enerji ve emisyon veri seti yedeği
│   └── processed/                İndirilen CSV karar özetleri
├── docs/
│   ├── gorseller/                Logo, kapak görselleri ve ekran görüntüleri
│   ├── raporlar_ve_taslaklar/    Uygulamadan üretilen A4 PDF karar raporları
│   └── sunumlar/                 Proje sunum dosyası
└── src/
    ├── EnerjiKararDestekApp.m    Ana uygulama kabuğu ve sayfa yönlendirme
    ├── motorlar/                 SQLite, makine öğrenmesi, simülasyon, oturum ve PDF motorları
    └── arayuz/                   Tema, kart yardımcısı ve tüm ekran modülleri
```

## Çalıştırma

Windows üzerinde doğrudan `Paneli_Ac.bat` dosyasına çift tıklayarak MATLAB arayüzünü açmadan sadece panel penceresini başlatabilirsiniz. MATLAB açıkken çalıştırmak için proje ana klasöründe `projeyi_baslat` komutunu yazmanız yeterlidir.

Varsayılan giriş bilgileri kullanıcı adı `mehmet` ve şifre `1234` şeklindedir. Yeni Kayıt sekmesinden oluşturulan hesaplar doğrudan SQLite `kullanicilar` tablosuna eklenir.
