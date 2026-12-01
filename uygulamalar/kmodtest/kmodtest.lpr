{==============================================================================

  Kodlayan: Fatih KILIÇ
  Telif Bilgisi: haklar.txt dosyasýna bakýnýz

  Program Adý: kmodtest.lpr
  Program Ýþlevi: ring3 seviyesi korumalý mod test programý

  Güncelleme Tarihi: 27/11/2026

 ==============================================================================}
{$mode objfpc}
program kmodtest;

uses anasayfafrm, n_uygulama;

begin

  Application.Title := 'Korumalý Mod Test (Ring3';
  Application.Initialize;

  Application.CreateForm(frmAnaSayfa, @frmAnaSayfa.Olustur, @frmAnaSayfa.Goster,
    @frmAnaSayfa.OlaylariIsle);

  Application.Run;
end.
