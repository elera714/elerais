{==============================================================================

  Kodlayan:
  Telif Bilgisi: haklar.txt dosyasına bakınız

  Program Adı: paneller.lpr
  Program İşlevi: panel test programı

  Güncelleme Tarihi: 27/11/2026

 ==============================================================================}
{$mode objfpc}
program paneller;

uses anasayfafrm, n_uygulama;

begin

  Application.Title := 'Paneller';
  Application.Initialize;

  Application.CreateForm(frmAnaSayfa, @frmAnaSayfa.Olustur, @frmAnaSayfa.Goster,
    @frmAnaSayfa.OlaylariIsle);

  Application.Run;
end.
