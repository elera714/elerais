{==============================================================================

  Kodlayan: Fatih KILIÇ
  Telif Bilgisi: haklar.txt dosyasına bakınız

  Dosya Adı: src_sata.pas
  Dosya İşlevi: ahci + sata yönetim işlevlerini içerir

  Güncelleme Tarihi: 10/12/2026

 ==============================================================================}
{$mode objfpc}
{$asmmode intel}
unit src_sata;

interface

uses paylasim, pci, aygit;

type
  PKomutBasligi = ^TKomutBasligi;
  TKomutBasligi = packed record
    Bayraklar: TSayi2;                  // Flags - bayrak değerleri
    FATTS: TSayi2;                      // PRDTL - TFATT sayısı
    BS: TSayi4;                         // PRDBC - okunacak veya yazılacak byte sayısı
    KTTA: TSayi4;                       // CTBA - TKomutTablosu temel adresi
    KTTAU: TSayi4;                      // CTBAU - TKomutTablosu temel adresi üst 32 bit kısım (64 bit adres için)
    Ayrildi: array[0..3] of TSayi4;     // reserved - 4 byte ayrıldı
  end;

type
  // PRDT = fiziksel alan tanım tablosu
  PFATT = ^TFATT;
  TFATT = packed record
    VTA: TSayi4;                          // DBA - veri temel adresi
    VTAU: TSayi4;                         // DBAU - veri temel adresi üst 32 bit kısım (64 bit adres için)
    Ayrildi: TSayi4;                      // reserved - ayrılan alan
    BS: TSayi4;                           // DBC - byte sayısı (bit 0..21), IOC (bit 31)
  end;

type
  PKomutTablosu = ^TKomutTablosu;
  TKomutTablosu = packed record
    CBYKomut: array[0..63] of TSayi1;       // cerceve bilgi yapısı (fis) komutu
    AKomut: array[0..15] of TSayi1;         // atapi komutu
    Ayrildi: array[0..47] of TSayi1;        // ayrılan alan
    FATT: array[0..0] of TFATT;             // $80 adresinden itibaren 65535 giriş
  end;

type
  // hba (host bus adapter) bellek
  PHBABellek = ^THBABellek;
  THBABellek = packed record
    Yetenek: TSayi4;          // $00 - CAP - denetleyici yetenekleri
    Kontrol: TSayi4;          // $04 - GHC - genel (host) kontrol
    Kesme: TSayi4;            // $08 - IS - kesme durumu
    Portlar: TSayi4;          // $0C - PI - kullanılabilir portlar
    Surum: TSayi4;            // $10 - VS - AHCI sürümü
    KomTamKontrol: TSayi4;    // $14 - CCC_CTL - komut tamamlama kontrolü
    KomTamPortlar: TSayi4;    // $18 - CCC_PORTS - komut tamamlama portları
    MuhYonKonum: TSayi4;      // $1C - EM_LOC - muhafaza yönetim konumu
    MuhYonKontrol: TSayi4;    // $20 - EM_CTL - muhafaza yönetim kontrolü
    EkYetenek: TSayi4;        // $24 - CAP2 - ek yetenekler
    BiosSisDevir: TSayi4;     // $28 - BOHC - bios / sistem devir teslim kontrol / durum
  end;

// her bir port için yazmaçlar
// port bellek başlangıç adresi: (BAR5 + $100) + (PortNo * $80)
type
  PPortYazmac = ^TPortYazmac;
  TPortYazmac = packed record
    KLADR: TSayi4;            // $00 - PxCLB - komut listesi temel adres
    KLADRU: TSayi4;           // $04 - PxCLBU - komut listesi temel adres üst 32 bit
    CBYAdr: TSayi4;           // $08 - PxFB - çerçeve bilgi yapısı (fis) temel adres
    CBYAdrU: TSayi4;          // $0C - PxFBU - çerçeve bilgi yapısı (fis) temel adres üst 32 bit
    Kesme: TSayi4;            // $10 - PxIS - kesme durumu
    KesmeA: TSayi4;           // $14 - PxIE - kesme aktif
    KomDrm: TSayi4;           // $18 - PxCMD - komut ve durum
    AYR1: TSayi4;             // $1C - Reserved - ayrıldı
    GDV: TSayi4;              // $20 - PxTFD - görev dosya verisi
    Imza: TSayi4;             // $24 - PxSIG - imza
    SATADrm: TSayi4;          // $28 - PxSSTS - sata durum
    SATAKntrl: TSayi4;        // $2C - PxSCTL - sata kontrol
    SATAHata: TSayi4;         // $30 - PxSERR - sata hata
    SATAAktif: TSayi4;        // $34 - PxSACT - sata aktif
    KomutSorun: TSayi4;       // $38 - PxCI - komut sorunu
    SATAUyari: TSayi4;        // $3C - PxSNTF - sata uyarı
    CBYDKntrl: TSayi4;        // $40 - PxFBS - çerçeve bilgi yapısı (fis) tabanlı değişim kontrol
    AygitUyku: TSayi4;        // $44 - PxDEVSLP - aygıt uykusu
    AYR2: TSayi4;             // $48 - Reserved - ayrıldı
    //70h 7Fh PxVS Port x Vendor Specific
  end;

const
  // KomDrm - $18 - PxCMD - komut ve durum sabitleri
  KD_BASLA    = $00000001;    // ST - komut listesini işlemeye başla
  KD_CBY_AA   = $00000010;    // FRE - çerçeve bilgi yapısı (fis) alım aktif
  KD_CBY_AC   = $00004000;    // FR - çerçeve bilgi yapısı (fis) alım çalışıyor
  KD_CBY_KLC  = $00008000;    // CR - komut listesi çalışıyor

  // GDV - $20 - PxTFD - görev dosya verisi sabitleri
  GDV_MESGUL  = $00000080;    // BSY - aygıt meşgul
  GDV_VAISTEK = $00000008;    // DRQ - veri aktarım isteği

type
  TAHCI = class
  private
    FPCIAygit: TPCI;
    FAygitMevcut: Boolean;
    FAygitBellek: PHBABellek;
    FPortYazmac: PPortYazmac;
    FSilindirSayisi, FKafaSayisi,
    FIzBasinaSektorSayisi,
    FToplamSektorSayisi: Word;
  public
    constructor Create(APCI: TPCI);
    procedure PortlariDenetle;
    procedure Yukle;
    procedure AygitErisiminiEtkinlestir;
    procedure AkisiBaslat;
    procedure AkisiDurdur;
    procedure SATAAygitDegerleriniAl;
    function Oku(AIlkSektor, ASektorSayisi: TSayi4; ABellekAdresi: Isaretci): TSayi4;
  end;

type
  TSATAAygiti = class(TFDAygiti)
  private
  public
    FAHCI: TAHCI;
    constructor Create; override;
    destructor Destroy; override;
    function Oku(AIlkSektor, ASektorSayisi: TSayi4; ABellekAdresi: Isaretci): TSayi4;
    function Yaz(AIlkSektor, ASektorSayisi: TSayi4; ABellekAdresi: Isaretci): TSayi4;
  end;

var
  GAHCI: TAHCI;

implementation

uses sysutils, fdepolama, src_ide;

{==============================================================================
  nesne ana yükleme işlevlerini gerçekleştirir
 ==============================================================================}
constructor TAHCI.Create(APCI: TPCI);
begin

  FPCIAygit := APCI;

  FAygitMevcut := False;

  // ahci / sata portlarını denetle
  PortlariDenetle;
end;

{==============================================================================
  ahci denetleyicisine bağlı sürücülerin varlığını denetler
 ==============================================================================}
procedure TAHCI.PortlariDenetle;
var
  Portlar, PortNo,
  i: TSayi4;
begin

  // ahci denetleyici bellek adresini (mmio) bar5'den al
  FAygitBellek := PHBABellek(GPCIAygitlar.Oku4(FPCIAygit.FYol, FPCIAygit.FAygit,
    FPCIAygit.FIslev, PCI_BAR5) and $FFFFFFF0);

  // pci aygıt erişim bayraklarını etkinleştirir
  AygitErisiminiEtkinlestir;

  // aktif port varsa
  if(FAygitBellek^.Portlar > 0) then
  begin

    PortNo := 0;
    Portlar := FAygitBellek^.Portlar;

    // 32 portu teker teker tara
    for i := 0 to 31 do
    begin

      if((Portlar and (1 shl i)) <> 0) then
      begin

        // bilgi: şu aşamada tek bir aygıt desteği mevcut
        FAygitMevcut := True;
        FPortYazmac := PPortYazmac(TSayi4(FAygitBellek) + $100 + (PortNo * $80));
        Break;
      end else Inc(PortNo);
    end;
  end;

  // aygıtı yükle
  if(FAygitMevcut) then Yukle;
end;

{==============================================================================
  ahci denetleyicisine bağlı sürücüleri yükler
 ==============================================================================}
procedure TAHCI.Yukle;
var
  FD: TFDAygiti;
begin

  SATAAygitDegerleriniAl;

  // aygıt mevcut ise fiziksel sürücü yapısını oluştur
  FD := GFizikselDepolama.AygitOlustur(fdaSATA);
  if(FD <> nil) then
  begin

    TSATAAygiti(FD).FAHCI := Self;

    FD.FAnaPort := $FFFFFFFF;
    FD.FKontrolPort := $FFFFFFFF;
    FD.FAnaKanal := $FFFFFFFF;
    FD.FIRQKanal := $FFFFFFFF;

    TSATAAygiti(FD).FOzellikler := 0;

    if(FD.AygitTipi = fdaSATA) then
    begin

      FD.FOku := @TSATAAygiti(FD).Oku;
      FD.FYaz := @TSATAAygiti(FD).Yaz;

      FD.FSilindirSayisi := FSilindirSayisi;
      FD.FKafaSayisi := FKafaSayisi;
      FD.FIzBasinaSektorSayisi := FIzBasinaSektorSayisi;
      FD.FToplamSektorSayisi := FSilindirSayisi * FKafaSayisi * FIzBasinaSektorSayisi;
    end;
  end;
end;

{==============================================================================
  pci aygıt erişim bayraklarını etkinleştirir
 ==============================================================================}
procedure TAHCI.AygitErisiminiEtkinlestir;
var
  EskiDeger,
  i: TSayi2;
begin

  EskiDeger := GPCIAygitlar.Oku2(FPCIAygit.FYol, FPCIAygit.FAygit,
    FPCIAygit.FIslev, PCI_KOMUT);

  // 1. bit = bellek erişimini etkinleştir, 2. bit = aygıtı master olarak belirle
  i := 2 or 4;
  if((EskiDeger and i) = i) then Exit;
  GPCIAygitlar.Yaz2(FPCIAygit.FYol, FPCIAygit.FAygit,
    FPCIAygit.FIslev, PCI_KOMUT, (EskiDeger or i));
end;

{==============================================================================
  çalışma içerisindeki akışlarını başlatır
 ==============================================================================}
procedure TAHCI.AkisiBaslat;
begin

  // FIS Receive motorunu başlat
  FPortYazmac^.KomDrm := (FPortYazmac^.KomDrm or (KD_CBY_AA or KD_BASLA));

  while (FPortYazmac^.KomDrm and (KD_CBY_AC or KD_CBY_KLC)) <>
    (KD_CBY_AC or KD_CBY_KLC) do;
end;

{==============================================================================
  çalışma içerisindeki akışlarını durdurur
 ==============================================================================}
procedure TAHCI.AkisiDurdur;
begin

  // cby aktif + komut işleme aktif bayraklarını pasifleştir
  FPortYazmac^.KomDrm := (FPortYazmac^.KomDrm and not(KD_CBY_AA or KD_BASLA));

  // pasifleştirme durumu gerçekleşene kadar bekle
  while (FPortYazmac^.KomDrm and (KD_CBY_AC or KD_CBY_KLC)) <> 0 do;
end;

{==============================================================================
  sata aygıt değerlerini alır
 ==============================================================================}
procedure TAHCI.SATAAygitDegerleriniAl;
var
  KomutBasligi: PKomutBasligi;
  KomutTablosu: PKomutTablosu;
  CBYBellek: Isaretci;
  Bellek: PATA4;

  procedure AygitModeliniAl;
  var
    i: TSayi4;
    s: string;
  begin

    s := '';

    for i := 27 to 46 do
    begin
      s := s + Chr(PByte(Bellek)[i * 2 + 1]);
      s := s + Chr(PByte(Bellek)[i * 2]);
    end;

    s := Trim(s);

    //SISTEM_MESAJ(mtUyari, RENK_KIRMIZI, 'Model: %s', [Model]);
  end;
begin

  if(FAygitMevcut) then
  begin

    GetMem(KomutBasligi, 4096);
    GetMem(KomutTablosu, 4096);
    GetMem(CBYBellek, 4096);
    GetMem(Bellek, 512);

    FillChar(KomutBasligi^, 4096, 0);
    FillChar(KomutTablosu^, 4096, 0);
    FillChar(CBYBellek^, 4096, 0);
    FillChar(Bellek^, 512, 0);

    // bellek adres atamaları
    FPortYazmac^.KLADR  := TSayi4(KomutBasligi);
    FPortYazmac^.KLADRU := 0;
    FPortYazmac^.CBYAdr  := TSayi4(CBYBellek);
    FPortYazmac^.CBYAdrU := 0;

    AkisiBaslat;

    // komut başlık yapısı
    KomutBasligi^.Bayraklar := 5;        // FCBYBellek dword olarak uzunluğu
    KomutBasligi^.FATTS := 1;            // TFATT girdi sayısı
    KomutBasligi^.BS := 0;               // aktarılan bayt sayısı
    KomutBasligi^.KTTA := TSayi4(KomutTablosu);
    KomutBasligi^.KTTAU := 0;

    // komut tablosu yapısı
    FillChar(KomutTablosu^, SizeOf(TKomutTablosu), 0);
    KomutTablosu^.FATT[0].VTA := TSayi4(Bellek);
    KomutTablosu^.FATT[0].BS := (512 - 1) or (1 shl 31);

    KomutTablosu^.CBYKomut[0] := $27;      // tip
    KomutTablosu^.CBYKomut[1] := $80;      // komut
    KomutTablosu^.CBYKomut[2] := $EC;      // aygıt tanı komutu

    while (FPortYazmac^.GDV and (GDV_MESGUL or GDV_VAISTEK)) <> 0 do;

    FPortYazmac^.KomutSorun := 1;
    while (FPortYazmac^.KomutSorun and 1) <> 0 do;

    if (FPortYazmac^.Kesme and (1 shl 30)) <> 0 then
    begin

      FreeMem(Bellek, 4096);
      FreeMem(CBYBellek, 4096);
      FreeMem(KomutTablosu, 4096);
      FreeMem(KomutBasligi, 4096);
      Exit;
    end;

    if(KomutBasligi^.BS <> 512) then
    begin

      FreeMem(Bellek, 4096);
      FreeMem(CBYBellek, 4096);
      FreeMem(KomutTablosu, 4096);
      FreeMem(KomutBasligi, 4096);
      Exit;
    end;

    //AygitModeliniAl;

    FSilindirSayisi := Bellek^.SilindirSayisi;
    FKafaSayisi := Bellek^.KafaSayisi;
    FIzBasinaSektorSayisi := Bellek^.IzBasinaSektor;
    FToplamSektorSayisi := FSilindirSayisi * FKafaSayisi * FIzBasinaSektorSayisi;

    AkisiDurdur;

    FreeMem(Bellek, 4096);
    FreeMem(CBYBellek, 4096);
    FreeMem(KomutTablosu, 4096);
    FreeMem(KomutBasligi, 4096);
  end;
end;

{==============================================================================
  lba modunda 28 bitlik disk sektör okuma işlevi - çoklu okuma
 ==============================================================================}
function TAHCI.Oku(AIlkSektor, ASektorSayisi: TSayi4; ABellekAdresi: Isaretci): TSayi4;
var
  KomutBasligi: PKomutBasligi;
  KomutTablosu: PKomutTablosu;
  CBYBellek: Isaretci;
begin

  Result := HATA_AYGITMESGUL;

  if(FAygitMevcut) then
  begin

    GetMem(KomutBasligi, 4096);
    GetMem(CBYBellek, 4096);
    GetMem(KomutTablosu, 4096);

    FillChar(KomutBasligi^, 4096, 0);
    FillChar(CBYBellek^, 4096, 0);
    FillChar(KomutTablosu^, 4096, 0);

    // bellek adres atamaları
    FPortYazmac^.KLADR  := TSayi4(KomutBasligi);
    FPortYazmac^.KLADRU := 0;
    FPortYazmac^.CBYAdr  := TSayi4(CBYBellek);
    FPortYazmac^.CBYAdrU := 0;

    AkisiBaslat;

    // komut başlık yapısı
    KomutBasligi^.Bayraklar := 5;        // FCBYBellek dword olarak uzunluğu
    KomutBasligi^.FATTS := 1;            // TFATT girdi sayısı
    KomutBasligi^.BS := 0;               // aktarılan bayt sayısı
    KomutBasligi^.KTTA := TSayi4(KomutTablosu);
    KomutBasligi^.KTTAU := 0;

    // komut tablosu yapısı
    FillChar(KomutTablosu^, SizeOf(TKomutTablosu), 0);
    KomutTablosu^.FATT[0].VTA := TSayi4(ABellekAdresi);
    KomutTablosu^.FATT[0].BS := ((ASektorSayisi * 512) - 1) or (1 shl 31);

    with KomutTablosu^ do
    begin
      CBYKomut[0]  := $27;        // tip
      CBYKomut[1]  := $80;        // komut
      CBYKomut[2]  := $25;        // gelişmiş dma okuma işlemi
      CBYKomut[4]  := TSayi1(AIlkSektor and $FF);
      CBYKomut[5]  := TSayi1((AIlkSektor shr 8) and $FF);
      CBYKomut[6]  := TSayi1((AIlkSektor shr 16) and $FF);
      CBYKomut[7]  := $40;        // $40 = lba modu
      CBYKomut[8]  := TSayi1((AIlkSektor shr 24) and $FF);
      CBYKomut[12] := TSayi1(ASektorSayisi and $FF);
      CBYKomut[13] := TSayi1((ASektorSayisi shr 8) and $FF);
    end;

    while (FPortYazmac^.GDV and (GDV_MESGUL or GDV_VAISTEK)) <> 0 do;

    FPortYazmac^.KomutSorun := 1;
    while (FPortYazmac^.KomutSorun and 1) <> 0 do;

    if (FPortYazmac^.Kesme and (1 shl 30)) <> 0 then
    begin

      FreeMem(KomutTablosu, 4096);
      FreeMem(CBYBellek, 4096);
      FreeMem(KomutBasligi, 4096);
      Exit;
    end;

    if KomutBasligi^.BS <> (ASektorSayisi * 512) then
    begin

      FreeMem(KomutTablosu, 4096);
      FreeMem(CBYBellek, 4096);
      FreeMem(KomutBasligi, 4096);
      Exit;
    end;

    AkisiDurdur;

    FreeMem(KomutTablosu, 4096);
    FreeMem(CBYBellek, 4096);
    FreeMem(KomutBasligi, 4096);

    Result := HATA_YOK;
  end;
end;

{==============================================================================
  sata aygıtı oluşturma işlevi
 ==============================================================================}
constructor TSATAAygiti.Create;
begin

  inherited Create;
end;

{==============================================================================
  sata aygıtı yok etme işlevi
 ==============================================================================}
destructor TSATAAygiti.Destroy;
begin

  inherited Destroy;
end;

{==============================================================================
  lba modunda 28 bitlik disk sektör okuma işlevi
 ==============================================================================}
function TSATAAygiti.Oku(AIlkSektor, ASektorSayisi: TSayi4; ABellekAdresi: Isaretci): TSayi4;
begin

  Result := FAHCI.Oku(AIlkSektor, ASektorSayisi, ABellekAdresi);
end;

{==============================================================================
  lba modunda 28 bitlik disk sektör yazma işlevi
 ==============================================================================}
function TSATAAygiti.Yaz(AIlkSektor, ASektorSayisi: TSayi4; ABellekAdresi: Isaretci): TSayi4;
begin

  Result := 1;
end;

end.
