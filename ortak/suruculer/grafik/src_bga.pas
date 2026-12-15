{==============================================================================

  Kodlayan: Fatih KILIÇ
  Telif Bilgisi: haklar.txt dosyasına bakınız

  Dosya Adı: src_bga.pas
  Dosya İşlevi: bochs grafik sürücüsü (Bochs Grafik Adaptörü)

  Güncelleme Tarihi: 15/12/2026

 ==============================================================================}
{$mode objfpc}
{$asmmode intel}
unit src_bga;

interface

uses paylasim;

const
  BGA_INDEX_PORT = $01CE;
  BGA_DATA_PORT  = $01CF;

  BGA_SURUM       = $00;    // bga sürüm bilgisi
  BGA_YCD         = $01;    // yatay çözünürlük değeri
  BGA_DCD         = $02;    // dikey çözünürlük değeri
  BGA_PBBS        = $03;    // pixel başına bit sayısı
  BGA_BAYRAKLAR   = $04;    // özellik açma / kapama bayrakları

const
  BGAModListesi: array[0..9, 0..1] of TSayi2 = (
    (640, 480), (800, 600),
    (1024, 768), (1152, 864),
    (1280, 720), (1280, 800),
    (1280, 1024), (1366, 768),
    (1600, 900), (1920, 1080));

function BGACozunurlukDegistir(AGenislik, AYukseklik, APBBS: TSayi4): Boolean;
procedure GecisYap(AGenislik, AYukseklik, APBBS: TSayi4);
function BGAKayitOku(ASiraNo: TSayi2): TSayi2;
procedure BGAKayitYaz(ASiraNo, ADeger: TSayi2);
function BGAVarmi: Boolean;

implementation

uses port;

{==============================================================================
  bga grafiksel sürücünün çözünürlüğünü değiştirir
 ==============================================================================}
function BGACozunurlukDegistir(AGenislik, AYukseklik, APBBS: TSayi4): Boolean;
var
  EGenislik, EYukseklik,
  EPBBS, EBayrak, i: TSayi2;
begin

  Result := False;

  // sistemde bga sürücüsü var mı?
  if not(BGAVarmi) then Exit;

  // mevcut modu sakla
  EGenislik := BGAKayitOku(BGA_YCD);
  EYukseklik := BGAKayitOku(BGA_DCD);
  EPBBS := BGAKayitOku(BGA_PBBS);
  EBayrak := BGAKayitOku(BGA_BAYRAKLAR);

  // sürücüyü devre dışı bırak
  // lfb pasif, vbe mod pasif
  BGAKayitYaz(BGA_BAYRAKLAR, 0);

  // yeni moda geçiş yap
  GecisYap(AGenislik, AYukseklik, APBBS);

  // geçiş işlemlerini doğrula
  if(BGAKayitOku(BGA_YCD) <> AGenislik) or (BGAKayitOku(BGA_DCD) <> AYukseklik) or
    (BGAKayitOku(BGA_PBBS) <> APBBS) then
  begin

    BGAKayitYaz(BGA_BAYRAKLAR, 0);
    GecisYap(EGenislik, EYukseklik, EPBBS);
    BGAKayitYaz(BGA_BAYRAKLAR, EBayrak);
    Exit;
  end;

  // sürücüyü etkinleştir
  // $40 = lfb aktif, $01 = vbe mod aktif
  BGAKayitYaz(BGA_BAYRAKLAR, $0041);

  // etkinleştirme kontrolü
  i := BGAKayitOku(BGA_BAYRAKLAR);

  if((i and $0041) <> $0041) then
  begin

    BGAKayitYaz(BGA_BAYRAKLAR, 0);
    GecisYap(EGenislik, EYukseklik, EPBBS);
    BGAKayitYaz(BGA_BAYRAKLAR, EBayrak);
    Exit;
  end;

  Result := True;
end;

{==============================================================================
  belirtilen moda geçiş yapar
 ==============================================================================}
procedure GecisYap(AGenislik, AYukseklik, APBBS: TSayi4);
begin

  BGAKayitYaz(BGA_YCD, AGenislik);
  BGAKayitYaz(BGA_DCD, AYukseklik);
  BGAKayitYaz(BGA_PBBS, APBBS);
end;

{==============================================================================
  bga yazmaç kaydı okur
 ==============================================================================}
function BGAKayitOku(ASiraNo: TSayi2): TSayi2;
begin

  PortYaz2(BGA_INDEX_PORT, ASiraNo);
  Result := PortAl2(BGA_DATA_PORT);
end;

{==============================================================================
  bga yazmacına değer yazar
 ==============================================================================}
procedure BGAKayitYaz(ASiraNo, ADeger: TSayi2);
begin

  PortYaz2(BGA_INDEX_PORT, ASiraNo);
  PortYaz2(BGA_DATA_PORT, ADeger);
end;

{==============================================================================
  sistemde bga aygıtının var olup olmadığını sorgular
 ==============================================================================}
function BGAVarmi: Boolean;
var
  i: TSayi2;
begin

  i := BGAKayitOku(BGA_SURUM);

  Result := (i >= $B0C0) and (i <= $B0C5);
end;

end.
