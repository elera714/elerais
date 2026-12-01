{==============================================================================

  Kodlayan:
  Telif Bilgisi: haklar.txt dosyasýna bakýnýz

  Program Adý: calistir.lpr
  Program Ýþlevi: komut satýrýndan çalýþtýrýlabilir programlarý çalýþtýrýr

  Güncelleme Tarihi: 27/11/2026

 ==============================================================================}
{$mode objfpc}
program calistir;

uses anasayfafrm, n_uygulama;

begin

  Application.Title := 'Program Çalýþtýr';
  Application.Initialize;

  Application.CreateForm(frmAnaSayfa, @frmAnaSayfa.Olustur, @frmAnaSayfa.Goster,
    @frmAnaSayfa.OlaylariIsle);

  Application.Run;
end.
