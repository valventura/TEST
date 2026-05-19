unit uLoop;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ComCtrls, Vcl.StdCtrls, Vcl.ExtCtrls,
  MyMath
    ;

type
  TfLoop = class(TForm)
    Button1: TButton;
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Edit1: TEdit;
    Edit2: TEdit;
    Edit3: TEdit;
    Label4: TLabel;
    Label9: TLabel;
    Edit7: TEdit;
    ProgressBar1: TProgressBar;
    ProgressBar2: TProgressBar;
    Label12: TLabel;
    Timer1: TTimer;
    Memo1: TMemo;
    Label13: TLabel;
    Label14: TLabel;
    Label15: TLabel;
    Label8: TLabel;
    Button3: TButton;
    Button6: TButton;
    procedure Button1Click(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
    procedure Button6Click(Sender: TObject);
    procedure Button3Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  fLoop: TfLoop;

implementation

{$R *.dfm}
uses
uSANCmodel,
parameters,
uPlot2
;


Var loopN, loopi: integer;
Clock_start_all_loops: Ttime;
Halt_loop_boo: boolean;


Procedure Do_loops(start1, end1, step1:double; sens1: integer);
var subfolder1, start1_str, s, s_add: string;
Save_Fix_dens_boo: boolean;
begin
   fLoop.Memo1.Clear;
   Halt_loop_boo:= false;
    Save_Fix_dens_boo := Form1.CheckBox1.Checked;

Loopi:=1;
Clock_start_all_loops:= time;
  fLoop.progressBar1.Min:=0;
  fLoop.progressBar1.Max:=100;
  fLoop.progressBar2.Min:=0;
  fLoop.progressBar2.Max:=100;
loopN:= trunc((end1 -  start1)/step1) + 1;
  fplot.CheckBox1.Checked:= true; // add sens at the end of each output file name
  fLoop.Timer1.Interval:=1000; // start timer; check progress each second

  subfolder1:=  Form1.edit33.Text;

 repeat
     case sens1 of
      1: begin
          Form1.CheckBox1.Checked:= true;
          Form1.Edit39.Text:= FloatToStrF(start1, ffgeneral, 8,8); // set new density
        end;
      2: begin

         end;
     end;

Application.ProcessMessages;

    start1_str:=  FloatToStrF(start1, ffgeneral, 8, 8);

    fplot.edit7.Text:= '_'+start1_str; // string at the end of each output file name
    Form1.edit33.Text:=subfolder1 + '\'+start1_str; // subfolder for this loop
    Form1.Button6.Click; // preview
    Form1.Button1.Click; // run
    Form1.Button28.Click; // save report


   // save CL result in memo
    s:= start1_str; // sens parameter
    s:= s + #9 +  Form1.edit35.text; // mean CL
    s:= s + #9 +  Form1.edit36.text; // SD CL
    fLoop.Memo1.Lines.Add(s);


     // save loop form
  s_add:=  '_'+RunName;
  if Pos('\',  RunName) <>0 then   s_add:= '_'+ CharStr('\', s_add, 2);
  // SAVE IMAGE OF THE ENTIRE MODEL FORM
  fLoop.GetFormImage.SaveToFile(ExportDirStr+'fLoopForm'+s_add+'.bmp');  // save to file

    // next loop?
    start1:= start1+ step1;
    inc(Loopi);

 until (start1>end1) or Halt_loop_boo;

  fLoop.Timer1.Interval:=0; // stop timer
 Form1.CheckBox1.Checked:=  Save_Fix_dens_boo; // restore ini state



end;






procedure TfLoop.Button1Click(Sender: TObject);
var p1, p2, p3: double;
begin
// density loop1
  p1:= StrToFloat(edit1.text);
  p2:= StrToFloat(edit2.text);
  p3:= StrToFloat(edit3.text);
  Form1.edit33.Text:=Edit7.Text; // subfolder for all data
  Do_loops(p1, p2, p3, 1);
end;



procedure TfLoop.Button3Click(Sender: TObject);
begin
// copy to clip board
memo1.CopyToClipboard;
end;

procedure TfLoop.Button6Click(Sender: TObject);
begin
Halt_loop_boo:= true;
Form1.button33.Click;
end;

procedure TfLoop.Timer1Timer(Sender: TObject);
var PercentCompleteCurrent, PercentCompleteAll: integer;
begin
// check progress each second
label13.Caption:= 'Current Loop '+ Form1.label1.Caption;
label14.Caption:= 'Total Compute Time='+ FormatDateTime('hh:nn:ss', time-Clock_start_all_loops);
label4.Caption:= 'Loop# '+ IntToStr(Loopi);

// progress current loop
  PercentCompleteCurrent:=  trunc(100*SimTime/SimTotalDuration_ms);
  progressBar1.Position:= PercentCompleteCurrent;
  progressBar1.Update;
  Label12.Caption:= IntToStr(PercentCompleteCurrent)+'% Progress current loop';

// progress all loops
   PercentCompleteAll := trunc(100*((loopi-1)/loopN + (1/loopN)* SimTime/SimTotalDuration_ms));
   progressBar2.Position:= PercentCompleteAll;
   progressBar2.Update;
  Label15.Caption:= IntToStr(PercentCompleteAll)+'% Progress total';

   Application.ProcessMessages;  // wait until all done

end;

end.
