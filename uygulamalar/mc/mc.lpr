{==============================================================================

  Kodlayan: Fatih KILIÇ
  Telif Bilgisi: haklar.txt dosyasýna bakýnýz

  Program Adý: mc.lpr
  Program Ýþlevi: müzeik çalar uygulamasý

  Güncelleme Tarihi: 14/12/2026

 ==============================================================================}
{$mode objfpc}
program mc;

uses anasayfafrm, n_uygulama;

begin

  Application.Title := 'Müzik Çalar';
  Application.Initialize;

  Application.CreateForm(frmAnaSayfa, @frmAnaSayfa.Olustur, @frmAnaSayfa.Goster,
    @frmAnaSayfa.OlaylariIsle);

  Application.Run;
end.
