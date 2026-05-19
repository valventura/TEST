unit uScan;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs,
  ExtCtrls, StdCtrls
  ;

type
  TfScan = class(TForm)
    Image1: TImage;
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  fScan: TfScan;

procedure ScanLineSet;
procedure ScanLineUpdate;


implementation


//  VISUALIZATION ///////////////////////////

procedure ScanLineSet;
begin
end;

procedure ScanLineUpdate;
begin
end;


{$R *.dfm}

end.
