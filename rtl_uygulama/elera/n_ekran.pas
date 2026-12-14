{==============================================================================

  Kodlayan: Fatih KILIÇ
  Telif Bilgisi: haklar.txt dosyasına bakınız

  Dosya Adı: n_ekran.pas
  Dosya İşlevi: ekran nesne işlevlerini içerir

  Güncelleme Tarihi: 14/12/2026

 ==============================================================================}
{$mode objfpc}
{$asmmode intel}
unit n_ekran;

interface

uses yapilar;

type
  PEkran = ^TEkran;
  TEkran = object
  protected
    FGenislik,              // ekran yatay çözünürlük
    FYukseklik,             // ekran dikey çözünürlük
    FA0,                    // 0 başlangıca sahip yatay ekran başlangıç
    FB0,                    // 0 başlangıca sahip dikey ekran başlangıç
    FGenislik0,             // 0 başlangıca sahip yatay ekran uzunluk
    FYukseklik0: TISayi4;   // 0 başlangıca sahip dikey ekran uzunluk
  public
    procedure CozunurlukAl;
    function EkranParlakliginiAl: TSayi4;
    procedure EkranParlakliginiYaz(ADeger: TSayi4);
  published
    property Genislik: TISayi4 read FGenislik;
    property Yukseklik: TISayi4 read FYukseklik;
    property A0: TISayi4 read FA0;
    property B1: TISayi4 read FB0;
    property Genislik0: TISayi4 read FGenislik0;
    property Yukseklik0: TISayi4 read FYukseklik0;
    property EkranParlakligi: TSayi4 read EkranParlakliginiAl write EkranParlakliginiYaz;
  end;

procedure _EkranCozunurlugunuAl(ANokta: PNokta); assembler;
function _EkranParlakliginiAl: TSayi4; assembler;
procedure _EkranParlakliginiYaz(ADeger: TSayi4); assembler;

implementation

procedure TEkran.CozunurlukAl;
var
  _Nokta: TNokta;
begin

  _EkranCozunurlugunuAl(@_Nokta);
  FGenislik := _Nokta.A1;
  FYukseklik := _Nokta.B1;
  FA0 := 0;
  FB0 := 0;
  FGenislik0 := FGenislik - 1;
  FYukseklik0 := FYukseklik - 1;
end;

function TEkran.EkranParlakliginiAl: TSayi4;
begin

  Result := _EkranParlakliginiAl;
end;

procedure TEkran.EkranParlakliginiYaz(ADeger: TSayi4);
begin

  _EkranParlakliginiYaz(ADeger);
end;

procedure _EkranCozunurlugunuAl(ANokta: PNokta);
asm
  push  DWORD ANokta
  mov   eax,EKRAN_COZUNURLUGUNUAL
  int   $34
  add   esp,4
end;

function _EkranParlakliginiAl: TSayi4;
asm
  mov   eax,EKRAN_PAR_DEGERAL
  int   $34
end;

procedure _EkranParlakliginiYaz(ADeger: TSayi4);
asm
  push  DWORD ADeger
  mov   eax,EKRAN_PAR_DEGERYAZ
  int   $34
  add   esp,4
end;

end.
