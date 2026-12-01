{==============================================================================

  Kodlayan: Fatih KILIÇ
  Telif Bilgisi: haklar.txt dosyasýna bakýnýz

  Program Adý: grfktest.lpr
  Program Ýþlevi: grafik test programý (fps deðerini ölçer)

  Güncelleme Tarihi: 27/11/2026

 ==============================================================================}
{$mode objfpc}
program grfktest;

uses anasayfafrm, n_uygulama;

begin

  Application.Title := 'Grafik Test - 200x200';
  Application.Initialize;

  Application.CreateForm(frmAnaSayfa, @frmAnaSayfa.Olustur, @frmAnaSayfa.Goster,
    @frmAnaSayfa.OlaylariIsle);

  Application.Run;
end.
