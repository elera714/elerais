unit usb_genel;

{$mode objfpc}{$H+}

interface

uses paylasim;

type
  // istek - request
  PUSBPaket = ^TUSBPaket;
  TUSBPaket = packed record
    IstekTipi,
    Istek: TSayi1;
    Deger,
    SiraNo,
    Uzunluk: TSayi2;
  end;

implementation

end.

