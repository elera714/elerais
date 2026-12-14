{==============================================================================

  Kodlayan: Fatih KILIÇ
  Telif Bilgisi: haklar.txt dosyasına bakınız

  Dosya Adı: k_diger.pas
  Dosya İşlevi: kategorik olmayan diğer işlevleri içerir

  Güncelleme Tarihi: 14/12/2026

 ==============================================================================}
{$mode objfpc}
{$asmmode intel}
unit k_diger;

interface

uses paylasim;

function DigerCagriIslevleri(AIslevNo: TSayi4; ADegiskenler: Isaretci): TISayi4;

implementation

uses src_sb16, gorev;

{==============================================================================
  kategorik olmayan kesme çağrılarını yönetir
 ==============================================================================}
function DigerCagriIslevleri(AIslevNo: TSayi4; ADegiskenler: Isaretci): TISayi4;
var
  Islev, Sayi4: TSayi4;
  s: string;
begin

  Result := HATA_ISLEV;

  // işlev no
  Islev := (AIslevNo and $FF);

  // test işlevi
  // zamanlayıcı sayacını geri döndür
  if(Islev = 1) then
  begin

    asm
      rdtsc
      mov Sayi4,eax
    end;

    Result := Sayi4;
  end
  else if(Islev = 2) then
  begin

    s := PKarakterKatari(PSayi4(ADegiskenler + 00)^ + GGorevler.FAktifGrvBelAdr)^;

    // ön değer olarak wav dosyasını stereo olarak çal
    GSB16.Yurut(s, True);
  end;
end;

end.
