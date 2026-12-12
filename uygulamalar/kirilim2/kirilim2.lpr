{==============================================================================

  Kodlayan: Fatih KILIÇ
  Telif Bilgisi: haklar.txt dosyasına bakınız

  Program Adı: kirilim2.lpr
  Program İşlevi: kırılım (fraktal) çizim programı - Julia Kümesi (Julia Set)

  Güncelleme Tarihi: 12/12/2026

 ==============================================================================}
{$mode objfpc}
program kirilim2;

uses anasayfafrm, n_uygulama;

begin

  Application.Title := 'Kırılım-2';
  Application.Initialize;

  Application.CreateForm(frmAnaSayfa, @frmAnaSayfa.Olustur, @frmAnaSayfa.Goster,
    @frmAnaSayfa.OlaylariIsle);

  Application.Run;
end.
