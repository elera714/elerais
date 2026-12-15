{==============================================================================

  Kodlayan: Fatih KILIÇ
  Telif Bilgisi: haklar.txt dosyasýna bakýnýz

  Program Adý: mustudk.lpr
  Program Ýþlevi: ekran ayar deðiþikliklerini gerçekleþtirir

  Güncelleme Tarihi: 15/12/2026

 ==============================================================================}
{$mode objfpc}
program ekran;

uses anasayfafrm, n_uygulama;

begin

  Application.Title := 'Ekran Ayarlarý';
  Application.Initialize;

  Application.CreateForm(frmAnaSayfa, @frmAnaSayfa.Olustur, @frmAnaSayfa.Goster,
    @frmAnaSayfa.OlaylariIsle);

  Application.Run;
end.
