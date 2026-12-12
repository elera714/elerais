{$mode objfpc}
unit anasayfafrm;

interface

uses n_uygulama, yapilar, n_gorev, gn_pencere;

type
  TfrmAnaSayfa = object(TForm)
  private
    FGorev: TGorev;
    FPencere: TPencere;
    FZoom: Double;
    FMerkezX: Double;
    FMerkezY: Double;
    procedure Ciz(AFareTusu, X, Y: TSayi4);
  public
    procedure Olustur;
    procedure Goster;
    function OlaylariIsle(AOlay: TOlay): TISayi4;
  end;

var
  frmAnaSayfa: TfrmAnaSayfa;

const
  PENCERE_G = 500;
  PENCERE_Y = 400;

implementation

const
  PencereAdi: string = 'Kýrýlým-2';

procedure TfrmAnaSayfa.Olustur;
begin

  FPencere.Olustur(-1, 50, 50, PENCERE_G, PENCERE_Y, ptIletisim,
    PencereAdi, RENK_BEYAZ);
  if(FPencere.Kimlik < 0) then FGorev.Sonlandir(-1);

  FZoom := 1.0;
  FMerkezX := 0;
  FMerkezY := 0;
end;

procedure TfrmAnaSayfa.Goster;
begin

  FPencere.Gorunum := True;
end;

function TfrmAnaSayfa.OlaylariIsle(AOlay: TOlay): TISayi4;
begin

  // çekirdek tarafýndan gönderilen programýn kendisini sonlandýrma talimatý
  if(AOlay.Olay = CO_SONLANDIR) then

    FGorev.Sonlandir(-1)

  else if(AOlay.Olay = FO_SOLTUS_BASILDI) then

    Ciz(1, AOlay.Deger1, AOlay.Deger2)

  else if(AOlay.Olay = FO_SAGTUS_BASILDI) then

    Ciz(2, AOlay.Deger1, AOlay.Deger2)

  else if(AOlay.Olay = CO_CIZIM) then

    Ciz(0, 0, 0);

  Result := 1;
end;

{ Julia'nýn güzelliði C_RE ve C_IM deðerlerinde saklý.
//tavþan
C_RE := -0.123;
C_IM := 0.745;
// spiral
C_RE := -0.745;
C_IM := 0.186;
// dallanma
C_RE := 0.285;
C_IM := 0.01;
// geometrik
C_RE := -0.4;
C_IM := 0.6;
}
procedure TfrmAnaSayfa.Ciz(AFareTusu, X, Y: TSayi4);
const
  MAX_ITER = 150;
  X_MIN = -1.8;
  X_MAX =  1.8;
  Y_MIN = -1.2;
  Y_MAX =  1.2;

  C_RE = -0.745;
  C_IM =  0.186;
var
  PX, PY, I: TSayi4;
  W, H: TSayi4;
  CX, CY: Double;
  ZX, ZY, ZX2, ZY2: Double;
  T: Double;
  Genislik, Yukseklik: Double;
  Renk: TSayi4;
begin

  W := PENCERE_G;
  H := PENCERE_Y;

  if (W = 0) or (H = 0) then Exit;

  // Fare koordinatýndaki matematiksel noktayý bul
  CX := FMerkezX + ((X / W) - 0.5) * ((X_MAX - X_MIN) / FZoom);
  CY := FMerkezY + ((Y / H) - 0.5) * ((Y_MAX - Y_MIN) / FZoom);

  // Zoom iþlemi
  if AFareTusu = 1 then
  begin

    FMerkezX := CX;
    FMerkezY := CY;
    FZoom := FZoom * 2;
  end
  else if AFareTusu = 2 then
  begin

    FMerkezX := CX;
    FMerkezY := CY;
    FZoom := FZoom / 2;
  end;

  Genislik := (X_MAX - X_MIN) / FZoom;
  Yukseklik := (Y_MAX - Y_MIN) / FZoom;

  for PY := 0 to H - 1 do
  begin

    for PX := 0 to W - 1 do
    begin

      CX := FMerkezX + ((PX / W) - 0.5) * Genislik;
      CY := FMerkezY + ((PY / H) - 0.5) * Yukseklik;

      ZX := CX;
      ZY := CY;
      I := 0;

      while I < MAX_ITER do
      begin

        ZX2 := ZX * ZX;
        ZY2 := ZY * ZY;

        if ZX2 + ZY2 > 4 then Break;

        T := ZX2 - ZY2 + C_RE;
        ZY := 2 * ZX * ZY + C_IM;
        ZX := T;

        Inc(I);
      end;

      if I = MAX_ITER then

        Renk := $000000

      else Renk := ((I * 7) mod 256) shl 16 or
        ((I * 13) mod 256) shl 8 or
        ((I * 23) mod 256);

      FPencere.Tuval.PixelYaz(PX, PY, Renk);
    end;
  end;
end;

end.
