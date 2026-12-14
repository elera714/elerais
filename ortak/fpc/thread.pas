{==============================================================================

  Kodlayan: Fatih KILIÇ
  Telif Bilgisi: haklar.txt dosyasına bakınız

  Dosya Adı: thread.pas
  Dosya İşlevi: çekirdek içerisinde ayrı olarak çalışarak işlem yapacak (process)
    iş birimini (thread) oluşturur

  Güncelleme Tarihi: 13/12/2026

 ==============================================================================}
{$mode objfpc}
{$asmmode intel}
unit thread;

interface

uses gorev, paylasim;

type
  TThread = class
  private
    FYiginAdresi: Isaretci;
    FGorev: TGorev;
  public
    constructor Create(AIslemAdi: string; CreateSuspended: Boolean = True); virtual;
    procedure Start;
    procedure Execute; virtual; abstract;
    function Ozellestir(AGorevAdi: string; AIslev: TOIslev; AYiginDegeri: TSayi4;
      ASeviyeNo: TSayi4; ACalistir: Boolean = False): TGorev;
    property Gorev0: TGorev read FGorev;
  end;

implementation

uses gdt;

const
  YIGIN_MIKTARI = 4096;

{==============================================================================
  çekirdek içerisinde kendi kaynaklarıyla çalışan, belli bir görevi yerine
    getiren işlev oluşturur - (thread)
 ==============================================================================}
constructor TThread.Create(AIslemAdi: string; CreateSuspended: Boolean = True);
begin

  FGorev := nil;

  // 4k miktarı yığın (stack) bellek ayır
  GetMem(FYiginAdresi, YIGIN_MIKTARI);

  // işlevi özelleştir
  // çekirdek içerisinde çalışan tüm servisler 0 imtiyaz seviyesinde çalışırlar
  FGorev := Ozellestir(AIslemAdi, @Execute, TSayi4(FYiginAdresi + (YIGIN_MIKTARI - 32)),
    CALISMA_SEVIYE0, CreateSuspended);
end;

{==============================================================================
  çalışma işlevini özelleştir
 ==============================================================================}
function TThread.Ozellestir(AGorevAdi: string; AIslev: TOIslev; AYiginDegeri: TSayi4;
  ASeviyeNo: TSayi4; ACalistir: Boolean = False): TGorev;
var
  G: TGorev;
  OBellekAdresi: POlay;
  // yazmaçların girdi içerisindeki sıra numaraları
  SeciciCSSiraNo,
  SeciciDSSiraNo: TSayi4;
begin

  Result := nil;

  //while KritikBolgeyeGir(GorevKilit) = False do;

  G := GGorevler.GorevOlustur;
  if not(G = nil) then
  begin

    // uygulamanın cs, ds seçicilerini belirle, her bir görev için 2 seçici oluşturulur
    SeciciCSSiraNo := (G.FKimlik + 1) * 2;
    SeciciDSSiraNo := SeciciCSSiraNo + 1;

    // kod seçicisi (CS)
    // Erişim  : 1 = mevcut, 00 = DPL0, 11 = kod yazmaç, 0 = dallanılamaz, 1 = okunabilir, 0 = erişilmedi
    // Esneklik: 1 = gran = 4K çözünürlük, 1 = 32 bit, 0, 1 = bana tahsis edildi, 1111 = uzunluk 16..19 bit
    GDTRGirdisiEkle(SeciciCSSiraNo, 0, $FFFFFFFF, %10011010, %11011111);
    // veri seçicisi (DS)
    // Erişim  : 1 = mevcut, 00 = DPL0, 10 = veri yazmaç, 0 = artarak büyüyen, 1 = yazılabilir, 0 = erişilmedi
    // Esneklik: 1 = gran = 4K çözünürlük, 1 = 32 bit, 0, 1 = bana tahsis edildi, 1111 = uzunluk 16..19 bit
    GDTRGirdisiEkle(SeciciDSSiraNo, 0, $FFFFFFFF, %10010010, %11011111);

    GSistemTSS^.ESP0 := (G.FKimlik * GOREV3_ESP_U) + GOREV3_ESP;

    // işlemin olay bellek bölgesini ata
    GetMem(OBellekAdresi, 4096);
    G.FOlayBellekAdresi := OBellekAdresi;

    // görev olay imleçlerini sıfırla
    G.FOlayYazmaImlec := 0;
    G.FOlayOkumaImlec := 0;

    // görev çalışma seviye numarası - öncelik derecesi
    G.FSeviyeNo := ASeviyeNo;

    // görev değişim sayacını sıfırla
    G.FGrvSayac := 0;

    FillByte(Isaretci((G.FKimlik * 512) + $510000)^, 512, 0);

    // görev fpu/sse'i ilk değerlerle yükle ve durumunu kaydet
    asm
      fninit
      mov   eax,G.FKimlik;
      imul  eax,512
      add   eax,$510000
      fxsave [eax]
    end;

    // bellek başlangıç adresi
    G.FBellekBaslAdr := TSayi4(@AIslev);

    // görev çalışma süreleri
    G.FCalismaSureMS := DPL0_SUREMS;
    G.FCalismaSureSayac := DPL0_SUREMS;

    // bellek miktarı
    G.FBellekUz := $FFFFFFFF;
    G.FYiginBellekUz := YIGIN_MIKTARI;
    G.FIhtiyacBellekUz := 0;
    G.FToplamBellekUz := $FFFFFFFF;

    // işlem başlangıç adresi
    G.FKodBaslAdr := TSayi4(@AIslev);

    G.FRing0ESP := (G.FKimlik * GOREV3_ESP_U) + GOREV3_ESP;
    G.FCS := SeciciCSSiraNo * 8;
    G.FDS := SeciciDSSiraNo * 8;
    G.FSS := SeciciDSSiraNo * 8;
    G.FESP := AYiginDegeri;
    G.FEFLAGS := $202;
    G.FEIP := TSayi4(AIslev);

    GGorevler.IlkCalismaYigininiOlustur(G.FKimlik);

    G.FAktifMasaustu := nil;
    G.FAktifPencere := nil;

    // işlemin adı
    G.FDosyaAdi := '*' + AGorevAdi;

    // program öndeğer adı
    G.FProgramAdi := '*' + AGorevAdi;

    // görevin durumunu belirle
    if(ACalistir) then
      GGorevler.DurumDegistir(G.FKimlik, gdCalisiyor)
    else GGorevler.DurumDegistir(G.FKimlik, gdDurduruldu);

    // görev işlem sayısını bir artır
    Inc(GGorevler.FCalisanGorevSayisi);

    // görev bayrak değerini artır
    Inc(GGorevler.FGorevBayrakDegeri);

    Result := G;
  end;

  //KritikBolgedenCik(GorevKilit);
end;

procedure TThread.Start;
begin

  FGorev.FDurum := gdCalisiyor;
end;

end.
