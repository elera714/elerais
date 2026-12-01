{$mode objfpc}
unit anasayfafrm;

interface

uses n_uygulama, n_gorev, gn_pencere, gn_etiket, gn_giriskutusu, gn_dugme,
  n_ekran, yapilar;

type
  TfrmAnaSayfa = object(TForm)
  private
    FGorev: TGorev;
    FPencere: TPencere;
    FEtiket: TEtiket;
    FGirisKutusu: TGirisKutusu;
    FCalistir: TDugme;
    FEkran: TEkran;
    procedure ProgramCalistir;
  public
    procedure Olustur;
    procedure Goster;
    function OlaylariIsle(AOlay: TOlay): TISayi4;
  end;

var
  frmAnaSayfa: TfrmAnaSayfa;

implementation

const
  PencereAdi: string = 'Program Çalýþtýr';

procedure TfrmAnaSayfa.Olustur;
begin

  // ekran çözünürlüðünü al
  FEkran.CozunurlukAl;

  // (Görev Çubuðu Yüksekliði = 40, Pencere Yüksekliði = 30, Pencere Baþlýk / Alt Yüksekliði = 32)
  FPencere.Olustur(-1, 0, FEkran.Yukseklik - (40 + 30 + 32), 365, 30, ptIletisim, PencereAdi, RENK_BEYAZ);
  if(FPencere.Kimlik < 0) then FGorev.Sonlandir(-1);

  FEtiket.Olustur(FPencere.Kimlik, 4, 7, 80, 16, RENK_SIYAH, 'Dosya Adý:');
  FEtiket.Goster;

  FGirisKutusu.Olustur(FPencere.Kimlik, 85, 5, 200, 20, '');
  FGirisKutusu.Goster;

  FCalistir.Olustur(FPencere.Kimlik, 290, 5, 70, 20, 'Çalýþtýr');
  FCalistir.Goster;
end;

procedure TfrmAnaSayfa.Goster;
begin

  FPencere.Gorunum := True;

  FGirisKutusu.Odaklan;
end;

function TfrmAnaSayfa.OlaylariIsle(AOlay: TOlay): TISayi4;
begin

  // çekirdek tarafýndan gönderilen programýn kendisini sonlandýrma talimatý
  if(AOlay.Olay = CO_SONLANDIR) then
  begin

    FGorev.Sonlandir(-1);
  end
  else if(AOlay.Olay = FO_TIKLAMA) then

    ProgramCalistir

  else if(AOlay.Olay = CO_TUSBASILDI) then
  begin

    if(AOlay.Deger1 = 10) then
      ProgramCalistir
    else if(AOlay.Deger1 = 27) then
      FGorev.Sonlandir(-1);
  end;

  Result := 1;
end;

procedure TfrmAnaSayfa.ProgramCalistir;
var
  s: string;
begin

  s := FGirisKutusu.IcerikAl;
  FGorev.Calistir(s);
  FGorev.Sonlandir(-1);
end;

end.
