{==============================================================================

  Kodlayan: Fatih KILIÇ
  Telif Bilgisi: haklar.txt dosyasına bakınız

  Dosya Adı: aygit.pas
  Dosya İşlevi: sistemde mevcut tüm aygıtların temel sınıflarını içerir

  Güncelleme Tarihi: 11/12/2026

 ==============================================================================}
{$mode objfpc}
unit aygit;

interface

uses pci, paylasim;

type
  TFDAygitTipi = (fdaBelirsiz, fdaDisket, fdaDisk, fdaCDROM, fdaSATA);

type
  { bilgi: sistemde mevcut tüm aygıtların türeyeceği temel sınıf }
  PTemelAygit = ^TTemelAygit;
  TTemelAygit = class
  private
    FKimlik: TKimlik;
    FAygitTipi: TFDAygitTipi;
    FSiraNo: TISayi4;
  private
    // aygıtın yüklenip yüklenmediğini belirtir
    FYuklendi,
    // aygıtın aktif / çalışır olup olmadığını belirtir
    FAktif: Boolean;
  public
    FAygitAdi: string[16];
    constructor Create; virtual;
  published
    property Kimlik: TKimlik read FKimlik write FKimlik;
    property AygitTipi: TFDAygitTipi read FAygitTipi write FAygitTipi;

    property Yuklendi: Boolean read FYuklendi write FYuklendi;
    property Aktif: Boolean read FAktif write FAktif;
  end;

type
  TFDAOkuYaz = function(AIlkSektor, ASektorSayisi: TSayi4;
    ABellek: Isaretci): TSayi4 of object;

type
  // Fiziksel Depolama Aygıtı (disk, disket vb.)
  PFDAygiti = ^TFDAygiti;
  TFDAygiti = class(TTemelAygit)
  public
    FAnaPort: TSayi4;
    FKontrolPort: TSayi4;
    FAnaKanal: TSayi4;        // ide için - master / slave kanalı
    FIRQKanal: TSayi4;        // ide için - porta bağlı irq kanalı

    FKafaSayisi: TSayi4;
    FSilindirSayisi: TSayi4;
    FIzBasinaSektorSayisi: TSayi4;
    FToplamSektorSayisi: TSayi4;

    FOzellikler: TSayi4;

    FOku: TFDAOkuYaz;
    FYaz: TFDAOkuYaz;

    constructor Create; override;
  end;

type
  TAgVeriGonder = procedure(AEthernetPaket: PEthernetPaket; AVeriUzunlugu: TSayi4);
  TAgVeriAl = function(ABellek: Isaretci): TSayi4;

type
  TBaglantiBilgisi = record
    Bagli: Boolean;
    Hiz: TSayi4;
    FullDuplex: Boolean;
  end;

type
  { ağ aygıtı }
  PAgAygiti = ^TAgAygiti;
  TAgAygiti = class(TTemelAygit)
  public
    FPCI: TPCI;
    // FBaglantiBilgisi: TBaglantiBilgisi;  // henüz aktif değil
    FVeriGonder: TAgVeriGonder;
    FVeriAl: TAgVeriAl;
    constructor Create; override;
    destructor Destroy; override;
    property SiraNo: TISayi4 read FSiraNo write FSiraNo;
  end;

implementation

uses aygityonetimi;

{==============================================================================
  temel aygıt oluşturma işlevlerini gerçekleştirir
 ==============================================================================}
constructor TTemelAygit.Create;
begin

  FSiraNo := GAygitlar.SiraNoAl;
  FKimlik := FSiraNo;

  FYuklendi := False;
  FAktif := False;
end;

{==============================================================================
  Fiziksel Depolama Aygıtı oluşturma işlevlerini gerçekleştirir
 ==============================================================================}
constructor TFDAygiti.Create;
begin

  inherited Create;
end;

{==============================================================================
  ağ aygıtı oluşturma işlevlerini gerçekleştirir
 ==============================================================================}
constructor TAgAygiti.Create;
begin

  inherited Create;

  FPCI := nil;

  FVeriGonder := nil;
  FVeriAl := nil;
end;

{==============================================================================
  ağ aygıtı yok etme işlevlerini gerçekleştirir
 ==============================================================================}
destructor TAgAygiti.Destroy;
begin

  inherited Destroy;
end;

end.
