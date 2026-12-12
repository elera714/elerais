{==============================================================================

  Kodlayan: Fatih KILIÇ
  Telif Bilgisi: haklar.txt dosyasına bakınız

  Program Adı: kirilim5.lpr
  Program İşlevi: kırılım (fraktal) çizim programı - Tricorn Fraktalı (Mandelbar)

  Güncelleme Tarihi: 12/12/2026

 ==============================================================================}
{$mode objfpc}
program kirilim5;

uses anasayfafrm, n_uygulama;

begin

  Application.Title := 'Kırılım-5';
  Application.Initialize;

  Application.CreateForm(frmAnaSayfa, @frmAnaSayfa.Olustur, @frmAnaSayfa.Goster,
    @frmAnaSayfa.OlaylariIsle);

  Application.Run;
end.
