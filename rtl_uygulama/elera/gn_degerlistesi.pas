{==============================================================================

  Kodlayan: Fatih KILIÇ
  Telif Bilgisi: haklar.txt dosyasına bakınız

  Dosya Adı: gn_degerlistesi.pas
  Dosya İşlevi: değer listesi (TValueListeEditor) yönetim işlevlerini içerir

  Güncelleme Tarihi: 27/11/2026

 ==============================================================================}
{$mode objfpc}
{$asmmode intel}
unit gn_degerlistesi;

interface

uses yapilar;

type
  PDegerListesi = ^TDegerListesi;
  TDegerListesi = object
  private
    FKimlik: TKimlik;
  public
    function Olustur(AAtaKimlik: TKimlik; ASol, AUst, AGenislik, AYukseklik: TISayi4): TKimlik;
    procedure Goster;
    procedure Hizala(AHiza: THiza);
    procedure BaslikBelirle(ABaslik1, ABaslik2: string; ABaslik1U: TSayi4);
    procedure DegerEkle(ADeger: string; AYaziRengi: TRenk);
    procedure Temizle;
    function SeciliYaziAl: string;
    function SeciliSiraNoAl: TISayi4;
    procedure SeciliSiraNoBelirle(ASiraNo: TISayi4);
    property Kimlik: TKimlik read FKimlik;
  end;

function _DegerListesiOlustur(AAtaKimlik: TKimlik; ASol, AUst, AGenislik,
  AYukseklik: TISayi4): TKimlik; assembler;
procedure _DegerListesiGoster(AKimlik: TKimlik); assembler;
procedure _DegerListesiHizala(AKimlik: TKimlik; AHiza: THiza); assembler;
procedure _DegerListesiBaslikBelirle(AKimlik: TKimlik; ABaslik1, ABaslik2: string;
  ABaslik1U: TSayi4); assembler;
procedure _DegerListesiDegerEkle(AKimlik: TKimlik; ADeger: string; AYaziRengi: TRenk); assembler;
procedure _DegerListesiTemizle(AKimlik: TKimlik); assembler;
procedure _DegerListesiSeciliYaziAl(AKimlik: TKimlik; AHedefBellek: Isaretci); assembler;
function _DegerListesiSeciliSiraNoAl(AKimlik: TKimlik): TISayi4; assembler;
procedure _DegerListesiSeciliSiraNoBelirle(AKimlik: TKimlik; ASiraNo: TISayi4); assembler;

implementation

function TDegerListesi.Olustur(AAtaKimlik: TKimlik; ASol, AUst, AGenislik, AYukseklik: TISayi4): TKimlik;
begin

  FKimlik := _DegerListesiOlustur(AAtaKimlik, ASol, AUst, AGenislik, AYukseklik);
  Result := FKimlik;
end;

procedure TDegerListesi.Goster;
begin

  _DegerListesiGoster(FKimlik);
end;

procedure TDegerListesi.Hizala(AHiza: THiza);
begin

  _DegerListesiHizala(FKimlik, AHiza);
end;

procedure TDegerListesi.BaslikBelirle(ABaslik1, ABaslik2: string;
  ABaslik1U: TSayi4);
begin

  _DegerListesiBaslikBelirle(FKimlik, ABaslik1, ABaslik2, ABaslik1U);
end;

procedure TDegerListesi.DegerEkle(ADeger: string; AYaziRengi: TRenk);
begin

  _DegerListesiDegerEkle(FKimlik, ADeger, AYaziRengi);
end;

procedure TDegerListesi.Temizle;
begin

  _DegerListesiTemizle(FKimlik);
end;

function TDegerListesi.SeciliYaziAl: string;
var
  s: string;
begin

  _DegerListesiSeciliYaziAl(FKimlik, Isaretci(@s[0]));
  Result := s;
end;

function TDegerListesi.SeciliSiraNoAl: TISayi4;
begin

  Result := _DegerListesiSeciliSiraNoAl(FKimlik);
end;

procedure TDegerListesi.SeciliSiraNoBelirle(ASiraNo: TISayi4);
begin

  _DegerListesiSeciliSiraNoBelirle(FKimlik, ASiraNo);
end;

function _DegerListesiOlustur(AAtaKimlik: TKimlik; ASol, AUst, AGenislik,
  AYukseklik: TISayi4): TKimlik;
asm
  push  DWORD AYukseklik
  push  DWORD AGenislik
  push  DWORD AUst
  push  DWORD ASol
  push  DWORD AAtaKimlik
  mov   eax,DEGERLISTESI_OLUSTUR
  int   $34
  add   esp,20
end;

procedure _DegerListesiGoster(AKimlik: TKimlik);
asm
  push  DWORD AKimlik
  mov   eax,DEGERLISTESI_GOSTER
  int   $34
  add   esp,4
end;

procedure _DegerListesiHizala(AKimlik: TKimlik; AHiza: THiza);
asm
  push  DWORD AHiza
  push  DWORD AKimlik
  mov   eax,DEGERLISTESI_HIZALA
  int   $34
  add   esp,8
end;

procedure _DegerListesiBaslikBelirle(AKimlik: TKimlik; ABaslik1, ABaslik2: string;
  ABaslik1U: TSayi4);
asm
  push  DWORD ABaslik1U
  push  DWORD ABaslik2
  push  DWORD ABaslik1
  push  DWORD AKimlik;
  mov   eax,DEGERLISTESI_YAZ_BASLIK
  int   $34
  add   esp,16
end;

procedure _DegerListesiDegerEkle(AKimlik: TKimlik; ADeger: string; AYaziRengi: TRenk);
asm
  push  DWORD AYaziRengi
  push  DWORD ADeger
  push  DWORD AKimlik
  mov   eax,DEGERLISTESI_YAZ_DEGEREKLE
  int   $34
  add   esp,12
end;

procedure _DegerListesiTemizle(AKimlik: TKimlik);
asm
  push  DWORD AKimlik
  mov   eax,DEGERLISTESI_YAZ_TEMIZLE
  int   $34
  add   esp,4
end;

procedure _DegerListesiSeciliYaziAl(AKimlik: TKimlik; AHedefBellek: Isaretci);
asm
  push  DWORD AHedefBellek
  push  DWORD AKimlik
  mov   eax,DEGERLISTESI_AL_SECILIYAZI
  int   $34
  add   esp,8
end;

function _DegerListesiSeciliSiraNoAl(AKimlik: TKimlik): TISayi4;
asm
  push  DWORD AKimlik
  mov   eax,DEGERLISTESI_AL_SECILISN
  int   $34
  add   esp,4
end;

procedure _DegerListesiSeciliSiraNoBelirle(AKimlik: TKimlik; ASiraNo: TISayi4);
asm
  push  DWORD ASiraNo
  push  DWORD AKimlik
  mov   eax,DEGERLISTESI_YAZ_SECILISN
  int   $34
  add   esp,8
end;

end.
