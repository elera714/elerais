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
  PencereAdi: string = 'Kýrýlým-5';

procedure TfrmAnaSayfa.Olustur;
begin

  FPencere.Olustur(-1, 50, 50, PENCERE_G, PENCERE_Y, ptIletisim,
    PencereAdi, RENK_BEYAZ);
  if(FPencere.Kimlik < 0) then FGorev.Sonlandir(-1);

  FZoom := 1;
  FMerkezX := 0;
  FMerkezY := 0;

  Ciz(0, 0, 0);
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

procedure TfrmAnaSayfa.Ciz(AFareTusu, X, Y: TSayi4);
const
  MAX_ITER = 100;
  X_MIN = -1.8;
  X_MAX =  1.8;
  Y_MIN = -1.8;
  Y_MAX =  1.8;
var
  PX, PY: TSayi4;
  I: TSayi4;
  CX, CY: Double;
  ZX, ZY: Double;
  ZX2, ZY2: Double;
  T: Double;
  Renk: TSayi4;
begin

  // Fare konumunu karmaþýk düzleme dönüþtür
  CX := FMerkezX + ((X / PENCERE_G) - 0.5) * ((X_MAX - X_MIN) / FZoom);
  CY := FMerkezY + (0.5 - (Y / PENCERE_Y)) * ((Y_MAX - Y_MIN) / FZoom);

  // Yakýnlaþtýrma / uzaklaþtýrma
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

  // Çizim
  for PY := 0 to PENCERE_Y - 1 do
  begin

    CY := FMerkezY + (0.5 - (PY / PENCERE_Y)) * ((Y_MAX - Y_MIN) / FZoom);

    for PX := 0 to PENCERE_G - 1 do
    begin

      CX := FMerkezX + ((PX / PENCERE_G) - 0.5) * ((X_MAX - X_MIN) / FZoom);
      ZX := 0;
      ZY := 0;
      I := 0;

      while I < MAX_ITER do
      begin

        ZX2 := ZX * ZX;
        ZY2 := ZY * ZY;

        if (ZX2 + ZY2) > 4 then Break;

        // z = z³ + c
        T := (ZX * ZX2) - (3 * ZX * ZY2);

        ZY := (3 * ZX2 * ZY) - (ZY * ZY2) + CY;
        ZX := T + CX;

        Inc(I);
      end;

      if I = MAX_ITER then

        Renk := 0

      else Renk := ((I * 7) mod 256) shl 16 or
        ((I * 13) mod 256) shl 8 or
        ((I * 23) mod 256);

      FPencere.Tuval.PixelYaz(PX, PY, Renk);
    end;
  end;
end;

end.
