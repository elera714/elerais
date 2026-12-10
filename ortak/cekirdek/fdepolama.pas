{==============================================================================

  Kodlayan: Fatih KILIÇ
  Telif Bilgisi: haklar.txt dosyasýna bakýnýz

  Dosya Adý: fdepolama.pas
  Dosya Ýþlevi: fiziksel depolama aygýt iþlevlerini yönetir

  Güncelleme Tarihi: 10/12/2026

 ==============================================================================}
{$mode objfpc}
unit fdepolama;

interface

uses paylasim, aygit;

{
  fiziksel depolama aygýt isimlendirmeleri

  disket -> disket1, disket2, .. disket...
  disk -> disk1, disk2, .. disk...
  cdrom -> cdrom1, cdrom2, .. cdrom...
}

const
  USTSINIR_FD       = 36;         // desteklenen fiziksel depolama aygýt sayýsý
  ILKDEGER_FDKIMLIK = $1000;      // fiziksel depolama kimlik sayacý

type
  TSiraListesi = array[1..12] of TSayi1;
  TSurucuListeleri = array[TFDAygitTipi] of TSiraListesi;

var
  GSurucuListeleri: TSurucuListeleri;

type
  TFizikselDepolama = class
  private
    // fiziksel sürücü listesi. en fazla 2 disket sürücüsü + 4 disk sürücüsü
    FAygitSayisi: TSayi4;
    FAygitListesi: array[0..USTSINIR_FD - 1] of TFDAygiti;
    function Al(ASiraNo: TISayi4): TFDAygiti;
    procedure Yaz(ASiraNo: TISayi4; AFDAygiti: TFDAygiti);
  public
    constructor Create;
    procedure Yukle;
    function AygitOlustur(AAygitTipi: TFDAygitTipi): TFDAygiti;
    function SurucuAl(ASiraNo: TISayi4): TFDAygiti;
    function SurucuAl2(AKimlik: TKimlik): TFDAygiti;
    function SurucuAl3(AAygitAdi: string): TFDAygiti;
    function VeriOku(AFDAygiti: TFDAygiti; ASektorNo,
      ASektorSayisi: TSayi4; ABellek: Isaretci): TSayi4;
    function VeriYaz(AFDAygiti: TFDAygiti; ASektorNo,
      ASektorSayisi: TSayi4; ABellek: Isaretci): TISayi4;
    property AygitSayisi: TSayi4 read FAygitSayisi;
    property Aygit[ASiraNo: TISayi4]: TFDAygiti read Al write Yaz;
  end;

var
  GFizikselDepolama: TFizikselDepolama;
  PDisket1: TFDAygiti;
  PDisket2: TFDAygiti;

implementation

uses src_disket, src_ide, sysutils, src_sata, sistemmesaj;

{==============================================================================
  fiziksel depolama nesne yükleme iþlevlerini gerçekleþtirir
 ==============================================================================}
constructor TFizikselDepolama.Create;
var
  AygitTipi: TFDAygitTipi;
  i: TSayi4;
begin

  PDisket1 := nil;
  PDisket2 := nil;

  // fiziksel sürücü dizi deðiþkenlerini sýfýrla
  FAygitSayisi := 0;

  for i := 0 to USTSINIR_FD - 1 do Aygit[i] := nil;

  // fiziksel sürücü sýra no deðiþkenlerini sýfýrla
  for AygitTipi := fdaDisket to fdaSATA do
  begin

    for i := 1 to 12 do GSurucuListeleri[AygitTipi][i] := 0;
  end;
end;

{==============================================================================
  sistemdeki fiziksel depolama aygýtlarýný yükler
 ==============================================================================}
procedure TFizikselDepolama.Yukle;
begin

  // disket aygýtlarýný yükle
  GDisketAygitlari := GDisketAygitlari.Create;
  GDisketAygitlari.Yukle;

  // ide disk aygýtlarýný yükle
  GIDEAygitListesi := TIDEAygitListesi.Create;
end;

function TFizikselDepolama.Al(ASiraNo: TISayi4): TFDAygiti;
begin

  if(ASiraNo >= 0) and (ASiraNo < USTSINIR_FD) then
    Result := FAygitListesi[ASiraNo]
  else Result := nil;
end;

procedure TFizikselDepolama.Yaz(ASiraNo: TISayi4; AFDAygiti: TFDAygiti);
begin

  if(ASiraNo >= 0) and (ASiraNo < USTSINIR_FD) then
    FAygitListesi[ASiraNo] := AFDAygiti;
end;

{==============================================================================
  fiziksel depolama aygýtý için sistemde sürücü oluþturma iþlevi
 ==============================================================================}
function TFizikselDepolama.AygitOlustur(AAygitTipi: TFDAygitTipi): TFDAygiti;
var
  FD: TFDAygiti;
  SATAAygiti: TSATAAygiti;
  IDEAygiti: TIDEAygiti;
  Disket: TDisket;
  AygitNo, i: TSayi4;

  function AygitNoAl: TSayi4;
  var
    ii: TSayi4;
  begin

    for ii := 1 to 12 do
    begin

      if(GSurucuListeleri[AAygitTipi][ii] = 0) then
      begin

        GSurucuListeleri[AAygitTipi][ii] := 1;
        Exit(ii);
      end;
    end;

    Result := 0;
  end;
begin

  Result := nil;

  AygitNo := AygitNoAl;
  if(AygitNo = 0) then Exit;

  // fiziksel sürücü için yeni bellek yapýsý oluþtur
  for i := 0 to USTSINIR_FD - 1 do
  begin

    if(Aygit[i] = nil) then
    begin

      if(AAygitTipi = fdaDisket) then
      begin

        Disket := TDisket.Create;
        Aygit[i] := Disket;
        FD := Disket;
      end
      else if(AAygitTipi = fdaDisk) or (AAygitTipi = fdaCDROM) then
      begin

        IDEAygiti := TIDEAygiti.Create;
        Aygit[i] := IDEAygiti;
        FD := IDEAygiti;
      end
      else if(AAygitTipi = fdaSATA) then
      begin

        SATAAygiti := TSATAAygiti.Create;
        Aygit[i] := SATAAygiti;
        FD := SATAAygiti;
      end
      else
      begin

        GSurucuListeleri[AAygitTipi][AygitNo] := 0;
        Exit;
      end;

      FD.Kimlik := ILKDEGER_FDKIMLIK + i;

      FD.AygitTipi := AAygitTipi;

      // fda = fiziksel depolama aygýt adý
      case FD.AygitTipi of
        fdaDisket : FD.FAygitAdi := 'disket' + IntToStr(AygitNo);
        fdaDisk   : FD.FAygitAdi := 'disk' + IntToStr(AygitNo);
        fdaCDROM  : FD.FAygitAdi := 'cdrom' + IntToStr(AygitNo);
        fdaSATA   : FD.FAygitAdi := 'sata' + IntToStr(AygitNo);
      end;

      // fiziksel sürücü sayýsýný artýr
      Inc(FAygitSayisi);

      Exit(FD);
    end;
  end;

  GSurucuListeleri[AAygitTipi][AygitNo] := 0;
end;

{==============================================================================
  0 bazlý sýra numarasýna göre fiziksel depolama aygýtýnýn veri yapýsýný geri döndürür
 ==============================================================================}
function TFizikselDepolama.SurucuAl(ASiraNo: TISayi4): TFDAygiti;
var
  FD: TFDAygiti;
  SiraNo: TISayi4;
  i: TSayi4;
begin

  if(ASiraNo >= 0) and (ASiraNo < USTSINIR_FD) then
  begin

    SiraNo := -1;
    for i := 0 to USTSINIR_FD - 1 do
    begin

      FD := Aygit[i];
      if not(FD = nil) then Inc(SiraNo);

      if(SiraNo = ASiraNo) then Exit(FD);
    end;
  end;

  Result := nil;
end;

{==============================================================================
  kimlik deðerine göre fiziksel depolama aygýtýnýn veri yapýsýný geri döndürür
 ==============================================================================}
function TFizikselDepolama.SurucuAl2(AKimlik: TKimlik): TFDAygiti;
var
  FD: TFDAygiti;
  i: TSayi4;
begin

  for i := 0 to USTSINIR_FD - 1 do
  begin

    FD := Aygit[i];
    if not(FD = nil) and (FD.Kimlik = AKimlik) then Exit(FD);
  end;

  Result := nil;
end;

{==============================================================================
  aygýt adýna (örnek: disk2) göre fiziksel depolama aygýtýnýn nesnesini geri döndürür
 ==============================================================================}
function TFizikselDepolama.SurucuAl3(AAygitAdi: string): TFDAygiti;
var
  FD: TFDAygiti;
  i: TSayi4;
begin

  for i := 0 to USTSINIR_FD - 1 do
  begin

    FD := Aygit[i];
    if not(FD = nil) and (FD.FAygitAdi = AAygitAdi) then Exit(FD);
  end;

  Result := nil;
end;

{==============================================================================
  fiziksel depolama aygýtýndan veri oku
 ==============================================================================}
function TFizikselDepolama.VeriOku(AFDAygiti: TFDAygiti; ASektorNo,
  ASektorSayisi: TSayi4; ABellek: Isaretci): TSayi4;
begin

{  SISTEM_MESAJ(RENK_MAVI, 'Depolama Kimlik: %d', [AFizikselDepolama^.FD3.Kimlik]);
  SISTEM_MESAJ(RENK_MAVI, 'Depolama Sürücü Tipi: %d', [AFizikselDepolama^.FD3.SurucuTipi]);
  SISTEM_MESAJ(RENK_MAVI, 'Depolama Adý: %s', [AFizikselDepolama^.FD3.AygitAdi]);
  SISTEM_MESAJ(RENK_MAVI, 'Okunacak Ýlk Sektör: %d', [ASektorNo]);
  SISTEM_MESAJ(RENK_MAVI, 'Okunacak Sektör Sayýsý: %d', [ASektorSayisi]); }

  Result := AFDAygiti.FOku(ASektorNo, ASektorSayisi, ABellek);
end;

{==============================================================================
  fiziksel depolama aygýtýna veri yaz
 ==============================================================================}
function TFizikselDepolama.VeriYaz(AFDAygiti: TFDAygiti; ASektorNo,
  ASektorSayisi: TSayi4; ABellek: Isaretci): TISayi4;
begin

  Result := AFDAygiti.FYaz(ASektorNo, ASektorSayisi, ABellek);
end;

end.
