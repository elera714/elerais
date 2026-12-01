{==============================================================================

  Kodlayan: Fatih KILIÇ
  Telif Bilgisi: haklar.txt dosyasýna bakýnýz

  Program Adý: nesnegor.lpr
  Program Ýþlevi: Görsel nesneler hakkýnda bilgiler verir.

  Güncelleme Tarihi: 27/11/2026

 ==============================================================================}
{$mode objfpc}
program nesnegor;

uses anasayfafrm, n_uygulama;

begin

  Application.Title := 'Nesne Görüntüleyici';
  Application.Initialize;

  Application.CreateForm(frmAnaSayfa, @frmAnaSayfa.Olustur, @frmAnaSayfa.Goster,
    @frmAnaSayfa.OlaylariIsle);

  Application.Run;
end.
