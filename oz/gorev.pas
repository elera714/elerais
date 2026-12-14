{==============================================================================

  Kodlayan: Fatih KILIÇ
  Telif Bilgisi: haklar.txt dosyasýna bakýnýz

  Dosya Adý: gorev.pas
  Dosya Ýþlevi: görev (program) yönetim iþlevlerini içerir

  Güncelleme Tarihi: 14/12/2026

 ==============================================================================}
{$mode objfpc}
{$asmmode intel}
unit gorev;

interface

uses paylasim, gn_masaustu, gorselnesne, sysutils;

type
  TBilgiMesajTipi = (bmtBilgi, bmtAyrinti);

const
  // çalýþma seviye numaralarý (0..3)
  CALISMA_SEVIYE0 = 0;
  CALISMA_SEVIYE1 = 1;
  CALISMA_SEVIYE2 = 2;
  CALISMA_SEVIYE3 = 3;

const
  // bir görev için tanýmlanan üst sýnýr olay sayýsý
  // olay belleði 4K olarak tanýmlanmýþtýr. 4096 / SizeOf(TOlay)
  USTSINIR_OLAY         = 64;
  // program yýðýný (stack) için ayrýlacak bellek (*4K)
  PROGRAM_YIGIN_BELLEK  = TSayi4(5 * 4096);
  // defter programý için program belleðinde ayrýlacak alan (1MB)
  DEFTER_BELLEK_U       = TSayi4(1 * 4096 * 4096);

type
  TDosyaTip = (dtBilinmiyor, dtDiger, dtCalistirilabilir, dtSurucu, dtResim,
    dtBelge, dtSes);

type
  TDosyaIliskisi = record
    Uzanti: string[5];            // iliþki kurulacak dosya uzantýsý
    Uygulama: string[30];         // uzantýnýn iliþkili olduðu program adý
    DosyaTip: TDosyaTip;          // uzantýnýn iliþkili olduðu dosya tipi
  end;

type
  TGorev = class
    FKimlik: TKimlik;                   // görev kimlik numarasý
    FSeviyeNo: TSayi4;                  // görevin çalýþma seviye numarasý (0..3)
    FDurum: TGorevDurum;                // görev çalýþma durumu

    FBellekBaslAdr: TSayi4;             // görevin yüklendiði bellek baþlangýç adresi
    FKodBaslAdr: TSayi4;                // görev kodlarýnýn ilk çalýþmaya baþlayacaðý bellek adresi

    FBellekUz: TSayi4;                  // görevin kullandýðý bellek uzunluðu (*4K)
    FYiginBellekUz: TSayi4;             // görev yýðýnýnýn bellek uzunluðu (*4K)
    FIhtiyacBellekUz: TSayi4;           // görev için (defter vb.) ihtiyaç duyulan bellek miktarý (*4K)
    FToplamBellekUz: TSayi4;            // görevin byte olarak kullandýðý tüm bellek kaynaklar toplamý

    FAktifMasaustu: TMasaustu;          // görevin çalýþtýðý aktif masaüstü
    FAktifPencere: TGorselNesne;        // görevin sahip olduðu pencere

    FGrvSayac: TSayi4;                  // zamanlayýcý her tetiklendiðinde artan görev deðiþim sayacý

    FCalismaSureMS,                     // görevin çalýþacaðý süre (irq0 tick sayýsý)
    FCalismaSureSayac: TSayi4;          // görevin çalýþacaðý sürenin sayaç deðeri

    // bilgi: olaylar hýzlýlýk amacýyla döngüsel okuma / yazma yapmaktadýr
    FOlayBellekAdresi: POlay;           // göreve ait olaylarýn yerleþtirileceði bellek bölgesi
    FOlayYazmaImlec,                    // olay okuma imleci
    FOlayOkumaImlec: TSayi4;            // görev yazma imleci

    // göreve baðlý pencere için toplam 32 olay için bayrak deðerleri
    // 0. bit CO_CIZIM bayraðý -> göreve baðlý pencere çizildiðinde aktifleþtirilen bayrak
    FOlayBayraklari: TSayi4;            // CO_CIZIM vb olaylarýn aktifleþtirdiði bayraklar

    FDosyaSonIslemDurum: TISayi4;       // göreve ait son dosya iþlem sonuç deðeri

    // hata ile ilgili deðerlerin yerleþtirileceði deðiþkenler
    FHataKodu: TISayi4;                 // hata kodu

    FDosyaAdi,                          // görev dosya adý
    FProgramAdi: string;                // program adý

    FKayitliESP: TSayi4;                // çekirdek yýðýn iþaretçisi - görev deðiþikliði için

    // her bir görevin (ring3) görev geçisinde kullanýlacak ring0 esp deðeri
    // TSS.ESP0 deðeri - görev deðiþikliði için
    FRing0ESP: TSayi4;

    // görev yazmaçlarý
    FCS, FDS, FES, FSS,
    FEAX, FEBX, FECX, FEDX, FESI, FEDI, FESP, FEBP,
    FEIP, FEFLAGS, FRing3ESP, FRing3SS: TSayi4;

    constructor Create(AKimlik: TKimlik);
  end;

type
  TGorevler = class
  private
    FGorevListesi: array[0..USTSINIR_GOREVSAYISI - 1] of TGorev;
    function Al(ASiraNo: TISayi4): TGorev;
    procedure BilgiMesajiDugmeOlayIsle(AGonderici: TGorselNesne; AOlay: TOlay);
    procedure BilgiMesajiPencereOlayIsle(AGonderici: TGorselNesne; AOlay: TOlay);
    procedure Yaz(ASiraNo: TISayi4; AGorev: TGorev);
  public
    FAktifGrv: TISayi4;                 // o an çalýþan program
    FCalisanGorevSayisi: TSayi4;        // oluþturulan / çalýþan program sayýsý
    FAktifGrvBelAdr: TSayi4;            // o an çalýþan programýn belleðe yüklendiði adres
    FGorevDegisimSayisi: TSayi4;        // çekirdek baþladýðý andan itibaren gerçekleþtirilen görev deðiþim sayýsý
    FGorevBayrakDegeri: TSayi4;         // her görev çalýþtýrma / sonlandýrma / aktifleþtirme durumunda 1 artýrýlýr
    FGorevDegisimBayragi: TSayi4;       // görev deðiþim bayraðý: 0 = görev deðiþtirme, 1 = görev deðiþtir
    constructor Create;
    property Gorev[ASiraNo: TISayi4]: TGorev read Al write Yaz;
    function GorevOlustur: TGorev;
    function GorevKimligiAl(AGorevAdi: string): TKimlik;
    procedure SecicileriOlustur(AKimlik, ABellekBaslAdr, AUzunluk,
      AKodBasAdresi, AYiginBasAdresi: TSayi4);
    procedure IlkCalismaYigininiOlustur(AKimlik: TSayi4);
    function Calistir(ATamDosyaYolu: string; ASeviyeNo: TSayi4): TGorev;
    procedure OlayEkle(AGorevKimlik: TKimlik; AOlay: TOlay);
    function OlayAl(AKimlik: TSayi4; var AOlay: TOlay): Boolean;
    function GorevBul(AGorevKimlik: TKimlik): TGorev;
    function GorevAl(AGorevKimlik: TKimlik = -1): TGorev;
    procedure DurumDegistir(AGorevKimlik: TKimlik; AGorevDurum: TGorevDurum);
    procedure GorevSayaciYaz(AGorevKimlik: TKimlik; ASayacDegeri: TSayi4);
    procedure Isaretle(AGorevKimlik: TKimlik; const ASonlanmaSebebi: TISayi4 = -1);
    function Sonlandir(AGorevKimlik: TKimlik; const ASonlanmaSebebi: TISayi4 = -1): TISayi4;
    function CalisacakYeniGoreviBul: TKimlik;
    function PencereSahipGorevSayisiniAl(AMasaustuKimlik: TKimlik = -1): TSayi4;
    function PencereSahipGorevBilgisiAl(AGorevSiraNo: TISayi4;
      AMasaustuKimlik: TKimlik = -1): TProgramKayit;
    function GorevSiraNumarasiniAl(AGorevSiraNo: TISayi4): TKimlik;
    function GorevBilgisiAl(AGorevSiraNo: TISayi4): TGorev;
    procedure IsaretlenenGorevleriSonlandir;
    function GorevBayrakDegeriniAl: TSayi4;
    function IliskiliProgramAl(ADosyaUzanti: string): TDosyaIliskisi;
    procedure BilgiMesajiGoster(ABilgiMesajTipi: TBilgiMesajTipi;
      ABaslik, AMesaj: AnsiString);
  end;

var
  GGorevler: TGorevler;
  GorevKilit: TSayi4 = 0;
  OlayKilit: TSayi4 = 0;

implementation

uses gdt, dosyalar, sistemmesaj, zamanlayici, gn_islevler, gn_dugme, gn_pencere,
  islevler, gn_etiket, gn_defter;

const
  IstisnaAciklamaListesi: array[0..15] of string = (
    ('Sýfýra Bölme Hatasý'),
    ('Hata Ayýklama'),
    ('Engellenemeyen Kesme'),
    ('Durma Noktasý'),
    ('Taþma Hatasý'),
    ('Dizi Aralýðý Aþma Hatasý'),
    ('Hatalý Ýþlemci Kodu'),
    ('Matematik Ýþlemci Mevcut Deðil'),
    ('Çifte Hata'),
    ('Matematik Ýþlemci Yazmaç Hatasý'),
    ('Hatalý TSS Giriþi'),
    ('Yazmaç Mevcut Deðil'),
    ('Yýðýn Hatasý'),
    ('Genel Koruma Hatasý'),
    ('Sayfa Hatasý'),
    ('Hata No: 15 - Tanýmlanmamýþ'));

const
  ILISKILI_UYGULAMA_SAYISI = 17;
  IliskiliUygulamaListesi: array[0..ILISKILI_UYGULAMA_SAYISI - 1] of TDosyaIliskisi = (
    (Uzanti: 'c';    Uygulama: '';             DosyaTip: dtCalistirilabilir),

    (Uzanti: 's';    Uygulama: '';             DosyaTip: dtSurucu),

    (Uzanti: 'asm';   Uygulama: 'defter.c';     DosyaTip: dtBelge),
    (Uzanti: 'ayar';  Uygulama: 'defter.c';     DosyaTip: dtBelge),
    (Uzanti: 'bat';   Uygulama: 'defter.c';     DosyaTip: dtBelge),
    (Uzanti: 'inc';   Uygulama: 'defter.c';     DosyaTip: dtBelge),
    (Uzanti: 'ini';   Uygulama: 'defter.c';     DosyaTip: dtBelge),
    (Uzanti: 'log';   Uygulama: 'defter.c';     DosyaTip: dtBelge),
    (Uzanti: 'lpr';   Uygulama: 'defter.c';     DosyaTip: dtBelge),
    (Uzanti: 'kayýt'; Uygulama: 'defter.c';     DosyaTip: dtBelge),
    (Uzanti: 'md';    Uygulama: 'defter.c';     DosyaTip: dtBelge),
    (Uzanti: 'pas';   Uygulama: 'defter.c';     DosyaTip: dtBelge),
    (Uzanti: 'sh';    Uygulama: 'defter.c';     DosyaTip: dtBelge),
    (Uzanti: 'txt';   Uygulama: 'defter.c';     DosyaTip: dtBelge),

    (Uzanti: 'wav';   Uygulama: 'mc.c';         DosyaTip: dtSes),

    (Uzanti: 'bmp';   Uygulama: 'resimgor.c';   DosyaTip: dtResim),

    (Uzanti: '';      Uygulama: 'dsybil.c';     DosyaTip: dtDiger));

var
  DosyaYukleme: TDosyaYukleme;
  FBMPencere: TPencere;
  FBMKapat: TDugme;

{==============================================================================
  görev nesnesi ana yükleme iþlevlerini içerir
 ==============================================================================}
constructor TGorev.Create(AKimlik: TKimlik);
begin

  FKimlik := AKimlik;

  FSeviyeNo := 0;
  FDurum := gdIptal;

  FBellekBaslAdr := 0;
  FKodBaslAdr := 0;

  FBellekUz := 0;
  FYiginBellekUz := 0;
  FIhtiyacBellekUz := 0;
  FToplamBellekUz := 0;

  FAktifMasaustu := nil;
  FAktifPencere := nil;

  FGrvSayac := 0;

  FCalismaSureMS := 0;
  FCalismaSureSayac := 0;

  // görevin fpu / sse alanýný sýfýrla
  FillByte(Isaretci((AKimlik * 512) + $510000)^, 512, 0);

  // görev fpu/sse'i ilk deðerlerle yükle ve durumunu kaydet
  asm
    fninit
    mov   eax,AKimlik
    imul  eax,512
    add   eax,$510000
    fxsave [eax]
  end;

  FOlayBellekAdresi := nil;
  FOlayYazmaImlec := 0;
  FOlayOkumaImlec := 0;

  FOlayBayraklari := 0;

  FDosyaSonIslemDurum := HATA_YOK;

  FHataKodu := 0;

  FDosyaAdi := '';
  FProgramAdi := '';

  FKayitliESP := 0;
  FRing0ESP := 0;
  FCS := 0;
  FDS := 0;
  FSS := 0;
  FESP := 0;
  FEFLAGS := 0;
  FEIP := 0;
end;

{==============================================================================
  görevler nesnesi ana yükleme iþlevlerini içerir
 ==============================================================================}
constructor TGorevler.Create;
var
  i: TISayi4;
begin

  // ilk deðer atamalarý
  FAktifGrv := 0;
  FCalisanGorevSayisi := 0;
  FAktifGrvBelAdr := 0;
  FGorevDegisimSayisi := 0;
  FGorevBayrakDegeri := 0;
  FGorevDegisimBayragi := 1;

  // görev nesnelerini sýfýrla
  for i := 0 to USTSINIR_GOREVSAYISI - 1 do Gorev[i] := nil;
end;

function TGorevler.Al(ASiraNo: TISayi4): TGorev;
begin

  if(ASiraNo >= 0) and (ASiraNo < USTSINIR_GOREVSAYISI) then
    Result := FGorevListesi[ASiraNo]
  else Result := nil;
end;

procedure TGorevler.Yaz(ASiraNo: TISayi4; AGorev: TGorev);
begin

  if(ASiraNo >= 0) and (ASiraNo < USTSINIR_GOREVSAYISI) then
    FGorevListesi[ASiraNo] := AGorev;
end;

{==============================================================================
  çalýþacak uygulama için görev oluþturur
 ==============================================================================}
function TGorevler.GorevOlustur: TGorev;
var
  G: TGorev;
  i: TSayi4;
begin

  // tüm iþlem giriþlerini incele
  for i := 0 to USTSINIR_GOREVSAYISI - 1 do
  begin

    G := Gorev[i];

    // eðer görev giriþi boþ ise
    if(G = nil) then
    begin

      // görev nesnesini diziye ata
      G := TGorev.Create(i);
      Gorev[i] := G;

      // görevi giriþini ayrýlmýþ olarak iþaretle ve çaðýran iþleve geri dön
      G.FDurum := gdOlusturuldu;
      Exit(G);
    end;
  end;

  Result := nil;
end;

{==============================================================================
  görev adýndan görev kimlik numarasýný alýr
 ==============================================================================}
function TGorevler.GorevKimligiAl(AGorevAdi: string): TKimlik;
var
  G: TGorev;
  i: TSayi4;
begin

  // tüm iþlem bellek bölgelerini araþtýr
  for i := 0 to USTSINIR_GOREVSAYISI - 1 do
  begin

    G := Gorev[i];

    // görev boþ deðil ise görev sýra numarasýný bir artýr
    if not(G = nil) and (G.FDosyaAdi = AGorevAdi) then Exit(G.FKimlik);
  end;

  Result := -1;
end;

{==============================================================================
  3. seviye görev için (uygulama) TSS seçicilerini (selektör) oluþturur
 ==============================================================================}
procedure TGorevler.SecicileriOlustur(AKimlik, ABellekBaslAdr, AUzunluk,
  AKodBasAdresi, AYiginBasAdresi: TSayi4);
var
  G: TGorev;
  SeciciCSSiraNo,
  SeciciDSSiraNo,
  Uzunluk: TSayi4;
begin

  G := Gorev[AKimlik];

  Uzunluk := AUzunluk shr 12;

  // uygulamanýn TSS, CS, DS seçicilerini belirle, her bir program 3 seçici içerir
  SeciciCSSiraNo := (G.FKimlik + 1) * 2;
  SeciciDSSiraNo := SeciciCSSiraNo + 1;

  // uygulama için CS selektörünü oluþtur
  // kod seçicisi (CS)
  // Eriþim  : 1 = mevcut, 11 = DPL3, 11 = kod segment, 0 = dallanýlamaz, 1 = okunabilir, 0 = eriþilmedi
  // Esneklik: 1 = gran = 4K çözünürlük, 1 = 32 bit, 0, 1 = bana tahsis edildi, 1111 = uzunluk 16..19 bit
  GDTRGirdisiEkle(SeciciCSSiraNo, ABellekBaslAdr, Uzunluk, %11111010, %11010000);
  // uygulama için DS selektörünü oluþtur
  // veri seçicisi (DS)
  // Eriþim  : 1 = mevcut, 11 = DPL3, 10 = veri yazmaç, 0 = artarak büyüyen, 1 = yazýlabilir, 0 = eriþilmedi
  // Esneklik: 1 = gran = 4K çözünürlük, 1 = 32 bit, 0, 1 = bana tahsis edildi, 1111 = uzunluk 16..19 bit
  GDTRGirdisiEkle(SeciciDSSiraNo, ABellekBaslAdr, Uzunluk, %11110010, %11010000);

  G.FCS := (SeciciCSSiraNo * 8) + 3;
  G.FDS := (SeciciDSSiraNo * 8) + 3;
  G.FSS := (SeciciDSSiraNo * 8) + 3;
  G.FEIP := AKodBasAdresi;
  G.FESP := AYiginBasAdresi;
  G.FEFLAGS := $202;
end;

{==============================================================================
  0. ve 3. seviyede çalýþacak görev için görev deðiþim yýðýnýný oluþturur
 ==============================================================================}
procedure TGorevler.IlkCalismaYigininiOlustur(AKimlik: TSayi4);
var
  G: TGorev;
  P: ^TSayi4;
begin

  // yýðýn oluþturulacak görev
  G := Gorev[AKimlik];

  // ring esp yaznaç deðerine konumlan
  P := Isaretci(G.FRing0ESP);

  // bilgi: aþaðýdaki tüm girdiler irq0'da 0. ve 3. seviye görevin ilk çalýþtýðýnda
  // yýðýndan alýnacak deðerleridir

  if(G.FSeviyeNo = CALISMA_SEVIYE0) then
  begin

    // seviye0 dönüþ çerçevesi - (iretd ile alýnacak deðerler)
    Dec(P); P^ := G.FEFLAGS;
    Dec(P); P^ := G.FCS;
    Dec(P); P^ := G.FEIP;
  end
  else
  begin

    // seviye3 dönüþ çerçevesi - (iretd ile alýnacak deðerler)
    Dec(P); P^ := G.FSS;          // ring3 kullanýcý ss
    Dec(P); P^ := G.FESP;         // ring3 kullanýcý esp
    Dec(P); P^ := G.FEFLAGS;
    Dec(P); P^ := G.FCS;
    Dec(P); P^ := G.FEIP;
  end;

  // pushad deðerleri (yukarýdan aþaðýya)
  Dec(P); P^ := 0;    // eax
  Dec(P); P^ := 0;    // ecx
  Dec(P); P^ := 0;    // edx
  Dec(P); P^ := 0;    // ebx
  Dec(P); P^ := 0;    // esp
  Dec(P); P^ := 0;    // ebp
  Dec(P); P^ := 0;    // esi
  Dec(P); P^ := 0;    // edi

  if(G.FSeviyeNo = CALISMA_SEVIYE0) then
  begin

    // irq0 kesme yordamýndaki komutlar
    Dec(P); P^ := $202;                       // pushfd
    Dec(P); P^ := SECICI_SISTEM_VERI * 8;     // push eax (eax ile ds saklanýyor)
  end
  else
  begin

    // irq0 kesme yordamýndaki komutlar
    Dec(P); P^ := G.FEFLAGS;      // pushfd
    Dec(P); P^ := G.FDS;          // push eax (eax ile ds saklanýyor)
  end;

  // tüm bu deðerler FKayitliESP deðiþkeninin gösterdiði noktadan alýnacak
  G.FKayitliESP := TSayi4(P);
end;

{==============================================================================
  görev program dosyalasýný çalýþtýrýr
 ==============================================================================}
function TGorevler.Calistir(ATamDosyaYolu: string; ASeviyeNo: TSayi4): TGorev;
var
  G: TGorev;
  ELFBaslik: PELFBaslik;
  AygitSurucusu: PAygitSurucusu;
  IliskiliProgram: TDosyaIliskisi;
  GeciciDosyaBellek,
  DosyaBellek: Isaretci;
  Olay: POlay;
  BellekUz, YiginBellekUz,
  IhtiyacBellekUz, ToplamBellekUz,
  YiginBaslAdresi, i, j: TSayi4;
  Surucu, Klasor,
  DosyaAdi, IzKayitDosyaAdi,
  TamDosyaYolu, Degiskenler,
  DosyaUzanti, TS: string;
  p1: PChar;
begin

  //while KritikBolgeyeGir(GorevKilit) = False do;

  // dosyayý, sürücü + Klasor + dosya adý parçalarýna ayýr
  DosyaYolunuParcala2(ATamDosyaYolu, Surucu, Klasor, DosyaAdi);

  { TODO : .c dosyalarý ileride .ç (çalýþtýrýlabilir) olarak deðiþtirilecek. }

  // dosya uzantýsýný al
  j := Length(DosyaAdi);
  i := Pos('.', DosyaAdi);
  if(i > 0) then
    DosyaUzanti := Copy(DosyaAdi, i + 1, j - i)
  else DosyaUzanti := '';

  IliskiliProgram := IliskiliProgramAl(DosyaUzanti);
  if(IliskiliProgram.DosyaTip = dtBilinmiyor) then
  begin

    BilgiMesajiGoster(bmtBilgi, 'Dosya Hatasý', DosyaAdi + ' dosyasýný iþleyecek ' +
      'uygulama bulunamadý!');
    //KritikBolgedenCik(GorevKilit);
    Exit(nil);
  end;

  Degiskenler := '';
  TamDosyaYolu := Surucu + ':' + Klasor + DosyaAdi;

  {SISTEM_MESAJ(mtBilgi, RENK_MAVI, 'TamDosyaYolu: %s', [TamDosyaYolu]);
  SISTEM_MESAJ(mtBilgi, RENK_MAVI, 'Surucu: %s', [Surucu]);
  SISTEM_MESAJ(mtBilgi, RENK_MAVI, 'Klasor: %s', [Klasor]);
  SISTEM_MESAJ(mtBilgi, RENK_MAVI, 'DosyaAdi: %s', [DosyaAdi]);}

  // dosya çalýþtýrýlabilir bir dosya deðil ise dosyanýn birlikte açýlacaðý
  // öndeðer olarak tanýmlanan programý bul
  if((IliskiliProgram.DosyaTip = dtBelge) or (IliskiliProgram.DosyaTip = dtSes) or
    (IliskiliProgram.DosyaTip = dtResim) or (IliskiliProgram.DosyaTip = dtDiger)) then
  begin

    // eðer dosya çalýþtýrýlabilir deðil ise dosyayý, öndeðer olarak tanýmlanan
    // program ile çalýþtýr
    Degiskenler := Surucu + ':' + Klasor + DosyaAdi;      // çalýþtýrýlacak dosya
    DosyaAdi := IliskiliProgram.Uygulama;                 // çalýþtýrýlacak dosyayý çalýþtýracak program
    TamDosyaYolu := AcilisSurucuAygiti + ':\' + KLASOR_PROGRAM + '\' + DosyaAdi;
  end;

  // program dosyasýný belleðe oku
  GeciciDosyaBellek := nil;
  DosyaYukleme := DosyaOku(TamDosyaYolu, GeciciDosyaBellek);
  if not(DosyaYukleme.Durum = HATA_YOK) then
  begin

    BilgiMesajiGoster(bmtBilgi, 'Bellek Hatasý', Format(ATamDosyaYolu + ' dosyasý ' +
      'belleðe yüklenemiyor: (%d)', [DosyaYukleme.Durum]));
    KritikBolgedenCik(GorevKilit);
    Exit(nil);
  end;

  // program için gereken bellek miktarýnýn *4K olarak hesaplanmasý
  BellekUz := DosyaYukleme.Uzunluk - 1;
  BellekUz := ((BellekUz shr 12) + 1) shl 12;

  // her bir program için gereken yýðýn bellek uzunluðu (*4K)
  YiginBellekUz := PROGRAM_YIGIN_BELLEK;

  // uygulamalarýn verilerini iþleyebilmesi için gerekli bellek uzunluðu
  IhtiyacBellekUz := 0;
  if(DosyaAdi = 'defter.c') or (DosyaAdi = 'pebilgi.c') then
    IhtiyacBellekUz := DEFTER_BELLEK_U;

  // görev için gerekli toplam bellek miktarý
  ToplamBellekUz := BellekUz + YiginBellekUz + IhtiyacBellekUz;

  GetMem(DosyaBellek, ToplamBellekUz);
  if(DosyaBellek = nil) then
  begin

    BilgiMesajiGoster(bmtBilgi, 'Bellek Hatasý', ATamDosyaYolu +
      'için yeterli bellek yok!');

    if not(GeciciDosyaBellek = nil) then FreeMem(GeciciDosyaBellek, DosyaYukleme.Uzunluk);

    KritikBolgedenCik(GorevKilit);
    Exit(nil);
  end;

  // program dosyasýný çalýþacaðý hedef belleðe kopyala
  Move(GeciciDosyaBellek^, DosyaBellek^, DosyaYukleme.Uzunluk);

  // programýn kopyalandýðý önceki belleði serbest býrak
  if not(GeciciDosyaBellek = nil) then FreeMem(GeciciDosyaBellek, DosyaYukleme.Uzunluk);

  // yeni görev yapýsý oluþtur
  G := GorevOlustur;
  if(G = nil) then
  begin

    BilgiMesajiGoster(bmtBilgi, 'Görev Hatasý', ATamDosyaYolu + ' için görev oluþturulamýyor!');
    FreeMem(DosyaBellek, ToplamBellekUz);
    KritikBolgedenCik(GorevKilit);
    Exit(nil);
  end;

  // ELF biçimindeki dosyanýn baþ tarafýna konumlan
  ELFBaslik := DosyaBellek;

  // aygýt sürücüsü çalýþmalarý - test - 31012019
  // testsrc.s çalýþtýrýlabilir aygýt sürücüsü dosyasý çalýþmalar devam etmektedir
  if(IliskiliProgram.DosyaTip = dtSurucu) then
  begin

    AygitSurucusu := PAygitSurucusu(DosyaBellek + PSayi4(DosyaBellek + $100 + 8)^);
    SISTEM_MESAJ(mtBilgi, RENK_SIYAH, 'Aygýt sürücüsü / açýklama', []);
    SISTEM_MESAJ(mtBilgi, RENK_SIYAH, AygitSurucusu^.AygitAdi, []);
    SISTEM_MESAJ(mtBilgi, RENK_SIYAH, AygitSurucusu^.Aciklama, []);
    SISTEM_MESAJ(mtBilgi, RENK_SIYAH, 'Deðer-1: $%.8x', [AygitSurucusu^.Deger1]);
    SISTEM_MESAJ(mtBilgi, RENK_SIYAH, 'Deðer-2: $%.8x', [AygitSurucusu^.Deger2]);
    SISTEM_MESAJ(mtBilgi, RENK_SIYAH, 'Deðer-3: $%.8x', [AygitSurucusu^.Deger3]);
    KritikBolgedenCik(GorevKilit);
    Exit(nil);
  end;

  // olay iþlemleri için bellekte yer ayýr
  GetMem(Olay, 4096);
  if(Olay = nil) then
  begin

    BilgiMesajiGoster(bmtBilgi, 'Bellek Hatasý', 'Olay girdisi için bellek ayrýlamýyor!');
    FreeMem(DosyaBellek, ToplamBellekUz);
    KritikBolgedenCik(GorevKilit);
    Exit(nil);
  end;

  // iþlemin olay bellek bölgesini ata
  G.FOlayBellekAdresi := Olay;
  G.FOlayYazmaImlec := 0;
  G.FOlayOkumaImlec := 0;

  // görev çalýþma seviye numarasý - öncelik derecesi
  G.FSeviyeNo := ASeviyeNo;

  // görev deðiþim sayacýný sýfýrla
  G.FGrvSayac := 0;

  // bellek baþlangýç adresi
  G.FBellekBaslAdr := TSayi4(DosyaBellek);

  // görev çalýþma süreleri
  G.FCalismaSureMS := DPL3_SUREMS;
  G.FCalismaSureSayac := DPL3_SUREMS;

  // bellek miktarý
  G.FBellekUz := BellekUz;
  G.FYiginBellekUz := YiginBellekUz;
  G.FIhtiyacBellekUz := IhtiyacBellekUz;
  G.FToplamBellekUz := ToplamBellekUz;

  // iþlem baþlangýç adresi
  G.FKodBaslAdr := ELFBaslik^.KodBaslangicAdresi;

  // görev yýðýn baþlama adresi
  YiginBaslAdresi := (BellekUz + YiginBellekUz) - 32;

  // dosyanýn çalýþtýrýlmasý için seçicileri oluþtur
  SecicileriOlustur(G.FKimlik, G.FBellekBaslAdr, ToplamBellekUz,
    G.FKodBaslAdr, YiginBaslAdresi);

  G.FRing0ESP := (G.FKimlik * GOREV3_ESP_U) + GOREV3_ESP;

  GGorevler.IlkCalismaYigininiOlustur(G.FKimlik);

  // iþlemin adý
  G.FDosyaAdi := DosyaAdi;

  // program öndeðer adý
  G.FProgramAdi := '';

  // deðiþken gönderimi
  // ilk deðiþken - çalýþan iþlemin adý

  // program bellek baþlangýcýnýn ilk 32 byte'ý çekirdeðin programa
  // bilgi vermesi amacýyla ayrýlmýþtýr.
  PSayi4(DosyaBellek + 00)^ := TSayi4(DosyaBellek);
  PSayi4(DosyaBellek + 04)^ := BellekUz + YiginBellekUz;

  PSayi4(DosyaBellek + 32)^ := 0;
  p1 := PChar(DosyaBellek + 32 + 4);
  Move(TamDosyaYolu[1], p1^, Length(TamDosyaYolu));
  p1 := p1 + Length(TamDosyaYolu);
  p1^ := #0;

  // eðer varsa ikinci deðiþken - çalýþan programýn kullanacaðý deðer
  if(Degiskenler <> '') then
  begin

    PSayi4(DosyaBellek + 32)^ := 1;
    Inc(p1);
    Move(Degiskenler[1], p1^, Length(Degiskenler));
    p1 := p1 + Length(Degiskenler);
    p1^ := #0;
  end;

  // görevin durumunu çalýþýyor olarak belirle
  G.FDurum := gdCalisiyor;

  // görev iþlem sayýsýný bir artýr
  Inc(FCalisanGorevSayisi);

  // görev bayrak deðerini artýr
  Inc(FGorevBayrakDegeri);

  // programýn iz kayýt dosyasýný oluþtur
  TS := TarihSaatBilgisiAl;

  IzKayitDosyaAdi := DosyaAdiniAl(DosyaAdi);
  IzKayitDosyaAdi := 'disk2:\kayýtlar\' + IzKayitDosyaAdi + '.kayýt';
  IzKaydiOlustur(IzKayitDosyaAdi, IzKayitDosyaAdi + ' uygulamasý ' + TS +
    ' itibariyle çalýþtýrýldý...');

  // görev bellek adresini geri döndür
  Result := G;

  KritikBolgedenCik(GorevKilit);
end;

{==============================================================================
  çekirdek tarafýndan görev için oluþturulan olayý kaydeder
 ==============================================================================}
procedure TGorevler.OlayEkle(AGorevKimlik: TKimlik; AOlay: TOlay);
var
  G: TGorev;
  Olay: POlay;
  YeniOYI: TSayi4;
begin

  //while KritikBolgeyeGir(OlayKilit) = False do;

  G := Gorev[AGorevKimlik];
  if(G = nil) then
  begin

//    KritikBolgedenCik(OlayKilit);
    Exit;
  end;

  // görev çalýþýyor ve olay bellek adresi tanýmlandýysa
  if(G.FDurum = gdCalisiyor) and not(G.FOlayBellekAdresi = nil) then
  begin

    // çizim olayý sadece deðiþkende ilgili bayraðý aktifleþtirir
    if(AOlay.Olay = CO_CIZIM) then
    begin

      G.FOlayBayraklari := G.FOlayBayraklari or 1;
    end

    // olay belleði dolu deðilse olayý kaydet
    else
    begin

      // bilgi: döngüsel kayýt iþleminde yazma iþlemi okuma iþlemine yetiþmemelidir
      YeniOYI := (G.FOlayYazmaImlec + 1) and (USTSINIR_OLAY - 1);
      if(YeniOYI <> G.FOlayOkumaImlec) then
      begin

          // iþlemin olay belleðine konumlan
        Olay := G.FOlayBellekAdresi;
        Inc(Olay, G.FOlayYazmaImlec);

        // olayý iþlem belleðine kaydet
        Olay^.Kimlik := AOlay.Kimlik;
        Olay^.Olay := AOlay.Olay;
        Olay^.Deger1 := AOlay.Deger1;
        Olay^.Deger2 := AOlay.Deger2;

        G.FOlayYazmaImlec := YeniOYI;
      end;
    end;
  end;

  //KritikBolgedenCik(OlayKilit);
end;

{==============================================================================
  görev için (çekirdek tarafýndan) oluþturulan olayý alýr
  bilgi: iþlev k_olay (uygulama çaðrýlarý) tarafýndan kullanýlmaktadýr
 ==============================================================================}
function TGorevler.OlayAl(AKimlik: TSayi4; var AOlay: TOlay): Boolean;
var
  G: TGorev;
  Olay: POlay;
  OlaySayisi: TSayi4;
begin

//  while KritikBolgeyeGir(OlayKilit) = False do;

  // öndeðer çýkýþ deðeri
  Result := False;

  G := Gorev[AKimlik];
  if(G = nil) then
  begin

//    KritikBolgedenCik(OlayKilit);
    Exit;
  end;

  OlaySayisi := (G.FOlayYazmaImlec - G.FOlayOkumaImlec) and (USTSINIR_OLAY - 1);

  // görev için oluþturulan olay yoksa çýk
  if(OlaySayisi = 0) then
  begin

//    KritikBolgedenCik(OlayKilit);
    Exit;
  end;

  // öndeðer çýkýþ deðeri
  Result := True;

  // görevin olay belleðine konumlan
  Olay := G.FOlayBellekAdresi;
  Inc(Olay, G.FOlayOkumaImlec);

  // olaylarý hedef alana kopyala
  AOlay.Olay := Olay^.Olay;
  AOlay.Kimlik := Olay^.Kimlik;
  AOlay.Deger1 := Olay^.Deger1;
  AOlay.Deger2 := Olay^.Deger2;

  // okuma imlecini 1 artýr
  G.FOlayOkumaImlec := (G.FOlayOkumaImlec + 1) and (USTSINIR_OLAY - 1);

//  KritikBolgedenCik(OlayKilit);
end;

{==============================================================================
  görev kimlik numarasýný görev listesinden bulur ve geri döndürür
 ==============================================================================}
function TGorevler.GorevBul(AGorevKimlik: TKimlik): TGorev;
var
  G: TGorev;
  i: TSayi4;
begin

  // tüm görev giriþlerini incele
  for i := 0 to USTSINIR_GOREVSAYISI - 1 do
  begin

    G := Gorev[i];

    // eðer görev giriþi boþ ise
    if not(G = nil) and (G.FDurum = gdCalisiyor) and (G.FKimlik = AGorevKimlik) then
      Exit(G);
  end;

  Result := nil;
end;

{==============================================================================
  görev sýra numarasýna sahip görevi alýr ve geri döndürür
 ==============================================================================}
function TGorevler.GorevAl(AGorevKimlik: TKimlik = -1): TGorev;
begin

  if(AGorevKimlik = -1) then
    Result := Gorev[FAktifGrv]
  else Result := Gorev[AGorevKimlik];
end;

{==============================================================================
  görevin yeni çalýþma durumunu belirler
 ==============================================================================}
procedure TGorevler.DurumDegistir(AGorevKimlik: TKimlik; AGorevDurum: TGorevDurum);
var
  G: TGorev;
begin

  G := Gorev[AGorevKimlik];
  if(G = nil) then Exit;

  if(G.FDurum <> AGorevDurum) then G.FDurum := AGorevDurum;
end;

{==============================================================================
  görev sayacýný belirler
 ==============================================================================}
procedure TGorevler.GorevSayaciYaz(AGorevKimlik: TKimlik; ASayacDegeri: TSayi4);
var
  G: TGorev;
begin

  G := Gorev[AGorevKimlik];
  if(G = nil) then Exit;

  G.FGrvSayac := ASayacDegeri;
end;

{==============================================================================
  görevi sonlandýrma amaçlý iþaretler
  bilgi: görev sonlandýrmasý hemen gerçekleþmez (çekirdek tarafýndan yapýlýr)
 ==============================================================================}
procedure TGorevler.Isaretle(AGorevKimlik: TKimlik; const ASonlanmaSebebi: TISayi4 = -1);
var
  G: TGorev;
begin

  G := Gorev[AGorevKimlik];
  if(G = nil) then Exit;

  G.FDurum := gdSonlandiriliyor;
  G.FHataKodu := -1;
  G.FESP := $FFFFFFFF;
end;

{==============================================================================
  çalýþan görevi sonlandýrýr
  bilgi: iþlev çekirdek tarafýndan çaðrýlýr
 ==============================================================================}
function TGorevler.Sonlandir(AGorevKimlik: TKimlik; const ASonlanmaSebebi: TISayi4 = -1): TISayi4;
var
  G: TGorev;
  Mesaj: AnsiString;
begin

//  while KritikBolgeyeGir(GorevKilit) = False do;

  G := Gorev[AGorevKimlik];
  if(G = nil) then
  begin

//    KritikBolgedenCik(GorevKilit);
    Result := 1;
    Exit;
  end;

  // görevin sonlandýrýlma bilgisini ver
  if(ASonlanmaSebebi <> -1) then
  begin

    Mesaj := G.FDosyaAdi + ' programý istenmeyen bir iþlem yaptýðýndan dolayý sonlandýrýldý.' + #13#10#13#10 +
      'Hata: ' + IstisnaAciklamaListesi[ASonlanmaSebebi] + #13#10 +
      Format('- Hata Kodu: %d', [ASonlanmaSebebi]) + #13#10 +
      Format('- CS: $%.8x', [G.FCS]) + #13#10 +
      Format('- DS: $%.8x', [G.FDS]) + #13#10 +
      Format('- EIP: $%.8x', [G.FEIP]) + #13#10 +
      Format('- ESP: $%.8x', [G.FESP]) + #13#10 +
      Format('- EBP: $%.8x', [G.FEBP]) + #13#10 +
      Format('- EAX: $%.8x', [G.FEAX]) + #13#10 +
      Format('- EBX: $%.8x', [G.FEBX]) + #13#10 +
      Format('- ECX: $%.8x', [G.FECX]) + #13#10 +
      Format('- EDX: $%.8x', [G.FEDX]) + #13#10 +
      Format('- EFLAGS: $%.8x', [G.FEFLAGS]);

    BilgiMesajiGoster(bmtAyrinti, 'Yazmaçlar', Mesaj);
  end;

  // göreve ait zamanlayýcýlarý durdur
  GZamanlayicilar.ZamanlayicilariDurdur(AGorevKimlik);

  // göreve ait pencere ve alt görsel nesneleri yok et
  GGNesneler.PencereyiYokEt(AGorevKimlik);

  // göreve ait zamanlayýcýlarý yok et
  GZamanlayicilar.ZamanlayicilariYokEt(AGorevKimlik);

  // göreve ait olay bellek bölgesini iptal et
  { TODO : 1. bu iþlev olay yönetim sistem nesnesinin içerisine dahil edilecek
           2. olay bellek bölgesi iptal edilmeden önce önceden oluþturulan olaylar da kayýtlardan çýkarýlacak }
  FreeMem(G.FOlayBellekAdresi, 4096);

  // görev için ayrýlan bellek bölgesini serbest býrak
  FreeMem(Isaretci(G.FBellekBaslAdr), G.FToplamBellekUz);

  // görevi iþlem listesinden çýkart
  Gorev[G.FKimlik] := nil;

  // görev için oluþturulan yapýyý yok et
  G.Destroy;

  // görev sayýsýný bir azalt
  Dec(FCalisanGorevSayisi);

  // görev bayrak deðerini artýr
  Inc(FGorevBayrakDegeri);

  Result := 0;

//  KritikBolgedenCik(GorevKilit);
end;

{==============================================================================
  çalýþtýrýlacak bir sonraki görevi bulur
 ==============================================================================}
function TGorevler.CalisacakYeniGoreviBul: TKimlik;
var
  G: TGorev;
  GorevKimlik: TKimlik;
  i: TISayi4;
begin

  // çalýþan göreve konumlan
  GorevKimlik := FAktifGrv;

  // bir sonraki görevden itibaren tüm görevleri incele
  for i := 0 to USTSINIR_GOREVSAYISI - 1 do
  begin

    Inc(GorevKimlik);
    if(GorevKimlik > USTSINIR_GOREVSAYISI) then GorevKimlik := 0;

    G := Gorev[GorevKimlik];

    // çalýþan görev aranan görev ise çaðýran iþleve geri dön
    if not(G = nil) and (G.FDurum = gdCalisiyor) then Break;
  end;

  Result := GorevKimlik;
end;

{==============================================================================
  pencereye sahip görev sayýsýný alýr
 ==============================================================================}
function TGorevler.PencereSahipGorevSayisiniAl(AMasaustuKimlik: TKimlik = -1): TSayi4;
var
  G: TGorev;
  i: TISayi4;
begin

  Result := 0;

  for i := 0 to USTSINIR_GOREVSAYISI - 1 do
  begin

    G := Gorev[i];

    // 1. görev boþ deðilse
    // 2. pencereye sahip ise
    // 3. pencere tipi baþlýksýz deðilse
    if not(G = nil) and not(G.FAktifPencere = nil) and
      not(TPencere(G.FAktifPencere).FPencereTipi = ptBasliksiz) then
    begin

      if(AMasaustuKimlik = -1) then
        Inc(Result)
      else if(G.FAktifMasaustu.Kimlik = AMasaustuKimlik) then
        Inc(Result);
    end;
  end;
end;

{==============================================================================
  pencereye sahip görev ile ilgili bilgi alýr
 ==============================================================================}
function TGorevler.PencereSahipGorevBilgisiAl(AGorevSiraNo: TISayi4;
  AMasaustuKimlik: TKimlik = -1): TProgramKayit;
var
  G: TGorev;
  i, ArananGorev: TISayi4;
begin

  ArananGorev := -1;

  Result.PencereKimlik := HATA_KIMLIK;

  for i := 0 to USTSINIR_GOREVSAYISI - 1 do
  begin

    G := Gorev[i];

    // 1. görev boþ deðilse
    // 2. pencereye sahip ise
    // 3. pencere tipi baþlýksýz deðilse
    if not(G = nil) and not(G.FAktifPencere = nil) and
      not(TPencere(G.FAktifPencere).FPencereTipi = ptBasliksiz) then
    begin

      if(AMasaustuKimlik = -1) then
        Inc(ArananGorev)
      else if(G.FAktifMasaustu.Kimlik = AMasaustuKimlik) then
        Inc(ArananGorev);
    end;

    // görev sýra no aranan görev ise iþlem bellek bölgesini geri döndür
    if(AGorevSiraNo = ArananGorev) then
    begin

      Result.PencereKimlik := TPencere(G.FAktifPencere).Kimlik;
      Result.GorevKimlik := G.FKimlik;
      Result.PencereTipi := TPencere(G.FAktifPencere).FPencereTipi;
      Result.PencereDurum := TPencere(G.FAktifPencere).FPencereDurum;
      Result.DosyaAdi := G.FDosyaAdi;
      Exit;
    end;
  end;
end;

{==============================================================================
  görev bellek sýra numarasýný geri döndürür
 ==============================================================================}
function TGorevler.GorevSiraNumarasiniAl(AGorevSiraNo: TISayi4): TKimlik;
var
  G: TGorev;
  i, j: TISayi4;
begin

  // aranacak görev sýra numarasý
  j := -1;

  // tüm iþlem bellek bölgelerini araþtýr
  for i := 0 to USTSINIR_GOREVSAYISI - 1 do
  begin

    G := Gorev[i];

    // görev çalýþýyor ise görev sýra numarasýný bir artýr
    if not(G = nil) and (G.FDurum = gdCalisiyor) then Inc(j);

    // görev sýra no aranan görev ise iþlem bellek bölgesini geri döndür
    if(AGorevSiraNo = j) then Exit(i);
  end;

  Result := -1;
end;

{==============================================================================
  sýralý olarak belli sýradaki (silinmiþ görevler hariç) görevi geri döndürür
 ==============================================================================}
function TGorevler.GorevBilgisiAl(AGorevSiraNo: TISayi4): TGorev;
var
  G: TGorev;
  i, j: TISayi4;
begin

  // aranacak görev sýra numarasý
  j := -1;

  // tüm iþlem bellek bölgelerini araþtýr
  for i := 0 to USTSINIR_GOREVSAYISI - 1 do
  begin

    G := Gorev[i];

    // listenin ilgili sýrasýnda görev mevcut ise görev sýra numarasýný bir artýr
    if not(G = nil) then Inc(j);

    // görev sýra no aranan görev ise iþlem bellek bölgesini geri döndür
    if(AGorevSiraNo = j) then Exit(G);
  end;

  Result := nil;
end;

{==============================================================================
  sonlandýrma amaçlý iþaretlenen görevleri sonlandýrýr
  bilgi: görev (uygulama) öncelikle sonlandýrýlmak için iþaretlenir daha sonra çekirdek
    tarafýndan sonlandýrýlýr
 ==============================================================================}
procedure TGorevler.IsaretlenenGorevleriSonlandir;
var
  G: TGorev;
  i: TISayi4;
begin

//  while KritikBolgeyeGir(GorevKilit) = False do;

  // bellek giriþlerini görev yapýlarýyla eþleþtir
  for i := 0 to USTSINIR_GOREVSAYISI - 1 do
  begin

    G := Gorev[i];
    if not(G = nil) and (G.FDurum = gdSonlandiriliyor) then
      Sonlandir(G.FKimlik, G.FHataKodu);
  end;

//  KritikBolgedenCik(GorevKilit);
end;

{==============================================================================
  görev bayrak deðerini al
  bilgi: bu deðer, her program çalýþtýrma ve sonlandýrmada deðiþen bayrak deðeridir
    t deðerinden t + 1 deðerine kadar "çalýþan program sayýsýnda" deðiþiklik olmasa bile
    baþlama ve sonlandýrma bazlý deðiþimleri yakalamak amaçlýdýr
 ==============================================================================}
function TGorevler.GorevBayrakDegeriniAl: TSayi4;
begin

  Result := FGorevBayrakDegeri;
end;

{==============================================================================
  dosya uzantýsý ile iliþkili program tanýmlarýný geri döndürür
 ==============================================================================}
function TGorevler.IliskiliProgramAl(ADosyaUzanti: string): TDosyaIliskisi;
var
  i: TSayi4;
begin

  // öndeðer dosya tipi
  Result.DosyaTip := dtBilinmiyor;

  for i := 0 to ILISKILI_UYGULAMA_SAYISI - 1 do
  begin

    if(IliskiliUygulamaListesi[i].Uzanti = ADosyaUzanti) then
    begin

      Result.Uzanti := IliskiliUygulamaListesi[i].Uzanti;
      Result.Uygulama := IliskiliUygulamaListesi[i].Uygulama;
      Result.DosyaTip := IliskiliUygulamaListesi[i].DosyaTip;
      Exit;
    end;
  end;
end;

{==============================================================================
  sistemin kullanýcýya bilgi vermesini saðlar
 ==============================================================================}
procedure TGorevler.BilgiMesajiGoster(ABilgiMesajTipi: TBilgiMesajTipi;
  ABaslik, AMesaj: AnsiString);
var
  Etiket: TEtiket;
  Defter: TDefter;
  Sol, Ust,
  Gen, Yuk: TSayi4;

  // pencereyi ortala
  procedure Ortala;
  begin

    Sol := (GGNesneler.AktifMasaustu.FCizimAlani.Genislik - Gen) div 2;
    Ust := (GGNesneler.AktifMasaustu.FCizimAlani.Yukseklik - Yuk) div 2;
  end;
begin

  // sade bilgi mesajý
  if(ABilgiMesajTipi = bmtBilgi) then
  begin

    Gen := 300;
    Yuk := 100;
    Ortala;

    FBMPencere := TPencere.Create;
    FBMPencere.Ozellestir(GGNesneler.AktifMasaustu, Sol, Ust, Gen, Yuk,
      ptIletisim, ABaslik, RENK_BEYAZ);
    FBMPencere.OlayYonlAdr := @BilgiMesajiPencereOlayIsle;

    Etiket := TEtiket.Create;
    Etiket.Ozellestir(ktNesne, FBMPencere, 2, 10, 296, 32, RENK_SIYAH, AMesaj);
    Etiket.Goster;

    FBMKapat := TDugme.Create;
    FBMKapat.Ozellestir(ktNesne, FBMPencere, 110, 60, 80, 26, 'Kapat');
    FBMKapat.OlayYonlAdr := @BilgiMesajiDugmeOlayIsle;
    FBMKapat.Goster;
  end
  // ayrýntýlý bilgi mesajý
  else if(ABilgiMesajTipi = bmtAyrinti) then
  begin

    Gen := 300;
    Yuk := 300;
    Ortala;

    FBMPencere := TPencere.Create;
    FBMPencere.Ozellestir(GGNesneler.AktifMasaustu, Sol, Ust, Gen, Yuk,
      ptIletisim, ABaslik, RENK_BEYAZ);
    FBMPencere.OlayYonlAdr := @BilgiMesajiPencereOlayIsle;

    Defter := TDefter.Create;
    Defter.Ozellestir(ktNesne, FBMPencere, 2, 2, 296, 245, RENK_BEYAZ, RENK_SIYAH,
      True);
    Defter.YaziEkle(PChar(AMesaj));
    Defter.Goster;

    FBMKapat := TDugme.Create;
    FBMKapat.Ozellestir(ktNesne, FBMPencere, 110, 265, 80, 26, 'Kapat');
    FBMKapat.OlayYonlAdr := @BilgiMesajiDugmeOlayIsle;
    FBMKapat.Goster;
  end;

  FBMPencere.Goster;
end;

{==============================================================================
  bilgi verme mesaj pencere olaylarýný iþler
 ==============================================================================}
procedure TGorevler.BilgiMesajiPencereOlayIsle(AGonderici: TGorselNesne; AOlay: TOlay);
begin

  if(AOlay.Olay = CO_SONLANDIR) then TPencere(AGonderici).Destroy;
end;

{==============================================================================
  bilgi verme mesaj düðme olaylarýný iþler
 ==============================================================================}
procedure TGorevler.BilgiMesajiDugmeOlayIsle(AGonderici: TGorselNesne; AOlay: TOlay);
var
  D: TDugme;
begin

  D := TDugme(AGonderici);
  if(AOlay.Olay = FO_TIKLAMA) and (D.Kimlik = FBMKapat.Kimlik) then FBMPencere.Destroy;
end;

end.
