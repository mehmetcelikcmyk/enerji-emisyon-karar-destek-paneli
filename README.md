# İnteraktif Enerji Tüketimi ve Karbon Emisyonu Karar Destek Paneli

Bu proje BMB708 dersi kapsamında MATLAB App Designer ortamında geliştirilmiş modüler bir enerji analizi ve karbon emisyonu karar destek uygulamasıdır. Uygulama ülke ölçeğinde enerji ve emisyon analizi ile bireysel COP31 iklim deneyimi ve karbon ayak izi hesaplayıcısını iki bağımsız modül halinde sunar.

## Proje Bilgileri

- Öğrenci Mehmet Çelik 230007028
- Ders BMB708 Bireysel Proje 2
- Ders Sorumlusu Dr. Öğr. Üyesi Mehmet Sait Vural
- Geliştirme Ortamı MATLAB R2023b App Designer

## Klasör Yapısı

```
Proje2_Enerji_Emisyon_Paneli/
├── Paneli_Ac.bat                 Masaüstünden tek tıkla başlatıcı
├── projeyi_baslat.m              MATLAB komut satırından başlatıcı
├── arka_planda_ac.m              Sadece pencereyi açan arka plan başlatıcı
├── data/
│   ├── raw/                      Ham enerji ve emisyon veri seti
│   └── processed/                Kullanıcı hesapları, analiz geçmişi ve CSV çıktıları
├── docs/
│   ├── gorseller/                Logo, kapak görselleri ve ekran görüntüleri
│   ├── raporlar_ve_taslaklar/    Uygulamadan üretilen A4 PDF karar raporları
│   └── sunumlar/                 Proje sunum dosyası
└── src/
    ├── EnerjiKararDestekApp.m    Ana uygulama kabuğu ve sayfa yönlendirme
    ├── motorlar/                 Veri, tahmin, simülasyon, oturum ve PDF motorları
    └── arayuz/                   Tema, kart yardımcısı ve tüm ekran modülleri
```

## Çalıştırma

Windows üzerinde doğrudan `Paneli_Ac.bat` dosyasına çift tıklayarak MATLAB arayüzünü açmadan sadece panel penceresini başlatabilirsiniz. MATLAB açıkken çalıştırmak için proje ana klasöründe `projeyi_baslat` komutunu yazmanız yeterlidir.

Varsayılan giriş bilgileri kullanıcı adı `mehmet` ve şifre `1234` şeklindedir. Yeni Kayıt sekmesinden farklı kullanıcı hesapları da oluşturulabilir.
