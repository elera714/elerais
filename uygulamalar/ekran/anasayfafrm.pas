{$mode objfpc}
unit anasayfafrm;

interface

uses n_uygulama, yapilar, n_gorev, gn_pencere, gn_etiket, gn_listekutusu,
  gn_dugme, gn_kaydirmacubugu, n_ekran;

const
  BGAModListesi: array[0..9, 0..1] of TSayi4 = (
    (640, 480),
    (800, 600),
    (1024, 768),
    (1152, 864),
    (1280, 720),
    (1280, 800),
    (1280, 1024),
    (1366, 768),
    (1600, 900),
    (1920, 1080));

type
  TfrmAnaSayfa = object(TForm)
  private
    FGorev: TGorev;
    FEkran: TEkran;
    FPencere: TPencere;
    FlkCozunurlukler: TListeKutusu;
    FetiBilgi: array[0..1] of TEtiket;
    FDugmeDegistir, FDugmeKapat: TDugme;
    FParlaklik: TKaydirmaCubugu;
    SistemBilgisi: TSistemBilgisi;
  public
    procedure Olustur;
    procedure Goster;
    function OlaylariIsle(AOlay: TOlay): TISayi4;
  end;

var
  frmAnaSayfa: TfrmAnaSayfa;

implementation

const
  PencereAdi: string = 'Ekran Ayarlarý';

procedure TfrmAnaSayfa.Olustur;
var
  i, X, Y: TSayi4;
begin

  FGorev.SistemBilgisiAl(@SistemBilgisi);
  X := (SistemBilgisi.GrafikGenislik - 200) div 2;
  Y := (SistemBilgisi.GrafikYukseklik - 230) div 2;

  FPencere.Olustur(-1, X, Y, 200, 230, ptIletisim, PencereAdi, $F9FAF9);
  if(FPencere.Kimlik < 0) then FGorev.Sonlandir(-1);

  FetiBilgi[0].Olustur(FPencere.Kimlik, 5, 3, 160, 16, $FF0000, 'Parlaklýk:');
  FetiBilgi[0].Goster;

  // ekran parlaklýk deðer çubuðu
  i := FEkran.EkranParlakliginiAl;
  FParlaklik.Olustur(FPencere.Kimlik, 5, 21, 186, 32, yYatay);
  FParlaklik.DegerleriBelirle(0, 255, i, 5);
  FParlaklik.Goster;

  FetiBilgi[1].Olustur(FPencere.Kimlik, 5, 54, 160, 16, $FF0000, 'Çözünürlük:');
  FetiBilgi[1].Goster;

  // liste kutusu oluþtur
  FlkCozunurlukler.Olustur(FPencere.Kimlik, 5, 72, 190, 111);
  for i := 0 to 9 do
  begin

    FlkCozunurlukler.ElemanEkle(IntToStr(BGAModListesi[i][0]) + 'x' +
      IntToStr(BGAModListesi[i][1]) + ' - 24 bit');
  end;
  FlkCozunurlukler.Goster;

  FDugmeKapat.Olustur(FPencere.Kimlik, 10, 196, 80, 22, 'Kapat');
  FDugmeKapat.Goster;

  FDugmeDegistir.Olustur(FPencere.Kimlik, 106, 196, 80, 22, 'Deðiþtir');
  FDugmeDegistir.Goster;
end;

procedure TfrmAnaSayfa.Goster;
begin

  // pencereyi görüntüle
  FPencere.Gorunum := True;
end;

function TfrmAnaSayfa.OlaylariIsle(AOlay: TOlay): TISayi4;
var
  i: TISayi4;
begin

  // çekirdek tarafýndan gönderilen programýn kendisini sonlandýrma talimatý
  if(AOlay.Olay = CO_SONLANDIR) then
  begin

    FGorev.Sonlandir(-1);
  end
  else if(AOlay.Olay = FO_TIKLAMA) then
  begin

    if(AOlay.Kimlik = FDugmeDegistir.Kimlik) then
    begin

      i := FlkCozunurlukler.SeciliSiraNoAl;
      FEkran.CozunurlukYaz(BGAModListesi[i][0], BGAModListesi[i][1], 24);
    end
    else if(AOlay.Kimlik = FParlaklik.Kimlik) then
    begin

      i := FParlaklik.MevcutDegerAl;
      FEkran.EkranParlakligi := i;

      //AyarlariDosyayaKaydet;
    end
    else if(AOlay.Kimlik = FDugmeKapat.Kimlik) then
    begin

      FGorev.Sonlandir(-1);
    end;
  end;

  Result := 1;
end;

end.
