{==============================================================================

  Kodlayan: Fatih KILIÇ
  Telif Bilgisi: haklar.txt dosyasýna bakýnýz

  Program Adý: resimgor.lpr
  Program Ýþlevi: resim görüntüleyici program

  Güncelleme Tarihi: 27/11/2026

 ==============================================================================}
{$mode objfpc}
program resimgor;

uses anasayfafrm, n_uygulama;

begin

  Application.Title := 'Resim Görüntüleyici';
  Application.Initialize;

  Application.CreateForm(frmAnaSayfa, @frmAnaSayfa.Olustur, @frmAnaSayfa.Goster,
    @frmAnaSayfa.OlaylariIsle);

  Application.Run;
end.
