{==============================================================================

  Kodlayan: Fatih KILIÇ
  Telif Bilgisi: haklar.txt dosyasına bakınız

  Program Adı: kirilim1.lpr
  Program İşlevi: kırılım (fraktal) çizim programı - Mandelbrot Kümesi (Mandelbrot Set)

  Güncelleme Tarihi: 12/12/2026

 ==============================================================================}
{$mode objfpc}
program kirilim1;

uses anasayfafrm, n_uygulama;

begin

  Application.Title := 'Kırılım-1';
  Application.Initialize;

  Application.CreateForm(frmAnaSayfa, @frmAnaSayfa.Olustur, @frmAnaSayfa.Goster,
    @frmAnaSayfa.OlaylariIsle);

  Application.Run;
end.
