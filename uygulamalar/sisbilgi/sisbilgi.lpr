{==============================================================================

  Kodlayan: Fatih KILIÇ
  Telif Bilgisi: haklar.txt dosyasýna bakýnýz

  Program Adý: sisbilgi.lpr
  Program Ýþlevi: sistem hakkýnda bilgi verir

  Güncelleme Tarihi: 30/11/2026

 ==============================================================================}
{$mode objfpc}
program sisbilgi;

uses anasayfafrm, n_uygulama;

begin

  Application.Title := 'Sistem Bilgisi';
  Application.Initialize;

  Application.CreateForm(frmAnaSayfa, @frmAnaSayfa.Olustur, @frmAnaSayfa.Goster,
    @frmAnaSayfa.OlaylariIsle);

  Application.Run;
end.
