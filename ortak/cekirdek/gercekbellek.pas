{==============================================================================

  Kodlayan: Fatih KILIÇ
  Telif Bilgisi: haklar.txt dosyasýna bakýnýz

  Dosya Adý: gercekbellek.pas
  Dosya Ýþlevi: gerçek (fiziksel) bellek yönetim iþlevlerini içerir

  Güncelleme Tarihi: 13/12/2026

 ==============================================================================}
{$mode objfpc}
unit gercekbellek;

interface

uses paylasim;

const
  BELLEK_HARITA_ADRESI: PSayi4 = PSayi4($0560D00);

  // sistem (çekirdek) için ayrýlmýþ RAM = 10MB
  SISTEME_AYRILMIS_RAM  = $0A00000;

var
  BellekDegeriniGoster: Boolean = False;

type
  PHafiza = ^THafiza;
  THafiza = record
    U,                  // tahsis edilen bellek uzunluðu
    F: TSayi4;          // U deðerinin 4 byte'ýn katlarýna yuvarlanmasý için gereken byte sayýsý (fark)
    BO,                 // bir önceki tahsis edilen bellek bölgesinin yapýsý
    BS: Isaretci;       // bir sonraki tahsis edilen bellek bölgesinin yapýsý
  end;

type
  PGercekBellek = ^TGercekBellek;
  TGercekBellek = object
  private
    FToplamRAM, FToplamBlok,
    FAyrilmisBlok, FKullanilmisBlok: TSayi4;
  public
    procedure Yukle;
    function ToplamBellekMiktariniAl: TSayi4;
    function BosBellekBul(AIstenenBlokSayisi: TSayi4): TISayi4;
    function Ayir(AIstenenBellek: TSayi4): Isaretci;
    procedure YokEt(ABellekAdresi: Isaretci; ABellekUzunlugu: TSayi4);
  published
    property ToplamRAM: TSayi4 read FToplamRAM write FToplamRAM;
    property ToplamBlok: TSayi4 read FToplamBlok write FToplamBlok;
    property AyrilmisBlok: TSayi4 read FAyrilmisBlok write FAyrilmisBlok;
    property KullanilmisBlok: TSayi4 read FKullanilmisBlok write FKullanilmisBlok;
  end;

var
  GGercekBellek: TGercekBellek;
  BellekYonetimFPC: TMemoryManager;
  GercekBellekKilit: TSayi4 = 0;

function ELRGetMem(AUzunluk: TSayi4): Isaretci;
function ELRFreeMemSize(ABellek: Isaretci; AUzunluk: TSayi4): TSayi4;

function ELRFreeMem(ABellek: Isaretci): TSayi4;
function ELRAllocMem(AUzunluk: TSayi4): Isaretci;
function ELRReAllocMem(var ABellek: Isaretci; AUzunluk: TSayi4): Isaretci;
function ELRMemSize(ABellekAdresi: Isaretci): TSayi4;
function Yasla4Byte(ADeger: TSayi4): TSayi4;

implementation

uses sistemmesaj;

{==============================================================================
  bellek yükleme / haritalama iþlevlerini gerçekleþtirir
 ==============================================================================}
procedure TGercekBellek.Yukle;
var
  i, ToplamBellekMiktari: TSayi4;
  Bellek: PSayi4;
begin

  ToplamBellekMiktari := ToplamBellekMiktariniAl;

  // sistemdeki toplam RAM miktarý
  FToplamRAM := ToplamBellekMiktari;

  // RAM miktarýný blok sayýsýna çevir. (1 blok = 4K)
  FToplamBlok := (FToplamRAM shr 12);

  // çekirdek için bellek ayrýmýný gerçekleþtir
  i := (SISTEME_AYRILMIS_RAM shr 12);
  FAyrilmisBlok := i;
  FKullanilmisBlok := i;

  // tüm belleði boþ olarak iþaretle
  Bellek := BELLEK_HARITA_ADRESI;
  for i := 0 to FToplamBlok - 1 do
  begin

    Bellek^ := $00000000;
    Inc(Bellek);
  end;

  // sisteme ayrýlan belleði "kullanýlýyor" olarak iþaretle
  Bellek := BELLEK_HARITA_ADRESI;
  for i := 0 to AyrilmisBlok - 1 do
  begin

    Bellek^ := $FFFFFFFF;
    Inc(Bellek);
  end;

  // çekirdek bellek yönetim iþlevlerini yükle
  BellekYonetimFPC.NeedLock := False;     // eski iþlev
  BellekYonetimFPC.GetMem := @ELRGetMem;
  BellekYonetimFPC.FreeMem := @ELRFreeMem;
  BellekYonetimFPC.FreeMemSize := @ELRFreeMemSize;
  BellekYonetimFPC.AllocMem := @ELRAllocMem;
  BellekYonetimFPC.ReAllocMem := @ELRReAllocMem;
  BellekYonetimFPC.MemSize := @ELRMemSize;
  BellekYonetimFPC.InitThread := nil;
  BellekYonetimFPC.DoneThread := nil;
  BellekYonetimFPC.RelocateHeap := nil;
  BellekYonetimFPC.GetHeapStatus := nil;
  BellekYonetimFPC.GetFPCHeapStatus := nil;

  SetMemoryManager(BellekYonetimFPC);
end;

{==============================================================================
  toplam bellek miktarýný hesaplar
 ==============================================================================}
{$asmmode intel}
function TGercekBellek.ToplamBellekMiktariniAl: TSayi4;
var
  i: TSayi4;
begin
asm
  pushad

  // önbellek iþlemini durdur
  mov   eax,cr0
  and   eax,not($40000000 + $20000000)
  or    eax,$40000000
  mov   cr0,eax
  wbinvd

  xor   edi,edi
  mov   ebx,'1234'
@tekrar:
  add   edi,$100000
  xchg  ebx,DWORD[edi]
  cmp   DWORD[edi],'1234'
  xchg  ebx,DWORD[edi]
  je    @tekrar

  // önbellek iþlemine devam et
  and   eax,not($40000000 + $20000000)
  mov   cr0,eax

  mov   i,edi

  popad
end;

  Result := i;
end;

{==============================================================================
  boþ bellek alanýný ayýrýr ve bellek bölgesini sýfýrlar
  bilgi: istenen bellek miktarý 4096 byte ve katlarý olarak tahsis edilir
  1    byte..4096 byte arasý 1 blok
  4097 byte..8192 byte arasý 2 blok tahsis edilir
 ==============================================================================}
function TGercekBellek.Ayir(AIstenenBellek: TSayi4): Isaretci;
var
  IlkBlok: TISayi4;
  IstenenBellek, BlokSayisi,
  i: TSayi4;
  Bellek: PSayi4;
begin

  // istenen bellek boyutu 0 ise hata vererek çýk
  if(AIstenenBellek = 0) then Exit(nil);

  // AIstenenBellek = byte türünden istenen bellek miktarý
  // 1..4096 arasý 1 blok tasarýmý
  IstenenBellek := AIstenenBellek - 1;

  BlokSayisi := (IstenenBellek shr 12) + 1;

  // boþ bellek alaný bul
  IlkBlok := BosBellekBul(BlokSayisi);
  if(IlkBlok < 0) then Exit(nil);

  Bellek := BELLEK_HARITA_ADRESI;
  Inc(Bellek, IlkBlok);

  // bellek bloðunu kullanýlýyor olarak iþaretle
  for i := 0 to BlokSayisi - 1 do
  begin

    Bellek^ := AIstenenBellek;
    Inc(Bellek);
  end;

  // bellek bölgesini sýfýr ile doldur
  i := (IlkBlok shl 12);
  FillByte(Isaretci(i)^, BlokSayisi shl 12, 0);

  Inc(FKullanilmisBlok, BlokSayisi);

  //SISTEM_MESAJ(mtBilgi, RENK_KIRMIZI, 'Ayrýlan: Blok Sayýsý: %d', [BlokSayisi]);
  //SISTEM_MESAJ(mtBilgi, RENK_KIRMIZI, 'Ayrýlan: Ýlk Blok: %d', [IlkBlok]);

  Result := Isaretci(i);
end;

{==============================================================================
  ayrýlmýþ belleði iptal eder
 ==============================================================================}
procedure TGercekBellek.YokEt(ABellekAdresi: Isaretci; ABellekUzunlugu: TSayi4);
var
  IlkBlok, BlokSayisi,
  BellekUzunlugu,
  i, BU, BlokNo: TSayi4;
  Bellek: PSayi4;
begin

  if(ABellekAdresi = nil) then Exit;

  if(ABellekUzunlugu = 0) then
  begin

    BlokNo := (TSayi4(ABellekAdresi) shr 12);

    Bellek := BELLEK_HARITA_ADRESI;
    Inc(Bellek, BlokNo);

    BU := PSayi4(Bellek)^;

  end else BU := ABellekUzunlugu;

  BellekUzunlugu := BU - 1;

  // bellek adresini ve uzunluðunu blok numarasýna çevir
  IlkBlok := (TSayi4(ABellekAdresi) shr 12);
  BlokSayisi := (BellekUzunlugu shr 12) + 1;

  Bellek := BELLEK_HARITA_ADRESI;
  Inc(Bellek, IlkBlok);

  // belirtilen blok sayýsý kadar iptal iþlemi gerçekleþtir
  for i := 0 to BlokSayisi - 1 do
  begin

    Bellek^ := 0;
    Inc(Bellek);
  end;

  Dec(FKullanilmisBlok, BlokSayisi);

  //SISTEM_MESAJ(mtBilgi, RENK_KIRMIZI, 'Yokedilen: Blok Sayýsý: %d', [BlokSayisi]);
  //SISTEM_MESAJ(mtBilgi, RENK_KIRMIZI, 'Yokedilen: Ýlk Blok: %d', [IlkBlok]);
end;

{==============================================================================
  boþ bellek alaný bulur (not : bulunan boþ alan ayrýlmaz)
 ==============================================================================}
function TGercekBellek.BosBellekBul(AIstenenBlokSayisi: TSayi4): TISayi4;
var
  Bellek: PSayi4;
  AranacakIlkBlok, AranacakSonBlok,
  BulunanIlkBlok, i: TSayi4;
  BellekBulundu: Boolean;
begin

  AranacakIlkBlok := FAyrilmisBlok;
  AranacakSonBlok := ToplamBlok;

  Bellek := BELLEK_HARITA_ADRESI;
  Inc(Bellek, AranacakIlkBlok);

  // ayrýlmýþ bloktan toplam blok sayýsýna kadar tüm bellek bloklarýný ara
  while (AranacakIlkBlok < AranacakSonBlok) do
  begin

    // eðer boþ blok var ise ...
    if(Bellek^ = $00000000) then
    begin

      // bulunan blok numarasýný kaydet
      BulunanIlkBlok := AranacakIlkBlok;
      BellekBulundu := True;

      // talep edilen blok kadar arama yap
      for i := 0 to AIstenenBlokSayisi - 1 do
      begin

        // eðer aranan blok daha önce ayrýldýysa arama iþlemini durdur
        if(Bellek^ <> $00000000) then
        begin

          BellekBulundu := False;
          Break;
        end
        else
        begin

          // aksi halde bir sonraki bloða bak
          Inc(Bellek);
          Inc(AranacakIlkBlok);
        end;
      end;

      if(BellekBulundu) then
      begin

        // istenen bloklar ardýþýk olarak boþ ise
        // ilk blok numarasýný geri döndür ve çýk
        Result := BulunanIlkBlok;
        Exit;
      end;
    end
    else
    begin

      Inc(Bellek);
      Inc(AranacakIlkBlok);
    end;
  end;

  Result := HATA_TUMBELLEKKULLANIMDA;
end;

{==============================================================================
  istenen miktarda bellek ayýr - fpc + çekirdek iþlevleri için
 ==============================================================================}
function ELRGetMem(AUzunluk: TSayi4): Isaretci;
begin

  Result := GGercekBellek.Ayir(AUzunluk);

  {if(BellekDegeriniGoster) then begin
  SISTEM_MESAJ(mtBilgi, RENK_KIRMIZI, 'ELRGetMem.Result: $%x', [Result]);
  SISTEM_MESAJ(mtBilgi, RENK_KIRMIZI, 'ELRGetMem.AUzunluk: %d', [AUzunluk]); end;}
end;

{==============================================================================
  sistemden alýnan belleði serbest býrak - fpc + çekirdek iþlevleri için
 ==============================================================================}
function ELRFreeMemSize(ABellek: Isaretci; AUzunluk: TSayi4): TSayi4;
begin

  {if(BellekDegeriniGoster) then begin
  SISTEM_MESAJ(mtBilgi, RENK_KIRMIZI, 'ELRFreeMemSize.ABellek: $%x', [ABellek]);
  SISTEM_MESAJ(mtBilgi, RENK_KIRMIZI, 'ELRFreeMemSize.AUzunluk: %d', [AUzunluk]); end;}

  GGercekBellek.YokEt(ABellek, AUzunluk);
  Result := 0;
end;

{==============================================================================
  sistemden alýnan belleði serbest býrak - fpc + çekirdek iþlevleri için
 ==============================================================================}
function ELRFreeMem(ABellek: Isaretci): TSayi4;
begin

  ELRFreeMemSize(ABellek, 0);
  Result := 0;
end;

{==============================================================================
  tahsis edilen belleðin ayrýlan uzunluðunu al - fpc + çekirdek iþlevleri için
 ==============================================================================}
function ELRMemSize(ABellekAdresi: Isaretci): TSayi4;
var
  BlokNo: TSayi4;
  BellekAdresi: PSayi4;
begin

  // bellek adresinin blok numarasýný belirle
  BlokNo := (TSayi4(ABellekAdresi) shr 12);

  BellekAdresi := BELLEK_HARITA_ADRESI;
  Inc(BellekAdresi, BlokNo);

  Result := PSayi4(BellekAdresi)^;
end;

{==============================================================================
  istenen miktarda bellek ayýr - fpc + çekirdek iþlevleri için
 ==============================================================================}
function ELRAllocMem(AUzunluk: TSayi4): Isaretci;
begin

  Result := ELRGetMem(AUzunluk);
end;

{==============================================================================
  mevcut belleði yeniden boyutlandýr - fpc + çekirdek iþlevleri için
 ==============================================================================}
function ELRReAllocMem(var ABellek: Isaretci; AUzunluk: TSayi4): Isaretci;
var
  Bellek: Isaretci;
  EskiBellekU: TSayi4;
  VeriU: TSayi4;
begin

  // bellek deðeri belirtilmediyse yeni bellek ayýr
  if(ABellek = nil) then Exit(ELRGetMem(AUzunluk));

  // uzunluðun sýfýr olmasý belleðin serbest býrakýlmasý anlamýna gelir
  if(AUzunluk = 0) then
  begin

    ELRFreeMem(ABellek);
    ABellek := nil;
    Exit(nil);
  end;

  // mevcut bellek uzunluðu
  EskiBellekU := ELRMemSize(ABellek);

  // istenen yeni belleði tahsis et
  Bellek := ELRGetMem(AUzunluk);
  if(Bellek = nil) then Exit(nil);

  // mevcut veriyi yeni yerine kopyala
  if(EskiBellekU < AUzunluk) then
    VeriU := EskiBellekU
  else VeriU := AUzunluk;

  Move(ABellek^, Bellek^, VeriU);

  ELRFreeMem(ABellek);
  ABellek := Bellek;

  Result := Bellek;
end;

{==============================================================================
  verilen deðeri 4'ün katlarýna yuvarlar
 ==============================================================================}
function Yasla4Byte(ADeger: TSayi4): TSayi4;
var
  i: TSayi4;
begin

  if((ADeger and 3) = 0) then

    Result := ADeger
  else
  begin

    i := ADeger;
    i := i shr 2;
    Inc(i);
    i := i shl 2;
    Result := i;
  end;
end;

end.
