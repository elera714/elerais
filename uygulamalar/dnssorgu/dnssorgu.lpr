{==============================================================================

  Kodlayan: Fatih KILIÇ
  Telif Bilgisi: haklar.txt dosyasýna bakýnýz

  Program Adý: dnssorgu.lpr
  Program Ýþlevi: dns adres sorgulama programý

  Güncelleme Tarihi: 27/11/2026

 ==============================================================================}
{$mode objfpc}
program dnssorgu;

uses anasayfafrm, n_uygulama;

begin

  Application.Title := 'DNS Sorgu';
  Application.Initialize;

  Application.CreateForm(frmAnaSayfa, @frmAnaSayfa.Olustur, @frmAnaSayfa.Goster,
    @frmAnaSayfa.OlaylariIsle);

  Application.Run;
end.
