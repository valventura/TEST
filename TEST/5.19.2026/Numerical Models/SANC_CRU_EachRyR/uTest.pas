unit uTest;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls,
  parameters, Vcl.ComCtrls
  ;

type
  TfTest = class(TForm)
    GroupBox2: TGroupBox;
    Label14: TLabel;
    Label15: TLabel;
    Label16: TLabel;
    Label17: TLabel;
    Label18: TLabel;
    Label19: TLabel;
    Label20: TLabel;
    Label21: TLabel;
    Label22: TLabel;
    Label23: TLabel;
    Edit14: TEdit;
    Edit15: TEdit;
    Edit16: TEdit;
    Edit17: TEdit;
    Edit18: TEdit;
    Edit19: TEdit;
    Edit20: TEdit;
    Button12: TButton;
    Edit21: TEdit;
    GroupBox4: TGroupBox;
    Label28: TLabel;
    Label29: TLabel;
    Label36: TLabel;
    Label37: TLabel;
    CheckBox1: TCheckBox;
    Edit3: TEdit;
    Edit23: TEdit;
    CheckBox9: TCheckBox;
    CheckBox3: TCheckBox;
    CheckBox10: TCheckBox;
    Button24: TButton;
    Edit26: TEdit;
    Button25: TButton;
    Edit27: TEdit;
    Button4: TButton;
    Button15: TButton;
    Edit6: TEdit;
    UpDown1: TUpDown;
    Button1: TButton;
    procedure Button12Click(Sender: TObject);
    procedure UpDown1Click(Sender: TObject; Button: TUDBtnType);
    procedure Button4Click(Sender: TObject);
    procedure Button25Click(Sender: TObject);
    procedure Button24Click(Sender: TObject);
    procedure Button1Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  fTest: TfTest;

Procedure Set_tests;


implementation

{$R *.dfm}

uses UPlot2, uSANCmodel, uImage;



Procedure Set_tests;
var i:integer;
begin
with fTest do
    begin
     Show_test_CRU_boo:= checkbox3.Checked;
      Show_test_voxels_xy_cross_lines_boo:=checkbox10.Checked;

      TestCRU_boo:= CheckBox1.Checked;
      TestCRU_trigger_boo:= TestCRU_boo;
      Plot_only_Ispark_boo := checkbox9.Checked;
      TestCRU_start_ms:= StrToInt(Edit3.text);
      i:= StrToInt(edit6.Text);

          if nCRUs = 0 then exit;
          label29.Caption := '#Voxels='+InttoStr(arCRU[i].NVoxels);
          label28.Caption := '#RyRs='+InttoStr(arCRU[i].NRyR);
    //     end;

         x_test_sub:= ArCRU[i].x_CM;
    //     IndexCircling(xGridLen,x_test_sub); // in case JSR is on the border of the grid
         y_test_sub:= ArCRU[i].y_CM;
    //     IndexCircling(yGridLen,y_test_sub); // in case JSR is on the border of the grid

         Fimage.Edit2.Text:= IntToStr(x_test_sub);
         Fimage.Edit3.Text:= IntToStr(y_test_sub);

    //     x_test_ring, y_test_ring:integer;
         with VoxelRing do
         begin
          x_test_ring:= x_test_sub div SzX;
          IndexCircling(NvoxX,x_test_ring);
          y_test_ring:=  y_test_sub div SzY;
          IndexCircling(NvoxY,y_test_ring);
         end;

       edit6.Text:= intToStr(i);
         CRUi_test:= i;
       UpDown1.Position:= CRUi_test;

    end;

end;




// V clamp
procedure TfTest.Button12Click(Sender: TObject);
var
  V_StepNumber:integer;
  DL_inf,  FL_inf: double;


begin

  Apply_voltage_clamp:= true;
  V_hold:= StrToFloat(Edit14.Text);
  V_begin:=StrToFloat(Edit15.Text);
  V_end:=StrToFloat(Edit16.Text);
  V_step:=StrToFloat(Edit17.Text);

  V_Tbegin:=  StrToFloat(Edit18.Text);
  V_Tend:=StrToFloat(Edit19.Text);
//  V_Trecord:=StrToFloat(Edit20.Text);
//  V_TSampling:=StrToFloat(Edit21.Text);

  Form1.Edit1.Text:=  Edit21.Text; // sampling
  Form1.Edit2.Text:=  Edit20.Text; // simduration

  V_StepNumber:=0;
repeat
  Model_setup;
  Vm:= V_hold;

//    dL:=	0.000584545564405;
//    fL:=	0.862381249774;

// re-set ICaL to activation and inactivation to their steady-state values at V_hold
   // Voltage-dependent activation
   DL_inf:=1/(1+ exp(-(Vm+6.6)/6));
   dL13:=DL_inf;
   label22.Caption:= 'dL_at_Vhold = '+ FloatToStrF(dL13, FFgeneral, 6,6);
// Voltage-dependent inactivation
   FL_inf:=1/(1+exp((Vm +35)/7.3));
   fL13:= FL_inf;
  label23.Caption:= 'fL_at_Vhold = '+ FloatToStrF(fL13, FFgeneral, 6,6);

  inc(V_StepNumber);
  V_pulse:=V_begin+ (V_StepNumber-1)*V_step;
  if V_pulse=-35 then  V_pulse:=-35.0001;

  Fplot.Edit7.Text:=FloatToStrF(V_Pulse, FFgeneral, 5,5); // add str
  Fplot.CheckBox1.checked:= true; // add str to file name end
  Model_Run;
  WriteFvsTtoASCIIfiles;
  Application.ProcessMessages;
until V_pulse>= V_end;
end; // proc

procedure TfTest.Button1Click(Sender: TObject);
var i: integer;
begin
// set cru test to a given CRU index
// reset and repaint image;
  Set_tests;
  Update_Image;
end;

procedure TfTest.Button24Click(Sender: TObject);
var voxeli, disturbXi, disturbYi, i:integer;

begin
// Disturb XY CRU_test
i:= CRUi_test;
disturbXi:= StrToInt(Edit26.Text);
disturbYi:= StrToInt(Edit27.Text);
      with ArCRU[i] do
      begin
         x_CM:=x_CM+ disturbXi;
       IndexCircling(xGridLen,x_CM);
         for voxeli := 0 to NVoxels -1 do
         with Voxels[voxeli] do
              begin
               xv:=xv+disturbXi;
              IndexCircling(xGridLen,xv);
              end;

         y_CM:=y_CM+ disturbYi;
       IndexCircling(yGridLen,y_CM);
        for voxeli := 0 to NVoxels -1 do
         with Voxels[voxeli] do
              begin
               yv:=yv+disturbYi;
              IndexCircling(yGridLen,yv);
              end;

        end;
       x_test_sub:= ArCRU[CRUi_test].x_CM; // to show cross-line
       y_test_sub:= ArCRU[CRUi_test].y_CM;
           Update_Image;
end;



procedure TfTest.Button25Click(Sender: TObject);
// set test ~ in the middle
var i: integer;
begin
   i:= high(ArCRU) div 2;
   edit6.Text:= IntToStr(i);
   Set_tests;
   Update_Image;
end;


procedure TfTest.Button4Click(Sender: TObject);
// Set_Test_CRU_to_a_given_size;
var CRUi:integer;
min1, mini, VoxelNtest:integer;
delta: integer;

begin
    if nCRUs = 0 then exit;
       VoxelNtest:= StrToInt(fTest.Edit23.Text);
       min1:= 1000000;
      for CRUi := 0 to High(arCRU) do // find the closest CRU size to that requested in interface
        begin
         delta:= abs(VoxelNtest-arCRU[CRUi].NVoxels);
         if (min1 > delta) then
          begin
            mini:= CRUi;
            min1:= delta;
          end;
        end;
 fTest.edit6.Text:= IntToStr(mini);
  Set_tests;
  Update_Image;
 end;




procedure TfTest.UpDown1Click(Sender: TObject; Button: TUDBtnType);
var i:integer;
begin
// updown CRU test
 i:= UpDown1.Position;
 Edit6.Text:= IntToStr(i);
  Set_tests;
  Update_Image;
end;


end.

