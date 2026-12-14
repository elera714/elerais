{==============================================================================

  Kodlayan: Fatih KILIÇ
  Telif Bilgisi: haklar.txt dosyasýna bakýnýz

  Dosya Adý: yonetim.pas
  Dosya Ýþlevi: sistem ana yönetim / kontrol kýsmý

  Güncelleme Tarihi: 03/12/2026

 ==============================================================================}
{$mode objfpc}
{$asmmode intel}
unit yonetim;

interface

uses paylasim, gn_pencere, zamanlayici, gorselnesne, arge, gn_dugme, aygit;

type
  TYonetim = object
  public
    procedure Yukle;
    procedure SistemAnaKontrol;
    procedure CekirdekDosyaTSDegeriniKaydet;
    procedure KaydedilenProgramlariYenidenYukle;
    procedure AssertIslevi(const FMesaj, FAd: shortstring; FSiraNo: TISayi4;
      FHataAdresi: Isaretci);
  end;

var
  GYonetim: TYonetim;
  GArge: TArGe;

implementation

uses gdt, gorev, src_klavye, dhcpv4i, sistemmesaj, dosyalar, gn_masaustu, src_disket,
  mdepolama, baglantilar, olayyonetim, sistem, gn_islevler, src_ps2, aygityonetimi,
  vbox, elr1, dhcpv4, src_sb16, usb, ohci, sysutils, fdepolama, src_pcnet32, src_e1000,
  pci, src_vesa20;

{==============================================================================
  yönetim ilk yükleme iþlevlerini gerçekleþtirir
 ==============================================================================}
procedure TYonetim.Yukle;
var
  G: TGorev;
  GMBilgi: PGMBilgi;
  Olay: POlay;
  OHCIESP, ARPESP1,
  Prg1ESP, Prg2ESP: Isaretci;
begin

  GMBilgi := PGMBilgi(BILDEN_VERIADRESI);

  // çekirdek bilgilerini al
  GSistem.FCekirdekBaslangicAdresi := GMBilgi^.CekirdekBaslangicAdresi;
  GSistem.FCekirdekUzunlugu := GMBilgi^.CekirdekKodUzunluk;

  // öndeðer fare göstergesini belirle
  GFareSurucusu.AktifFareImlec := fitBekle;

  GetMem(GSistemTSS, TSS_UZUNLUK);

  // çekirdeðin kullanacaðý TSS'nin içeriðini sýfýrla
  FillByte(GSistemTSS^, 104, $00);

  GSistemTSS^.IOHaritaGAdres := TSS_UZUNLUK;

  // giriþ / çýkýþ haritasýný doldur
  if(TSS_UZUNLUK > 104) then
  begin

    // her bit 1 porta karþýlýk gelir. deðerin 1 olmasý DPL3 görevi için port kullanýmýný yasaklar
    FillByte(Isaretci(@GSistemTSS^.IOHarita)^, TSS_UZUNLUK - 104, $FF);
  end;

  // not: sistem için CS ve DS seçicileri bilden programý tarafýndan
  // oluþturuldu. tekrar oluþturmaya gerek yok

  // sistem için görev seçicisi (TSS) - görev geçiþi için kullanýlacak
  // Eriþim  : 1 = mevcut, 00 = DPL0, 010 = 32 bit kullanýlabilir TSS, 0 = meþgul biti (meþgul deðil), 1
  // Esneklik: 0 = gran = 1Byte çözünürlük, 1 = 32 bit yazmaç, 0000 = uzunluk 16..19 bit
  GDTRGirdisiEkle(SECICI_SISTEM_TSS, TSayi4(GSistemTSS), 104, %10001001, %01000000);

  // sistem görev deðerlerini belirle
  G := TGorev.Create(0);
  GGorevler.Gorev[0] := G;
  G.FSeviyeNo := CALISMA_SEVIYE0;
  G.FGrvSayac := 0;
  G.FBellekBaslAdr := GSistem.FCekirdekBaslangicAdresi;

  G.FCalismaSureMS := DPL0_SUREMS;
  G.FCalismaSureSayac := DPL0_SUREMS;

  { TODO - CekirdekUzunlugu -> *4K olarak hesaplanacak }
  G.FBellekUz := GSistem.FCekirdekUzunlugu;
  G.FYiginBellekUz := $100000;
  G.FIhtiyacBellekUz := 0;
  G.FToplamBellekUz := $FFFFFFFF;

  G.FRing0ESP := (G.FKimlik * GOREV3_ESP_U) + GOREV3_ESP;
  G.FCS := SECICI_SISTEM_KOD * 8;
  G.FDS := SECICI_SISTEM_VERI * 8;
  G.FSS := SECICI_SISTEM_VERI * 8;
  G.FESP := SISTEM_ESP;
  G.FEFLAGS := $202;
  G.FEIP := TSayi4(@SistemAnaKontrol);

  // tek bir kez yüklenmesi yeterlidir
  GSistemTSS^.SS0 := SECICI_SISTEM_VERI * 8;

  GGorevler.IlkCalismaYigininiOlustur(G.FKimlik);

  // çekirdek için olay iþlemleri gerçekleþmeyecek
  G.FOlayBellekAdresi := nil;
  G.FOlayYazmaImlec := 0;
  G.FOlayOkumaImlec := 0;

  G.FAktifMasaustu := nil;
  G.FAktifPencere := nil;

  G.FDosyaAdi := 'cekirdek.bin';
  G.FProgramAdi := 'Sistem Çekirdeði';

  GGorevler.DurumDegistir(0, gdCalisiyor);

  // çalýþan ve oluþturulan görev deðerlerini belirle
  GGorevler.FCalisanGorevSayisi := 1;
  GGorevler.FAktifGrv := 0;

  // ilk TSS'yi yükle
  // not : tss'nin yükleme iþlevi görev geçiþini gerçekleþtirmez. sadece
  // TSS'yi meþgul olarak ayarlar.
  asm
    mov ax,SECICI_SISTEM_TSS * 8;
    ltr ax
  end;
end;

const
  ICMPv6TestIP6Adres: TIP6Adres = (
    $FE, $80, $00, $00, $00, $00, $00, $00,
    $54, $A7, $B5, $12, $96, $04, $A5, $1D);
  ICMPv6TestMACAdres: TMACAdres = ($08, $00, $AB, $CD, $EF, $02);

{==============================================================================
  sistem ana kontrol kýsmý
 ==============================================================================}
procedure TYonetim.SistemAnaKontrol;
const
  PingVeri: string = 'abcdefghijklmnopqrstuvwabcdefghi';
var
  TusDegeri,
  TusKontrolDegeri: TSayi2;
  TusKarakterDegeri: Char;
  TusDurum: TTusDurum;
  i, j, k: TSayi4;
  Masaustu: TMasaustu;
  GN: PGorselNesne;
  Olay: TOlay;
  MD: TMDNesne;
  B: TBaglanti;
  DSELR: TELR1;
  DosyaKimlik: TKimlik;
  FDugme: array of TDugme;
  Bellek: array[0..31] of TSayi1;
  s: string;
  p: Isaretci;
  D: TBaglantiBilgisi;
begin

  // masaüstü aktif olana kadar bekle
  while GGNesneler.AktifMasaustu = nil do;

  // çekirdek dosyasýnýn deðiþim kontrolü için cekirdek.bin dosyasýnýn
  // yüklenme aþamasýndaki tarih + saat deðerlerini kaydet
  CekirdekDosyaTSDegeriniKaydet;

  // sistem kapanýþ aþamasýnda "çalýþýr olarak" kaydedilen çalýþan uygulamalarý yükle
  KaydedilenProgramlariYenidenYukle;

  GKlavye.FSistemTusDurumuKontrolSol := tdYok;
  GKlavye.FSistemTusDurumuKontrolSag := tdYok;
  GKlavye.FSistemTusDurumuAltSol := tdYok;
  GKlavye.FSistemTusDurumuAltSag := tdYok;
  GKlavye.FSistemTusDurumuDegisimSol := tdYok;
  GKlavye.FSistemTusDurumuDegisimSag := tdYok;

  {GArge := TArGe.Create(2);
  GArge.Calistir;}

  while True do
  begin

    // sistem sayacýný artýr
    Inc(GSistem.FSistemSayaci);

    // klavyeden basýlan tuþu al
    // 2 bytelýk TusDegeri deðiþken deðerinin üst byte'ý kontrol deðeri, alt byte'ý ise karakter deðeridir
    TusDurum := GKlavye.KlavyedenTusAl(TusDegeri);
    TusKontrolDegeri := (TusDegeri and $FF00);
    TusKarakterDegeri := Char(TusDegeri and $FF);

    if(TusDegeri <> 0) then
    begin

      if(TusDurum = tdBasildi) then
      begin

        //SISTEM_MESAJ(mtBilgi, RENK_KIRMIZI, 'Basýlan Tuþ Deðeri: %x', [TusDegeri]);

        if(TusDegeri = TUS_KONTROL_SOL) then
          GKlavye.FSistemTusDurumuKontrolSol := tdBasildi
        else if(TusDegeri = TUS_KONTROL_SAG) then
          GKlavye.FSistemTusDurumuKontrolSag := tdBasildi
        else if(TusDegeri = TUS_ALT_SOL) then
          GKlavye.FSistemTusDurumuAltSol := tdBasildi
        else if(TusDegeri = TUS_ALT_SAG) then
          GKlavye.FSistemTusDurumuAltSag := tdBasildi
        else if(TusDegeri = TUS_DEGISIM_SOL) then
          GKlavye.FSistemTusDurumuDegisimSol := tdBasildi
        else if(TusDegeri = TUS_DEGISIM_SAG) then
          GKlavye.FSistemTusDurumuDegisimSag := tdBasildi;

        if(GKlavye.FSistemTusDurumuKontrolSol = tdBasildi) or
          (GKlavye.FSistemTusDurumuKontrolSag = tdBasildi) then
        begin

          // DHCP sunucusundan IP adresi al
          // bilgi: agbilgi.c programýnýn seçeneðine baðlýdýr
          if(TusKarakterDegeri = '2') then
          begin

            if(GAygitlar.ToplamAgAygitSayisi > 0) then
            begin

              GAgBaglantilari.AB.IP4AdresiAlindi := False;
              B := GAgBaglantilari.AB.BaglantiOlustur(bnDHCPv4i, itIP4, btYAktif,
                ttUDP, DHCPv4_ISTEMCI_PORT, DHCPv4_SUNUCU_PORT);
              B.FDHCPv4i.OtomatikIpAdresiAl;
            end
            else
            begin

              SISTEM_MESAJ(mtUyari, RENK_KIRMIZI,
                'Að yüklü olmadýðý için DHCP''den IP adresi alýnamýyor!', []);
            end;
          end
          // test amaçlý
          else if(TusKarakterDegeri = '3') then
          begin

            //CreateDir('disk2:\ayarlar');
            //CreateDir('disk2:\kedi1\kedi2');

            {AssignFile(DosyaKimlik, 'disk2:\kayýtlar\kayýt-1.kayýt');
            ReWrite(DosyaKimlik);
            Write(DosyaKimlik, 'disk2:\kayýtlar\kayýt-1.kayýt');
            CloseFile(DosyaKimlik);}
            //DosyaKopyala('disk1:\progrmlr\agbilgi.c', 'disk2:\progrmlr\agbilgi.c');
            //DosyalariKopyala;

            {i := BGAKayitOku(BGA_ID);
            j := BGAKayitOku(BGA_VIDEO_MEMORY);
            SISTEM_MESAJ(mtBilgi, RENK_KIRMIZI, 'i: %.4x', [i]);
            SISTEM_MESAJ(mtBilgi, RENK_KIRMIZI, 'j: %.4x', [j]);}
            // Güzel. i = $B0C4 deðeri BGA aygýtýnýn VBE 2.0 uyumlu olduðunu gösteriyor.
            //j = $0001 ise video belleðinin 1 × 64 KB, yani 64 KB olduðunu gösteriyor.


            if BGAModAyarla(BGAModListesi[1][0], BGAModListesi[1][1], 24) then
              SISTEM_MESAJ(mtBilgi, RENK_KIRMIZI, 'i: %.8x', [i])
            else SISTEM_MESAJ(mtBilgi, RENK_KIRMIZI, 'j: %.8x', [i]);

            GEkranKartSurucusu.KartBilgisi.YatayCozunurluk := 800;
            GEkranKartSurucusu.KartBilgisi.DikeyCozunurluk := 600;
            GEkranKartSurucusu.KartBilgisi.SatirdakiByteSayisi := 800 * 3;
              // Baþarýsýz

              {i := BGAKayitOku(BGA_XRES);
              SISTEM_MESAJ(mtBilgi, RENK_KIRMIZI, 'i: %.4x', [i]);
              i := BGAKayitOku(BGA_YRES);
              SISTEM_MESAJ(mtBilgi, RENK_KIRMIZI, 'j: %.4x', [i]);
              i := BGAKayitOku(BGA_BPP);
              SISTEM_MESAJ(mtBilgi, RENK_KIRMIZI, 'k: %.4x', [i]);}

            {BGAKayitYaz(BGA_ENABLE, $0000);

            BGAKayitYaz(BGA_XRES, 800);
            BGAKayitYaz(BGA_YRES, 600);
            BGAKayitYaz(BGA_BPP, 24);

            BGAKayitYaz(BGA_VIRT_WIDTH, 800);
            BGAKayitYaz(BGA_X_OFFSET, 0);
            BGAKayitYaz(BGA_Y_OFFSET, 0);

            BGAKayitYaz(BGA_ENABLE, $0041);}


            //BGA'nýn ENABLE kaydýndaki $40 LFB etkinliðini, $01 ise görüntü modunun etkin olduðunu gösterir.
{
      GUSB.FUsbOHCI.Calistir(0, $80, $06, $0100, 18, @Bellek);

      s := '';
      for i := 0 to 18 - 1 do
      begin

        s := s + Format('%.2x,', [Bellek[i]]);
      end;
      SISTEM_MESAJ(mtBilgi, RENK_MAVI, 'Deðer: %s', [s]);
}
            {MD := GMantiksalDepolama.SurucuAl('disk2');
            DSELR := TELR1(GDosyalar.Yeni(MD));
            DSELR.SistemKlasorleriniOlustur;}

            // icmp v6 komþu isteði mesajý - tutanaðý test etme amacýyla eklendi
            //GAgBaglantilari.AB.FICMP6.KomsuIstegiGonder(ICMPv6TestIP6Adres);

            //AssertErrorProc := @AssertIslev;
            //Assert(1 > 2, 'Merhaba');
          end
          // test iþlev tuþu-1
          else if(TusKarakterDegeri = '4') then
          begin

            {p := GUSB.FUsbOHCI.Calistir(0, $00, $05, 1, 0, nil);
            SISTEM_MESAJ(mtBilgi, RENK_KIRMIZI, 'U: %.8x', [POHCITD(p)^.Control]);}
            if BGAModAyarla(BGAModListesi[2][0], BGAModListesi[2][1], 24) then
              SISTEM_MESAJ(mtBilgi, RENK_KIRMIZI, 'i: %.8x', [i])
            else SISTEM_MESAJ(mtBilgi, RENK_KIRMIZI, 'j: %.8x', [i]);

            GEkranKartSurucusu.KartBilgisi.YatayCozunurluk := 1024;
            GEkranKartSurucusu.KartBilgisi.DikeyCozunurluk := 768;
            GEkranKartSurucusu.KartBilgisi.SatirdakiByteSayisi := 1024 * 3;



{            k := GUSB.FUsbOHCI.PortDurum(0);
            SISTEM_MESAJ(mtBilgi, RENK_MAVI, 'aygýt durumu %.8x', [k]);
            k := GUSB.FUsbOHCI.FOHCI^.FizikselAdres; // Kontrol;
            SISTEM_MESAJ(mtBilgi, RENK_MAVI, 'D1 %.8x', [k]);
            k := GUSB.FUsbOHCI.FOHCI^.CerceveAralik; //KomutDurumu;
            SISTEM_MESAJ(mtBilgi, RENK_MAVI, 'D2 %.8x', [k]);
            k := GUSB.FUsbOHCI.FOHCI^.DevirBaslangic; //KomutDurumu;
            SISTEM_MESAJ(mtBilgi, RENK_MAVI, 'D3 %.8x', [k]);}


            //dosyalar.DeleteFile('disk2:\haklar.txt');

            //GVirtualBox.FareDurumDegistir(True);
            //GAgBaglantilari.AB.FARP.PaketleVeGonder(arpIstek, nil, @IP4Adres);

            // icmp v6 ping mesajý - tutanaðý test etme amacýyla eklendi
            {GAgBaglantilari.AB.FICMP6.PingMesajiGonder(ICMP6_PING_ISTEK,
              ICMPv6TestIP6Adres, ICMPv6TestMACAdres, PingSiraNo, @PingVeri[1], 32);
            Inc(PingSiraNo);}

            //iiiii := Align(SizeOf(TIzgara) + 64, 16);
            //SISTEM_MESAJ(mtBilgi, RENK_KIRMIZI, 'U: %d', [iiiii]);
          end
          // test iþlev tuþu-2
          else if(TusKarakterDegeri = '5') then
          begin

            // -> fare için
            // descriptor bilgisini alma
            p := GUSB.FUsbOHCI.Calistir(1, $80, $06, $0200, 34, @Bellek);
            s := '';
            for i := 0 to 16 do
            begin

              s := s + Format('%.2x,', [Bellek[i]]);
            end;
            SISTEM_MESAJ(mtBilgi, RENK_MAVI, 'Deðer: %s', [s]);

            s := '';
            for i := 17 to 33 do
            begin

              s := s + Format('%.2x,', [Bellek[i]]);
            end;
            SISTEM_MESAJ(mtBilgi, RENK_MAVI, 'Deðer: %s', [s]);

            // set configuration - config 1
            p := GUSB.FUsbOHCI.Calistir(1, $00, $09, 1, 0, nil);

            {bmRequestType := $21;
            bRequest      := $0B;
            wValue        := $0000;  // Boot Protocol
            wIndex        := $0000;  // Interface 0
            wLength       := $0000;}
            p := GUSB.FUsbOHCI.Calistir(1, $21, $0B, 0, 0, nil);

            {bmRequestType := $21;
            bRequest      := $0A;
            wValue        := $0000;  // Duration = 0, Report ID = 0
            wIndex        := $0000;  // Interface 0
            wLength       := $0000;}
            p := GUSB.FUsbOHCI.Calistir(1, $21, $0A, 0, 0, nil);

            GFare := TUsbFare.Create(
              GUsbOHCI,
              {FAdres} 1,
              0,
              $81,
              10,
              8,
              False
            );
            GFare.Baslat;

            { sektör okuma
            p := GUSB.FUsbOHCI.Calistir(1, $80, $06, $0200, 32, @Bellek);}

            {s := '';
            for i := 0 to 15 do
            begin

              s := s + Format('%.2x,', [Bellek[i]]);
            end;
            SISTEM_MESAJ(mtBilgi, RENK_MAVI, 'Deðer: %s', [s]);}

            { sektör okuma
            p := GUSB.FUsbOHCI.Calistir(1, $00, $09, $0001, 0, nil);

            GUSB.FUsbOHCI.SektorOku;

            SISTEM_MESAJ(mtBilgi, RENK_MAVI, 'A1: %.8x', [GUSB.FUsbOHCI.FOHCI^.Kontrol]);
            SISTEM_MESAJ(mtBilgi, RENK_MAVI, 'A2: %.8x', [GUSB.FUsbOHCI.FOHCI^.PortDurum[0]]);}


            //i := GUSB.FUsbOHCI.Oku($10);
            {SISTEM_MESAJ(mtBilgi, RENK_MAVI, 'D1 %.8x', [GUSB.FUsbOHCI.FOHCIHCCA^.FrameNumber]);
            SISTEM_MESAJ(mtBilgi, RENK_MAVI, 'D2 %.8x', [GUSB.FUsbOHCI.FOHCIHCCA^.DoneHead]);
            SISTEM_MESAJ(mtBilgi, RENK_MAVI, 'D3 %.8x', [GUSB.FUsbOHCI.FOHCI^.AnaKontrolED]);
            SISTEM_MESAJ(mtBilgi, RENK_MAVI, 'D4 %.8x', [GUSB.FUsbOHCI.FOHCI^.AktifKontrolED]);}
            {SISTEM_MESAJ(mtBilgi, RENK_MAVI, 'D5 %.8x', [GUSB.FUsbOHCI.FOHCI^.Kontrol]);
            SISTEM_MESAJ(mtBilgi, RENK_MAVI, 'D6 %.8x', [GUSB.FUsbOHCI.FOHCI^.KomutDurumu]);
            SISTEM_MESAJ(mtBilgi, RENK_MAVI, 'D7 %.8x', [GUSB.FUsbOHCI.FOHCIED^.HeadP]);}

            {SISTEM_MESAJ(mtBilgi, RENK_MAVI, 'D5 %.8x', [POHCITD($530200)^.Control]);
            SISTEM_MESAJ(mtBilgi, RENK_MAVI, 'D6 %.8x', [POHCITD($530300)^.Control]);
            SISTEM_MESAJ(mtBilgi, RENK_MAVI, 'D7 %.8x', [POHCITD($530400)^.Control]);}

            {SISTEM_MESAJ(mtBilgi, RENK_MAVI, 'D1 %.8x', [GUSB.FUsbOHCI.FOHCI^.Kontrol]);
            SISTEM_MESAJ(mtBilgi, RENK_MAVI, 'D2 %.8x', [GUSB.FUsbOHCI.FOHCI^.KomutDurumu]);}


            {i := GUSB.FUsbOHCI.PortDurum(0);
            SISTEM_MESAJ(mtBilgi, RENK_MAVI, 'D0 %.8x', [i]);}


            {MD := GMantiksalDepolama.SurucuAl('disk2');
            if not(MD = nil) then
            begin

              DSELR := TELR1(GDosyalar.Yeni(MD));
              DSELR.DiskiBicimle;
            end;}
          end

          // program çalýþtýrma programýný çalýþtýr
          else if(TusKarakterDegeri = 'c') then

            GGorevler.Calistir('calistir.c', CALISMA_SEVIYE3)

          // dosya yöneticisi programýný çalýþtýr
          else if(TusKarakterDegeri = 'd') then

            GGorevler.Calistir('dsyyntcs.c', CALISMA_SEVIYE3)

          // görev yöneticisi programýný çalýþtýr
          else if(TusKarakterDegeri = 'g') then

            //GGorevler.Calistir('yzmcgor2.c', CALISMA_SEVIYE3)
            GGorevler.Calistir('grvyntcs.c', CALISMA_SEVIYE3)

          // giriþ kutusundaki veriyi panoya kopyala
          else if(TusKarakterDegeri = 'k') then
          begin

            if(GGNesneler.AktifPencere <> nil) then
            begin

              GN := PGorselNesne(GGNesneler.AktifPencere.FAktifNesne);
              if(GN <> nil) and (GN^.NesneTipi = gntGirisKutusu) then
              begin

                PanoDegeri := GN^.Baslik;
              end;
            end;
          end

          // mesaj görüntüleme programýný çalýþtýr
          else if(TusKarakterDegeri = 'm') then

            GGorevler.Calistir('smsjgor.c', CALISMA_SEVIYE3)

          // resim görüntüleme programýný çalýþtýr
          else if(TusKarakterDegeri = 'r') then

            GGorevler.Calistir('resimgor.c', CALISMA_SEVIYE3)

          // panodaki veriyi giriþ kutusuna yapýþtýr
          else if(TusKarakterDegeri = 'y') then
          begin

            if(GGNesneler.AktifPencere <> nil) then
            begin

              GN := PGorselNesne(GGNesneler.AktifPencere.FAktifNesne);
              if(GN <> nil) and (GN^.NesneTipi = gntGirisKutusu) then
              begin

                if(Length(PanoDegeri) > 0) then
                  GN^.Baslik := PanoDegeri;
              end;
            end;
          end
          else if(TusKontrolDegeri >= TUS_F1) and (TusKontrolDegeri <= TUS_F4) then
          begin

            i := ((TusKontrolDegeri shr 8) - (TUS_F1 shr 8));

            //SISTEM_MESAJ(mtBilgi, RENK_YESIL, 'Aktif Masaüstü: %d', [i]);

            // aktif masaüstünü deðiþtir
            Masaustu := GGNesneler.Masaustleri[i];
            if not(Masaustu = nil) then
            begin

              // masaüstünü aktif olarak iþaretle
              GGNesneler.AktifMasaustu := Masaustu;
              GGNesneler.AktifMasaustu.Aktiflestir;

              // masaüstünü çiz
              GGNesneler.AktifMasaustu.Ciz;
            end;
          end;
        end
        else if(GKlavye.FSistemTusDurumuAltSol = tdBasildi) or (GKlavye.FSistemTusDurumuAltSag = tdBasildi) then
        begin

          // aktif uygulamaya kendisini kapatma mesajý gönder
          if(TusDegeri = TUS_F4) then
          begin

            Olay.Kimlik := GGNesneler.AktifPencere.Kimlik;
            Olay.Olay := CO_SONLANDIR;
            Olay.Deger1 := 0;
            Olay.Deger2 := 0;
            if not(GGNesneler.AktifPencere.OlayYonlAdr = nil) then
              GGNesneler.AktifPencere.OlayYonlAdr(GGNesneler.AktifPencere, Olay)
            else GGorevler.OlayEkle(GGNesneler.AktifPencere.GrvKimlik, Olay);
          end;
        end
        else
        begin

          //SISTEM_MESAJ(mtBilgi, RENK_KIRMIZI, 'Basýlan Tuþ Deðeri: %x', [TusDegeri]);

          // klavye olaylarýný iþle
          // kontrol tuþu haricinde basýlan tüm tuþlarý ilgili uygulamaya yönlendir

          { TODO - burada kontrol tuþlarý ve karakter tuþlarý ayrý ayrý deðerlendirilerek
            farklý olaylar olarak uygulamalara gönderilecek }
          //if((TusDegeri and $FF00) = 0) then
            GOlayYonetim.KlavyeOlaylariniIsle(TusDegeri, TusDurum);
        end;
      end
      else if(TusDurum = tdBirakildi) then
      begin

        if(TusDegeri = TUS_KONTROL_SOL) then
          GKlavye.FSistemTusDurumuKontrolSol := tdBirakildi
        else if(TusDegeri = TUS_KONTROL_SAG) then
          GKlavye.FSistemTusDurumuKontrolSag := tdBirakildi
        else if(TusDegeri = TUS_ALT_SOL) then
          GKlavye.FSistemTusDurumuAltSol := tdBirakildi
        else if(TusDegeri = TUS_ALT_SAG) then
          GKlavye.FSistemTusDurumuAltSag := tdBirakildi
        else if(TusDegeri = TUS_DEGISIM_SOL) then
          GKlavye.FSistemTusDurumuDegisimSol := tdBirakildi
        else if(TusDegeri = TUS_DEGISIM_SAG) then
          GKlavye.FSistemTusDurumuDegisimSag := tdBirakildi;
      end;
    end;

    if(GAgBaglantilari <> nil) and (GAgBaglantilari.AgBaglantiSayisi > 0) then
      GAgBaglantilari.AB.VerileriIsle;

    //if not(GVirtualBox = nil) then GVirtualBox.FareKonumDegerleriniAl;

    // fare olaylarýný iþle
    GOlayYonetim.FareOlaylariniIsle;

    // disket sürücü motorunun aktifliðini kontrol eder, gerekirse motoru kapatýr
    if not(GDisketAygitlari = nil) then GDisketAygitlari.DisketSurucuMotorunuKontrolEt;

    // sonlandýrýlmýþ olarak iþaretlenen görevleri sonlandýr
    GGorevler.IsaretlenenGorevleriSonlandir;

    {D := PCNET32BaglantiDurumuOku;
    if(D.Bagli) then
      SISTEM_MESAJ(mtBilgi, RENK_KIRMIZI, 'baðlý', [])
    else SISTEM_MESAJ(mtBilgi, RENK_KIRMIZI, 'baðsýz', []);}

    //if not(GFare = nil) and GFare.FBasladi then GFare.RaporuIsle;

    // ohci port deðiþim iþlemlerini gerçekleþtirir
    if(GUSB.FAygitSayisi > 0) then GUSB.FUsbOHCI.PortDegisimleriniIsle;

    //if not(GAgBaglantilari.AB = nil) then GAgBaglantilari.AB.OnayMesajlariniGonder;
  end;
end;

{==============================================================================
  sistemin yüklenme esnasýnda çekirdeðin tarih + saat deðerini kaydeder
 ==============================================================================}
procedure TYonetim.CekirdekDosyaTSDegeriniKaydet;
var
  AramaKaydi: TDosyaArama;
  i: TISayi4;
  j: TSayi2;
begin

  i := dosyalar.FindFirst('disket1:\*.*', 0, AramaKaydi);
  while (i = HATA_YOK) do
  begin

    if(AramaKaydi.DosyaAdi = 'cekirdek.bin') then
    begin

      j := AramaKaydi.SonDegisimTarihi;
      CekirdekYuklemeTS.Gun := j and 31;
      CekirdekYuklemeTS.Ay := (j shr 5) and 15;
      CekirdekYuklemeTS.Yil := ((j shr 9) and 127) + 1980;

      j := AramaKaydi.SonDegisimSaati;
      CekirdekYuklemeTS.Saniye := (j and 31) * 2;
      CekirdekYuklemeTS.Dakika := (j shr 5) and 63;
      CekirdekYuklemeTS.Saat := (j shr 11) and 31;

      Break;
    end;

    i := dosyalar.FindNext(AramaKaydi);
  end;

  dosyalar.FindClose(AramaKaydi);
end;

{==============================================================================
  sistem kapanýþ aþamasýnda "çalýþýr olarak" kaydedilen uygulamalarý yükler
 ==============================================================================}
procedure TYonetim.KaydedilenProgramlariYenidenYukle;
var
  GN: TGorselNesne;
  MUGorev: TGorev;
  Konum: TKonum;
  Boyut: TBoyut;
  Bellek: Isaretci;
  DosyaKimlik: TKimlik;
  DosyaAdi, s, s2: string;
  U: TISayi8;
  SiraNo, Kod,
  i, j, k: TSayi4;
begin

  AssignFile(DosyaKimlik, 'disk2:\yuklenecek_programlar.ini');
  Reset(DosyaKimlik);
  if(IOResult = HATA_YOK) then
  begin

    U := FileSize(DosyaKimlik);
    GetMem(Bellek, U);

    Read(DosyaKimlik, Bellek);

    j := 0;
    i := 0;
    repeat

      i := Pos(#10, PChar(Bellek));
      if(i > 0) then
      begin

        Dec(i);
        s := Copy(PChar(Bellek + j), 0, (i - j) - 1);
        PChar(Bellek + i)^ := ' ';
        j := i + 1;

        if(Length(s) > 0) then
        begin

          DosyaAdi := '';
          Konum.Sol := 0;
          Konum.Ust := 0;
          Boyut.Genislik := 0;
          Boyut.Yukseklik := 0;
          SiraNo := 1;

          repeat

            k := Pos(';', s);
            if(k > 0) then
            begin

              case SiraNo of
                1: DosyaAdi := Copy(s, 1, k - 1);
                2: begin s2:= Copy(s, 1, k - 1); Val(s2, Konum.Sol, Kod) end;
                3: begin s2:= Copy(s, 1, k - 1); Val(s2, Konum.Ust, Kod) end;
                4: begin s2:= Copy(s, 1, k - 1); Val(s2, Boyut.Genislik, Kod) end;
              end;

              Delete(s, 1, k);
              Inc(SiraNo);
            end
            else
            begin

              s2:= s;
              Val(s2, Boyut.Yukseklik, Kod);
              k := 0;
            end;

          until k = 0;

          {SISTEM_MESAJ(mtBilgi, RENK_KIRMIZI, 'Dosya Adý: "%s"', [DosyaAdi]);
          SISTEM_MESAJ(mtBilgi, RENK_KIRMIZI, 'Sol: "%d, Üst: %d"', [Sol, Ust]);
          SISTEM_MESAJ(mtBilgi, RENK_KIRMIZI, 'Geniþlik: "%d, Yükseklik: %d"', [Genislik, Yukseklik]);}

          MUGorev := GGorevler.Calistir(AcilisSurucuAygiti + ':\progrmlr\' + DosyaAdi, CALISMA_SEVIYE3);

          GZamanlayicilar.BekleMS(CALISMA_FREKANSI div 2);

          GN := GGNesneler.NesneAl(TPencere(MUGorev.FAktifPencere).Kimlik);

          TPencere(GN).FAtananAlan.Sol := Konum.Sol;
          TPencere(GN).FAtananAlan.Ust := Konum.Ust;
          TPencere(GN).FAtananAlan.Genislik := Boyut.Genislik;
          TPencere(GN).FAtananAlan.Yukseklik := Boyut.Yukseklik;
          TPencere(GN).Guncelle;

          TMasaustu(GN.AtaNesne).Ciz;
        end;
      end;
    until i = 0;

    FreeMem(Bellek, U);
  end;

  CloseFile(DosyaKimlik);
end;

procedure TYonetim.AssertIslevi(const FMesaj, FAd: shortstring; FSiraNo: TISayi4;
  FHataAdresi: Isaretci);
begin

  SISTEM_MESAJ(mtBilgi, RENK_KIRMIZI, 'Assert: %s', [FMesaj]);
end;

end.
