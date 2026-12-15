{==============================================================================

  Kodlayan: Fatih KILIÇ
  Telif Bilgisi: haklar.txt dosyasına bakınız

  Dosya Adı: n_ekran.pas
  Dosya İşlevi: ekran nesne işlevlerini içerir

  Güncelleme Tarihi: 15/12/2026

 ==============================================================================}
{$mode objfpc}
{$asmmode intel}
unit n_ekran;

interface

uses yapilar;

type
  PEkran = ^TEkran;
  TEkran = object
  public
    // Yatay Çözünürlük, Dikey Çözünürlük, Pixel Başına Byte Sayısı
    procedure CozunurlukAl(var AYC, ADC, APBBS: TSayi4);
    procedure CozunurlukYaz(AYC, ADC, APBBS: TSayi4);
    function EkranParlakliginiAl: TSayi4;
    procedure EkranParlakliginiYaz(ADeger: TSayi4);
  published
    property EkranParlakligi: TSayi4 read EkranParlakliginiAl write EkranParlakliginiYaz;
  end;

procedure _EkranCozunurlugunuAl(var AYC, ADC, APBBS: TSayi4); assembler;
procedure _EkranCozunurlugunuYaz(AYC, ADC, APBBS: TSayi4); assembler;
function _EkranParlakliginiAl: TSayi4; assembler;
procedure _EkranParlakliginiYaz(ADeger: TSayi4); assembler;

implementation

procedure TEkran.CozunurlukAl(var AYC, ADC, APBBS: TSayi4);
begin

  _EkranCozunurlugunuAl(AYC, ADC, APBBS);
end;

procedure TEkran.CozunurlukYaz(AYC, ADC, APBBS: TSayi4);
begin

  _EkranCozunurlugunuYaz(AYC, ADC, APBBS);
end;

function TEkran.EkranParlakliginiAl: TSayi4;
begin

  Result := _EkranParlakliginiAl;
end;

procedure TEkran.EkranParlakliginiYaz(ADeger: TSayi4);
begin

  _EkranParlakliginiYaz(ADeger);
end;

procedure _EkranCozunurlugunuAl(var AYC, ADC, APBBS: TSayi4);
asm
  push  DWORD APBBS
  push  DWORD ADC
  push  DWORD AYC
  mov   eax,EKRAN_COZUNUKAL
  int   $34
  add   esp,12
end;

procedure _EkranCozunurlugunuYaz(AYC, ADC, APBBS: TSayi4);
asm
  push  DWORD APBBS
  push  DWORD ADC
  push  DWORD AYC
  mov   eax,EKRAN_COZUNUKYAZ
  int   $34
  add   esp,12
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
