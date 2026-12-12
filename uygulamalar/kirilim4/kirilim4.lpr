{==============================================================================

  Kodlayan: Fatih KILIÇ
  Telif Bilgisi: haklar.txt dosyasına bakınız

  Program Adı: kirilim4.lpr
  Program İşlevi: kırılım (fraktal) çizim programı - Tricorn Fraktalı (Mandelbar)

  Güncelleme Tarihi: 12/12/2026

 ==============================================================================}
{$mode objfpc}
program kirilim4;

uses anasayfafrm, n_uygulama;

begin

  Application.Title := 'Kırılım-4';
  Application.Initialize;

  Application.CreateForm(frmAnaSayfa, @frmAnaSayfa.Olustur, @frmAnaSayfa.Goster,
    @frmAnaSayfa.OlaylariIsle);

  Application.Run;
end.
