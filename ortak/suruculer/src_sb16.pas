{==============================================================================

  Kodlayan: Fatih KILIÇ
  Telif Bilgisi: haklar.txt dosyasýna bakýnýz

  Dosya Adý: src_sb16.pas
  Dosya Ýþlevi: sound blaster 16 ses kartý sürücüsü

  Güncelleme Tarihi: 05/12/2026

 ==============================================================================}
{$mode objfpc}
unit src_sb16;

interface

uses paylasim;

const
  // sound blaster 16 sabitleri
  SB16_PORTNO           = $220;

  SB16_MIXER_ADRES      = $04;
  SB16_MIXER_VERI       = $05;
  SB16_YZMC_SIFIRLA     = $06;
  SB16_YZMC_DSPOKU      = $0A;        // dsp oku
  SB16_YZMC_DSPYAZ      = $0C;        // dsp yaz
  SB16_YZMC_DSPDOKU     = $0E;        // dsp durum oku - 8-bit IRQ Onay (ACK)

  // DSP Komutlarý
  DSP16_KOMUT_ORNEKLEME = $41;        // örnekleme hýzýný ayarla
  DSP16_KOMUT_HOPAC     = $D1;        // hoparlör aç
  DSP16_KOMUT_HOPKAPAT  = $D3;
  DSP16_KOMUT_SURUM     = $E1;

  // 8237 dma portlarý - kanal 1 - 8-bit ses
  DMA1_MASKE            = $0A;
  DMA1_MOD              = $0B;
  DMA1_FLIPFLOP         = $0C;
  DMA1_ADRES            = $02;
  DMA1_SAYAC            = $03;
  DMA1_SAYFA            = $83;

  // 8237 dma portlarý - kanal 5 - 16-bit ses
  DMA5_MASKE            = $D4;
  DMA5_MOD              = $D6;
  DMA5_FLIPFLOP         = $D8;
  DMA5_ADRES            = $C4;
  DMA5_SAYAC            = $C6;
  DMA5_SAYFA            = $8B;

type
  PSB16 = ^TSB16;
  TSB16 = class
  private
    FAygitYuklendi: Boolean;
    FDSPSurum: TSayi2;
    FAygitAdi: string;
  public
    constructor Create;
    function DSPSifirla: Boolean;
    function DSPOku: TSayi1;
    procedure DSPYaz(ADeger: TSayi1);
    function DSPSurumAl: TSayi2;
    procedure HoparloruAc;
    procedure HoparloruKapat;
    procedure Bekle;
    procedure OrneklemeHiziniBelirle(AHiz: TSayi2);
    procedure SesSeviyesiniAyarla(AAnaSes, APCM: TSayi1);
    procedure Yurut(ADosyaAdi: string; AStereo: Boolean);
    procedure YurutDMA8Bit(ADosyaBellek: Isaretci; ADosyaUzunluk: TSayi2;
      AStereo: Boolean);
  end;

var
  GSB16: TSB16;

implementation

uses sistemmesaj, port, dosyalar;

{==============================================================================
  sound blaster 16 ses kartý ana yükleme kýsmý
 ==============================================================================}
constructor TSB16.Create;
begin

  FAygitYuklendi := DSPSifirla;

  if(FAygitYuklendi) then
  begin

    FDSPSurum := DSPSurumAl;

    FAygitAdi := 'Bilinmeyen ses kartý';
    case FDSPSurum of
      $0100: FAygitAdi := 'Sound Blaster';
      $0105: FAygitAdi := 'Sound Blaster 1.5';
      $0200: FAygitAdi := 'Sound Blaster Pro 2';
      $0300: FAygitAdi := 'Sound Blaster Pro 3';
      else
      begin

        if(Hi(FDSPSurum) >= 4) then
          FAygitAdi := 'Sound Blaster 16/ASP/AWE 32/AWE 64';
      end;
    end;

    SISTEM_MESAJ(mtBilgi, RENK_YESIL, '  - Ses kartý ($%.4x): %s', [FDSPSurum, FAygitAdi]);
  end;
end;

{==============================================================================
  ses kartýný sýfýrla iþlemi
 ==============================================================================}
function TSB16.DSPSifirla: Boolean;
var
  i: TSayi4;
begin

  Result := False;

  PortYaz1(SB16_PORTNO + SB16_YZMC_SIFIRLA, 1);
  Bekle;
  PortYaz1(SB16_PORTNO + SB16_YZMC_SIFIRLA, 0);

  i := $FFF;
  while i > 0 do
  begin

    if((PortAl1(SB16_PORTNO + SB16_YZMC_DSPDOKU) and %10000000) <> 0) then Break;
    Dec(i);
  end;

  // zaman aþýmý oluþmuþsa çýk
  if(i = 0) then Exit;

  // $AA onayý gelmediyse çýk
  if(PortAl1(SB16_PORTNO + SB16_YZMC_DSPOKU) <> $AA) then Exit;

  Result := True;
end;

{==============================================================================
  dsp aygýttan veri okuma iþlemi
 ==============================================================================}
function TSB16.DSPOku: TSayi1;
begin

  // 7. bit 1 oluncaya kadar bekle
  while ((PortAl1(SB16_PORTNO + SB16_YZMC_DSPDOKU) and %10000000) = 0) do;
  Result := PortAl1(SB16_PORTNO + SB16_YZMC_DSPOKU);
end;

{==============================================================================
  dsp aygýta veri gönderme iþlemi
 ==============================================================================}
procedure TSB16.DSPYaz(ADeger: TSayi1);
begin

  // 7. bit 0 oluncaya kadar bekle
  while (PortAl1(SB16_PORTNO + SB16_YZMC_DSPYAZ) and %10000000 <> 0) do;
  PortYaz1(SB16_PORTNO + SB16_YZMC_DSPYAZ, ADeger);
end;

{==============================================================================
  dsp sürüm deðerini alýr
 ==============================================================================}
function TSB16.DSPSurumAl: TSayi2;
begin

  DSPYaz(DSP16_KOMUT_SURUM);
  Result := (DSPOku shl 8);
  Result := Result or DSPOku;
end;

{==============================================================================
  hoparlörü açar
 ==============================================================================}
procedure TSB16.HoparloruAc;
begin

  DSPYaz(DSP16_KOMUT_HOPAC);
end;

{==============================================================================
  hoparlörü kapatýr
 ==============================================================================}
procedure TSB16.HoparloruKapat;
begin

  DSPYaz(DSP16_KOMUT_HOPKAPAT);
end;

{==============================================================================
  post portu üzerinden gerçekleþtirilen gecikme
 ==============================================================================}
procedure TSB16.Bekle;
var
  i: TSayi4;
begin

  for i := 1 to 10 do PortAl1($80);
end;

{==============================================================================
  örnekleme hýzýný belirler
 ==============================================================================}
procedure TSB16.OrneklemeHiziniBelirle(AHiz: TSayi2);
begin

  DSPYaz(DSP16_KOMUT_ORNEKLEME);
  DSPYaz(Hi(AHiz));                 // yüksek byte
  DSPYaz(Lo(AHiz));                 // düþük byte
end;

{==============================================================================
  ses seviyelerini ayarlar
 ==============================================================================}
procedure TSB16.SesSeviyesiniAyarla(AAnaSes, APCM: TSayi1);
begin

  // $22 = ana ses, üst 4 bit sol, alt 4 bit sað
  PortYaz1(SB16_PORTNO + SB16_MIXER_ADRES, $22);
  PortYaz1(SB16_PORTNO + SB16_MIXER_VERI, AAnaSes);

  // $04 = pcm
  PortYaz1(SB16_PORTNO + SB16_MIXER_ADRES, $04);
  PortYaz1(SB16_PORTNO + SB16_MIXER_VERI, APCM);
end;

{==============================================================================
  ses dosyasýný yürütür
 ==============================================================================}
procedure TSB16.Yurut(ADosyaAdi: string; AStereo: Boolean);
var
  DosyaBellek: Isaretci;
  DosyaKimlik: TKimlik;
  DosyaUzunluk: TSayi4;
begin

  if(FAygitYuklendi) then
  begin

    HoparloruAc;

    // sol ve sað %80 seviye
    SesSeviyesiniAyarla($CC, $CC);

    OrneklemeHiziniBelirle(11025);

    AssignFile(DosyaKimlik, ADosyaAdi);
    Reset(DosyaKimlik);
    if(IOResult = HATA_YOK) then
    begin

      // dosya uzunluðunu al
      DosyaUzunluk := FileSize(DosyaKimlik);

      //SISTEM_MESAJ(mtBilgi, RENK_SIYAH, 'Ses dosya uzunluðu: %d', [DosyaUzunluk]);

      // dosyanýn çalýþtýrýlmasý için bellekte yer ayýr
      GetMem(DosyaBellek, DosyaUzunluk);
      if(DosyaBellek <> nil) then
      begin

        {SISTEM_MESAJ(mtBilgi, RENK_SIYAH, 'Dosya için ayrýlan bellek adresi: $%.8x',
          [TSayi4(DosyaBellek)]);}

        // dosyayý hedef adrese kopyala
        Read(DosyaKimlik, DosyaBellek);

        Move(Isaretci(DosyaBellek + 44)^, Isaretci($90000)^, DosyaUzunluk - 44);

        YurutDMA8Bit(Isaretci($90000), DosyaUzunluk - 44, AStereo);

        // dosyayý kapat
        CloseFile(DosyaKimlik);

        FreeMem(DosyaBellek, DosyaUzunluk);
      end;
    end;
  end;
end;

{==============================================================================
  8 bitlik ses içeriðini yürütür
 ==============================================================================}
procedure TSB16.YurutDMA8Bit(ADosyaBellek: Isaretci; ADosyaUzunluk: TSayi2;
  AStereo: Boolean);
var
  Sayfa: TSayi1;
  Uzunluk, Adres: TSayi2;
begin

  Uzunluk := ADosyaUzunluk - 1;
  Sayfa := (TSayi4(ADosyaBellek) shr 16) and $FF;
  Adres := TSayi4(ADosyaBellek) and $FFFF;

  // kanal 1'i maskele - pasifleþtir
  PortYaz1(DMA1_MASKE, $04 or $01);
  // byte iþaretçi sýfýrla
  PortYaz1(DMA1_FLIPFLOP, $00);
  // tekli mod, okuma, kanal 1
  PortYaz1(DMA1_MOD, $48 or $01);

  PortYaz1(DMA1_ADRES, Lo(Adres));
  PortYaz1(DMA1_ADRES, Hi(Adres));
  PortYaz1(DMA1_SAYFA, Sayfa);
  PortYaz1(DMA1_SAYAC, Lo(Uzunluk));
  PortYaz1(DMA1_SAYAC, Hi(Uzunluk));

  // kanal 1 maskesini kaldýr - aktifleþtir
  PortYaz1(DMA1_MASKE, $01);

  // $C0 = 8 bit transfer, fifo açýk
  DSPYaz($C0);
  if(AStereo) then
    DSPYaz($20)
  else DSPYaz($00);

  // dsp'ye transfer edilecek örnek uzunluðu
  DSPYaz(Lo(Uzunluk));
  DSPYaz(Hi(Uzunluk));
end;

end.
