{==============================================================================

  Kodlayan:
  Telif Bilgisi: haklar.txt dosyasýna bakýnýz

  Program Adý: takvim.lpr
  Program Ýþlevi: takvim uygulamasý

  Güncelleme Tarihi: 27/11/2026

 ==============================================================================}
{$mode objfpc}
program takvim;

uses anasayfafrm, n_uygulama;

begin

  Application.Title := 'Takvim';
  Application.Initialize;

  Application.CreateForm(frmAnaSayfa, @frmAnaSayfa.Olustur, @frmAnaSayfa.Goster,
    @frmAnaSayfa.OlaylariIsle);

  Application.Run;
end.
