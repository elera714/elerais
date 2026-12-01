{==============================================================================

  Kodlayan: Fatih KILIÇ
  Telif Bilgisi: haklar.txt dosyasına bakınız

  Dosya Adı: k_sistem.pas
  Dosya İşlevi: sistem kesme işlevlerini içerir

  Güncelleme Tarihi: 30/11/2026

 ==============================================================================}
{$mode objfpc}
unit k_sistem;

interface

uses paylasim;

function SistemCagriIslevleri(AIslevNo: TSayi4; ADegiskenler: Isaretci): TISayi4;

implementation

uses sistem, gorev, src_vesa20, islemci;

type
  PIslemciBilgisi3 = ^TIslemciBilgisi3;
  TIslemciBilgisi3 = record
    Satici: string;                   // cpu id = 0
    Ozellik1_EAX, Ozellik1_EDX,
    Ozellik1_ECX: TSayi4;             // cpu id = 1
  end;

function SistemCagriIslevleri(AIslevNo: TSayi4; ADegiskenler: Isaretci): TISayi4;
var
  SB: PSistemBilgisi;
  IB: PIslemciBilgisi3;
  IslevNo, i: TSayi4;
  s: string;
  p: Isaretci;
begin

  Result := HATA_ISLEV;

  // işlev no
  IslevNo := (AIslevNo and $FF);

  // sistem bilgilerini al
  if(IslevNo = 1) then
  begin

    SB := PSistemBilgisi(PSayi4(ADegiskenler + 00)^ + GGorevler.FAktifGrvBelAdr);
    SB^.SistemAdi := SistemAdi;
    SB^.DerlemeBilgisi := DerlemeTarihi;
    SB^.FPCMimari := FPCMimari;
    SB^.FPCSurum := FPCSurum;
    SB^.GrafikGenislik := GEkranKartSurucusu.KartBilgisi.YatayCozunurluk;
    SB^.GrafikYukseklik := GEkranKartSurucusu.KartBilgisi.DikeyCozunurluk;
    SB^.GrafikBitSayisi := GEkranKartSurucusu.KartBilgisi.PixelBasinaBitSayisi;
  end

  // işlemci bilgisini al
  else if(IslevNo = 2) then
  begin

    IB := PIslemciBilgisi3(PSayi4(ADegiskenler + 00)^ + GGorevler.FAktifGrvBelAdr);
    IB^.Satici := GIslemci.Satici;
    IB^.Ozellik1_EAX := GIslemci.Ozellik1_EAX;
    IB^.Ozellik1_EDX := GIslemci.Ozellik1_EDX;
    IB^.Ozellik1_ECX := GIslemci.Ozellik1_ECX;
  end

  // sistem sürücü / klasör / dosya bilgisini al
  // sistem ile ilgili tüm sürücü / klasör / dosya bilgileri bu işlev yoluyla alınacaktır
  else if(IslevNo = 3) then
  begin

    i := PSayi4(ADegiskenler + 00)^;
    case i of
      // sistem açılış sürücüsü
      0: s := AcilisSurucuAygiti;
      // sistem programlarının bulunduğu klasör
      1: s := KLASOR_PROGRAM;
      else s := '';
    end;

    p := Isaretci(PSayi4(ADegiskenler + 04)^ + GGorevler.FAktifGrvBelAdr);
    PKarakterKatari(p)^ := s;
  end

  // bilgisayarı yeniden başlat
  else if(IslevNo = 4) then
  begin

    GSistem.YenidenBaslat;
  end

  // bilgisayarı kapat
  else if(IslevNo = 5) then
  begin

    GSistem.BilgisayariKapat;
  end;
end;

end.
