{==============================================================================

  Kodlayan: Fatih KILIÇ
  Telif Bilgisi: haklar.txt dosyasýna bakýnýz

  Program Adý: pcibil.lpr
  Program Ýþlevi: pci aygýtlarý hakkýnda bilgi verir

  Güncelleme Tarihi: 27/11/2026

 ==============================================================================}
{$mode objfpc}
program pcibil;

uses anasayfafrm, n_uygulama;

begin

  Application.Title := 'PCI Aygýt Bilgileri';
  Application.Initialize;

  Application.CreateForm(frmAnaSayfa, @frmAnaSayfa.Olustur, @frmAnaSayfa.Goster,
    @frmAnaSayfa.OlaylariIsle);

  Application.Run;
end.
