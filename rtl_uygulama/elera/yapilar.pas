{==============================================================================

  Kodlayan: Fatih KILIÇ
  Telif Bilgisi: haklar.txt dosyasına bakınız

  Dosya Adı: elera.pas
  Dosya İşlevi: elera işletim sistemi api işlev birim / dosyalarını içerir

  Güncelleme Tarihi: 30/11/2026

 ==============================================================================}
{$mode objfpc}
{$asmmode intel}
unit yapilar;

interface

// elera işletim sistemine ait tüm sabit/değişken/yapı/işlev/ek dosyalar bu dosyanın içerisindedir
{==============================================================================
    Data Type	  Bytes   Number type	Range
    Byte	    1	  Integer	0..255
    ShortInt	    1	  Integer	-127..128
    Word	    2	  Integer	0..65535
    SmallInt	    2	  Integer	-32767..32768
    LongWord	    4	  Integer	0..4294967295
    LongInt	    4	  Integer	-2147483648 .. 2147483647
    QWord	    8	  Integer	0..18446744073709551615
    Int64	    8	  Integer	-9223372036854775808 .. 9223372036854775807
    Real	  4/8	  F.Point	system dependent
    Single	    4	  F.Point	1.5E-45..3.4E38, 7-8 significant digits
    Double	    8	  F.Point	5.0E-324 .. 1.7E308, 15-16 significant digits
    Extended	   10	  F.Point	1.9E-4951 .. 1.1E4932, 19-20 significant digits
    Comp	    8	  F.Point	-2E64+1 .. 2E63-1, 19-20 significant digits
    Currency	    8	  Fix.point	-922337203685477.5808..922337203685477.5807 (fixed at 4 digits < 1)
 ==============================================================================}
type

  // ÖNEMLİ
  // Integer veri tipi bellekte 2 byte'lık yer ayırır. 4 byte'lık
  // işaretli (signed) sayısal veriler için LongInt kullanılmalıdır.

//  Cardinal = LongWord;
////  DWord = LongWord;
//  HResult = LongInt;
//  PChar = ^Char;
//  PByte = ^Byte;
//  PShortInt = ^ShortInt;
//  PWord = ^Word;
//  PDWord = ^DWord;
  TColor = LongWord;
  PColor = ^TColor;
//  PHandle = ^THandle;
//  PLongWord = ^LongWord;
//  PLongInt = ^LongInt;
//  PSmallInt = ^SmallInt;

  //THandle = LongInt;
  TCursor = Byte;
  TPID0 = LongInt;

  //PTime1 = ^TTime1;
//  PBoolean = ^Boolean;

const
  CALISMA_FREKANSI      = 1000;     // 1000mhz - saniyede 1000 vuruş

type
  Sayi1 = Byte;
  ISayi1 = ShortInt;
  Sayi2 = Word;
  ISayi2 = SmallInt;
  ISayi4 = LongInt;
  Sayi4 = LongWord;
  Isaretci = Pointer;
  TISayi1 = ISayi1;             // 1 byte'lık işaretli sayı
  PISayi1 = ^ISayi1;            // 1 byte'lık işaretli sayıya işaretçi
  TSayi1 = Sayi1;               // 1 byte'lık işaretsiz sayı
  PSayi1 = ^Sayi1;              // 1 byte'lık işaretsiz sayıya işaretçi
  TISayi2 = ISayi2;             // 2 byte'lık işaretli sayı
  PISayi2 = ^ISayi2;            // 2 byte'lık işaretli sayıya işaretçi
  TSayi2 = Sayi2;               // 2 byte'lık işaretsiz sayı
  PSayi2 = ^Sayi2;              // 2 byte'lık işaretsiz sayıya işaretçi
  TISayi4 = ISayi4;             // 4 byte'lık işaretli sayı
  PISayi4 = ^ISayi4;            // 4 byte'lık işaretli sayıya işaretçi
  TSayi4 = Sayi4;               // 4 byte'lık işaretsiz sayı
  PSayi4 = ^Sayi4;              // 4 byte'lık işaretsiz sayıya işaretçi
  TKarakterKatari = ShortString;
  PKarakterKatari = ^ShortString;
  TRenk = Sayi4;
  PRenk = ^TRenk;
  TSaat = Sayi4;
  PSaat = ^TSaat;
//  HResult = ISayi4;
//  PChar = ^Char;
//  PByte = ^Byte;
//  PShortInt = ^ShortInt;
//  PWord = ^Word;
  TKimlik = TISayi4;
  PKimlik = ^TKimlik;
//  PSmallInt = ^SmallInt;
//  TDate = Sayi4;
//  PBoolean = ^Boolean;

{$i paylasim.inc}

// sistem dosya arama yapısı
type
  PDosyaArama = ^TDosyaArama;
  TDosyaArama = record
    DosyaAdi: string;                 // 8.3 dosya adı veya uzun dosya adı
    DosyaUzunlugu: TSayi4;
    Kimlik: TKimlik;                  // arama kimliği
    BaslangicKumeNo: TSayi4;          // geçici
    Ozellikler: TSayi1;
    OlusturmaSaati: TSayi4;
    OlusturmaTarihi: TSayi4;
    SonErisimTarihi: TSayi4;
    SonDegisimSaati: TSayi4;
    SonDegisimTarihi: TSayi4;
  end;

type
  PCizgiTipi = ^TCizgiTipi;
  TCizgiTipi = (ctDuz, ctNokta);

type
  PKonum = ^TKonum;
  TKonum = record
    Sol, Ust: TISayi4;
  end;

type
  PBoyut = ^TBoyut;
  TBoyut = record
    Genislik, Yukseklik: TISayi4;
  end;

type
  PNokta = ^TNokta;
  TNokta = record
    A1, B1: TISayi4;
  end;

type
  PYon = ^TYon;
  TYon = (yYatay, yDikey);

type
  PPencereTipi = ^TPencereTipi;
  TPencereTipi = (ptBasliksiz, ptIletisim, ptBoyutlanabilir);

  PPencereDurum = ^TPencereDurum;
  TPencereDurum = (pdNormal, pdKucultuldu, pdBuyutuldu);

type
  PPOlay = ^POlay;
  POlay = ^TOlay;
  TOlay = record
    Kimlik: TKimlik;
    Olay, Deger1, Deger2: TISayi4;
  end;

type
  PTSS = ^TTSS;
  TTSS = packed record
    OncekiTSS: TSayi2;
    AYRLD00: TSayi2;
    ESP0: TSayi4;
    SS0: TSayi2;
    AYRLD01: TSayi2;
    ESP1: TSayi4;
    SS1: TSayi2;
    AYRLD02: TSayi2;
    ESP2: TSayi4;
    SS2: TSayi2;
    AYRLD03: TSayi2;
    CR3: TSayi4;
    EIP: TSayi4;
    EFLAGS: TSayi4;
    EAX: TSayi4;
    ECX: TSayi4;
    EDX: TSayi4;
    EBX: TSayi4;
    ESP: TSayi4;
    EBP: TSayi4;
    ESI: TSayi4;
    EDI: TSayi4;
    ES: TSayi2;
    AYRLD04: TSayi2;
    CS: TSayi2;
    AYRLD05: TSayi2;
    SS: TSayi2;
    AYRLD06: TSayi2;
    DS: TSayi2;
    AYRLD07: TSayi2;
    FS: TSayi2;
    AYRLD08: TSayi2;
    GS: TSayi2;
    AYRLD09: TSayi2;
    LDT: TSayi2;
    AYRLD10: TSayi2;
    TrapBit: TSayi2;
    IOMap: TSayi2;
  end;    // 104 byte

type
  TFDAygitTipi = (fdaBelirsiz, fdaDisket, fdaDisk, fdaCDROM, fdaSATA);

const   // DST = dosya sistem tipi (FAT)
  DST_BELIRSIZ      = TSayi1($00);
  DST_FAT12         = TSayi1($01);
  DST_FAT16_1       = TSayi1($04);    // < 16MB
  DST_FAT16_2       = TSayi1($06);    // > 16MB
  DST_FAT32         = TSayi1($0B);
  DST_FAT32LBA      = TSayi1($0C);
  DST_ELR1          = TSayi1($40);

// fiziksel depolama nesnesi - program için
type
  PFDNesne3 = ^TFDNesne3;
  TFDNesne3 = packed record
    Kimlik: TKimlik;
    AygitTipi: TFDAygitTipi;
    AygitAdi: string[16];
    KafaSayisi: TSayi4;
    SilindirSayisi: TSayi4;
    IzBasinaSektorSayisi: TSayi4;
    ToplamSektorSayisi: TSayi4;
  end;
  
// mantıksal depolama nesnesi - program için
type
  PMDNesne3 = ^TMDNesne3;
  TMDNesne3 = packed record
    Kimlik: TKimlik;
    AygitTipi: TFDAygitTipi;
    AygitAdi: string[16];
    DST: TSayi4;                      // dosya sistem tipi
    BolumIlkSektor: TSayi4;
    BolumToplamSektor: TSayi4
  end;

type
  PMACAdres = ^TMACAdres;
  TMACAdres = array[0..5] of TSayi1;
  
  // sistemin her yerinde kodlama amacıyla kullanılacak
  PIP6Adres = ^TIP6Adres;
  TIP6Adres = array[0..15] of TSayi1;

  // SADECE ekrana değer basma amacıyla kullanılacak
  PIP6Adres2 = ^TIP6Adres2;
  TIP6Adres2 = array[0..7] of TSayi2;

  PIP4Adres = ^TIP4Adres;
  TIP4Adres = array[0..3] of TSayi1;

const
  IPAdres0: TIP4Adres = (0, 0, 0, 0);
  IPAdres255: TIP4Adres = (255, 255, 255, 255);
  MACAdres0: TMACAdres = (0, 0, 0, 0, 0, 0);
  MACAdres255: TMACAdres = (255, 255, 255, 255, 255, 255);

type
  // tutanak tipleri
  PTutanakTipi = ^TTutanakTipi;
  TTutanakTipi = (ttBilinmiyor, ttIP4, ttIP6, ttARP, ttTCP, ttUDP, ttICMP4, ttICMP6);
  
type
  TGorevDurum = (gdBos, gdOlusturuldu, gdCalisiyor, gdDurduruldu);

type
  // program için (API) görev yapısı
  PGorevKayit = ^TGorevKayit;
  TGorevKayit = record
    GorevDurum: TGorevDurum;            // görev durumu
    GorevKimlik: TKimlik;               // görev kimliği - sıra numarası
    GorevSayaci: TSayi4;                // görevin kaç kez çalıştığı
    BellekBaslangicAdresi: TSayi4;      // görevin yerleştirildiği bellek adresi
    BellekUzunlugu: TSayi4;             // görev bellek uzunluğu
    OlaySayisi: TSayi4;                 // görev için işlenmeyi bekleyen olay sayısı
    ProgramAdi: string;                 // program adı
  end;

type
  // program için (API) program yapısı
  PProgramKayit = ^TProgramKayit;
  TProgramKayit = record
    PencereKimlik: TKimlik;             // pencere kimliği
    GorevKimlik: TKimlik;               // görev kimliği
    PencereTipi: TPencereTipi;          // pencere tipi
    PencereDurum: TPencereDurum;        // pencere durumu
    ProgramAdi: string;                 // program adı
  end;

type
  PSistemBilgisi = ^TSistemBilgisi;
  TSistemBilgisi = record
    SistemAdi, DerlemeBilgisi,
    FPCMimari, FPCSurum: string;
    GrafikGenislik, GrafikYukseklik,
    GrafikBitSayisi: TSayi4;
  end;

type
  PIslemciBilgisi = ^TIslemciBilgisi;
  TIslemciBilgisi = record
    Satici: string;                   // cpu id = 0
    Ozellik1_EAX, Ozellik1_EDX,
    Ozellik1_ECX: TSayi4;             // cpu id = 1
  end;

type
  PPCIAygitBilgisi = ^TPCIAygitBilgisi;
  TPCIAygitBilgisi = packed record
    //sistem tarafından gelen bilgiler
    Yol: TSayi1;
    Aygit: TSayi1;
    Islev: TSayi1;
    AYRLD0: TSayi1;
    SaticiKimlik: TSayi2;
    AygitKimlik: TSayi2;
    SinifKod: TSayi4;
    //programcı tarafından gelen bilgiler
    Komut: TSayi2;
    Durum: TSayi2;
    RevizyonKimlik: TSayi1;
    OnbellekHatUzunluk: TSayi1;
    GecikmeSuresi: TSayi1;
    BaslikTip: TSayi1;
    BIST: TSayi1;
    TemelAdres: array[0..5] of TSayi4;
    KartYolCISIsaretci: TSayi4;
    AltSistemSaticiKimlik: TSayi2;
    AltSistemKimlik: TSayi2;
    GenisletilmisROMTemelAdres: TSayi4;
    KesmeNo: TSayi1;
    KesmePin: TSayi1;
    EnDusukImtiyaz: TSayi1;
    AzamiGecikme: TSayi1;
  end;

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
  PARPKayit = ^TARPKayit;
  TARPKayit = packed record
    IPAdres: TIP4Adres;
    MACAdres: TMACAdres;
    YasamSuresi: TISayi2;
  end;

type
  PAgBilgisi3 = ^TAgBilgisi3;
  TAgBilgisi3 = record
    MACAdres: TMACAdres;
    IP6Adres: TIP6Adres;
    IP4Adres, AltAgMaskesi, AgGecitAdresi,
    DHCPSunucusu, DNSSunucusu: TIP4Adres;
    IPKiraSuresi: TSayi4;     // saniye cinsinden
    GelenByte, GidenByte: TSayi4;    
  end;

type
  TDNSDurum = (ddOlusturuldu, ddHazir, ddSorgulaniyor, ddSorgulandi);

type
  PDNSPaket = ^TDNSPaket;
  TDNSPaket = packed record
  	Tanimlayici,
    Bayrak,
    SorguSayisi,
    YanitSayisi,
    YetkiSayisi,
    DigerSayisi: TSayi2;
    Veriler: Isaretci;
  end;

type
  PHiza = ^THiza;
  THiza = (hzYok, hzUst, hzSag, hzAlt, hzSol, hzTum);
  THizalar = set of THiza;

type
  PSecimDurumu = ^TSecimDurumu;
  TSecimDurumu = (sdNormal, sdSecili);

function Trim(const S: string): string;
function IntToStr(ADeger: TISayi4): string;
function StrToInt(const s: string): TISayi4;
function HexToStr(Val: LongInt; WritePrefix: LongBool; DivNum: LongInt): string;
function TimeToStr(Buffer: array of Byte): string;
function Saat2KK(ADeger: TSayi4): string;
function DateToStr(Buffer: array of Word; GunAdiEkle: Boolean): string;
function Tarih2KK(ADeger: TSayi4): string;
function IntToHex(Deger: QWord; Basamak: TSayi1): string;
function StrToHex(Val: string): LongWord;
function UpperCase(s: string): string;
procedure Tasi2(AKaynak, AHedef: Isaretci; AUzunluk: TSayi4);
function ntohs(ADeger: TSayi2): TSayi2;
function ntohs(ADeger: TSayi4): TSayi4;
function htons(ADeger: TSayi2): TSayi2;
function htons(ADeger: TSayi4): TSayi4;
function StrToIP(AIPAdres: string): TIP4Adres;
function IPAdresiGecerliMi(AIPAdresi: string): Boolean;
function IP_KarakterKatari4(AIPAdres: TIP4Adres): string;
function IP_KarakterKatari6(AIPAdres: TIP6Adres2): string;
function MAC_KarakterKatari(AMACAdres: TMACAdres): string;
procedure StrPasEx(Src, Dest: Pointer);
function StrPasEx(ASrc: PChar): string;
function IPKarsilastir(IP1, IP2: TIP4Adres): Boolean;
function ParamCount: LongInt;
function ParamStr(Index: LongInt): string;
function ParamStr1(Index: LongInt): string;

implementation

const
  SayiSistemi16: PChar = ('0123456789ABCDEF');

{$asmmode intel}

{TODO - lazarus'tan buraya eklendi. lazarus birimi eklenince kaldırılacak }
function Trim(const S: string): string;
var
  Ofs, Len: sizeint;
begin
  len := Length(S);
  while (Len>0) and (S[Len]<=' ') do
   dec(Len);
  Ofs := 1;
  while (Ofs<=Len) and (S[Ofs]<=' ') do
    Inc(Ofs);
  result := Copy(S, Ofs, 1 + Len - Ofs);
end;

procedure MoveEx(Src, Dest: Pointer; Size: LongInt); assembler;
asm

  pushad
  mov esi,Src
  mov edi,Dest
  mov ecx,Size
  cld
  rep movsb
  popad
end;
{$asmmode att}

{==============================================================================
  10lu sayı sistem sayı değerini karakter katarına dönüştürür
 ==============================================================================}
function IntToStr(ADeger: TISayi4): string;
var
  _Bellek: array[0..11] of Char;
  _Negatif: Boolean;
  _HaneSayisi: TISayi4;
  _Deger: TISayi4;
	_p: PChar;
begin

  // 32 bit maximum sayı = 4294967295 - on hane

  // hane sayısını sıfırla
  _HaneSayisi := 0;

  // değerlerin yerleştirileceği belleğin en son kısmına konumlan
  _p := @_Bellek[11];

  // sayısal değer negatif mi ? pozitif mi ?
	if (ADeger < 0) then
	begin

		_Deger := -ADeger;
		_Negatif := True;
	end
	else
	begin

		_Deger := ADeger;
		_Negatif := False;
	end;

  // sayısal değeri çevir
	repeat

		_p^ := Char((_Deger mod 10) + Byte('0'));
		_Deger := _Deger div 10;
    Inc(_HaneSayisi);
		Dec(_p);
	until (_Deger = 0);

  // sayısal değer negatif ise - işaretini de ekle
	if(_Negatif) then
	begin

		PChar(_p)^ := '-';
    Inc(_HaneSayisi);
	end;

  // değeri hedef bölgeye kopyala
  Tasi2(@_Bellek[11 - _HaneSayisi + 1], @Result[1], _HaneSayisi);
  SetLength(Result, _HaneSayisi);
end;

function StrToInt(const s: string): TISayi4;
var
  Basl, i: TISayi4;
  Negatif: Boolean;
begin

  Result := 0;

  if(Length(s) = 0) then Exit;

  i := 1;
  Negatif := False;

  if(s[1] = '-') then
  begin

    Negatif := True;
    Inc(i);
  end
  else if(s[1] = '+') then
    Inc(i);

  if(i > Length(s)) then Exit;

  Basl := i;

  while (i <= Length(s)) do
  begin

    if(S[i] < '0') or (s[i] > '9') then Exit;

    Result := (Result * 10) + (Ord(s[i]) - Ord('0'));
    Inc(i);
  end;

  if(Negatif) then Result := -Result;
end;

{==============================================================================
  saat değerini string değere dönüştürür
 ==============================================================================}
function TimeToStr(Buffer: array of Byte): string;
begin

  // array[0] = saat
  // array[1] = dakika
  // array[2] = saniye
  SetLength(Result, 8);

  // saat değerini string'e çevir
  if(Buffer[0] > 9) then
    Result := IntToStr(Buffer[0])
  else Result := '0' + IntToStr(Buffer[0]);
  Result += ':';

  // dakika değerini string'e çevir
  if(Buffer[1] > 9) then
    Result += IntToStr(Buffer[1])
  else Result += '0' + IntToStr(Buffer[1]);
  Result += ':';

  // saniye değerini string'e çevir
  if(Buffer[2] > 9) then
    Result += IntToStr(Buffer[2])
  else Result += '0' + IntToStr(Buffer[2]);
end;

{==============================================================================
  dosya saat değerini karakter katarına çevirir
 ==============================================================================}
function Saat2KK(ADeger: TSayi4): string;
var
  s: string;
begin

  SetLength(Result, 8);

  // saat değerini karakter katarına çevir
  s := IntToStr(ADeger and $FF);
  if(Length(s) = 1) then
    Result := '0' + s
  else Result := s;

  // dakika değerini karakter katarına çevir
  s := IntToStr((ADeger shr 8) and $FF);
  if(Length(s) = 1) then
    Result += ':0' + s
  else Result += ':' + s;

  // saniye değerini karakter katarına çevir
  s := IntToStr((ADeger shr 16) and $FF);
  if(Length(s) = 1) then
    Result += ':0' + s
  else Result += ':' + s;

  // bilgi: salise değeri sonuç değerine eklenmiyor - eklenebilir
end;

{==============================================================================
  tarih değerini string değere dönüştürür
 ==============================================================================}
function DateToStr(Buffer: array of Word; GunAdiEkle: Boolean): string;
const
  Gunler: array[0..6] of string = ('Pz', 'Pt', 'Sa', 'Ça', 'Pe', 'Cu', 'Ct');
begin

  // array[0] = gün
  // array[1] = ay
  // array[2] = yıl
  // array[3] = haftanın günü
  if(GunAdiEkle) then
    SetLength(Result, 13)
  else SetLength(Result, 10);

  // gün değerini string'e çevir
  if(Buffer[0] > 9) then
    Result := IntToStr(Buffer[0])
  else Result := '0' + IntToStr(Buffer[0]);
  Result += '.';

  // ay değerini string'e çevir
  if(Buffer[1] > 9) then
    Result += IntToStr(Buffer[1])
  else Result += '0' + IntToStr(Buffer[1]);

  if(GunAdiEkle) then
  begin

    Result += '.';
    Result += IntToStr(Buffer[2]) + ' ';
    Result += Gunler[Buffer[3]];
  end
  else
  begin

    Result += '.';
    Result += IntToStr(Buffer[2]);
  end;
end;

{==============================================================================
  dosya tarih değerini karakter katarına çevirir
 ==============================================================================}
function Tarih2KK(ADeger: TSayi4): string;
var
  s: string;
begin

  SetLength(Result, 10);

  // gün değerini karakter katarına çevir
  s := IntToStr(ADeger and $FF);
  if(Length(s) = 1) then
    Result := '0' + s
  else Result := s;

  // ay değerini karakter katarına çevir
  s := IntToStr((ADeger shr 8) and $FF);
  if(Length(s) = 1) then
    Result += '.0' + s
  else Result += '.' + s;

  // yıl değerini karakter katarına çevir
  Result += '.' + IntToStr((ADeger shr 16) and $FFFF);
end;

function IntToHex(Deger: QWord; Basamak: TSayi1): string;
const
  HexKarakterler: array[0..15] of Char = '0123456789ABCDEF';
var
  i: TSayi4;
begin

  SetLength(Result, Basamak);

  for i := Basamak downto 1 do
  begin

    Result[i] := HexKarakterler[Deger and $0F];
    Deger := Deger shr 4;
  end;
end;

{==============================================================================
  hexadesimal sayı değerini string değere dönüştürür
 ==============================================================================}
function HexToStr(Val: LongInt; WritePrefix: LongBool; DivNum: LongInt): string;
var
  i: Byte;
  p: PChar;
begin

  p := @Result;

  // eğer ön ek varsa ekle ve yerleştirilecek sayısal değerin
  // en sonuna konumlan
  if(WritePrefix) then
  begin

    SetLength(Result, DivNum + 2);
    p[1] := '0';
    p[2] := 'x';
    Inc(p, DivNum + 2);
  end
  else
  begin

    SetLength(Result, DivNum);
    Inc(p, DivNum);
  end;

  // sayısal değeri sondan başa doğru belleğe yerleştir
  for i := 0 to DivNum - 1 do
  begin

    p^ := SayiSistemi16[(Val shr (i * 4) and $F)];
    Dec(p);
  end;
end;

{==============================================================================
  string değeri hexadesimal sayı değerine dönüştürür
 ==============================================================================}
function StrToHex(Val: string): LongWord;
var
  i: LongInt;
  s: string;
begin

  Result := 0;
  if(Length(Val) > 0) then
  begin

    s := UpperCase(Val);
    for i := 1 to Length(s) do
    begin

      Result := Result shl 4;
      case s[i] of
        '0'..'9': begin Result := Result + Ord(s[i]) - 48 end;
        'A'..'F': begin Result := Result + Ord(s[i]) - 55 end;
      end;
    end;
  end;
end;

{==============================================================================
  string değeri büyük harfe çevirir
 ==============================================================================}
function UpperCase(s: string): string;
var
  i: Integer;
  C: Char;
begin

  if(Length(s) > 0) then
  begin

    Result := '';
    for i := 1 to Length(s) do
    begin

      C := s[i];
    	if(C in [#97..#122]) then
        Result := Result + Char(Byte(C) - 32)
      else Result := Result + C;
    end;
  end else Result := '';
end;

{$asmmode intel}
procedure Tasi2(AKaynak, AHedef: Isaretci; AUzunluk: TSayi4); assembler;
asm
  pushad
  mov esi,AKaynak
  mov edi,AHedef
  mov ecx,AUzunluk
  cld
  rep movsb
  popad
end;

// big endian -> little endian çevrimi

// network sıralı değeri host sıralı değere çevirir (örnek: $1234 -> $3412)
function ntohs(ADeger: TSayi2): TSayi2;
begin

  Result := SwapEndian(ADeger);
end;

// network sıralı değeri host sıralı değere çevirir (örnek: $12345678 -> $56781234)
function ntohs(ADeger: TSayi4): TSayi4;
begin

  Result := SwapEndian(ADeger);
end;

// host sıralı değeri network sıralı değere çevirir (örnek: $1234 -> $3412)
function htons(ADeger: TSayi2): TSayi2;
begin

  Result := SwapEndian(ADeger);
end;

// host sıralı değeri network sıralı değere çevirir (örnek: $12345678 -> $56781234)
function htons(ADeger: TSayi4): TSayi4;
begin

  Result := SwapEndian(ADeger);
end;

{==============================================================================
  IP v4 adresini karakter katarına dönüştürür
 ==============================================================================}
function IP_KarakterKatari4(AIPAdres: TIP4Adres): string;
var
  Toplam, i: TSayi4;
  Deger: string[3];
begin

  Toplam := 0;
  Result := '';

  // ip adresini çevir
  for i := 0 to 3 do
  begin

    Deger := IntToStr(AIPAdres[i]);
    Toplam := Toplam + Length(Deger);
    Result := Result + Deger;

    if(i < 3) then
    begin

      Result := Result + '.'
    end;
  end;

  SetLength(Result, Toplam + 3);  // + 3 = sayı aralardaki her nokta
end;

{==============================================================================
  IP v6 adresini karakter katarına dönüştürür
 ==============================================================================}
function IP_KarakterKatari6(AIPAdres: TIP6Adres2): string;
var
  i: TSayi4;
  Deger: string[4];
begin

  Result := '';

  // ip adresini çevir
  for i := 0 to 7 do
  begin

    Deger := HexStr(ntohs(AIPAdres[i]), 4);
    Result := Result + Deger;

    if(i < 7) then Result := Result + ':'
  end;

  SetLength(Result, 39);
end;

{==============================================================================
  karakter katar değerini IP adres değerine dönüştürür
 ==============================================================================}
function StrToIP(AIPAdres: string): TIP4Adres;
var
  IPAdres, s: string;
  NoktaSayisi, SiraNo,
  Sonuc, i: TSayi1;
  s2: TSayi2;
  Deger: Char;
label
  Hata;
begin

  // ip adresinin sağ / sol taraflarındaki boşlukları yok et
  IPAdres := Trim(AIPAdres);
  NoktaSayisi := 0;
  SiraNo := 0;
  s := '';

  // ip adresini çevir
  for i := 1 to Length(IPAdres) do
  begin

    Deger := IPAdres[i];
    if(Deger = '.') then
    begin

      Inc(NoktaSayisi);

      // 2 nokta arasında rakam yoksa çık
      if(Length(s) = 0) then Goto Hata;

      Val(s, s2, Sonuc);
      if(s2 > 255) then Goto Hata;

      Result[SiraNo] := s2;

      s := '';
      Inc(SiraNo);
    end
    else
    begin

      if(Deger in ['0'..'9']) then
        s += IPAdres[i]
      else Goto Hata;
    end;
  end;

  Val(s, s2, Sonuc);
  if(s2 > 255) then Goto Hata;

  Result[SiraNo] := s2;

  if(NoktaSayisi <> 3) then Goto Hata;
  Exit;

Hata:
  Result := IPAdres0;
end;

{==============================================================================
  IP adresinin geçerli bir ip adresi olup olmadığını kontrol eder
 ==============================================================================}
function IPAdresiGecerliMi(AIPAdresi: string): Boolean;
var
  IPAdres: TIP4Adres;
begin

  IPAdres := StrToIP(AIPAdresi);
  Result := not(IPKarsilastir(IPAdres, IPAdres0));
end;

{==============================================================================
  MAC adresini karakter katarına dönüştürür
 ==============================================================================}
function MAC_KarakterKatari(AMACAdres: TMACAdres): string;
var
  Deger, i: TSayi4;
begin

  Result := '';

  // mac adresini çevir
  for i := 0 to 5 do
  begin

    Deger := AMACAdres[i];
    Result := Result + SayiSistemi16[((Deger shr 4) and $F)];
    Result := Result + SayiSistemi16[Deger and $F];
    if(i < 5) then
    begin

      Result := Result + Char('-');
    end;
  end;

  SetLength(Result, 17);
end;

function IPKarsilastir(IP1, IP2: TIP4Adres): Boolean;
var
  i: TISayi4;
begin

  Result := False;

  for i := 0 to 3 do if(IP1[i] <> IP2[i]) then Exit;

  Result := True;
end;

function ParamCount: LongInt;
begin

  Result := PLongWord(32 + 0)^;
end;

function ParamStr(Index: LongInt): string;
var
  i, j: LongInt;
  p: PChar;
begin

  i := ParamCount;

  Result := '';
  if(Index < 0) or (Index > i) then Exit;

  if(Index = 0) then
  begin

    Result := StrPasEx(Pointer(4));
    //Exit;
  end;

  {j := 0;
  p := PChar(4);

  while not(Index = j) do
  begin

    while (p^ <> #0) do begin Inc(p); end;

    Inc(p);
    Inc(j);
  end;

  Result := StrPasEx(p);}
end;

function ParamStr1(Index: LongInt): string;
var
  i, j: LongInt;
  p: PChar;
begin

  i := ParamCount;

  Result := '';
  if(Index < 0) or (Index > i) then Exit;

  if(Index = 0) then
  begin

    Result := StrPasEx(PChar(32 + 4));
    Exit;
  end;

  j := 0;
  p := PChar(32 + 4);

  while not(Index = j) do
  begin

    while (p^ <> #0) do begin Inc(p); end;

    Inc(p);
    Inc(j);
  end;

  Result := StrPasEx(p);
end;

procedure StrPasEx(Src, Dest: Pointer);
var
  p, p2: PChar;
  i: Byte;
begin

  i := 0;
  p := Src;
  p2 := PChar(Dest);
  while (p^ <> #0) do
  begin

    Inc(i);
    p2^ := p^;
    Inc(p);
    Inc(p2);
  end;
  PByte(Dest)^ := i;
end;

function StrPasEx(ASrc: PChar): string;
var
  Src, Dest: PChar;
  i: Byte;
begin

  i := 0;
  Src := ASrc;
  Dest := @Result[1];

  while (Src^ <> #0) do
  begin

    Dest^ := Src^;
    Inc(Src);
    Inc(Dest);
    Inc(i);
  end;
  SetLength(Result, i);
end;

end.
