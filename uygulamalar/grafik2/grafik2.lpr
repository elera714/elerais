{==============================================================================

  Kodlayan: Fatih KILIÇ
  Telif Bilgisi: haklar.txt dosyasına bakınız

  Program Adı: grafik2.lpr
  Program İşlevi: grafik test programı

  Güncelleme Tarihi: 27/11/2026

 ==============================================================================}
{$mode objfpc}
program grafik2;

uses anasayfafrm, n_uygulama;

begin

  Application.Title := 'Grafik-2';
  Application.Initialize;

  Application.CreateForm(frmAnaSayfa, @frmAnaSayfa.Olustur, @frmAnaSayfa.Goster,
    @frmAnaSayfa.OlaylariIsle);

  Application.Run;
end.
