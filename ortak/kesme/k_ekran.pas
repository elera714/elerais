{==============================================================================

  Kodlayan: Fatih KILIÇ
  Telif Bilgisi: haklar.txt dosyasına bakınız

  Dosya Adı: k_ekran.pas
  Dosya İşlevi: ekran (screen) yönetim işlevlerini içerir

  Güncelleme Tarihi: 15/12/2026

 ==============================================================================}
{$mode objfpc}
unit k_ekran;

interface

uses paylasim;

function EkranCagriIslevleri(AIslevNo: TSayi4; ADegiskenler: Isaretci): TISayi4;

implementation

uses gorev, src_vesa20;

{==============================================================================
  ekran kesme çağrılarını yönetir
 ==============================================================================}
function EkranCagriIslevleri(AIslevNo: TSayi4; ADegiskenler: Isaretci): TISayi4;
var
  IslevNo: TSayi4;
  p: PSayi4;
  i: TSayi4;
  Gen, Yuk, BS: Sayi4;    // Genişlik, Yükseklik, Bit Sayısı
begin

  Result := HATA_ISLEV;

  // işlev no
  IslevNo := ((AIslevNo shr 8) and $FFFF);

  // ekran çözünürlüğünü al
  if(IslevNo = $010E) then
  begin

    // çözünürlük değerlerini belirtilen bellek adresine yaz
    p := PSayi4(PSayi4(ADegiskenler + 00)^ + GGorevler.FAktifGrvBelAdr);
    p^ := GEkranKartSurucusu.KartBilgisi.YatayCozunurluk;
    p := PSayi4(PSayi4(ADegiskenler + 04)^ + GGorevler.FAktifGrvBelAdr);
    p^ := GEkranKartSurucusu.KartBilgisi.DikeyCozunurluk;
    p := PSayi4(PSayi4(ADegiskenler + 08)^ + GGorevler.FAktifGrvBelAdr);
    p^ := GEkranKartSurucusu.KartBilgisi.PixelBasinaBitSayisi;

    // işlev başarı kodunu geri döndür
    Result := HATA_YOK;
  end

  // ekran çözünürlüğünü değiştir
  else if(IslevNo = $010F) then
  begin

    Gen := PSayi4(ADegiskenler + 00)^;
    Yuk := PSayi4(ADegiskenler + 04)^;
    BS := PSayi4(ADegiskenler + 08)^;

    if(GEkranKartSurucusu.CozunurlukDegister(Gen, Yuk, BS)) then
      Result := HATA_YOK
    else Result := 1;
  end

  // ekran parlaklığını al
  else if(IslevNo = $020E) then
  begin

    Result := GEkranKartSurucusu.Parlaklik;
  end

  // ekran parlaklığını değiştir
  else if(IslevNo = $020F) then
  begin

    i := PSayi4(ADegiskenler + 00)^;
    GEkranKartSurucusu.Parlaklik := i;
    Result := HATA_YOK;
  end;
end;

end.
