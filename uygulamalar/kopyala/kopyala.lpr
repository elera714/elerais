{==============================================================================

  Kodlayan: Fatih KILIÇ
  Telif Bilgisi: haklar.txt dosyasýna bakýnýz

  Program Adý: kopyala.lpr
  Program Ýþlevi: fiziksel disk kopyalama iþlevini gerçekleþtirir

  Güncelleme Tarihi: 27/11/2026

 ==============================================================================}
{$mode objfpc}
program kopyala;

uses anasayfafrm, n_uygulama;

begin

  Application.Title := 'Disk Kopyala';
  Application.Initialize;

  Application.CreateForm(frmAnaSayfa, @frmAnaSayfa.Olustur, @frmAnaSayfa.Goster,
    @frmAnaSayfa.OlaylariIsle);

  Application.Run;
end.
