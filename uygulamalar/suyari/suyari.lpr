{==============================================================================

  Kodlayan: Fatih KILIÇ
  Telif Bilgisi: haklar.txt dosyasýna bakýnýz

  Program Adý: suyari.lpr
  Program Ýþlevi: sistem uyarý mesajlarýný görüntüler

  Güncelleme Tarihi: 27/11/2026

 ==============================================================================}
{$mode objfpc}
program suyari;

uses anasayfafrm, n_uygulama;

begin

  Application.Title := 'Sistem Uyarý';
  Application.Initialize;

  Application.CreateForm(frmAnaSayfa, @frmAnaSayfa.Olustur, @frmAnaSayfa.Goster,
    @frmAnaSayfa.OlaylariIsle);

  Application.Run;
end.
