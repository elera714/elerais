{==============================================================================

  Kodlayan: Fatih KILIÇ
  Telif Bilgisi: haklar.txt dosyasýna bakýnýz

  Dosya Adý: src_ide.pas
  Dosya Ýþlevi: ide aygýt sürücüsü

  Güncelleme Tarihi: 01/12/2026

 ==============================================================================}
{$mode objfpc}
{$asmmode intel}
//{$DEFINE IDE_BILGI}
unit src_ide;

interface

uses paylasim, port, aygit;

const
  USTSINIR_IDE_AYGIT_SAYISI         = 8;
  BEKLEME_SURESI                    = 3;

const
  ATAYAZMAC_VERI                    = $00;    // okunabilir / yazýlabilir
  ATAYAZMAC_HATA                    = $01;    // okunabilir
  ATAYAZMAC_OZELLIK                 = $01;    // yazýlabilir
  ATAYAZMAC_SEKTORSAYISI            = $02;    // okunabilir / yazýlabilir
  ATAYAZMAC_SEKTOR_A8               = $03;    // okunabilir / yazýlabilir - Alt 8 bit
  ATAYAZMAC_SEKTOR_O8               = $04;    // okunabilir / yazýlabilir - Orta 8 bit
  ATAYAZMAC_SEKTOR_U8               = $05;    // okunabilir / yazýlabilir - Üst 8 bit
  ATAYAZMAC_AYGITSECIM              = $06;    // okunabilir / yazýlabilir
  ATAYAZMAC_DURUM                   = $07;    // okunabilir
  ATAYAZMAC_KOMUT                   = $07;    // yazýlabilir

  ATAKOMUT_SEKTOROKU                = $20;
  ATAKOMUT_SEKTORYAZ                = $30;

  ATAYAZMAC_DURUM_MESGUL            = $80;    // aygýt meþgul
  ATAYAZMAC_DURUM_AYGITHAZIR        = $40;    // aygýt hazýr
  ATAYAZMAC_DURUM_YAZMAHATASI       = $20;    // aygýt yazma hatasý
  ATAYAZMAC_DURUM_KOMULANMABASARILI = $10;    // aygýt konumlanma tamamlandý
  ATAYAZMAC_DURUM_VERIHAZIR         = $08;    // aygýt veri için hazýr
  ATAYAZMAC_DURUM_DUZELTILMISVERI   = $04;    // düzeltilmiþ veri
  ATAYAZMAC_DURUM_SIRANO            = $02;    // sýra no
  ATAYAZMAC_DURUM_HATA              = $01;    // hata

  ATA_KANAL0                        = 0;
  ATA_KANAL1                        = 1;

  ATAPI_SEKTOR_BOYUT                = 2048;

  KOMUT_AYGITTANIMLA                = $EC;
  KOMUT_ATAPI_PAKET                 = $A0;
  KOMUT_ATAPI_OKU                   = $28;

type
  PBoolean = ^Boolean;

type
  TIDEKayit = record
    AnaPort, KontrolPort,
    AnaKanal,               // master / slave kanalý
    IRQKanal: TSayi4;       // porta baðlý irq kanalý
  end;

var
  IDEKayitListesi: array[0..3] of TIDEKayit = (
    (AnaPort: $1F0; KontrolPort: $3F6; AnaKanal: ATA_KANAL0; IRQKanal: 0),
    (AnaPort: $1F0; KontrolPort: $3F6; AnaKanal: ATA_KANAL1; IRQKanal: 0),
    (AnaPort: $170; KontrolPort: $376; AnaKanal: ATA_KANAL0; IRQKanal: 1),
    (AnaPort: $170; KontrolPort: $376; AnaKanal: ATA_KANAL1; IRQKanal: 1));

type
  PATA4 = ^TATA4;
  TATA4 = packed record
    Ayar: Word;                               // 0
    SilindirSayisi: Word;                     // 1
    Ayrildi1: Word;                           // 2
    KafaSayisi: Word;                         // 3
    Eskidi1: array[0..1] of Word;             // 4-5
    IzBasinaSektor: Word;                     // 6
    Eskidi2: array[0..2] of Word;             // 7-9
    SeriNo: array[0..19] of Char;             // 10-19
    Eskidi3: array[0..1] of Word;             // 20-21
    Eskidi4: Word;                            // 22
    FirmaYazilimSurum: array[0..7] of Char;   // 23-26
    ModelNo: array[0..39] of Char;            // 27-46
    IslemAzamiSektorSayisi: Word;             // 47
    Ayrildi2: Word;                           // 48
    Yetenek1: Word;                           // 49 - 8. bit dma desteði, 9. bit = lba desteði
    Yetenek2: Word;                           // 50
    PIOModu: Word;                            // 51
    Eskidi5: Word;                            // 52
    AlanDogrulugu1: Word;                     // 53
    SilindirSayisi2: Word;                    // 54
    KafaSayisi2: Word;                        // 55
    IzBasinaSektor2: Word;                    // 56
    SektorOlarakKapasite: LongWord;           // 57-58
    CokluSektor: Word;                        // 59
    ToplamSektor: LongWord;                   // 60-61 - (lba modunda)
    Diger1: array[0..17] of Word;             // 62-79
    SurumNo: Word;                            // 80
    Diger2: array[81..255] of Word;           // diðer veri alanlarý
  end;

type
  PATA6 = ^TATA6;
  TATA6 = packed record
    Ayar: Word;                               // 0
    Eskidi1: Word;                            // 1
    OzelAyar: Word;                           // 2
    Eskidi2: Word;                            // 3
    Eskidi3: array[0..1] of Word;             // 4-5
    Eskidi4: Word;                            // 6
    Ayrildi1: array[0..1] of Word;            // 7-8
    Eskidi5: Word;                            // 9
    SeriNo: array[0..19] of Char;             // 10-19
    Eskidi6: array[0..1] of Word;             // 20-21
    Eskidi7: Word;                            // 22
    FirmaYazilimSurum: array[0..7] of Char;   // 23-26
    ModelNo: array[0..39] of Char;            // 27-46
    IslemAzamiSektorSayisi: Word;             // 47
    Ayrildi2: Word;                           // 48
    Yetenek1: Word;                           // 49
    Yetenek2: Word;                           // 50
    Eskidi8: array[0..1] of Word;             // 51-52
    AlanDogrulugu1: Word;                     // 53
    Eskidi9: array[0..4] of Word;             // 54-58
    AlanDogrulugu2: Word;                     // 59
    ToplamSektor: LongWord;                   // 60-61
    Eskidi10: array[0..17] of Word;           // 62-79
    SurumNo: Word;                            // 80
    Diger: array[81..255] of Word;            // diðer data alanlarý
  end;

type
  TIDEAygiti = class(TFDAygiti)
  public
    constructor Create; override;
    destructor Destroy; override;
    function ATAOku28(AIlkSektor, ASektorSayisi: TSayi4; ABellekAdresi: Isaretci): TSayi4;
    function ATAYaz28(AIlkSektor, ASektorSayisi: TSayi4; ABellekAdresi: Isaretci): TSayi4;
    function ATAPIOku(AIlkSektor, ASektorSayisi: TSayi4; ABellekAdresi: Isaretci): TSayi4;
    function ATAPIYaz(AIlkSektor, ASektorSayisi: TSayi4; ABellekAdresi: Isaretci): TSayi4;
  end;

type
  TIDEAygitListesi = class
  private
    FToplamAygit: TSayi4;
    FDiskAygitlari: array[0..USTSINIR_IDE_AYGIT_SAYISI - 1] of TIDEAygiti;
    function Al(ASiraNo: TISayi4): TIDEAygiti;
    procedure Yaz(ASiraNo: TISayi4; AIDEDisk: TIDEAygiti);
    procedure Yukle;
    function IDEAygitiMevcutMu(AIDEKayit: TIDEKayit; AAygitBilgisi: Isaretci): TFDAygitTipi;
    function IDEAygitiMesgulMu(AAnaPort: TSayi4): Boolean;
    function IDEVeriHazirMi(AAnaPort: TSayi4): Boolean;
  public
    constructor Create;
    destructor Destroy; override;
    property DiskAygitlari[ASiraNo: TISayi4]: TIDEAygiti read Al write Yaz;
    property ToplamAygit: TSayi4 read FToplamAygit;
  end;

procedure IRQ14KesmeIslevi;
procedure IRQ15KesmeIslevi;
procedure Bekle(AKontrolPort: TSayi2);

var
  GIDEAygitListesi: TIDEAygitListesi;
  IRQ14Tetiklendi,
  IRQ15Tetiklendi: Boolean;
  SektorOkuYazKilit: TSayi4;

implementation

uses irq, fdepolama, zamanlayici, sistemmesaj;

// ide kanalýný kilitler
function IDEKanalKilitle(AKanal: TSayi4): Boolean; assembler; nostackframe;
asm

  lock  bts [SektorOkuYazKilit],eax
  setnc al
  movzx eax, al
end;

// ide kanalýný açar
procedure IDEKanalKilidiAc(AKanal: TSayi4); assembler; nostackframe;
asm

  lock  btr [SektorOkuYazKilit],eax
end;

{==============================================================================
  ide aygýtý oluþturma iþlevi
 ==============================================================================}
constructor TIDEAygiti.Create;
begin

  inherited Create;
end;

{==============================================================================
  ide aygýtý yok etme iþlevi
 ==============================================================================}
destructor TIDEAygiti.Destroy;
begin

  inherited Destroy;
end;

{==============================================================================
  lba modunda 28 bitlik disk sektör okuma iþlevi - çoklu okuma
 ==============================================================================}
function TIDEAygiti.ATAOku28(AIlkSektor, ASektorSayisi: TSayi4; ABellekAdresi: Isaretci): TSayi4;
var
  BellekAdresi: Isaretci;
  BeklemeSuresi,
  Sektor, i: TSayi4;
  PortNo: TSayi2;
  j: TSayi1;
  IRQTetiklendi: PBoolean;
begin

  Result := HATA_AYGITMESGUL;

  // iþlev kontrolleri

  // okunacak sektör sayýsý kontrolleri
  if(ASektorSayisi = 0) or (ASektorSayisi > 256) then Exit;

  // sektör numarasý sýnýr kontrolleri
  if(AIlkSektor > $0FFFFFFF) or (AIlkSektor - 1 > $0FFFFFFF - ASektorSayisi) then Exit;

  // kanal kilitliyse (aygýt kullanýmda) çýk
  if not(IDEKanalKilitle(FIRQKanal)) then Exit;

  if(FIRQKanal = 0) then
    IRQTetiklendi := @IRQ14Tetiklendi
  else IRQTetiklendi := @IRQ15Tetiklendi;

  try

    BellekAdresi := ABellekAdresi;

    // 0..3 bit - lba 27..24
    i := ((AIlkSektor shr 24) and $0F);
    // 4. bit - aygýt seçimi -> 0 = 0. aygýt, 1 = 1. aygýt
    i := i or (FAnaKanal shl 4);
    // 7. bit - 1, 6. bit - LBA ise 1, 5. bit = 1
    i := i or %11100000;
    PortYaz1(FAnaPort + ATAYAZMAC_AYGITSECIM, i);

    Bekle(FKontrolPort);

    // aygýtýn meþgul durumu varsa bitmesini bekle
    BeklemeSuresi := GZamanlayicilar.FZamanlayiciSayaci + (BEKLEME_SURESI * CALISMA_FREKANSI);
    while True do
    begin

      i := PortAl1(FAnaPort + ATAYAZMAC_DURUM);
      if((i and ATAYAZMAC_DURUM_MESGUL) = 0) then Break;
      if(BeklemeSuresi <= GZamanlayicilar.FZamanlayiciSayaci) then Exit;
    end;

    // okunacak sektör sayýsý
    PortYaz1(FAnaPort + ATAYAZMAC_SEKTORSAYISI, ASektorSayisi and $FF);

    // okunacak sektör numarasý (28 bit)
    // LBA 07..00
    PortYaz1(FAnaPort + ATAYAZMAC_SEKTOR_A8, (AIlkSektor and $FF));
    // LBA 15..08
    PortYaz1(FAnaPort + ATAYAZMAC_SEKTOR_O8, ((AIlkSektor shr 8) and $FF));
    // LBA 23..16
    PortYaz1(FAnaPort + ATAYAZMAC_SEKTOR_U8, ((AIlkSektor shr 16) and $FF));

    // irq durumu sýfýrlanýyor
    IRQTetiklendi^ := False;

    sti;

    // sektör oku komutu gönder
    PortYaz1(FAnaPort + ATAYAZMAC_KOMUT, ATAKOMUT_SEKTOROKU);

    PortNo := FAnaPort + ATAYAZMAC_VERI;

    // çoklu okuma iþlevini gerçekleþtir
    for Sektor := 0 to ASektorSayisi - 1 do
    begin

      BeklemeSuresi := GZamanlayicilar.FZamanlayiciSayaci + (BEKLEME_SURESI * CALISMA_FREKANSI);

      // belirlenen süre içerisinde sektör okuma için irq sinyalini bekle
      while not IRQTetiklendi^ do
      begin

        if(BeklemeSuresi <= GZamanlayicilar.FZamanlayiciSayaci) then Exit;
      end;

      // irq durumu sýfýrlanýyor
      IRQTetiklendi^ := False;

      // durum yazmacýný oku
      j := PortAl1(FAnaPort + ATAYAZMAC_DURUM);

      // hata kontrolü
      if((j and ATAYAZMAC_DURUM_HATA) <> 0) or ((j and ATAYAZMAC_DURUM_YAZMAHATASI) <> 0) then
      begin

        PortAl1(FAnaPort + ATAYAZMAC_HATA);
        Exit;
      end;

      // durum meþgul kontrolü
      if((j and ATAYAZMAC_DURUM_MESGUL) <> 0) then Exit;

      // veri hazýr kontrolü
      if((j and ATAYAZMAC_DURUM_VERIHAZIR) = 0) then Exit;

      // hazýr olan veriyi oku
      asm
        mov dx,PortNo
        mov ecx,256
        mov edi,BellekAdresi
        cld
        rep insw
      end;

      BellekAdresi := BellekAdresi + 512;
    end;

    // belirlenen süre içerisinde son iþlem durumunu bekle
    BeklemeSuresi := GZamanlayicilar.FZamanlayiciSayaci + (BEKLEME_SURESI * CALISMA_FREKANSI);

    repeat

      j := PortAl1(FAnaPort + ATAYAZMAC_DURUM);

      if((j and ATAYAZMAC_DURUM_HATA) <> 0) or ((j and ATAYAZMAC_DURUM_YAZMAHATASI) <> 0) then
      begin

        PortAl1(FAnaPort + ATAYAZMAC_HATA);
        Exit;
      end;

      // durum meþgul kontrolü
      if((j and ATAYAZMAC_DURUM_MESGUL) = 0) then Break;

    until BeklemeSuresi <= GZamanlayicilar.FZamanlayiciSayaci;

    // durum meþgul kontrolü
    if((j and ATAYAZMAC_DURUM_MESGUL) <> 0) then Exit;

    Result := HATA_YOK;

  finally

    IDEKanalKilidiAc(FIRQKanal);
  end;
end;

{==============================================================================
  lba modunda 28 bitlik disk sektör yazma iþlevi - çoklu yazma
 ==============================================================================}
function TIDEAygiti.ATAYaz28(AIlkSektor, ASektorSayisi: TSayi4; ABellekAdresi: Isaretci): TSayi4;
var
  BellekAdresi: Isaretci;
  BeklemeSuresi, ZamanAsimi,
  i, Sektor: TSayi4;
  PortNo: TSayi2;
  j: TSayi1;
  IRQTetiklendi: PBoolean;
begin

  Result := HATA_AYGITMESGUL;

  if(ASektorSayisi = 0) or (ASektorSayisi > 256) then Exit;

  if(AIlkSektor > $0FFFFFFF - (ASektorSayisi - 1)) then Exit;

  // kanal kilitliyse (aygýt kullanýmda) çýk
  if not(IDEKanalKilitle(FIRQKanal)) then Exit;

  if(FIRQKanal = 0) then
    IRQTetiklendi := @IRQ14Tetiklendi
  else IRQTetiklendi := @IRQ15Tetiklendi;

  try

    BellekAdresi := ABellekAdresi;

    // 0..3 bit - lba 27..24
    i := ((AIlkSektor shr 24) and $0F);
    // 4. bit - aygýt seçimi
    i := i or (FAnaKanal shl 4);
    // 7. bit - 1, 6. bit - LBA ise 1, 5. bit = 1
    i := i or %11100000;
    PortYaz1(FAnaPort + ATAYAZMAC_AYGITSECIM, i);

    Bekle(FKontrolPort);

    // aygýtýn meþgul durumu varsa bitmesini bekle
    BeklemeSuresi := GZamanlayicilar.FZamanlayiciSayaci + (BEKLEME_SURESI * CALISMA_FREKANSI);
    while True do
    begin

      i := PortAl1(FAnaPort + ATAYAZMAC_DURUM);
      if((i and ATAYAZMAC_DURUM_MESGUL) = 0) then Break;
      if(BeklemeSuresi <= GZamanlayicilar.FZamanlayiciSayaci) then Exit;
    end;

    // yazýlacak sektör sayýsý
    // 0 deðeri 256 sektör olarak yorumlanýr
    PortYaz1(FAnaPort + ATAYAZMAC_SEKTORSAYISI, ASektorSayisi and $FF);

    // yazýlacak sektör numarasý (28 bit)
    // LBA 07..00
    PortYaz1(FAnaPort + ATAYAZMAC_SEKTOR_A8, (AIlkSektor and $FF));
    // LBA 15..08
    PortYaz1(FAnaPort + ATAYAZMAC_SEKTOR_O8, ((AIlkSektor shr 8) and $FF));
    // LBA 23..16
    PortYaz1(FAnaPort + ATAYAZMAC_SEKTOR_U8, ((AIlkSektor shr 16) and $FF));

    // irq durumu sýfýrlanýyor
    IRQTetiklendi^ := False;

    sti;

    // sektör yaz komutu gönder
    PortYaz1(FAnaPort + ATAYAZMAC_KOMUT, ATAKOMUT_SEKTORYAZ);

    PortNo := FAnaPort + ATAYAZMAC_VERI;

    // çoklu yazma iþlevini gerçekleþtir
    for Sektor := 0 to ASektorSayisi - 1 do
    begin

      // ilk sektör haricindeki yazma iþlemi için irq bekle
      if(Sektor > 0) then
      begin

        BeklemeSuresi := GZamanlayicilar.FZamanlayiciSayaci + (BEKLEME_SURESI * CALISMA_FREKANSI);

        // belirlenen süre içerisinde sektör yazma için irq sinyalini bekle
        while not IRQTetiklendi^ do
        begin

          if(BeklemeSuresi <= GZamanlayicilar.FZamanlayiciSayaci) then Exit;
        end;

        // irq durumu sýfýrlanýyor
        IRQTetiklendi^ := False;
      end;

      // yazmaç durum kontrolü - drq ve hata kontrolü
      BeklemeSuresi := GZamanlayicilar.FZamanlayiciSayaci + (BEKLEME_SURESI * CALISMA_FREKANSI);

      repeat

        j := PortAl1(FAnaPort + ATAYAZMAC_DURUM);

        if((j and ATAYAZMAC_DURUM_HATA) <> 0) or
          ((j and ATAYAZMAC_DURUM_YAZMAHATASI) <> 0) then
        begin

          PortAl1(FAnaPort + ATAYAZMAC_HATA);
          Exit;
        end;

        // durum meþgul ve veri hazýr kontrolü
        if((j and ATAYAZMAC_DURUM_MESGUL) = 0) and
          ((j and ATAYAZMAC_DURUM_VERIHAZIR) <> 0) then Break;

      until BeklemeSuresi <= GZamanlayicilar.FZamanlayiciSayaci;

      // veri hazýr kontrolü
      if((j and ATAYAZMAC_DURUM_VERIHAZIR) = 0) then Exit;

      asm
        mov dx,PortNo
        mov ecx,256
        mov esi,BellekAdresi
        cld
        rep outsw
      end;

      BellekAdresi := BellekAdresi + 512;
    end;

    BeklemeSuresi := GZamanlayicilar.FZamanlayiciSayaci + (BEKLEME_SURESI * CALISMA_FREKANSI);

    // belirlenen süre içerisinde sektör yazma tamamlanmasý için irq sinyalini bekle
    while not IRQTetiklendi^ do
    begin

      if(BeklemeSuresi <= GZamanlayicilar.FZamanlayiciSayaci) then Exit;
    end;

    // irq durumu sýfýrlanýyor
    IRQTetiklendi^ := False;

    // durum yazmacýný oku
    j := PortAl1(FAnaPort + ATAYAZMAC_DURUM);

    if((j and ATAYAZMAC_DURUM_HATA) <> 0) or
      ((j and ATAYAZMAC_DURUM_YAZMAHATASI) <> 0) then
    begin

      PortAl1(FAnaPort + ATAYAZMAC_HATA);
      Exit;
    end;

    // durum meþgul ve veri hazýr kontrolü
    if((j and ATAYAZMAC_DURUM_MESGUL) = 0) and
      ((j and ATAYAZMAC_DURUM_VERIHAZIR) = 0) then Result := HATA_YOK;

  finally

    IDEKanalKilidiAc(FIRQKanal);
  end;
end;

function TIDEAygiti.ATAPIOku(AIlkSektor, ASektorSayisi: TSayi4; ABellekAdresi: Isaretci): TSayi4;
var
  BellekAdresi: Isaretci;
  BeklemeSuresi,
  Sektor, OkunanacakBayt, i: TSayi4;
  KomutPaketi: array[0..11] of TSayi1;
  P2: PSayi2;
  PortNo: TSayi2;
  j: TSayi1;
  IRQTetiklendi: PBoolean;
begin

  Result := HATA_AYGITMESGUL;

  // iþlev kontrolleri
  if(ASektorSayisi = 0) or (ASektorSayisi > $FFFF) then Exit;

  // kanal kilitliyse (aygýt kullanýmda) çýk
  if not(IDEKanalKilitle(FIRQKanal)) then Exit;

  if(FIRQKanal = 0) then
    IRQTetiklendi := @IRQ14Tetiklendi
  else IRQTetiklendi := @IRQ15Tetiklendi;

  try

    BellekAdresi := ABellekAdresi;

    // 4. bit - aygýt seçimi -> 0 = 0. aygýt, 1 = 1. aygýt
    i := (FAnaKanal shl 4);
    // 7. bit - 1, 6. bit - LBA ise 1, 5. bit = 1
    i := i or %11100000;
    PortYaz1(FAnaPort + ATAYAZMAC_AYGITSECIM, i);

    Bekle(FKontrolPort);

    // aygýtýn meþgul durumu varsa bitmesini bekle
    BeklemeSuresi := GZamanlayicilar.FZamanlayiciSayaci + (BEKLEME_SURESI * CALISMA_FREKANSI);
    while True do
    begin

      i := PortAl1(FAnaPort + ATAYAZMAC_DURUM);
      if((i and ATAYAZMAC_DURUM_MESGUL) = 0) then Break;
      if(BeklemeSuresi <= GZamanlayicilar.FZamanlayiciSayaci) then Exit;
    end;

    // 2. PIO modu ve sektör baþýna beklenen bayt sýnýrý (2048 = $0800)
    PortYaz1(FAnaPort + ATAYAZMAC_OZELLIK, 0);
    PortYaz1(FAnaPort + ATAYAZMAC_SEKTOR_O8, ATAPI_SEKTOR_BOYUT and $FF);
    PortYaz1(FAnaPort + ATAYAZMAC_SEKTOR_U8, (ATAPI_SEKTOR_BOYUT shr 8) and $FF);

    // irq durumu sýfýrlanýyor
    IRQTetiklendi^ := False;

    sti;

    PortYaz1(FAnaPort + ATAYAZMAC_KOMUT, KOMUT_ATAPI_PAKET);

    // komut göndermeden önce aygýtýn meþgul olmadýðýndan ve veri göndermeye
    // hazýr olduðundan emin ol
    BeklemeSuresi := GZamanlayicilar.FZamanlayiciSayaci + (BEKLEME_SURESI * CALISMA_FREKANSI);
    repeat

      j := PortAl1(FAnaPort + ATAYAZMAC_DURUM);
      if((j and ATAYAZMAC_DURUM_HATA) <> 0) then
      begin

        PortAl1(FAnaPort + ATAYAZMAC_HATA);
        Exit;
      end;

      if((j and ATAYAZMAC_DURUM_MESGUL) <> 0) then Continue;
      if((j and ATAYAZMAC_DURUM_VERIHAZIR) <> 0) then Break;

    until (BeklemeSuresi <= GZamanlayicilar.FZamanlayiciSayaci);

    if((j and ATAYAZMAC_DURUM_MESGUL) <> 0) then Exit;

    // 4. 12 baytlýk SCSI READ(10) paketini hazýrla (Big-Endian LBA ve transfer sayýsý)
    FillByte(KomutPaketi, SizeOf(KomutPaketi), 0);
    KomutPaketi[0] := KOMUT_ATAPI_OKU;
    KomutPaketi[2] := (AIlkSektor shr 24) and $FF;
    KomutPaketi[3] := (AIlkSektor shr 16) and $FF;
    KomutPaketi[4] := (AIlkSektor shr 8) and $FF;
    KomutPaketi[5] := AIlkSektor and $FF;
    KomutPaketi[7] := (ASektorSayisi shr 8) and $FF;
    KomutPaketi[8] := ASektorSayisi and $FF;

    P2 := @KomutPaketi[0];
    for i := 0 to 5 do
    begin

      // paket komut içeriðine 2 byte olarak ters çevirerek gönder
      PortYaz2(FAnaPort + ATAYAZMAC_VERI, P2^);
      Inc(P2);
    end;

    PortNo := FAnaPort + ATAYAZMAC_VERI;

    // her sektör için 2048 baytlýk veriyi oku
    for Sektor := 0 to ASektorSayisi - 1 do
    begin

      BeklemeSuresi := GZamanlayicilar.FZamanlayiciSayaci + (BEKLEME_SURESI * CALISMA_FREKANSI);
      while not IRQTetiklendi^ do
      begin

        if(BeklemeSuresi <= GZamanlayicilar.FZamanlayiciSayaci) then Exit;
      end;

      IRQTetiklendi^ := False;

      j := PortAl1(FAnaPort + ATAYAZMAC_DURUM);
      if((j and ATAYAZMAC_DURUM_HATA) <> 0) then
      begin

        PortAl1(FAnaPort + ATAYAZMAC_HATA);
        Exit;
      end;

      if((j and ATAYAZMAC_DURUM_MESGUL) <> 0) then Exit;
      if((j and ATAYAZMAC_DURUM_VERIHAZIR) = 0) then Exit;

      OkunanacakBayt := PortAl1(FAnaPort + ATAYAZMAC_SEKTOR_O8) or
        (PortAl1(FAnaPort + ATAYAZMAC_SEKTOR_U8) shl 8);

      if(OkunanacakBayt = 0) or (OkunanacakBayt > ATAPI_SEKTOR_BOYUT) then
        OkunanacakBayt := ATAPI_SEKTOR_BOYUT;

      asm
        mov dx,PortNo
        mov ecx,OkunanacakBayt
        shr ecx,1
        mov edi,BellekAdresi
        cld
        rep insw
      end;

      BellekAdresi := BellekAdresi + OkunanacakBayt;
    end;

    // iþlem sonrasý meþgul durumunun kalkmasýný bekle
    BeklemeSuresi := GZamanlayicilar.FZamanlayiciSayaci + (BEKLEME_SURESI * CALISMA_FREKANSI);
    repeat

      j := PortAl1(FAnaPort + ATAYAZMAC_DURUM);
      if((j and ATAYAZMAC_DURUM_HATA) <> 0) then
      begin

        PortAl1(FAnaPort + ATAYAZMAC_HATA);
        Exit;
      end;

      if((j and ATAYAZMAC_DURUM_MESGUL) = 0) then Break;

    until BeklemeSuresi <= GZamanlayicilar.FZamanlayiciSayaci;

    if((j and ATAYAZMAC_DURUM_MESGUL) <> 0) then Exit;

    Result := HATA_YOK;

  finally

    IDEKanalKilidiAc(FIRQKanal);
  end;
end;

function TIDEAygiti.ATAPIYaz(AIlkSektor, ASektorSayisi: TSayi4; ABellekAdresi: Isaretci): TSayi4;
begin

  Result := 1;
end;

{==============================================================================
  ide aygýtlarý nesne yükleme iþlevlerini gerçekleþtirir
 ==============================================================================}
constructor TIDEAygitListesi.Create;
var
  i: TSayi4;
begin

  FToplamAygit := 0;

  // nesneleri ilk deðerlerle yükle
  for i := 0 to USTSINIR_IDE_AYGIT_SAYISI - 1 do DiskAygitlari[i] := nil;

  SektorOkuYazKilit := 0;

  // sistemde mevcut ide aygýtlarýný yükle
  Yukle;
end;

{==============================================================================
  ide aygýtlarý nesne yok etme iþlevlerini gerçekleþtirir
 ==============================================================================}
destructor TIDEAygitListesi.Destroy;
var
  i: TSayi4;
begin

  for i := 0 to USTSINIR_IDE_AYGIT_SAYISI - 1 do
  begin

    if not(DiskAygitlari[i] = nil) then
    begin

      DiskAygitlari[i].Destroy;
      DiskAygitlari[i] := nil;
    end;
  end;

  inherited Destroy;
end;

function TIDEAygitListesi.Al(ASiraNo: TISayi4): TIDEAygiti;
begin

  if(ASiraNo >= 0) and (ASiraNo < USTSINIR_IDE_AYGIT_SAYISI) then
    Result := FDiskAygitlari[ASiraNo]
  else Result := nil;
end;

procedure TIDEAygitListesi.Yaz(ASiraNo: TISayi4; AIDEDisk: TIDEAygiti);
begin

  if(ASiraNo >= 0) and (ASiraNo < USTSINIR_IDE_AYGIT_SAYISI) then
    FDiskAygitlari[ASiraNo] := AIDEDisk;
end;

{==============================================================================
  ide aygýtlarýný yükleme iþlevlerini gerçekleþtirir
 ==============================================================================}
procedure TIDEAygitListesi.Yukle;
var
  FD: TFDAygiti;
  Bellek: TATA4;
  AygitTipi: TFDAygitTipi;
  i: TSayi4;
begin

  {$IFDEF IDE_BILGI}
  SISTEM_MESAJ(mtBilgi, RENK_MOR, '+ IDE disk aygýtlarý aranýyor...', []);
  {$ENDIF}

  // birinci ve ikinci disk sürücüsü IRQ istek kanalýný etkinleþtir
  IRQIsleviAta(14, @IRQ14KesmeIslevi);
  IRQIsleviAta(15, @IRQ15KesmeIslevi);

  // tüm ide aygýtlarýný tara
  for i := 0 to 3 do
  begin

    // ide aygýtý mevcut mu ?
    AygitTipi := IDEAygitiMevcutMu(IDEKayitListesi[i], @Bellek);
    if(AygitTipi <> fdaBelirsiz) then
    begin

      {$IFDEF IDE_BILGI}
      SISTEM_MESAJ(mtBilgi, RENK_LACIVERT, '  - Aygýt: %d', [i + 1]);
      SISTEM_MESAJ(mtBilgi, RENK_LACIVERT, '  - Aygýt Tipi: %d', [AygitTipi]);
      SISTEM_MESAJ(mtBilgi, RENK_LACIVERT, '    - Port No: $%.4x', [IDEKayitListesi[i].AnaPort]);
      SISTEM_MESAJ(mtBilgi, RENK_LACIVERT, '    - Kafa Sayýsý: %d', [Bellek.KafaSayisi]);
      SISTEM_MESAJ(mtBilgi, RENK_LACIVERT, '    - Silindir Sayýsý: %d', [Bellek.SilindirSayisi]);
      SISTEM_MESAJ(mtBilgi, RENK_LACIVERT, '    - Ýz Baþýna Sektör: %d', [Bellek.IzBasinaSektor]);
      SISTEM_MESAJ(mtBilgi, RENK_LACIVERT, '    - Toplam Sektor: %d', [Bellek.ToplamSektor]);
      SISTEM_MESAJ(mtBilgi, RENK_LACIVERT, '    - Sektör Olarak Kapasite: %d', [Bellek.SektorOlarakKapasite]);
      {$ENDIF}

      // aygýt mevcut ise fiziksel sürücü yapýsýný oluþtur
      FD := GFizikselDepolama.AygitOlustur(AygitTipi);
      if(FD <> nil) then
      begin

        FD.FAnaPort := IDEKayitListesi[i].AnaPort;
        FD.FKontrolPort := IDEKayitListesi[i].KontrolPort;
        FD.FAnaKanal := IDEKayitListesi[i].AnaKanal;
        FD.FIRQKanal := IDEKayitListesi[i].IRQKanal;

        TIDEAygiti(FD).FOzellikler := 0;

        if(FD.AygitTipi = fdaDisk) then
        begin

          FD.FOku := @TIDEAygiti(FD).ATAOku28;
          FD.FYaz := @TIDEAygiti(FD).ATAYaz28;

          FD.FSilindirSayisi := Bellek.SilindirSayisi;
          FD.FKafaSayisi := Bellek.KafaSayisi;
          FD.FIzBasinaSektorSayisi := Bellek.IzBasinaSektor;
          FD.FToplamSektorSayisi := Bellek.SilindirSayisi * Bellek.KafaSayisi * Bellek.IzBasinaSektor;
        end
        else if(FD.AygitTipi = fdaCDROM) then
        begin

          FD.FOku := @TIDEAygiti(FD).ATAPIOku;
          FD.FYaz := @TIDEAygiti(FD).ATAPIYaz;

          { TODO - aþaðýdaki deðerler iþlevin çalýþabilmesi için geçicidir }
          FD.FSilindirSayisi := $FFFFFFFF; //Bellek.SilindirSayisi;
          FD.FKafaSayisi := $FFFFFFFF; //Bellek.KafaSayisi;
          FD.FIzBasinaSektorSayisi := $FFFFFFFF; //Bellek.IzBasinaSektor;
          FD.FToplamSektorSayisi := $FFFFFFFF; //Bellek.SilindirSayisi * Bellek.KafaSayisi * Bellek.IzBasinaSektor;
        end;

        // kesmeyi aktifleþtir
        PortYaz1(FD.FKontrolPort, 0);
      end;
    end;
  end;
end;

{==============================================================================
  ide aygýtýnýn sistemde mevcut olup olmadýðýný kontrol eder
 ==============================================================================}
function TIDEAygitListesi.IDEAygitiMevcutMu(AIDEKayit: TIDEKayit; AAygitBilgisi: Isaretci): TFDAygitTipi;
var
  i, j: TSayi1;
  PortNo: TSayi4;
begin

  // öndeðer geri dönüþ deðeri
  Result := fdaBelirsiz;

  i := %11100000 or (AIDEKayit.AnaKanal shl 4);
  PortYaz1(AIDEKayit.AnaPort + ATAYAZMAC_AYGITSECIM, i);

  // 400ns bekleme süresi
  Bekle(AIDEKayit.KontrolPort);

  i := PortAl1(AIDEKayit.AnaPort + ATAYAZMAC_DURUM);
  if(i = 0) then Exit;

  // aygýt meþgul mü ?
  if(IDEAygitiMesgulMu(AIDEKayit.AnaPort)) then Exit;

  // sektör deðerlerini sýfýrla
  PortYaz1(AIDEKayit.AnaPort + ATAYAZMAC_SEKTORSAYISI, 0);
  PortYaz1(AIDEKayit.AnaPort + ATAYAZMAC_SEKTOR_A8, 0);
  PortYaz1(AIDEKayit.AnaPort + ATAYAZMAC_SEKTOR_O8, 0);
  PortYaz1(AIDEKayit.AnaPort + ATAYAZMAC_SEKTOR_U8, 0);

  PortYaz1(AIDEKayit.AnaPort + ATAYAZMAC_KOMUT, KOMUT_AYGITTANIMLA);

  // 400ns bekleme süresi
  Bekle(AIDEKayit.KontrolPort);

  i := PortAl1(AIDEKayit.AnaPort + ATAYAZMAC_DURUM);
  if(i = 0) then Exit;

  // aygýt meþgul mü ?
  if(IDEAygitiMesgulMu(AIDEKayit.AnaPort)) then Exit;

  i := PortAl1(AIDEKayit.AnaPort + ATAYAZMAC_SEKTOR_O8);
  j := PortAl1(AIDEKayit.AnaPort + ATAYAZMAC_SEKTOR_U8);

  // atapi / cdrom aygýtý mevcut mu?
  if((i = $14) and (j = $EB)) or ((i = $69) and (j = $96)) then Exit(fdaCDROM);

  if(IDEVeriHazirMi(AIDEKayit.AnaPort)) then
  begin

    PortNo := AIDEKayit.AnaPort + ATAYAZMAC_VERI;

    asm
      mov edx,PortNo
      mov ecx,512 / 2
      mov edi,AAygitBilgisi
      cld
      rep insw
    end;

    Exit(fdaDisk);
  end;
end;

{==============================================================================
  ide aygýtýnýn meþgul olup olmadýðýný kontrol eder
 ==============================================================================}
function TIDEAygitListesi.IDEAygitiMesgulMu(AAnaPort: TSayi4): Boolean;
var
  i: TSayi4;
  j: TSayi1;
begin

  Result := True;

  for i := 1 to 10000 do
  begin

    j := PortAl1(AAnaPort + ATAYAZMAC_DURUM);

    if((j and ATAYAZMAC_DURUM_MESGUL) = 0) then Exit(False);
  end;
end;

{==============================================================================
  ide aygýtýnýn veri alýþ / veriþine hazýr olup olmadýðýný kontrol eder
 ==============================================================================}
function TIDEAygitListesi.IDEVeriHazirMi(AAnaPort: TSayi4): Boolean;
var
  i: TSayi4;
  j: TSayi1;
begin

  Result := False;

  for i := 1 to 10000 do
  begin

    j := PortAl1(AAnaPort + ATAYAZMAC_DURUM);

    if((j and ATAYAZMAC_DURUM_HATA) <> 0) then
    begin

      PortAl1(AAnaPort + ATAYAZMAC_DURUM_HATA);
      Exit;
    end;

    if((j and ATAYAZMAC_DURUM_VERIHAZIR) <> 0) then Exit(True);
  end;
end;

{==============================================================================
  birinci ide disk irq rutini
 ==============================================================================}
procedure IRQ14KesmeIslevi;
begin

  IRQ14Tetiklendi := True;
end;

{==============================================================================
  ikinci ide disk irq rutini
 ==============================================================================}
procedure IRQ15KesmeIslevi;
begin

  IRQ15Tetiklendi := True;
end;

{==============================================================================
  4 milisaniye bekleme iþlevi
 ==============================================================================}
procedure Bekle(AKontrolPort: TSayi2);
begin

  PortAl1(AKontrolPort);
  PortAl1(AKontrolPort);
  PortAl1(AKontrolPort);
  PortAl1(AKontrolPort);
end;

end.
