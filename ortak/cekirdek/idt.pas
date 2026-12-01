{==============================================================================

  Kodlayan: Fatih KILIÇ
  Telif Bilgisi: haklar.txt dosyasýna bakýnýz

  Dosya Adý: idt.pas
  Dosya Ýþlevi: kesme servis rutinlerini (isr) içerir

  Güncelleme Tarihi: 27/11/2026

 ==============================================================================}
{$mode objfpc}
{$asmmode intel}
unit idt;
 
interface

uses paylasim;

type
  PIDTYazmac = ^TIDTYazmac;
  TIDTYazmac = packed record
    Uzunluk: TSayi2;
    Baslangic: TSayi4;
  end;

const
  USTSINIR_IDT = $35;

type
  PYazmaclar1 = ^TYazmaclar1;
  TYazmaclar1 = packed record
    DS, ES, SS, FS, GS,
    EDI, ESI, EBP, ESP, EBX, EDX, ECX, EAX: TSayi4;
    ISRNo, HataKodu, EIP, CS, EFLAGS, OrjESP: TSayi4;
  end;

type
  PYazmaclar2 = ^TYazmaclar2;
  TYazmaclar2 = packed record
    DS, ES, SS, FS, GS,
    EDI, ESI, EBP, ESP, EBX, EDX, ECX, EAX: TSayi4;
    ISRNo, EIP, CS, EFLAGS, OrjESP: TSayi4;
  end;

type
  PIDTGirdisi = ^TIDTGirdisi;
  TIDTGirdisi = packed record
    BaslangicAdresi00_15: TSayi2;
    Secici: TSayi2;
    Sifir: TSayi1;
    Bayrak: TSayi1;
    BaslangicAdresi16_31: TSayi2;
  end;

var
  IDTYazmac: TIDTYazmac;
  IDTGirdiListesi: array[0..$34] of TIDTGirdisi;

procedure Yukle;
procedure KesmeGirisiBelirle(AGirdiNo: TSayi4; ABaslangicAdresi: Isaretci;
  ASecici: TSayi2; ABayrak: TSayi1);
procedure KesmeIslevi00;
procedure KesmeIslevi01;
procedure KesmeIslevi02;
procedure KesmeIslevi03;
procedure KesmeIslevi04;
procedure KesmeIslevi05;
procedure KesmeIslevi06;
procedure KesmeIslevi07;
procedure KesmeIslevi08;
procedure KesmeIslevi09;
procedure KesmeIslevi0A;
procedure KesmeIslevi0B;
procedure KesmeIslevi0C;
procedure KesmeIslevi0D;
procedure KesmeIslevi0E;
procedure KesmeIslevi0F;
procedure KesmeIslevi10;
procedure KesmeIslevi11;
procedure KesmeIslevi12;
procedure KesmeIslevi13;
procedure KesmeIslevi14;
procedure KesmeIslevi15;
procedure KesmeIslevi16;
procedure KesmeIslevi17;
procedure KesmeIslevi18;
procedure KesmeIslevi19;
procedure KesmeIslevi1A;
procedure KesmeIslevi1B;
procedure KesmeIslevi1C;
procedure KesmeIslevi1D;
procedure KesmeIslevi1E;
procedure KesmeIslevi1F;
procedure KesmeIslevi30;
procedure KesmeIslevi31;
procedure KesmeIslevi32;
procedure KesmeIslevi33;
procedure YazmaclariKaydet1;
procedure YazmaclariKaydet2;
procedure YazmacGoruntule1(AYazmaclar1: PYazmaclar1);
procedure YazmacGoruntule2(AYazmaclar2: PYazmaclar2);

implementation

uses pic, kesme34, gorev, sistemmesaj;

{==============================================================================
  kesme giriþlerini belirler ve IDTYazmac'ý yükler
 ==============================================================================}
procedure Yukle;
begin

  // IDTYazmac yazmacýnýn limit ve ilk giriþ noktasýný belirle
  IDTYazmac.Uzunluk := (SizeOf(TIDTGirdisi) * USTSINIR_IDT) - 1;    // uzunluk = uzunluk - 1
  IDTYazmac.Baslangic := TSayi4(@IDTGirdiListesi);                  // baþlangýç adresi (32 bit)

  // istisnalar - exceptions
  // %10001110 = 1 = mevcut, 00 = DPL0, 0, 1 = 32 bit kod, 110 - kesme kapýsý
  KesmeGirisiBelirle($00, @KesmeIslevi00, SECICI_SISTEM_KOD * 8, %10001110);
  KesmeGirisiBelirle($01, @KesmeIslevi01, SECICI_SISTEM_KOD * 8, %10001110);
  KesmeGirisiBelirle($02, @KesmeIslevi02, SECICI_SISTEM_KOD * 8, %10001110);
  KesmeGirisiBelirle($03, @KesmeIslevi03, SECICI_SISTEM_KOD * 8, %10001110);
  KesmeGirisiBelirle($04, @KesmeIslevi04, SECICI_SISTEM_KOD * 8, %10001110);
  KesmeGirisiBelirle($05, @KesmeIslevi05, SECICI_SISTEM_KOD * 8, %10001110);
  KesmeGirisiBelirle($06, @KesmeIslevi06, SECICI_SISTEM_KOD * 8, %10001110);
  KesmeGirisiBelirle($07, @KesmeIslevi07, SECICI_SISTEM_KOD * 8, %10001110);
  KesmeGirisiBelirle($08, @KesmeIslevi08, SECICI_SISTEM_KOD * 8, %10001110);
  KesmeGirisiBelirle($09, @KesmeIslevi09, SECICI_SISTEM_KOD * 8, %10001110);
  KesmeGirisiBelirle($0A, @KesmeIslevi0A, SECICI_SISTEM_KOD * 8, %10001110);
  KesmeGirisiBelirle($0B, @KesmeIslevi0B, SECICI_SISTEM_KOD * 8, %10001110);
  KesmeGirisiBelirle($0C, @KesmeIslevi0C, SECICI_SISTEM_KOD * 8, %10001110);
  KesmeGirisiBelirle($0D, @KesmeIslevi0D, SECICI_SISTEM_KOD * 8, %10001110);
  KesmeGirisiBelirle($0E, @KesmeIslevi0E, SECICI_SISTEM_KOD * 8, %10001110);
  KesmeGirisiBelirle($0F, @KesmeIslevi0F, SECICI_SISTEM_KOD * 8, %10001110);
  KesmeGirisiBelirle($10, @KesmeIslevi10, SECICI_SISTEM_KOD * 8, %10001110);
  KesmeGirisiBelirle($11, @KesmeIslevi11, SECICI_SISTEM_KOD * 8, %10001110);
  KesmeGirisiBelirle($12, @KesmeIslevi12, SECICI_SISTEM_KOD * 8, %10001110);
  KesmeGirisiBelirle($13, @KesmeIslevi13, SECICI_SISTEM_KOD * 8, %10001110);
  KesmeGirisiBelirle($14, @KesmeIslevi14, SECICI_SISTEM_KOD * 8, %10001110);
  KesmeGirisiBelirle($15, @KesmeIslevi15, SECICI_SISTEM_KOD * 8, %10001110);
  KesmeGirisiBelirle($16, @KesmeIslevi16, SECICI_SISTEM_KOD * 8, %10001110);
  KesmeGirisiBelirle($17, @KesmeIslevi17, SECICI_SISTEM_KOD * 8, %10001110);
  KesmeGirisiBelirle($18, @KesmeIslevi18, SECICI_SISTEM_KOD * 8, %10001110);
  KesmeGirisiBelirle($19, @KesmeIslevi19, SECICI_SISTEM_KOD * 8, %10001110);
  KesmeGirisiBelirle($1A, @KesmeIslevi1A, SECICI_SISTEM_KOD * 8, %10001110);
  KesmeGirisiBelirle($1B, @KesmeIslevi1B, SECICI_SISTEM_KOD * 8, %10001110);
  KesmeGirisiBelirle($1C, @KesmeIslevi1C, SECICI_SISTEM_KOD * 8, %10001110);
  KesmeGirisiBelirle($1D, @KesmeIslevi1D, SECICI_SISTEM_KOD * 8, %10001110);
  KesmeGirisiBelirle($1E, @KesmeIslevi1E, SECICI_SISTEM_KOD * 8, %10001110);
  KesmeGirisiBelirle($1F, @KesmeIslevi1F, SECICI_SISTEM_KOD * 8, %10001110);

  // yazýlým kesmeleri
  KesmeGirisiBelirle($30, @KesmeIslevi30, SECICI_SISTEM_KOD * 8, %10001110);
  KesmeGirisiBelirle($31, @KesmeIslevi31, SECICI_SISTEM_KOD * 8, %10001110);
  KesmeGirisiBelirle($32, @KesmeIslevi32, SECICI_SISTEM_KOD * 8, %10001110);
  KesmeGirisiBelirle($33, @KesmeIslevi33, SECICI_SISTEM_KOD * 8, %10001110);

  // sistem ana kesmesi
  // %11101110 = 1 = mevcut, 11 = DPL3, 0, 1 = 32 bit kod, 110 - kesme kapýsý
  KesmeGirisiBelirle($34, @Kesme34CagriIslevleri, SECICI_SISTEM_KOD * 8, %11101110);

  // IDTYazmac'ý yükle
  asm
    lidt  [IDTYazmac]
  end;
end;

{==============================================================================
  IDT giriþ noktalarýný belirler
 ==============================================================================}
procedure KesmeGirisiBelirle(AGirdiNo: TSayi4; ABaslangicAdresi: Isaretci;
  ASecici: TSayi2; ABayrak: TSayi1);
var
  BaslangicAdresi: TSayi4;
begin
{
      +-----------------------------------------------------+
      |31                    16|15                        00|  bit deðerleri 00-31
      +------------------------+----------------------------+
      |   Seçici (selector)    | BaslangicAdresi 15..00     |
      +------------------------+----------------------------+

      +------------------------------+---------+------+-----+
      |63                          48|47     43|    37|   32|
      +------------------------------+-+-+-+-+-+------+-----+
      |       Baþlangýç: 31-16       |P|DPL|0|D|110000|     |  bit deðerleri 32-63
      +------------------------------+-+-+-+-+|+------+--|--+
                        D = 1 = 32 bit kod  <-+          +-> kullanýlmýyor
}

  BaslangicAdresi := TSayi4(ABaslangicAdresi);

  // temel bellek adresi (ABaslangicAdresi) - IDT: 15..00
  IDTGirdiListesi[AGirdiNo].BaslangicAdresi00_15 := (BaslangicAdresi and $FFFF);

  // temel bellek adresi (ABaslangicAdresi) - IDT: 63..48
  IDTGirdiListesi[AGirdiNo].BaslangicAdresi16_31 := (BaslangicAdresi shr 16) and $FFFF;

  // seçici - IDT: 31..16
  IDTGirdiListesi[AGirdiNo].Secici := ASecici;

  // 000 kullanýlmýyor - IDT: 39..32
  IDTGirdiListesi[AGirdiNo].Sifir := 0;

  // P, DPL, S, TYPE - IDT: 47..40
  IDTGirdiListesi[AGirdiNo].Bayrak := ABayrak;
end;

{==============================================================================
  içsel kesmeler (exceptions) - int00..int1F
 ==============================================================================}

{==============================================================================
  sýfýra bölme hatasý - hata kodu döndürmez
 ==============================================================================}
procedure KesmeIslevi00; nostackframe; assembler;
asm

  // tüm kesmeleri durdur
  cli

  // hata kodu
  push  DWORD $00

  // tüm yazmaçlarý kaydet
  call  YazmaclariKaydet2
end;

{==============================================================================
  KesmeIslevi01 - hata kodu döndürmez
 ==============================================================================}
procedure KesmeIslevi01; nostackframe; assembler;
asm

  // tüm kesmeleri durdur
  cli

  // hata kodu
  push  DWORD $01

  // tüm yazmaçlarý kaydet
  call  YazmaclariKaydet2
end;

{==============================================================================
  KesmeIslevi02 - hata kodu döndürmez
 ==============================================================================}
procedure KesmeIslevi02; nostackframe; assembler;
asm

  // tüm kesmeleri durdur
  cli

  // hata kodu
  push  DWORD $02

  // tüm yazmaçlarý kaydet
  call  YazmaclariKaydet2
end;

{==============================================================================
  KesmeIslevi03 - hata kodu döndürmez
 ==============================================================================}
procedure KesmeIslevi03; nostackframe; assembler;
asm

  // tüm kesmeleri durdur
  cli

  // hata kodu
  push  DWORD $03

  // tüm yazmaçlarý kaydet
  call  YazmaclariKaydet2
end;

{==============================================================================
  KesmeIslevi04 - hata kodu döndürmez
 ==============================================================================}
procedure KesmeIslevi04; nostackframe; assembler;
asm

  // tüm kesmeleri durdur
  cli

  // hata kodu
  push  DWORD $04

  // tüm yazmaçlarý kaydet
  call  YazmaclariKaydet2
end;

{==============================================================================
  KesmeIslevi05 - hata kodu döndürmez
 ==============================================================================}
procedure KesmeIslevi05; nostackframe; assembler;
asm

  // tüm kesmeleri durdur
  cli

  // hata kodu
  push  DWORD $05

  // tüm yazmaçlarý kaydet
  call  YazmaclariKaydet2
end;

{==============================================================================
  KesmeIslevi06 - hata kodu döndürmez
 ==============================================================================}
procedure KesmeIslevi06; nostackframe; assembler;
asm

  // tüm kesmeleri durdur
  cli

  // hata kodu
  push  DWORD $06

  // tüm yazmaçlarý kaydet
  call  YazmaclariKaydet2
end;

{==============================================================================
  KesmeIslevi07 - hata kodu döndürmez
 ==============================================================================}
procedure KesmeIslevi07; nostackframe; assembler;
asm

  cli
  pushad
  pushfd
  xor   eax,eax
  mov   ax,ds
  push  eax
  mov   ax,SECICI_SISTEM_VERI * 8
  mov   ds,ax
  mov   es,ax

  //mov eax,esp
  //call  YazmacGoruntuleHY

  { TODO : yapýlandýrýlacak }
  clts

  pop   eax
  mov   ds,ax
  mov   es,ax
  popfd
  popad
  sti
  iretd
end;

{==============================================================================
  KesmeIslevi08 - hata kodu döndürür (0)
 ==============================================================================}
procedure KesmeIslevi08; nostackframe; assembler;
asm

  // tüm kesmeleri durdur
  cli

  // hata kodu
  push  DWORD $08

  // tüm yazmaçlarý kaydet
  call  YazmaclariKaydet1
end;

{==============================================================================
  KesmeIslevi09 - hata kodu döndürmez
 ==============================================================================}
procedure KesmeIslevi09; nostackframe; assembler;
asm

  // tüm kesmeleri durdur
  cli

  // hata kodu
  push  DWORD $09

  // tüm yazmaçlarý kaydet
  call  YazmaclariKaydet2
end;

{==============================================================================
  KesmeIslevi0A - Invalid TSS - hata kodu döndürür
 ==============================================================================}
procedure KesmeIslevi0A; nostackframe; assembler;
asm

  // tüm kesmeleri durdur
  cli

  // hata kodu
  push  DWORD $0A

  // tüm yazmaçlarý kaydet
  call  YazmaclariKaydet1
end;

{==============================================================================
  KesmeIslevi0B - hata kodu döndürür
 ==============================================================================}
procedure KesmeIslevi0B; nostackframe; assembler;
asm

  // tüm kesmeleri durdur
  cli

  // hata kodu
  push  DWORD $0B

  // tüm yazmaçlarý kaydet
  call  YazmaclariKaydet1
end;

{==============================================================================
  KesmeIslevi0C - Stack Exception - hata kodu döndürür
 ==============================================================================}
procedure KesmeIslevi0C; nostackframe; assembler;
asm

  // tüm kesmeleri durdur
  cli

  // hata kodu
  push  DWORD $0C

  // tüm yazmaçlarý kaydet
  call  YazmaclariKaydet1
end;

{==============================================================================
  genel koruma hatasý - hata kodu döndürür
 ==============================================================================}
procedure KesmeIslevi0D; nostackframe; assembler;
asm

  // tüm kesmeleri durdur
  cli

  // hata kodu
  push  DWORD $0D

  // tüm yazmaçlarý kaydet
  call  YazmaclariKaydet1
end;

{==============================================================================
  KesmeIslevi0E - hata kodu döndürür
 ==============================================================================}
procedure KesmeIslevi0E; nostackframe; assembler;
asm

  // tüm kesmeleri durdur
  cli

  // hata kodu
  push  DWORD $0E

  // tüm yazmaçlarý kaydet
  call  YazmaclariKaydet1
end;

{==============================================================================
  KesmeIslevi0F - hata kodu döndürmez
 ==============================================================================}
procedure KesmeIslevi0F; nostackframe; assembler;
asm

  // tüm kesmeleri durdur
  cli

  // hata kodu
  push  DWORD $0F

  // tüm yazmaçlarý kaydet
  call  YazmaclariKaydet2
end;

{==============================================================================
  KesmeIslevi10 - hata kodu döndürmez
 ==============================================================================}
procedure KesmeIslevi10; nostackframe; assembler;
asm

  // tüm kesmeleri durdur
  cli

  // hata kodu
  push  DWORD $10

  // tüm yazmaçlarý kaydet
  call  YazmaclariKaydet2
end;

{==============================================================================
  KesmeIslevi11 - hata kodu döndürür
 ==============================================================================}
procedure KesmeIslevi11; nostackframe; assembler;
asm

  // tüm kesmeleri durdur
  cli

  // hata kodu
  push  DWORD $11

  // tüm yazmaçlarý kaydet
  call  YazmaclariKaydet1
end;

{==============================================================================
  KesmeIslevi12 - hata kodu döndürmez
 ==============================================================================}
procedure KesmeIslevi12; nostackframe; assembler;
asm

  // tüm kesmeleri durdur
  cli

  // hata kodu
  push  DWORD $12

  // tüm yazmaçlarý kaydet
  call  YazmaclariKaydet2
end;

{==============================================================================
  KesmeIslevi13 - hata kodu döndürmez
 ==============================================================================}
procedure KesmeIslevi13; nostackframe; assembler;
asm

  // tüm kesmeleri durdur
  cli

  // hata kodu
  push  DWORD $13

  // tüm yazmaçlarý kaydet
  call  YazmaclariKaydet2
end;

{==============================================================================
  KesmeIslevi14 - hata kodu döndürmez
 ==============================================================================}
procedure KesmeIslevi14; nostackframe; assembler;
asm

  // tüm kesmeleri durdur
  cli

  // hata kodu
  push  DWORD $14

  // tüm yazmaçlarý kaydet
  call  YazmaclariKaydet2
end;

{==============================================================================
  KesmeIslevi15 - hata kodu döndürmez
 ==============================================================================}
procedure KesmeIslevi15; nostackframe; assembler;
asm

  // tüm kesmeleri durdur
  cli

  // hata kodu
  push  DWORD $15

  // tüm yazmaçlarý kaydet
  call  YazmaclariKaydet2
end;

{==============================================================================
  KesmeIslevi16 - hata kodu döndürmez
 ==============================================================================}
procedure KesmeIslevi16; nostackframe; assembler;
asm

  // tüm kesmeleri durdur
  cli

  // hata kodu
  push  DWORD $16

  // tüm yazmaçlarý kaydet
  call  YazmaclariKaydet2
end;

{==============================================================================
  KesmeIslevi17 - hata kodu döndürmez
 ==============================================================================}
procedure KesmeIslevi17; nostackframe; assembler;
asm

  // tüm kesmeleri durdur
  cli

  // hata kodu
  push  DWORD $17

  // tüm yazmaçlarý kaydet
  call  YazmaclariKaydet2
end;

{==============================================================================
  KesmeIslevi18 - hata kodu döndürmez
 ==============================================================================}
procedure KesmeIslevi18; nostackframe; assembler;
asm

  // tüm kesmeleri durdur
  cli

  // hata kodu
  push  DWORD $18

  // tüm yazmaçlarý kaydet
  call  YazmaclariKaydet2
end;

{==============================================================================
  KesmeIslevi19 - hata kodu döndürmez
 ==============================================================================}
procedure KesmeIslevi19; nostackframe; assembler;
asm

  // tüm kesmeleri durdur
  cli

  // hata kodu
  push  DWORD $19

  // tüm yazmaçlarý kaydet
  call  YazmaclariKaydet2
end;

{==============================================================================
  KesmeIslevi1A - hata kodu döndürmez
 ==============================================================================}
procedure KesmeIslevi1A; nostackframe; assembler;
asm

  // tüm kesmeleri durdur
  cli

  // hata kodu
  push  DWORD $1A

  // tüm yazmaçlarý kaydet
  call  YazmaclariKaydet2
end;

{==============================================================================
  KesmeIslevi1B - hata kodu döndürmez
 ==============================================================================}
procedure KesmeIslevi1B; nostackframe; assembler;
asm

  // tüm kesmeleri durdur
  cli

  // hata kodu
  push  DWORD $1B

  // tüm yazmaçlarý kaydet
  call  YazmaclariKaydet2
end;

{==============================================================================
  KesmeIslevi1C - hata kodu döndürmez
 ==============================================================================}
procedure KesmeIslevi1C; nostackframe; assembler;
asm

  // tüm kesmeleri durdur
  cli

  // hata kodu
  push  DWORD $1C

  // tüm yazmaçlarý kaydet
  call  YazmaclariKaydet2
end;

{==============================================================================
  KesmeIslevi1D - hata kodu döndürmez
 ==============================================================================}
procedure KesmeIslevi1D; nostackframe; assembler;
asm

  // tüm kesmeleri durdur
  cli

  // hata kodu
  push  DWORD $1D

  // tüm yazmaçlarý kaydet
  call  YazmaclariKaydet2
end;

{==============================================================================
  KesmeIslevi1E - hata kodu döndürür
 ==============================================================================}
procedure KesmeIslevi1E; nostackframe; assembler;
asm

  // tüm kesmeleri durdur
  cli

  // hata kodu
  push  DWORD $1E

  // tüm yazmaçlarý kaydet
  call  YazmaclariKaydet1
end;

{==============================================================================
  KesmeIslevi1F - hata kodu döndürmez
 ==============================================================================}
procedure KesmeIslevi1F; nostackframe; assembler;
asm

  // tüm kesmeleri durdur
  cli

  // hata kodu
  push  DWORD $1F

  // tüm yazmaçlarý kaydet
  call  YazmaclariKaydet2
end;

{==============================================================================
  yazýlým kesmeleri - int30..int34
 ==============================================================================}

{==============================================================================
  KesmeIslevi30
 ==============================================================================}
procedure KesmeIslevi30; nostackframe; assembler;
asm

  // tüm kesmeleri durdur
  cli

  // hata kodu
  push  DWORD $30

  // tüm yazmaçlarý kaydet
  call  YazmaclariKaydet2
end;

{==============================================================================
  KesmeIslevi31
 ==============================================================================}
procedure KesmeIslevi31; nostackframe; assembler;
asm

  // tüm kesmeleri durdur
  cli

  // hata kodu
  push  DWORD $31

  // tüm yazmaçlarý kaydet
  call  YazmaclariKaydet2
end;

{==============================================================================
  KesmeIslevi32
 ==============================================================================}
procedure KesmeIslevi32; nostackframe; assembler;
asm

  // tüm kesmeleri durdur
  cli

  // hata kodu
  push  DWORD $32

  // tüm yazmaçlarý kaydet
  call  YazmaclariKaydet2
end;

{==============================================================================
  KesmeIslevi33
 ==============================================================================}
procedure KesmeIslevi33; nostackframe; assembler;
asm

  // tüm kesmeleri durdur
  cli

  // hata kodu
  push  DWORD $33

  // tüm yazmaçlarý kaydet
  call  YazmaclariKaydet2
end;

{==============================================================================
  yazmaçlarý görevin yazmaç deðiþkenlerine yazar - hata kodu var
 ==============================================================================}
procedure YazmaclariKaydet1; nostackframe; assembler;
asm

  // yazmaçlarý yýðýna at
  pushad

{ yýðýn durumu
  +00 EDI                       <---- pushad son
  +04 ESI
  +08 EBP
  +12 ESP                       pushad öncesi esp deðeri
  +16 EBX
  +20 EDX
  +24 ECX
  +28 EAX                       <---- pushad baþ

  +32 iþlev eip
  +36 hata kodu - program

  +40 hata kodu                 <---- kesme ile yýðýna atýlan - son
  +44 EIP
  +48 CS
  +52 EFLAGS
  +56 Ring3 ESP
  +60 Ring3 SS                  <---- kesme ile yýðýna atýlan - baþ }

  // ds ve es yazmaçlarýný sistem yazmaçlarýna ayarla
  mov   ax,SECICI_SISTEM_VERI * 8
  mov   ds,ax
  mov   es,ax

  // programý ilgili deðerlerle iþaretle
  mov   esi,[GGorevler]
  mov   eax,[esi + TGorevler.FAktifGrv]
  imul  eax,SizeOf(TGorev)
  mov   edi,[esi + TGorevler.FGorevListesi + eax]

  mov   eax,TGorevDurum(gdSonlandiriliyor)
  mov   [edi + TGorev.FDurum],eax
  mov   eax,[esp + 00]
  mov   [edi + TGorev.FEDI],eax
  mov   eax,[esp + 04]
  mov   [edi + TGorev.FESI],eax
  mov   eax,[esp + 08]
  mov   [edi + TGorev.FEBP],eax
  mov   eax,[esp + 16]
  mov   [edi + TGorev.FEBX],eax
  mov   eax,[esp + 20]
  mov   [edi + TGorev.FEDX],eax
  mov   eax,[esp + 24]
  mov   [edi + TGorev.FECX],eax
  mov   eax,[esp + 28]
  mov   [edi + TGorev.FEAX],eax
  mov   eax,[esp + 36]
  mov   [edi + TGorev.FHataKodu],eax
  mov   eax,[esp + 44]
  mov   [edi + TGorev.FEIP],eax
  mov   eax,[esp + 48]
  mov   [edi + TGorev.FCS],eax
  mov   eax,[esp + 52]
  mov   [edi + TGorev.FEFLAGS],eax
  mov   eax,[esp + 56]
  mov   [edi + TGorev.FESP],eax
  mov   [edi + TGorev.FRing3ESP],eax
  mov   eax,[esp + 60]
  // aþaðýdaki 3 deðer eþittir
  mov   [edi + TGorev.FSS],eax
  mov   [edi + TGorev.FES],eax
  mov   [edi + TGorev.FDS],eax
  mov   [edi + TGorev.FRing3SS],eax

  int   $20

@@son:
  jmp   @@son
end;

{==============================================================================
  yazmaçlarý görevin yazmaç deðiþkenlerine yazar - hata kodu yok
 ==============================================================================}
procedure YazmaclariKaydet2; nostackframe; assembler;
asm

  // yazmaçlarý yýðýna at
  pushad

{ yýðýn durumu
  +00 EDI                       <---- pushad son
  +04 ESI
  +08 EBP
  +12 ESP                       pushad öncesi esp deðeri
  +16 EBX
  +20 EDX
  +24 ECX
  +28 EAX                       <---- pushad baþ

  +32 iþlev eip
  +36 hata kodu - program

  +40 EIP                       <---- kesme ile yýðýna atýlan - son
  +44 CS
  +48 EFLAGS
  +52 Ring3 ESP
  +56 Ring3 SS                  <---- kesme ile yýðýna atýlan - baþ }

  // ds ve es yazmaçlarýný sistem yazmaçlarýna ayarla
  mov   ax,SECICI_SISTEM_VERI * 8
  mov   ds,ax
  mov   es,ax

  // programý ilgili deðerlerle iþaretle
  mov   esi,[GGorevler]
  mov   eax,[esi + TGorevler.FAktifGrv]
  imul  eax,SizeOf(TGorev)
  mov   edi,[esi + TGorevler.FGorevListesi + eax]

  mov   eax,TGorevDurum(gdSonlandiriliyor)
  mov   [edi + TGorev.FDurum],eax
  mov   eax,[esp + 00]
  mov   [edi + TGorev.FEDI],eax
  mov   eax,[esp + 04]
  mov   [edi + TGorev.FESI],eax
  mov   eax,[esp + 08]
  mov   [edi + TGorev.FEBP],eax
  mov   eax,[esp + 16]
  mov   [edi + TGorev.FEBX],eax
  mov   eax,[esp + 20]
  mov   [edi + TGorev.FEDX],eax
  mov   eax,[esp + 24]
  mov   [edi + TGorev.FECX],eax
  mov   eax,[esp + 28]
  mov   [edi + TGorev.FEAX],eax
  mov   eax,[esp + 36]
  mov   [edi + TGorev.FHataKodu],eax
  mov   eax,[esp + 40]
  mov   [edi + TGorev.FEIP],eax
  mov   eax,[esp + 44]
  mov   [edi + TGorev.FCS],eax
  mov   eax,[esp + 48]
  mov   [edi + TGorev.FEFLAGS],eax
  mov   eax,[esp + 52]
  mov   [edi + TGorev.FESP],eax
  mov   [edi + TGorev.FRing3ESP],eax
  mov   eax,[esp + 56]
  // aþaðýdaki 3 deðer eþittir
  mov   [edi + TGorev.FSS],eax
  mov   [edi + TGorev.FES],eax
  mov   [edi + TGorev.FDS],eax
  mov   [edi + TGorev.FRing3SS],eax

  int   $20

@@son:
  jmp   @@son
end;

{==============================================================================
  hata kodu da dahil yazmaç içeriklerini görüntüle - hata kodu var
 ==============================================================================}
procedure YazmacGoruntule1(AYazmaclar1: PYazmaclar1);
begin

  SISTEM_MESAJ(mtHata, RENK_SIYAH, 'Görev: %d, Kesme: %d, Hata Kodu: %d', [GGorevler.FAktifGrv,
    AYazmaclar1^.ISRNo, AYazmaclar1^.HataKodu]);
  SISTEM_MESAJ(mtHata, RENK_SIYAH, '  EIP: %x, ESP: %x', [AYazmaclar1^.EIP, AYazmaclar1^.ESP]);
  SISTEM_MESAJ(mtHata, RENK_SIYAH, '   CS: %x,  DS: %x', [AYazmaclar1^.CS, AYazmaclar1^.DS]);
  SISTEM_MESAJ(mtHata, RENK_SIYAH, '   ES: %x,  SS: %x', [AYazmaclar1^.ES, AYazmaclar1^.SS]);
  SISTEM_MESAJ(mtHata, RENK_SIYAH, '   FS: %x,  GS: %x', [AYazmaclar1^.FS, AYazmaclar1^.GS]);
  SISTEM_MESAJ(mtHata, RENK_SIYAH, '  EAX: %x, EBX: %x', [AYazmaclar1^.EAX, AYazmaclar1^.EBX]);
  SISTEM_MESAJ(mtHata, RENK_SIYAH, '  ECX: %x, EDX: %x', [AYazmaclar1^.ECX, AYazmaclar1^.EDX]);
  SISTEM_MESAJ(mtHata, RENK_SIYAH, '  ESI: %x, EDI: %x', [AYazmaclar1^.ESI, AYazmaclar1^.EDI]);
  SISTEM_MESAJ(mtHata, RENK_SIYAH, '  EBP: %x, FLG: %x', [AYazmaclar1^.EBP, AYazmaclar1^.EFLAGS]);
  asm @@: jmp @@ end;
end;

{==============================================================================
  yazmaç içeriklerini görüntüle - hata kodu yok
 ==============================================================================}
procedure YazmacGoruntule2(AYazmaclar2: PYazmaclar2);
begin

  SISTEM_MESAJ(mtHata, RENK_SIYAH, 'Görev: %d, Kesme: %d', [GGorevler.FAktifGrv, AYazmaclar2^.ISRNo]);
  SISTEM_MESAJ(mtHata, RENK_SIYAH, '  EIP: %x, ESP: %x', [AYazmaclar2^.EIP, AYazmaclar2^.ESP]);
  SISTEM_MESAJ(mtHata, RENK_SIYAH, '   CS: %x,  DS: %x', [AYazmaclar2^.CS, AYazmaclar2^.DS]);
  SISTEM_MESAJ(mtHata, RENK_SIYAH, '   ES: %x,  SS: %x', [AYazmaclar2^.ES, AYazmaclar2^.SS]);
  SISTEM_MESAJ(mtHata, RENK_SIYAH, '   FS: %x,  GS: %x', [AYazmaclar2^.FS, AYazmaclar2^.GS]);
  SISTEM_MESAJ(mtHata, RENK_SIYAH, '  EAX: %x, EBX: %x', [AYazmaclar2^.EAX, AYazmaclar2^.EBX]);
  SISTEM_MESAJ(mtHata, RENK_SIYAH, '  ECX: %x, EDX: %x', [AYazmaclar2^.ECX, AYazmaclar2^.EDX]);
  SISTEM_MESAJ(mtHata, RENK_SIYAH, '  ESI: %x, EDI: %x', [AYazmaclar2^.ESI, AYazmaclar2^.EDI]);
  SISTEM_MESAJ(mtHata, RENK_SIYAH, '  EBP: %x, FLG: %x', [AYazmaclar2^.EBP, AYazmaclar2^.EFLAGS]);
  asm @@: jmp @@ end;
end;

end.
