{$mode objfpc}
unit anasayfafrm;

interface

uses n_uygulama, yapilar, n_gorev, gn_pencere, n_zamanlayici, gn_durumcubugu,
  gn_panel, gn_dugme, n_sistemmesaj;

type
  TfrmAnaSayfa = object(TForm)
  private
    FGorev: TGorev;
    FDurumCubugu: TDurumCubugu;
    FPencere: TPencere;
    FPanel: TPanel;
    FdugTemizle: TDugme;
    FSistemMesaj: TSistemMesaj;
    FZamanlayici: TZamanlayici;
    FMesajKayit: TMesajKayit3;
  public
    procedure Olustur;
    procedure Goster;
    function OlaylariIsle(AOlay: TOlay): TISayi4;
  end;

var
  frmAnaSayfa: TfrmAnaSayfa;

implementation

const
  PencereAdi: string = 'Sistem Mesaj Görüntüleyici';

  PENCERE_BASLIK        = TSayi4(22);
  USTPANEL_YUKSEKLIK    = TSayi4(28);
  DURUMCUBUGU_YUKSEKLIK = TSayi4(20);
  ANABASLIK             = TSayi4(16);     // mesaj baþlýðý
  FONT_YUKSEKLIGI       = TSayi4(16);

  // pencere içerisinde kullanýlan alan
  KULLANILAN_ALAN       = PENCERE_BASLIK + USTPANEL_YUKSEKLIK +
    DURUMCUBUGU_YUKSEKLIK + (2 * ANABASLIK);

var
  IlkMesajNo, SatirNo, UstBosluk,
  GMesajSayisi, PencereY,
  ToplamMesaj, Imza, i: TSayi4;

procedure TfrmAnaSayfa.Olustur;
begin

  // pencere yüksekliði
  PencereY := 450;

  FPencere.Olustur(-1, 0, 0, 600, PencereY, ptBoyutlanabilir, PencereAdi, RENK_BEYAZ);
  if(FPencere.Kimlik < 0) then FGorev.Sonlandir(-1);

  FPanel.Olustur(FPencere.Kimlik, 0, 0, 180, USTPANEL_YUKSEKLIK, 2, RENK_GRI, $E0EEFA, 0, '');
  FPanel.Hizala(hzUst);
  FPanel.Goster;

  FdugTemizle.Olustur(FPanel.Kimlik, 3, 3, 18 * 8, 22, 'Kayýtlarý Temizle');
  FdugTemizle.Goster;

  FDurumCubugu.Olustur(FPencere.Kimlik, 0, 0, 100, DURUMCUBUGU_YUKSEKLIK, 'Toplam Mesaj Sayýsý: 0');
  FDurumCubugu.Goster;
end;

procedure TfrmAnaSayfa.Goster;
begin

  FPencere.Gorunum := True;

  FZamanlayici.Olustur(CALISMA_FREKANSI);
  FZamanlayici.Baslat;

  // görüntülenecek mesaj sayýsý
  GMesajSayisi := (PencereY - KULLANILAN_ALAN) div FONT_YUKSEKLIGI;
  ToplamMesaj := 0;
  Imza := 0;
end;

function TfrmAnaSayfa.OlaylariIsle(AOlay: TOlay): TISayi4;
var
  YeniImza: TSayi4;
begin

  // çekirdek tarafýndan gönderilen programýn kendisini sonlandýrma talimatý
  if(AOlay.Olay = CO_SONLANDIR) then
  begin

    FGorev.Sonlandir(-1);
  end
  else if(AOlay.Olay = CO_ZAMANLAYICI) then
  begin

    YeniImza := FSistemMesaj.ImzaAl;
    if(YeniImza <> Imza) then
    begin

      Imza := YeniImza;

      ToplamMesaj := FSistemMesaj.Toplam;

      FDurumCubugu.DurumYazisiDegistir('Toplam Mesaj Sayýsý: ' + IntToStr(FSistemMesaj.Toplam));

      FPencere.Ciz;
    end;
  end
  else if(AOlay.Olay = CO_BOYUTLANDIRMA) then
  begin

    PencereY := AOlay.Deger2;
    GMesajSayisi := (PencereY - KULLANILAN_ALAN) div FONT_YUKSEKLIGI;
  end
  else if(AOlay.Olay = FO_SOLTUS_BASILDI) and (AOlay.Kimlik = FdugTemizle.Kimlik) then
  begin

    FSistemMesaj.Temizle;

    FPencere.Ciz;
  end
  else if(AOlay.Olay = CO_CIZIM) then
  begin

    FPencere.Tuval.KalemRengi := $32323E;
    FPencere.Tuval.YaziYaz(0, 30, 'No   Saat     Mesaj');

    if(ToplamMesaj > 0) then
    begin

      if(ToplamMesaj <=  GMesajSayisi) then
        IlkMesajNo := 0
      else IlkMesajNo := ToplamMesaj - GMesajSayisi;

      UstBosluk := 46;
      SatirNo := 0;

      for i := IlkMesajNo to ToplamMesaj - 1 do
      begin

        FSistemMesaj.Al(i, @FMesajKayit);

        // veri içeriðine göre sýra no ve saat bilgisinin ekrana yazýlmasý
        if(FMesajKayit.MesajTipi = mtBilgi) then
          FPencere.Tuval.KalemRengi := RENK_YESIL
        else if(FMesajKayit.MesajTipi = mtUyari) then
          FPencere.Tuval.KalemRengi := $FF8000
        else if(FMesajKayit.MesajTipi = mtHata) then
          FPencere.Tuval.KalemRengi := RENK_KIRMIZI;

        FPencere.Tuval.SayiYaz16(0, UstBosluk + SatirNo * 16, True, 2, FMesajKayit.SiraNo);
        FPencere.Tuval.SaatYaz(5 * 8, UstBosluk + SatirNo * 16, FMesajKayit.Saat);

        // belirtilen renge göre mesajýn yazýlmasý
        FPencere.Tuval.KalemRengi := FMesajKayit.Renk;
        FPencere.Tuval.YaziYaz(14 * 8, UstBosluk + SatirNo * 16, FMesajKayit.Mesaj);

        Inc(SatirNo);
      end;
    end;
  end;

  Result := 1;
end;

end.
