{==============================================================================

  Kodlayan: Fatih KILIÇ
  Telif Bilgisi: haklar.txt dosyasýna bakýnýz

  Program Adý: saat.lpr
  Program Ýþlevi: dijital tarih / saat programý

  Güncelleme Tarihi: 27/11/2026

 ==============================================================================}
{$mode objfpc}
program saat;

uses anasayfafrm, n_uygulama;

begin

  Application.Title := 'Dijital Saat';
  Application.Initialize;

  Application.CreateForm(frmAnaSayfa, @frmAnaSayfa.Olustur, @frmAnaSayfa.Goster,
    @frmAnaSayfa.OlaylariIsle);

  Application.Run;
end.
