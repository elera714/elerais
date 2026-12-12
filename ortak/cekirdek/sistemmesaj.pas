{==============================================================================

  Kodlayan: Fatih KILIÇ
  Telif Bilgisi: haklar.txt dosyasına bakınız

  Dosya Adı: sistemmesaj.pas
  Dosya İşlevi: hata ayıklama (debug) amaçlı mesaj yönetim işlevlerini içerir

  Bilgi: USTSINIR_MESAJ adedince sistem mesajı çekirdekte yukarıdan aşağıya doğru sıralı olarak depolanır,
    tüm mesaj alanları dolduğunda kayıtlı mesajlar bir yukarı kaydırılarak yeni mesaj en alta eklenir

  Güncelleme Tarihi: 12/12/2026

 ==============================================================================}
{$mode objfpc}
{$asmmode intel}
unit sistemmesaj;

interface

uses paylasim;

const
  USTSINIR_MESAJ = 64;

type
  PMesajTipi = ^TMesajTipi;
  TMesajTipi = (mtBilgi = 1, mtUyari, mtHata);

  // programlar için yapı
type
  PMesajKayit3 = ^TMesajKayit3;
  TMesajKayit3 = record
    MesajTipi: TMesajTipi;
    SiraNo: TSayi4;
    Saat: TSayi4;
    Renk: TRenk;
    Mesaj: string;
  end;

type
  PMesajKayit = ^TMesajKayit;
  TMesajKayit = class
  public
    MesajTipi: TMesajTipi;
    SiraNo: TSayi4;
    Saat: TSayi4;
    Renk: TRenk;
    Mesaj: string;
  end;

type
  //TMesajListesi = specialize TFPGObjectList<TMesajKayit>;
  PSistemMesaj = ^TSistemMesaj;
  TSistemMesaj = class
  private
    FServisCalisiyor: Boolean;
    // sistem mesaj imzası. her kayıt eklenişinde 1 artar
    // uygulamalar yeni mesaj olduğunu bu değerden anlar
    FSMImza: TSayi4;
    FMesajSN, FToplamMesaj: TSayi4;
    FMesajKayitListesi: array[0..USTSINIR_MESAJ - 1] of TMesajKayit;
    function Al(ASiraNo: TISayi4): TMesajKayit;
    procedure Yaz(ASiraNo: TISayi4; AMesajKayit: TMesajKayit);
  public
    constructor Create;
    procedure Ekle(AMesajTipi: TMesajTipi; ARenk: TRenk; AMesaj: string);
    procedure Temizle;
    procedure MesajAl(ASiraNo: TISayi4; var AMesajKayit: PMesajKayit3);
    property ServisCalisiyor: Boolean read FServisCalisiyor write FServisCalisiyor;
    property SMImza: TSayi4 read FSMImza;
    property ToplamMesaj: TSayi4 read FToplamMesaj;
    property Mesaj[ASiraNo: TISayi4]: TMesajKayit read Al write Yaz;
  end;

var
  GSistemMesaj: TSistemMesaj;
  SistemMesajKilit: TSayi4 = 0;

{ TODO : // aşağıdaki tüm çağrılar iptal edilerek bu çağrının içerisine alınacak }
procedure SISTEM_MESAJ(AMesajTipi: TMesajTipi; ARenk: TRenk; AMesaj: string;
  ADegerler: array of const);

procedure SISTEM_MESAJ_YAZI(AMesajTipi: TMesajTipi; ARenk: TRenk; AMesaj1: PChar;
  AMesajUz1: TISayi4; AMesaj2: PChar; AMesajUz2: TISayi4);
procedure SISTEM_MESAJ_YAZI(AMesajTipi: TMesajTipi; ARenk: TRenk;
  ABellekAdres: Isaretci; ABellekUz: TSayi4);
procedure SISTEM_MESAJ_MAC(AMesajTipi: TMesajTipi; ARenk: TRenk; AMesaj: string;
  AMACAdres: TMACAdres);
procedure SISTEM_MESAJ_IP4(AMesajTipi: TMesajTipi; ARenk: TRenk; AMesaj: string;
  AIP4Adres: TIP4Adres);
procedure SISTEM_MESAJ_IP6(AMesajTipi: TMesajTipi; ARenk: TRenk; AMesaj: string;
  AIP6Adres: TIP6Adres);

implementation

uses cmos, donusum, sysutils;

{==============================================================================
  oluşturulacak mesajların ana yükleme işlevlerini içerir
 ==============================================================================}
constructor TSistemMesaj.Create;
var
  i: TSayi4;
begin

  // mesaj yapılarını ilk değerlerle yükle
  for i := 0 to USTSINIR_MESAJ - 1 do Mesaj[i] := nil;

  // mesaj sıra numarası
  FMesajSN := 0;

  // toplam mesaj sayısını sıfırla
  FToplamMesaj := 0;

  FSMImza := 0;

  // mesaj servisini başlat
  ServisCalisiyor := True;
end;

function TSistemMesaj.Al(ASiraNo: TISayi4): TMesajKayit;
begin

  // istenen verinin belirtilen aralıkta olup olmadığını kontrol et
  if(ASiraNo >= 0) and (ASiraNo < USTSINIR_MESAJ) then
    Result := FMesajKayitListesi[ASiraNo]
  else Result := nil;
end;

procedure TSistemMesaj.Yaz(ASiraNo: TISayi4; AMesajKayit: TMesajKayit);
begin

  // istenen verinin belirtilen aralıkta olup olmadığını kontrol et
  if(ASiraNo >= 0) and (ASiraNo < USTSINIR_MESAJ) then
    FMesajKayitListesi[ASiraNo] := AMesajKayit;
end;

{==============================================================================
  mesajı sistem kayıtlarına ekler
 ==============================================================================}
procedure TSistemMesaj.Ekle(AMesajTipi: TMesajTipi; ARenk: TRenk; AMesaj: string);
var
  Saat, Dakika,
  Saniye: TSayi1;
  i, j: TISayi4;
  M: TMesajKayit;
begin

  if not(ServisCalisiyor) then Exit;

//  while KritikBolgeyeGir(SistemMesajKilit) = False do;

  // kaydedilecek mesaj sıra numarasını belirle
  Inc(FMesajSN);

  // mesaj sayısının USTSINIR_MESAJ sayısını aşması durumunda tüm mesajları yukarı kaydır
  // ve yeni mesajı en alta ekle
  i := FToplamMesaj;
  if(i >= USTSINIR_MESAJ) then
  begin

    // ilk mesajı sil
    Mesaj[0].Destroy;

    // mesajları bir yukarı kaydır
    for j := 1 to USTSINIR_MESAJ - 1 do Mesaj[j - 1] := Mesaj[j];

    Dec(i);
  end;

  // yeni mesaj için bellekte yer ayır
  M := TMesajKayit.Create;

  // mesajın adresini mesaj listesine kaydet
  Mesaj[i] := M;

  // mesaj tipi
  M.MesajTipi := AMesajTipi;

  // mesaj sıra numarası
  M.SiraNo := FMesajSN;

  // mesaj saati
  SaatAl(Saat, Dakika, Saniye);
  M.Saat := (Saniye shl 16) or (Dakika shl 8) or Saat;

  // mesaj rengi
  M.Renk := ARenk;

  // mesaj
  M.Mesaj := AMesaj;

  Inc(i);
  FToplamMesaj := i;

  Inc(FSMImza);

//  KritikBolgedenCik(SistemMesajKilit);
end;

{==============================================================================
  mesaj kayıtlarını temizler
 ==============================================================================}
procedure TSistemMesaj.Temizle;
var
  M: TMesajKayit;
  i: TSayi4;
begin

//  while KritikBolgeyeGir(SistemMesajKilit) = False do;

  FMesajSN := 0;
  FToplamMesaj := 0;

  for i := 0 to USTSINIR_MESAJ - 1 do
  begin

    M := Mesaj[i];
    if not(M = nil) then Mesaj[i].Destroy;
  end;

//  KritikBolgedenCik(SistemMesajKilit);
end;

{==============================================================================
  mesaj kayıtlarından istenen sıradaki mesajı alır
 ==============================================================================}
procedure TSistemMesaj.MesajAl(ASiraNo: TISayi4; var AMesajKayit: PMesajKayit3);
var
  M: TMesajKayit;
begin

//  while KritikBolgeyeGir(SistemMesajKilit) = False do;

  M := Mesaj[ASiraNo];
  if not(M = nil) then
  begin

    AMesajKayit^.MesajTipi := M.MesajTipi;
    AMesajKayit^.SiraNo := M.SiraNo;
    AMesajKayit^.Saat := M.Saat;
    AMesajKayit^.Renk := M.Renk;
    AMesajKayit^.Mesaj := M.Mesaj;
  end;

//  KritikBolgedenCik(SistemMesajKilit);
end;

{==============================================================================
  sistem kayıtlarına mesaj ekle
 ==============================================================================}
procedure SISTEM_MESAJ(AMesajTipi: TMesajTipi; ARenk: TRenk; AMesaj: string;
  ADegerler: array of const);
var
  s: string;
  i: TSayi4;
begin

  i := Length(AMesaj);
  if(i > 0) then
  begin

    s := Format(AMesaj, ADegerler);

    // sistem mesaj servisi çalışıyorsa, mesajı kayıt listesine ekle
    if(GSistemMesaj.ServisCalisiyor) then GSistemMesaj.Ekle(AMesajTipi, ARenk, s);
  end;
end;

{==============================================================================
  sistem kayıtlarına mesaj ekle - sadece mesaj (pchar türünde veri)
 ==============================================================================}
procedure SISTEM_MESAJ_YAZI(AMesajTipi: TMesajTipi; ARenk: TRenk; AMesaj1: PChar;
  AMesajUz1: TISayi4; AMesaj2: PChar; AMesajUz2: TISayi4);
var
  i: TSayi4;
  p: PChar;
  s: string;
begin

  s := '';

  p := AMesaj1;
  for i := 0 to AMesajUz1 - 1 do s := s + p[i];

  p := AMesaj2;
  for i := 0 to AMesajUz2 - 1 do s := s + p[i];

  // sistem mesaj servisi çalışıyorsa, mesajı kayıt listesine ekle
  if(GSistemMesaj.ServisCalisiyor) then GSistemMesaj.Ekle(AMesajTipi, ARenk, s);
end;

{==============================================================================
  sistem kayıtlarına mesaj ekle - belirli bellek adresinden, belirli uzunlukta veri
 ==============================================================================}
procedure SISTEM_MESAJ_YAZI(AMesajTipi: TMesajTipi; ARenk: TRenk;
  ABellekAdres: Isaretci; ABellekUz: TSayi4);
var
  i: TSayi4;
  p: PChar;
  s: string;
begin

  p := PChar(ABellekAdres);
  s := '';
  for i := 0 to ABellekUz - 1 do s := s + p[i];

  // sistem mesaj servisi çalışıyorsa, mesajı kayıt listesine ekle
  if(GSistemMesaj.ServisCalisiyor) then GSistemMesaj.Ekle(AMesajTipi, ARenk, s);
end;

{==============================================================================
  sistem kayıtlarına mesaj ekle - mesaj + mac adres birleşimi
 ==============================================================================}
procedure SISTEM_MESAJ_MAC(AMesajTipi: TMesajTipi; ARenk: TRenk; AMesaj: string;
  AMACAdres: TMACAdres);
var
  MACAdres: string[17];
  s: string;
begin

  // mac adres değerini karaktere çevir
  MACAdres := MAC_KarakterKatari(AMACAdres);

  s := AMesaj + MACAdres;

  if(GSistemMesaj.ServisCalisiyor) then GSistemMesaj.Ekle(AMesajTipi, ARenk, s);
end;

{==============================================================================
  sistem kayıtlarına mesaj ekle - mesaj + ip v4 adres birleşimi
 ==============================================================================}
procedure SISTEM_MESAJ_IP4(AMesajTipi: TMesajTipi; ARenk: TRenk; AMesaj: string;
  AIP4Adres: TIP4Adres);
var
  IP4Adres: string[15];
  s: string;
begin

  // ip v4 adres değerini karaktere çevir
  IP4Adres := IP_KarakterKatari4(AIP4Adres);

  s := AMesaj + IP4Adres;

  if(GSistemMesaj.ServisCalisiyor) then GSistemMesaj.Ekle(AMesajTipi, ARenk, s);
end;

{==============================================================================
  sistem kayıtlarına mesaj ekle - mesaj + ip v6 adres birleşimi
 ==============================================================================}
procedure SISTEM_MESAJ_IP6(AMesajTipi: TMesajTipi; ARenk: TRenk; AMesaj: string;
  AIP6Adres: TIP6Adres);
var
  IP4Adres: string[39];
  s: string;
begin

  // ip v6 adres değerini karaktere çevir
  IP4Adres := IP_KarakterKatari6(TIP6Adres2(PIP6Adres2(@AIP6Adres)^));

  s := AMesaj + IP4Adres;

  if(GSistemMesaj.ServisCalisiyor) then GSistemMesaj.Ekle(AMesajTipi, ARenk, s);
end;

end.
