{==============================================================================

  Kodlayan: Fatih KILIÇ
  Telif Bilgisi: haklar.txt dosyasına bakınız

  Program Adı: kirilim3.lpr
  Program İşlevi: kırılım (fraktal) çizim programı - Yanan Gemi (Burning Ship Fraktalı)

  Güncelleme Tarihi: 12/12/2026

 ==============================================================================}
{$mode objfpc}
program kirilim3;

uses anasayfafrm, n_uygulama;

begin

  Application.Title := 'Kırılım-3';
  Application.Initialize;

  Application.CreateForm(frmAnaSayfa, @frmAnaSayfa.Olustur, @frmAnaSayfa.Goster,
    @frmAnaSayfa.OlaylariIsle);

  Application.Run;
end.
