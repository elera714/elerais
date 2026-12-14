{==============================================================================

  Kodlayan: Fatih KILIÇ
  Telif Bilgisi: haklar.txt dosyasına bakınız

  Dosya Adı: n_diger.pas
  Dosya İşlevi: sınıflandırma haricinde uygulama işlevlerini içerir

  Güncelleme Tarihi: 14/12/2026

 ==============================================================================}
{$mode objfpc}
{$asmmode intel}
unit n_diger;

interface

uses yapilar;

type
  PDiger = ^TDiger;
  TDiger = object
  private
    FBaglanti: TKimlik;
  public
    function RDTSCDegeriniAl: TSayi4; assembler;
    procedure DosyaCal(const ADosyaAdi: string); assembler;
  end;

implementation

function TDiger.RDTSCDegeriniAl: TSayi4;
asm
  mov   eax,DIGER_RDTSC_AL
  int   $34
end;

procedure TDiger.DosyaCal(const ADosyaAdi: string);
asm
  push	DWORD ADosyaAdi
  mov   eax,DIGER_DOSYA_CAL
  int	  $34
  add	  esp,4
end;

end.
