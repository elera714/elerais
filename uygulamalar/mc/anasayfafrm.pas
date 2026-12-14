{$mode objfpc}
unit anasayfafrm;

interface

uses n_uygulama, yapilar, n_gorev, gn_pencere, n_genel, gn_etiket, gn_listekutusu,
  gn_dugme, n_diger;

type
  TfrmAnaSayfa = object(TForm)
  private
    FGenel: TGenel;
    FGorev: TGorev;
    FDiger: TDiger;
    FPencere: TPencere;
    FetiListe: TEtiket;
    FlkListe: TListeKutusu;
    FDugmeCal, FDugmeKapat: TDugme;
    SistemBilgisi: TSistemBilgisi;
    procedure DosyalariListele;
  public
    procedure Olustur;
    procedure Goster;
    function OlaylariIsle(AOlay: TOlay): TISayi4;
  end;

var
  frmAnaSayfa: TfrmAnaSayfa;

implementation

const
  PencereAdi: string = 'Müzik Çalar';

procedure TfrmAnaSayfa.Olustur;
var
  X, Y: TSayi4;
begin

  FGorev.SistemBilgisiAl(@SistemBilgisi);
  X := (SistemBilgisi.GrafikGenislik - 400) div 2;
  Y := (SistemBilgisi.GrafikYukseklik - 230) div 2;

  FPencere.Olustur(-1, X, Y, 400, 168, ptIletisim, PencereAdi, $F9FAF9);
  if(FPencere.Kimlik < 0) then FGorev.Sonlandir(-1);

  FetiListe.Olustur(FPencere.Kimlik, 5, 3, 160, 16, $FF0000, 'Þarký Listesi:');
  FetiListe.Goster;

  FlkListe.Olustur(FPencere.Kimlik, 5, 20, 360, 111);
  FlkListe.Goster;

  FDugmeCal.Olustur(FPencere.Kimlik, 370, 20, 24, 24, '>');
  FDugmeCal.Goster;

  FDugmeKapat.Olustur(FPencere.Kimlik, 282, 140, 80, 22, 'Kapat');
  FDugmeKapat.Goster;

  //AyarDosyasiniOku;
end;

procedure TfrmAnaSayfa.Goster;
var
  DosyaAdi: string;
begin

  // uygulama ile açýlacak dosya varsa listeye ekle
  // aksi durumda ses dosyalarýnýn bulunduðu dosyalarý listeye ekle
  if(ParamCount > 0) then
  begin

    DosyaAdi := ParamStr1(1);

    FlkListe.ElemanEkle(DosyaAdi);

  end else DosyalariListele;

  if(FlkListe.ToplamElemanSayisiAl > 0) then FlkListe.SeciliSiraNoYaz(0);

  // pencereyi görüntüle
  FPencere.Gorunum := True;
end;

function TfrmAnaSayfa.OlaylariIsle(AOlay: TOlay): TISayi4;
var
  i: TISayi4;
  s: string;
begin

  // çekirdek tarafýndan gönderilen programýn kendisini sonlandýrma talimatý
  if(AOlay.Olay = CO_SONLANDIR) then
  begin

    FGorev.Sonlandir(-1);
  end
  else if(AOlay.Olay = FO_TIKLAMA) then
  begin

    // liste kutusuna týklanmasý halinde dosyayý çalýþtýr
    if(AOlay.Kimlik = FDugmeCal.Kimlik) then
    begin

      i := FlkListe.SeciliSiraNoAl;
      s := FlkListe.SeciliYaziAl(i);
      FDiger.DosyaCal(s);
    end
    else if(AOlay.Kimlik = FDugmeKapat.Kimlik) then
    begin

      FGorev.Sonlandir(-1);
    end;
  end;

  Result := 1;
end;

procedure TfrmAnaSayfa.DosyalariListele;
var
  DosyaArama: TDosyaArama;
  AramaSonuc, i, j: TSayi4;
begin

  FlkListe.Temizle;

  j := 0;

  AramaSonuc := FGenel._FindFirst('disk1:\muzik\*.*', 0, DosyaArama);

  while (AramaSonuc = 0) do
  begin

    i := Length(DosyaArama.DosyaAdi);
    if(i > 4) and (DosyaArama.DosyaAdi[i - 3] = '.') and
      (DosyaArama.DosyaAdi[i - 2] = 'w') and (DosyaArama.DosyaAdi[i - 1] = 'a') and
      (DosyaArama.DosyaAdi[i] = 'v') then
    begin

      FlkListe.ElemanEkle('disk1:\muzik\' + DosyaArama.DosyaAdi);
      Inc(j);
    end;

    AramaSonuc := FGenel._FindNext(DosyaArama);
  end;

  FGenel._FindClose(DosyaArama);
end;

end.
