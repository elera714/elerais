{==============================================================================

  Kodlayan: Fatih KILIÇ
  Telif Bilgisi: haklar.txt dosyasına bakınız

  Dosya Adı: gn_sayfakontrol.pas
  Dosya İşlevi: sayfa kontrol (TPageControl) nesne yönetim işlevlerini içerir

  Güncelleme Tarihi: 04/12/2026

 ==============================================================================}
{$mode objfpc}
unit gn_sayfakontrol;

interface

uses gorselnesne, paylasim, gn_panel, gn_dugme, gn_etiket;

const
  AZAMI_SEKMESAYISI   = 32;     // sayfa kontrol nesnesinde kullanılacak azami sekme sayısı (panel)
  AZAMI_ETIKETSAYISI  = 1024;   // (sekme) panel nesne içeriğindeki azami etiket sayısı

type
  PSayfaKontrol = ^TSayfaKontrol;
  TSayfaKontrol = class(TPanel)
  private
    FSayfaSayisi, FAktifSayfa: TISayi4;
    FDugmeler: array of TDugme;     // nesnedeki her bir paneli temsil eden düğmeler
    FPaneller: array of TPanel;     // nesnedeki paneller
    FEtiketler: array of TEtiket;   // panel içerisindeki etiketler
    FSayfaBaslikX: TSayi4;          // en son eklenecek sayfanın başlık x değeri
  public
    constructor Create; override;
    destructor Destroy; override;
    function Ozellestir(AKullanimTipi: TKullanimTipi; AAtaNesne: TGorselNesne;
      ASol, AUst, AGenislik, AYukseklik: TISayi4): TISayi4;
    procedure Goster;
    procedure Gizle;
    procedure Hizala;
    procedure Ciz;
    procedure OlaylariIsle(AGonderici: TGorselNesne; AOlay: TOlay);
    procedure SekmeOlaylariniIsle(AGonderici: TGorselNesne; AOlay: TOlay);
    function SayfaEkle(ABaslik: string): TKimlik;
    procedure EtiketEkle(ASayfaNo, ASol, AUst: TISayi4; ABaslik: string);
  end;

function SayfaKontrolCagriIslevleri(AIslevNo: TSayi4; ADegiskenler: Isaretci): TISayi4;
function SayfaKontrolGNOlustur(AAtaNesne: TGorselNesne; ASol, AUst, AGenislik, AYukseklik: TISayi4): TKimlik;

implementation

uses gorev, gn_islevler, src_ps2, sistemmesaj;

{==============================================================================
  sayfa kontrol kesme çağrılarını yönetir
 ==============================================================================}
function SayfaKontrolCagriIslevleri(AIslevNo: TSayi4; ADegiskenler: Isaretci): TISayi4;
var
  GN: TGorselNesne;
  SayfaKontrol: TSayfaKontrol;
  p: PKarakterKatari;
begin

  Result := HATA_ISLEV;

  case AIslevNo of

    ISLEV_OLUSTUR:
    begin

      GN := GGNesneler.NesneAl(PKimlik(ADegiskenler + 00)^);
      Result := SayfaKontrolGNOlustur(GN, PISayi4(ADegiskenler + 04)^, PISayi4(ADegiskenler + 08)^,
        PISayi4(ADegiskenler + 12)^, PISayi4(ADegiskenler + 16)^);
    end;

    ISLEV_GOSTER:
    begin

      SayfaKontrol := TSayfaKontrol(GGNesneler.NesneAl(PKimlik(ADegiskenler + 00)^));
      SayfaKontrol.Goster;
    end;

    ISLEV_GIZLE:
    begin

      SayfaKontrol := TSayfaKontrol(GGNesneler.NesneAl(PKimlik(ADegiskenler + 00)^));
      SayfaKontrol.Gizle;
    end;

    // sayfa kontrol nesnesine yeni sayfa ekle
    $010F:
    begin

      SayfaKontrol := TSayfaKontrol(GGNesneler.NesneAl(PKimlik(ADegiskenler + 00)^));
      p := PKarakterKatari(PSayi4(ADegiskenler + 04)^ + GGorevler.FAktifGrvBelAdr);
      SayfaKontrol.SayfaEkle(p^);
    end;

    // panel sekme içeriğine etiket ekle
    $020F:
    begin

      SayfaKontrol := TSayfaKontrol(GGNesneler.NesneAl(PKimlik(ADegiskenler + 00)^));
      p := PKarakterKatari(PSayi4(ADegiskenler + 16)^ + GGorevler.FAktifGrvBelAdr);
      SayfaKontrol.EtiketEkle(PISayi4(ADegiskenler + 04)^, PISayi4(ADegiskenler + 08)^,
        PISayi4(ADegiskenler + 12)^, p^);
    end;
  end;
end;

{==============================================================================
  uygulama için sayfa kontrol nesnesi oluşturur - api
 ==============================================================================}
function SayfaKontrolGNOlustur(AAtaNesne: TGorselNesne; ASol, AUst, AGenislik, AYukseklik: TISayi4): TKimlik;
var
  SayfaKontrol: TSayfaKontrol;
begin

  SayfaKontrol := TSayfaKontrol.Create;

  if(SayfaKontrol = nil) then

    Result := HATA_NESNEOLUSTURMA
  else
  begin

    SayfaKontrol.Ozellestir(ktNesne, AAtaNesne, ASol, AUst, AGenislik, AYukseklik);

    Result := SayfaKontrol.Kimlik;
  end;
end;

{==============================================================================
  sayfa kontrol nesnesi oluşturur
 ==============================================================================}
constructor TSayfaKontrol.Create;
begin

  inherited Create;

  NesneTipi := gntSayfaKontrol;

  GGNesneler.GorselNesne[FSiraNo] := Self;
end;

{==============================================================================
  sayfa kontrol nesnesini yok eder
 ==============================================================================}
destructor TSayfaKontrol.Destroy;
var
  U, i: TSayi4;
begin

  // (sekme) panel içerisindeki etiket nesneleri yok ediliyor
  U := Length(FEtiketler);
  if(U > 0) then
  begin

    for i := 0 to U - 1 do
    begin

      if not(FEtiketler[i] = nil) then FEtiketler[i].Destroy;
    end;
  end;
  SetLength(FEtiketler, 0);

  // sekmeler yok ediliyor
  if(FSayfaSayisi > 0) then
  begin

    for i := 0 to FSayfaSayisi - 1 do
    begin

      if Assigned(FPaneller[i]) then FPaneller[i].Destroy;
      if Assigned(FDugmeler[i]) then FDugmeler[i].Destroy;
    end;
  end;

  GGNesneler.YokEt(Self);

  inherited Destroy;
end;

{==============================================================================
  sayfa kontrol nesnesini özelleştirir
 ==============================================================================}
function TSayfaKontrol.Ozellestir(AKullanimTipi: TKullanimTipi; AAtaNesne: TGorselNesne;
  ASol, AUst, AGenislik, AYukseklik: TISayi4): TISayi4;
begin

  Yapilandir2(AKullanimTipi, Self, AAtaNesne, ASol, AUst, AGenislik, AYukseklik,
    2, RENK_BEYAZ, RENK_BEYAZ, 0, '');

  OlayCagriAdr := @OlaylariIsle;

  FSayfaSayisi := 0;
  FAktifSayfa := -1;

  FPaneller := nil;
  FDugmeler := nil;
  FEtiketler := nil;

  FSayfaBaslikX := 0;

  // geri dönüş değeri
  Result := HATA_YOK;
end;

{==============================================================================
  sayfa kontrol nesnesini görüntüler
 ==============================================================================}
procedure TSayfaKontrol.Goster;
begin

  if(FSayfaSayisi = 0) then Exit;

  inherited Goster;
end;

{==============================================================================
  sayfa kontrol nesnesini gizler
 ==============================================================================}
procedure TSayfaKontrol.Gizle;
begin

  inherited Gizle;
end;

{==============================================================================
  sayfa kontrol nesnesini hizalandırır
 ==============================================================================}
procedure TSayfaKontrol.Hizala;
begin

  inherited Hizala;
end;

{==============================================================================
  sayfa kontrol nesnesini çizer
 ==============================================================================}
procedure TSayfaKontrol.Ciz;
begin

  if(FSayfaSayisi = 0) then Exit;

  // öncelikle kendini çiz
  inherited Ciz;
end;

{==============================================================================
  sayfa kontrol nesne olaylarını işler
 ==============================================================================}
procedure TSayfaKontrol.OlaylariIsle(AGonderici: TGorselNesne; AOlay: TOlay);
var
  SayfaKontrol: TSayfaKontrol;
begin

  SayfaKontrol := TSayfaKontrol(AGonderici);

  // aktif fare göstergesini güncelle
  GFareSurucusu.AktifFareImlec := SayfaKontrol.FareImlec;
end;

{==============================================================================
  sekme olaylarını işler
 ==============================================================================}
procedure TSayfaKontrol.SekmeOlaylariniIsle(AGonderici: TGorselNesne; AOlay: TOlay);
var
  Dugme: TDugme;
  SayfaKontrol: TSayfaKontrol;
  i, U: TSayi4;
begin

  // nesnenin kimlik, tip değerlerini denetle.
  Dugme := TDugme(AGonderici);
  if(Dugme = nil) then Exit;

  SayfaKontrol := TSayfaKontrol(Dugme.AtaNesne);

  // hangi sekmeye tıklandıysa o sekmenin panel görünürlüğünü aktifleştir
  if(AOlay.Olay = FO_SOLTUS_BASILDI) then
  begin

    U := Length(FDugmeler);
    if(U > 0) then
    begin

      for i := 0 to U - 1 do
      begin

        if(AOlay.Kimlik = FDugmeler[i].Kimlik) then
        begin

          FPaneller[i].Gorunum := True;
          SayfaKontrol.FAktifSayfa := i;

        end else FPaneller[i].Gorunum := False;
      end;
    end;

    SayfaKontrol.Ciz;
  end
end;

function TSayfaKontrol.SayfaEkle(ABaslik: string): TKimlik;
var
  G, i: TSayi4;
begin

  i := FSayfaSayisi;
  if(i >= AZAMI_SEKMESAYISI) then Exit(HATA_ALTNESNEBELLEKDOLU);

  SetLength(FPaneller, FSayfaSayisi + 1);
  SetLength(FDugmeler, FSayfaSayisi + 1);

  // sayfa başlık genişliği
  G := Length(ABaslik) * 8 + 10;

  // sekme düğmesi
  FDugmeler[FSayfaSayisi] := TDugme.Create;
  FDugmeler[FSayfaSayisi].Ozellestir(ktBilesen, Self, FSayfaBaslikX, 0, G, 20, ABaslik);
  FDugmeler[FSayfaSayisi].CizimModelDegistir(False, RENK_GRI, RENK_GUMUS, RENK_SIYAH, RENK_KIRMIZI);
  FDugmeler[FSayfaSayisi].OlayYonlAdr := @SekmeOlaylariniIsle;
  FDugmeler[FSayfaSayisi].Goster;

  // sekme paneli
  FPaneller[FSayfaSayisi] := TPanel.Create;
  FPaneller[FSayfaSayisi].Yapilandir2(ktBilesen, FPaneller[FSayfaSayisi], Self, 0, 20,
    FAtananAlan.Genislik, FAtananAlan.Yukseklik - 20, 3, RENK_SIYAH, RENK_BEYAZ, 0, '');
  //FPaneller[i].FHiza := hzTum;

  if(i = 0) then
    FPaneller[FSayfaSayisi].Gorunum := True
  else FPaneller[FSayfaSayisi].Gorunum := False;

  Result := FPaneller[FSayfaSayisi].Kimlik;

  FSayfaSayisi := FSayfaSayisi + 1;

  FAktifSayfa := 0;

  // sekme düğme başlık genişliği
  FSayfaBaslikX := FSayfaBaslikX + G;
end;

{==============================================================================
  her bir sekmeyi temsil eden panelinin içerisine etiket (yazı) ekler
 ==============================================================================}
procedure TSayfaKontrol.EtiketEkle(ASayfaNo, ASol, AUst: TISayi4; ABaslik: string);
var
  Panel: TPanel;
  Genislik, i: TSayi4;
begin

  if(ASayfaNo < FSayfaSayisi) then
  begin

    Panel := FPaneller[ASayfaNo];

    Genislik := Length(ABaslik) * 8;

    // etiket limit sayısı aşıldı mı?
    i := Length(FEtiketler);
    if(i >= AZAMI_ETIKETSAYISI) then Exit;

    SetLength(FEtiketler, i + 1);
    FEtiketler[i] := TEtiket.Create;
    FEtiketler[i].Ozellestir(ktNesne, Panel, ASol, AUst, Genislik, 16, RENK_SIYAH, ABaslik);
    FEtiketler[i].Gorunum := True;
  end;
end;

end.
