{==============================================================================

  Kodlayan: Fatih KILIÇ
  Telif Bilgisi: haklar.txt dosyasýna bakýnýz

  Program Adý: dsyyntcs.lpr
  Program Ýþlevi: dosya yöneticisi

  Güncelleme Tarihi: 27/11/2026

 ==============================================================================}
{$mode objfpc}
program dsyyntcs;

uses anasayfafrm, n_uygulama;

begin

  Application.Title := 'Dosya Yöneticisi';
  Application.Initialize;

  Application.CreateForm(frmAnaSayfa, @frmAnaSayfa.Olustur, @frmAnaSayfa.Goster,
    @frmAnaSayfa.OlaylariIsle);

  Application.Run;
end.
