unit uSANCmodel;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, DateUtils,
  UITypes,
  Math,
  IOUtils,
    parameters, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.ToolWin, Vcl.ComCtrls,
  VclTee.TeeGDIPlus, VCLTee.TeEngine, VCLTee.Series, VCLTee.TeeProcs,
  VCLTee.Chart,
UPlot2, uImage, uImage2, uCheck, uCmap,
uParams, myMath,
uLoop,
//uMovie,
uTest,
PlotNames
;


type
  TForm1 = class(TForm)
    OpenDialog1: TOpenDialog;
    Button9: TButton;
    Chart1: TChart;
    Series1: TBarSeries;
    Label9: TLabel;
    Edit7: TEdit;
    Label10: TLabel;
    Label11: TLabel;
    Edit8: TEdit;
    Edit9: TEdit;
    Button13: TButton;
    Memo4: TMemo;
    Edit31: TEdit;
    Label43: TLabel;
    Label45: TLabel;
    Edit33: TEdit;
    Chart2: TChart;
    Series2: TLineSeries;
    Label46: TLabel;
    Edit34: TEdit;
    CheckBox11: TCheckBox;
    Label47: TLabel;
    Edit35: TEdit;
    Label48: TLabel;
    Edit36: TEdit;
    GroupBox1: TGroupBox;
    Label7: TLabel;
    Label8: TLabel;
    Button7: TButton;
    Button8: TButton;
    Edit39: TEdit;
    GroupBox3: TGroupBox;
    Label33: TLabel;
    Label34: TLabel;
    Label35: TLabel;
    Label38: TLabel;
    Label39: TLabel;
    Edit13: TEdit;
    Button23: TButton;
    Edit25: TEdit;
    Edit28: TEdit;
    Edit29: TEdit;
    CheckBox5: TCheckBox;
    Button31: TButton;
    GroupBox5: TGroupBox;
    Button6: TButton;
    Button1: TButton;
    Button11: TButton;
    Button10: TButton;
    Label1: TLabel;
    GroupBox6: TGroupBox;
    Label3: TLabel;
    Edit2: TEdit;
    Label27: TLabel;
    Edit22: TEdit;
    Label2: TLabel;
    Label12: TLabel;
    Label13: TLabel;
    Edit1: TEdit;
    CheckBox2: TCheckBox;
    Edit10: TEdit;
    Edit11: TEdit;
    CheckBox4: TCheckBox;
    CheckBox12: TCheckBox;
    CheckBox6: TCheckBox;
    Button2: TButton;
    Button3: TButton;
    Button16: TButton;
    Button18: TButton;
    Button28: TButton;
    Button27: TButton;
    Button32: TButton;
    Button33: TButton;
    Label6: TLabel;
    Button34: TButton;
    Label41: TLabel;
    Edit5: TEdit;
    Edit4: TEdit;
    Label4: TLabel;
    CheckBox7: TCheckBox;
    Edit42: TEdit;
    Edit43: TEdit;
    Label32: TLabel;
    Label52: TLabel;
    Button5: TButton;
    GroupBox2: TGroupBox;
    Button26: TButton;
    Button17: TButton;
    Label44: TLabel;
    Edit32: TEdit;
    Memo1: TMemo;
    Memo3: TMemo;
    Label28: TLabel;
    Label16: TLabel;
    Label23: TLabel;
    Edit3: TEdit;
    Label17: TLabel;
    Label31: TLabel;
    Label25: TLabel;
    Label42: TLabel;
    CheckBox1: TCheckBox;
    Label21: TLabel;
    Button4: TButton;
    Label22: TLabel;
    Label36: TLabel;
    Label40: TLabel;
    Label53: TLabel;
    Label54: TLabel;
    Edit6: TEdit;
    Button12: TButton;
    RadioGroup2: TRadioGroup;
    CheckBox3: TCheckBox;
    Label5: TLabel;
    Edit12: TEdit;
    GroupBox4: TGroupBox;
    Button14: TButton;
    Edit14: TEdit;
    Button19: TButton;
    Label14: TLabel;
    Edit15: TEdit;
    Label15: TLabel;
    Label18: TLabel;
    Edit16: TEdit;
    Edit17: TEdit;
    Label19: TLabel;
    Button15: TButton;
    Label20: TLabel;
    Edit18: TEdit;
    CheckBox9: TCheckBox;
    Label24: TLabel;
    Edit19: TEdit;
    Label26: TLabel;
    Edit20: TEdit;
    Label29: TLabel;
    Edit21: TEdit;
    Button20: TButton;
    Button21: TButton;
    Button22: TButton;
    CheckBox10: TCheckBox;
    CheckBox8: TCheckBox;
    Edit23: TEdit;
    Label30: TLabel;
    Edit24: TEdit;
    Label37: TLabel;
    Label49: TLabel;
    Edit26: TEdit;
    procedure Button1Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
    procedure Button3Click(Sender: TObject);
    procedure Button6Click(Sender: TObject);
    procedure Button7Click(Sender: TObject);
    procedure Button8Click(Sender: TObject);
    procedure Button9Click(Sender: TObject);
    procedure Button10Click(Sender: TObject);
    procedure Button11Click(Sender: TObject);
    procedure Button13Click(Sender: TObject);
    procedure Button16Click(Sender: TObject);
    procedure Button18Click(Sender: TObject);
    procedure Button23Click(Sender: TObject);
    procedure Button26Click(Sender: TObject);
    procedure Button17Click(Sender: TObject);
    procedure Button28Click(Sender: TObject);
    procedure Button31Click(Sender: TObject);
    procedure Button27Click(Sender: TObject);
    procedure Button33Click(Sender: TObject);
    procedure Button32Click(Sender: TObject);
    procedure Button34Click(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure Button5Click(Sender: TObject);
    procedure Button4Click(Sender: TObject);
    procedure Button12Click(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure Button14Click(Sender: TObject);
    procedure Button19Click(Sender: TObject);
    procedure Button15Click(Sender: TObject);
    procedure Button20Click(Sender: TObject);
    procedure Button21Click(Sender: TObject);
    procedure Button22Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  Form1: TForm1;

procedure IndexCircling(gridSize:integer; var index_test:integer);// going around the torus
//procedure   Set_geometry;
procedure   Set_SERCA_tabulation;
procedure Calculate_CRU_parameters;


procedure Model_setup;
procedure Model_Run;



var
ExportDirStr, RunName:String;
CRUSizeDistrRead: array of double;
Show_CRU_fine_structure: boolean;


implementation

{$R *.dfm}

// Set tests






procedure TForm1.Button5Click(Sender: TObject);
begin
 fTest.Visible:= true;
  fTest.BringToFront;
end;







//////////////////////
var
Repultion_Stop_bo:boolean;


// Interface
procedure Read_Interface;
begin



//     nCRUs:=StrToInt(Form1.Edit13.Text); // total # of CRUs
     NRyRs_per_mkm2:= StrToFloat(Form1.Edit39.Text);

with fParams do
begin
  NTicks_Diffu2D_Ring_FSR:=StrToInt(edit5.text);
  NTicks_Diffu_FSR_to_JSR:=StrToInt(edit6.text);
  NTicks_Diffu_Ring_to_Core_FSR:=StrToInt(edit7.text);
  NTicks_Diffu_Ring_to_Core_Cyt:=StrToInt(edit8.text);
  NTicks_SERCA:=StrToInt(edit9.text);
//  NTicks_test_trends:=StrToInt(edit10.text);
end;

with Form1 do
begin
  TimeTick:=  StrToFloat(Edit22.Text);
  ImageOut_t1_t2_boo:= CheckBox4.checked;
  ImageOut_t1:= StrToFloat(Edit10.Text);
  ImageOut_t2:= StrToFloat(Edit11.Text);

   SimTotalDuration_ms:= StrToFloat(Edit2.Text); //300;
   SimOutputSampling_ms:=StrToFloat(Edit1.Text);// 1


  bAR_stimulation_apply:= fParams.CheckBox3.Checked;
  bAR_onset:= StrToFloat(fParams.Edit22.Text);
  bAR_percent:=  StrToFloat(fParams.Edit23.Text);
  SK_current_apply:= fParams.CheckBox15.Checked;
  gSK:= StrToFloat(fParams.Edit43.Text);
  KmSK:= StrToFloat(fParams.Edit44.Text);
  nSK:= StrToFloat(fParams.Edit45.Text);
  SOCE_current_apply:= fParams.CheckBox16.Checked;
  gSOCE:= StrToFloat(fParams.Edit46.Text);
  KdSOCE:= StrToFloat(fParams.Edit47.Text);
  nSOCE:=2;
  ESOCE:=0;
  PIEZO_current_apply:= fParams.CheckBox17.Checked;
  gPIEZO:= StrToFloat(fParams.Edit48.Text);
  stretch:= StrToFloat(fParams.Edit49.Text);
  Kstretch:=1.1;
  nstretch:=3;
  EPIEZO:=0;
  IP3R_current_apply:= fParams.CheckBox18.Checked;
  IP3:= StrToFloat(fParams.Edit50.Text);
  kIP3:= StrToFloat(fParams.Edit51.Text);
  IP3_AC_PKA_apply:= fParams.CheckBox19.Checked;
  KdIP3:=0.0001;
  KmIP3Ca:=0.0006;
  kiIP3Ca:=0.003;
  nIP3:=2;
  KmCaM:=0.0003;
  nCaM:=4;
  kAC:=0.05;
  KmAC_CaM:=0.3;
  nAC:=2;
  kPDE:=0.05;
  KmPDE:=0.5;
  kPKA_on:=0.005;
  KmPKA_cAMP:=0.3;
  nPKA:=2;
  PLB_phos_max:=2.0;
  RyR_phos_max:=1.6;
  ICaL_phos_max:=1.4;
  If_phos_max:=1.25;

// Default Basal state values:

    V_Ih12 := -64;
    gKr := 0.05679781;

//    gCaL := 0.464;
//    Pup := 0.014;

  Pup:= StrToFloat(fParams.edit12.Text);
  gCaL:= StrToFloat(fParams.edit13.Text);

// set CRU firing
    CRU_Casens := StrToFloat(fParams.edit1.Text);// 0.00015; // mM: sensitivity of Ca release to Casub
    CRU_ProbConst := StrToFloat(fParams.edit2.Text);// 0.00027; // 0.0003 ms-1: CRU open probability rate at Casub=CRU_Casens
    ScalingPobConst:=  StrToFloat(fParams.edit11.Text); // 4.3 to match previosu model with new Stern activation vs. SR Ca
    Ispark_activation_tau_ms:=   StrToFloat(fParams.edit14.Text);

      Ispark_activation_tau_in_timeticks:=  Ispark_activation_tau_ms/TimeTick;
      Ispark_inactivation_tau_in_timeticks:= Ispark_inactivation_tau_ms/TimeTick; //tau = 1/kom; //  = 8.54700854701 ms

    CRU_ProbPower := StrToFloat(fParams.edit3.Text); // 3; //: Cooperativity of CRU activation by Casub
    Ispark_Termination_scale:=      StrToFloat( fParams.Edit25.Text);
// p:= CRU_ProbConst * power((Casub_local /CRU_Casens ), CRU_ProbPower)*TimeTick;

 frac13_gCaL:=StrToFloat(fParams.edit4.Text); // fraction of ICaL via Cav1.3
 frac12_gCaL:= 1 - frac13_gCaL; // fraction of ICaL via Cav1.2

   Collect_CRU_fire_statistics:= CheckBox8.Checked;

  end;// with Form1
end;


// going around the torus
procedure IndexCircling(gridSize:integer; var index_test:integer);
begin
     index_test:= index_test mod gridSize;
     if  index_test <0 then  index_test := gridSize + index_test;
end;


procedure Ar2D_free_memory;
begin
  ArSubCyt:=nil;
  ArSubCyt_dCa:=nil;
  ArSubfCM:=nil;
  ArRingfCM:=nil;
  ArRingCyt:=nil;
  ArRingFSR:=nil;
  ArRingCyt_dCa:=nil;
  ArRingfSR_dCa:=nil;
end;


// Set sizes for 2D arrays for Ca dynamics
Procedure Ar2D_Set_Size;
begin
with VoxelSub do
begin
  SetLength(ArSubCyt,     NvoxY, NvoxX); // create subspace Ca arrasy
  SetLength(ArSubCyt_dCa, NvoxY, NvoxX); // + subspace Ca each time tick
  SetLength(ArSubfCM, NvoxY, NvoxX); // Fractional occupancy of calmodulin by Ca in submembrane space
end;

with VoxelRing do
begin
  SetLength(ArRingfCM, NvoxY, NvoxX); // Fractional occupancy of calmodulin by Ca in myoplasm
  SetLength(ArRingCyt, NvoxY, NvoxX); // create cytosol Ca array
  SetLength(ArRingFSR, NvoxY, NvoxX); // free SR Ca
  SetLength(ArRingCyt_dCa, NvoxY, NvoxX); // + cytosol Ca  each time tick
  SetLength(ArRingfSR_dCa, NvoxY, NvoxX); // + free SR Ca  each time tick
end;
end;// end proc


// setting a value in a 2D array
Procedure Ar2D_Set_Value(var Ar:Ar2Dtype; val: double);
var xi,yi:integer;
begin
  for xi:=0 to High(Ar[0]) do  Ar[0][xi]:= val;
  for yi:=1 to High(Ar) do Ar[yi]:= Copy(Ar[0]);
end;


procedure Set_geometry;
begin


L_cell_approx_mkm:= StrToFloat(Form1.edit42.Text); // = 54; // μm
R_cell_approx_mkm:=StrToFloat(Form1.edit43.Text); //  = 3.5; // μm


// Calculate Grid size in grid units
xGridLen := Trunc(L_cell_approx_mkm/GridSz_mkm);
L_cross_perimeter_approx_mkm := 2*Pi* R_cell_approx_mkm;
yGridLen := Trunc(L_cross_perimeter_approx_mkm / GridSz_mkm);



// Exact cell sizes
L_cell_mkm :=  xGridLen*GridSz_mkm;
L_cross_mkm := yGridLen*GridSz_mkm;
R_cell_mkm :=  L_cross_mkm/(2*Pi);
S_cell_mkm2 := L_cell_mkm* L_cross_mkm; // ??? add two ends





// Cell volume for a cylinder Vcell = pi*Rcell^2 * Lcell
	V_cell_mkm3 := Pi * R_cell_mkm*R_cell_mkm*L_cell_mkm;

// Total Submembrane volume
// ??? use this to calculate volumes incl volume of subspace elementary volume
  V_sub_mkm3 := 2*Pi*Sub_depth_mkm*(R_cell_mkm - Sub_depth_mkm/2)*L_cell_mkm;
  V_sub_picoliter :=  V_sub_mkm3*1e-3;

// Cell core located under cytosol ring
  R_core_mkm:=  R_cell_mkm - VoxelRing_depth_mkm - Sub_depth_mkm;

// Ring is a cell compartment between the core and subspace
V_ring_mkm3 := Pi* sqr(R_cell_mkm - Sub_depth_mkm) * L_cell_mkm  -Pi* sqr(R_core_mkm) * L_cell_mkm;


//We place JSRs inside respective ring voxels just below their outer
// side facing the cell membrane. To simplify computation, volumes of these ring
// voxels are kept the same by their extending into the core by
// the exact volume of the JSR. To calculate the core volume, we then subtract
// all JSR volumes from the volume of the cylinder core.
  V_core_mkm3 := Pi* sqr(R_core_mkm) * L_cell_mkm -  V_JSR_total_mkm3;

 // Set subspace voxels
With VoxelSub do
begin
  SzX:= 1;
  SzY:= 1;
  NvoxX:= xGridLen div  SzX;
  NvoxY:= yGridLen div  SzY;
  Num_Sub_voxels:= NvoxX*NvoxY;
  V1_mkm3:= V_sub_mkm3 / Num_Sub_voxels;
  V1_liters:= V_sub_mkm3*1e-15 / Num_Sub_voxels;
// distance between neighboring voxel centers in x
 dX_mkm:=  SzX * GridSz_mkm;
// distance between neighboring voxel centers in y
  dY_mkm:=  2*(R_cell_mkm - Sub_depth_mkm/2)*sin(2*pi/(NvoxY*2));
end; //   With VoxelSub

// set ring voxel
 With VoxelRing do
begin
   SzX:= VoxelRing_GridSizeX;
   SzY:= VoxelRing_GridSizeY;
   NvoxX:= xGridLen div  SzX;
   NvoxY:= yGridLen div  SzY;
   Num_Ring_voxels:= NvoxX*NvoxY;
   V1_mkm3:= V_ring_mkm3 / Num_Ring_voxels;
   V1_liters:= V_ring_mkm3*1e-15/ Num_Ring_voxels;
// distance between neighboring voxel centers in x
   dX_mkm:=  SzX * GridSz_mkm;
// distance between neighboring voxel centers in y
   dY_mkm:= 2*(R_core_mkm + VoxelRing_depth_mkm/2)*sin(2*pi/(NvoxY*2));
end;
 Volume_ratio_fSR_to_cyt:= V_fSR_part/V_cyt_part;  // used in SERCA pumping


end; // proc SetGeometry












//////////////// ONLY For dSTORM and for CRUbin=1 /////////////////////////
procedure ReadRyRSizeDistribution_dSTORM; // N =  TotalNRyRs
var N :integer;

Xread, Max_Xread, Max_Xinterface, Max_RyRs_in_one_CRU:double;
MaxBin, Nbins,i: integer;
Nbins_read: double;
Yscaling: double;
dSTORMboo: boolean;
S_cell_mkm2_dSTORM, NRyRs_per_mkm2_dSTORM: double;
co_CRU_dist: double; // CRU count in original distribution
co_RyR_dist: double; // RyR count in original distribution
y: double;
s, s1, s2:string;

//NRyRtotalModel: integer;
NRyR_in_given_bin: double;
DelimCh: char;

begin /////////////////////////


with Form1 do
begin
if  Memo1.Lines.Count = 0 then exit;

// find  DelimCh in the text
i:=-1;
DelimCh:= 'N';
repeat
  inc(i);
  s:= Memo1.Lines[i];

      if Pos(',', s)<>0 then  DelimCh:= ',';
      if Pos(#9, s)<>0 then  DelimCh:= #9;

until (i=Memo1.Lines.Count-1) or (DelimCh<>'N');
  if DelimCh = 'N' then
        exit;

  s1:=CharStr(DelimCh, Memo1.Lines[i],1);
  s2:=CharStr(DelimCh, Memo1.Lines[i+1],1);

 // find bin size
//  BinSise_read:=  StrToFloat(s2) - StrToFloat(s1);


// find MaxX_read in experimental RyR distribution
Max_Xread:= -maxdouble;
for i := 0 to Memo1.Lines.Count-1 do
begin
  s:= Memo1.Lines[i];
  s1:=CharStr(DelimCh, Memo1.Lines[i],1);
  if TryStrToFloat(s1, Xread) then
  begin
   if Xread>Max_Xread then Max_Xread:=Xread;
  end;
end;
   Max_RyRs_in_one_CRU:= Max_Xread;

 MaxBin:= trunc(Max_RyRs_in_one_CRU);

//create array for data distribution (histogram) in real numbers
   CRUSizeDistrRead:= nil;
   setlength(CRUSizeDistrRead, MaxBin+1);  //+1 for 0 bin (MaxBin can be 0, populated by CRUs each 16RyRs in old model)


// rebin data and read data in real numbers
co_CRU_dist:=0;
co_RyR_dist:=0;

for i := 0 to Memo1.Lines.Count-1 do
begin
  s:= Memo1.Lines[i];
  s1:=CharStr(DelimCh, Memo1.Lines[i],1);
  s2:=CharStr(DelimCh, Memo1.Lines[i],2);

  if TryStrToFloat(s2, y) then  // read data = y
    if TryStrToFloat(s1, Nbins_read) then  // read bin = Nbins_read
    begin
       Nbins:= trunc(Nbins_read);
       CRUSizeDistrRead[Nbins]:= y;
       co_RyR_dist:=co_RyR_dist+ Nbins_read*y;
       co_CRU_dist:= co_CRU_dist+y;
    end;
end;
if CRUSizeDistrRead[MaxBin] = 0 then setlength(CRUSizeDistrRead, MaxBin); // nothig in the highest bin


// original distribution
  label36.Caption:= 'Total CRUs='+ FloatToStrF(co_CRU_dist, ffgeneral, 8, 8);
  label22.Caption:= 'Total RyRs='+ FloatToStrF(co_RyR_dist, ffgeneral, 8, 8);
  label40.Caption:= 'Average CRU='+ FloatToStrF(co_RyR_dist/co_CRU_dist, ffgeneral, 8, 8);




// create model distribution in integer
// create array
   CRUSizeDistr:= nil;
   setlength(CRUSizeDistr, MaxBin+1);  //+1 for 0 bin

 // We have to recaulculate total RyR numbers and the RyR density
        S_cell_mkm2_dSTORM:= StrToFloat(Edit3.Text);
        NRyRs_per_mkm2_dSTORM:= co_RyR_dist/S_cell_mkm2_dSTORM;

        Form1.label21.Caption:= 'RyR/um2= '+FloatToStrF(NRyRs_per_mkm2_dSTORM, ffgeneral, 8, 8);
//        label51.Caption:= 'RyR/um2='+ FloatToStrF(co_RyR_dist2/S_cell_mkm2_dSTORM, ffgeneral, 8, 8);


//     find total number of RyRs in the model
        if CheckBox1.Checked then // set fixed densiy
          begin
           N:= round(NRyRs_per_mkm2* S_cell_mkm2); // fixed, i.e. read in interface
          end
          else
          begin
            NRyRs_per_mkm2:= NRyRs_per_mkm2_dSTORM; // obtained from dSTORM data: distribution and cell patch surface
            N:=  round(NRyRs_per_mkm2* S_cell_mkm2);
          end;


   // Y scale rebinned data distribution into final model distribution
  Yscaling:=  N/co_RyR_dist;

 for i := 0 to High(CRUSizeDistrRead) do
    CRUSizeDistr[i]:= round(Yscaling*CRUSizeDistrRead[i]);

Form1.label28.Caption:= 'Scaling Y = '+ FloatToStrF(Yscaling, ffgeneral, 8, 8);





end; // with Form1

end; // proc




Procedure Show_distr_RyR_cluster_sizes_data;
///Histogram of RyR cluster sizes in the model
var Hist_test: array of integer;
NBins, i:integer;
bin1: integer;

begin // show distr or RyR cluster sizes
if CRUSizeDistrRead = nil then exit;
// bin1:= StrToInt(Form1.edit6.Text);

 // create histogram
{        NBins:= (MaxRyRNcluster div bin1)+1;
        SetLength(Hist_test, NBins);
        for i := 0 to High(ArCRU) do
        with  ArCRU[i] do
        begin
          inc(Hist_test[NRyR div bin1]); // zero bin contains CRUs of bin1 RyRs size
        end;
 }
//OUTPUT
// create histogram and output text
 //      Form1.Memo3.Clear;
    Form1.Series1.Clear;
// set auto xy axes
   Form1.Chart1.leftAxis.Automatic:= true;
   Form1.Chart1.BottomAxis.Automatic:= true;
  for i := 0 to High(CRUSizeDistrRead) do
  begin
  Form1.Series1.AddXY(i,trunc(CRUSizeDistrRead[i])); // make histo (plot)
//  Form1.Memo3.Lines.Add(IntToStr(i*bin1)+#9+IntToStr(Hist_test[i]));// write numbers to memo (text)
  end;


// free memory
Hist_test:=nil;
end;      // proc



Procedure Show_distr_RyR_cluster_sizes_model;
///Histogram of RyR cluster sizes in the model
var Hist_test: array of integer;
NBins, i:integer;
bin1: integer;

begin // show distr or RyR cluster sizes

 bin1:= StrToInt(Form1.edit6.Text);

 // create histogram
        NBins:= (MaxRyRNcluster div bin1)+1;
        SetLength(Hist_test, NBins);
        for i := 0 to High(ArCRU) do
        with  ArCRU[i] do
        begin
          inc(Hist_test[NRyR div bin1]); // zero bin contains CRUs of bin1 RyRs size
        end;

//OUTPUT
// create histogram and output text
       Form1.Memo3.Clear;
    Form1.Series1.Clear;
// set auto xy axes
   Form1.Chart1.leftAxis.Automatic:= true;
   Form1.Chart1.BottomAxis.Automatic:= true;
  for i := 0 to High(Hist_test) do
  begin
  Form1.Series1.AddXY(i,Hist_test[i]); // make histo (plot)
  Form1.Memo3.Lines.Add(IntToStr(i*bin1)+#9+IntToStr(Hist_test[i]));// write numbers to memo (text)
  end;


// free memory
Hist_test:=nil;
end;      // proc




procedure TForm1.Button12Click(Sender: TObject);
begin
   if ArCRU = nil then exit;
     Case Form1.RadioGroup2.ItemIndex of
      0:// original data distributon
      Show_distr_RyR_cluster_sizes_data;
      1:// model distribution
      Show_distr_RyR_cluster_sizes_model;
     End;
end;
///////////////////////////////


procedure Calculate_CRU_parameters;
var CRUi: integer;
RyRcount: integer; // RyR counter


begin
    if ArCRU = nil  then exit;  // exit  of no CRU created

    nCRUs:=High(ArCRU)+1;    // record all CRUs that have been  created

 // find:
 // total number of voxels
 // total number of RyRs
// max and min CRU size [in voxels] used in histograms
// max and min RyR cluster  [in RyR numebers] used in histograms
// volumes

     MaxVoxelsN:= -maxint;
     MinVoxelsN:= maxint;

     MaxRyRNcluster:=-maxint;
     MinRyRNcluster:=maxint;

     NvoxelsInAllCRUs:=0;
     RyRcount:= 0;

   for CRUi := 0 to High(ArCRU) do
     with ArCRU[CRUi] do
     begin
//        fused:= false;
 // counting RyRs
               RyRcount:= RyRcount + NRyR;


// For dSTORM, we keep formulation for Dyadic volume as # of submembrane voxels linked to dyadc space
// This is important oto calculate correctly [Ca] change during Ca release
// the exact formulation of real dyadic volume
//  Dyadic_volume_mkm3:=NRyR*GridSz_RyR_mkm * GridSz_RyR_mkm* Sub_depth_mkm *V_cyt_part;
//will not work becuase it will be less than submembrane voxel in CRUs less than 16 RyRs
// Thus we will not know exactly [Ca] in dyadic space but
// only [Ca] in submembrane voxesl are important for CRU-to-CRU CICR, not exact dyadic [Ca]
          Dyadic_volume_liter:=NVoxels*VoxelSub.V1_liters*V_cyt_part;

// this is old formulation for SIM project
// It assigned Dyadic_volume_liter and JSR volume proportional to number of voxels of the CRU
      //     JSR1_volume_mkm3:= NVoxels * GridSz_mkm * GridSz_mkm* jSR_depth_mkm;
     //      JSR1_volume_liter:= JSR1_volume_mkm3*1e-15;

 //This is the new formulation for dSTORM
// It assigned JSR volume in the CRU proportional to number of RyRs in the CRU

  JSR1_volume_mkm3:= NRyR * GridSz_RyR_mkm * GridSz_RyR_mkm* jSR_depth_mkm;
  JSR1_volume_liter:= JSR1_volume_mkm3*1e-15;

          Ispark_at_1mM_CaJSR1:= NRyR* Iryr_at_1mM_CaJSR; // pA

          NvoxelsInAllCRUs:= NvoxelsInAllCRUs+ NVoxels; // counting voxels

          // finding CRU with Max # of voxels
          if NVoxels > MaxVoxelsN then  MaxVoxelsN:=NVoxels;
          if NVoxels < MinVoxelsN then MinVoxelsN:= NVoxels;

          // finding max RyR cluster
          if NRyR > MaxRyRNcluster then MaxRyRNcluster:= NRyR;
          if NRyR < MinRyRNcluster then MinRyRNcluster:= NRyR;
     end;
       TotalNRyRs:= RyRcount; // record the number of RyRs

   // Total junctional SR volume. It is used to find CORE volume
   //Old formulation
//      V_JSR_total_mkm3 := NvoxelsInAllCRUs*GridSz_mkm * GridSz_mkm*Sub_depth_mkm;
   //New formulation
      V_JSR_total_mkm3 := TotalNRyRs*GridSz_RyR_mkm * GridSz_RyR_mkm * JSR_depth_mkm;

      // display prameters
      Form1.label25.Caption:=  'TotalNCRUs = '+IntToStr(nCRUs);
      Form1.label31.Caption:=  'TotalNRyRs = '+IntToStr(TotalNRyRs);
      Form1.label42.Caption:=  'Average CRU size = '+FloatToStrF(TotalNRyRs/nCRUs, ffgeneral, 8, 8);
      Form1.label53.Caption:=  'RyR/um2=' + FloatToStrF(TotalNRyRs/S_cell_mkm2, ffgeneral, 8, 8);
end;



/////////////////////////////
procedure Set_CRUs; // creates CRU network based on histogram of CRU distribution
var
BINi: integer; // current CRU histogram bin that we process
xi, yi: integer; // indexes in x and y
RandomRotation:integer;
RandomRotation_boo: boolean;
CRUi: integer; // cru index
x_CRU, y_CRU:integer;  // coordinates of CRU left upper corner in cell grid
// boolean grid to track vacant locations for new CRU positions to exlude overlap
Vacant_locations: array of array of boolean;
Ntry: integer; // counter of attempts

label AllDone;


// this subroutine checks for overlap
function  No_overlap(CRUi:integer): boolean; // subroutine
var
No_overlap_test:boolean;
i:integer;
x1, y1:integer;
xx, yy: integer;
xxi, yyi: integer;
begin
   No_overlap_test:=true;
   for i:=0  to ArCRU[CRUi].NVoxels -1  do
   begin
     x1:=  ArCRU[CRUi].Voxels[i].xv;
     y1:=  ArCRU[CRUi].Voxels[i].yv;
     for xxi := -1 to 1 do
     for yyi := -1 to 1 do
     begin
       xx:= x1+xxi;
       yy:= y1+yyi;
       IndexCircling(xGridLen,xx);
       IndexCircling(yGridLen,yy);
      No_overlap_test:= No_overlap_test and Vacant_locations[yy, xx];
     end;
  end;
  result:= No_overlap_test;
end; // subroutine


// this subroutine marks locations occupied with CRUi
procedure MarkLocations(CRUi:integer); // subroutine
var
i:integer;
x1, y1:integer;
begin
    for i:=0  to ArCRU[CRUi].NVoxels -1  do
     begin
       x1:=  ArCRU[CRUi].Voxels[i].xv;
       y1:=  ArCRU[CRUi].Voxels[i].yv;
       Vacant_locations[y1, x1]:=false;
    end;
end;// subroutine


//////////////////////////////
procedure createCRUi;
var i, j: integer; // indexes in x and y
voxeli:integer; // voxel index
NRyRi: integer;  // RyR down-counter
Nvox: integer; // number of voxel in a CRU
CM_voxel_index: integer; // center mass voxel


procedure    FindCenterMass;
var i : integer;
distance, distance_min, sum1, y_center_mass, x_center_mass: double;
  begin
// find the center mass
// total mass is NRyR
    with ArCRU[CRUi] do
     begin
      sum1:= 0;
      for  i:= 0 to NVoxels-1 do sum1:= sum1 + voxels[i].nRyRv*voxels[i].xv;
      x_center_mass:= sum1/nRyR;

      sum1:= 0;
      for  i:= 0 to NVoxels-1 do sum1:= sum1 + voxels[i].nRyRv*voxels[i].yv;
      y_center_mass:= sum1/nRyR;

      distance_min:=maxsingle;
      for  i:= 0 to NVoxels-1 do
      begin
        distance:= sqrt( sqr(x_center_mass - voxels[i].xv) +  sqr(y_center_mass - voxels[i].yv));
        if  distance< distance_min then
         begin
          CM_voxel_index:= i;
          distance_min:=  distance;
         end;
      end; // for
     end; // with
  end; // proc



procedure AddOneVoxelToCRUi; // sub-sub-routine to add voxel i, j to CRUi
begin
if NRyRi>0 then
  begin
    inc(voxeli);
    ArCRU[CRUi].voxels[voxeli].xv:=x_CRU+i;
    ArCRU[CRUi].voxels[voxeli].yv:=y_CRU+j;

    if NRyRi>16 then // there will be more voxels
      ArCRU[CRUi].voxels[voxeli].nRyRv:=16
    else // if number of RyRs =16 or less (dSTORM), then this is the last voxel
     ArCRU[CRUi].voxels[voxeli].nRyRv:= NRyRi; // recording the last voxel created above
    NRyRi:= NRyRi - 16; // no voxels anymore
    ArCRU[CRUi].voxels[voxeli].Rotationv:=  RandomRotation;
  end; // if NRyR>0;
end;

////////////////////////////////////
begin
    with ArCRU[CRUi] do
   begin
           Nvox:= NRyR div 16;
           if (NRyR mod 16)>0 then inc(Nvox);

           voxels:=nil;
           SetLength(voxels,Nvox); // reserve voxel array to fit voxels in the grid

           // we try to fit voxels in a square with a side length = SizeMax .
           // If not exact a square, we add remaining voxels on one side of that square
           SizeMax:= trunc(sqrt(Nvox));
           if frac(sqrt(Nvox))>0 then inc(SizeMax);

           voxeli:=-1;   // voxel counter
           NRyRi:= NRyR; // RyR down counter

        if RandomRotation_boo then    // generates a random number among 1,2,3,4 (not 5)
            RandomRotation:=RandomRange(1, 5)
            else  RandomRotation:=1; // no rotation

             case RandomRotation of
            // double loops create CRU with all voxels in different +90 grad rotation
              1: begin
                   for i := 0 to SizeMax-1 do
                   for j := 0 to SizeMax-1 do
                   AddOneVoxelToCRUi;
                 end;

              2: begin
                   for i := SizeMax-1 downto 0 do
                   for j := 0 to SizeMax-1 do
                   AddOneVoxelToCRUi;
                 end;

              3: begin
                   for i := 0 to SizeMax-1 do
                   for j := SizeMax-1 downto 0 do
                   AddOneVoxelToCRUi;
                 end;

              4: begin
                   for i := SizeMax-1 downto 0 do
                   for j := SizeMax-1 downto 0 do
                   AddOneVoxelToCRUi;
                 end;

             end;
    NVoxels:=voxeli+1;  // record N of created voxels in CRU object

    // find  center of mass (before placing CRU on the "donut")
      FindCenterMass;

    //  CRU accomadation onto the cell "donut" (IndexCircling)
    for voxeli := 0 to NVoxels-1 do
     begin
      IndexCircling(xGridLen,voxels[voxeli].xv);
      IndexCircling(yGridLen,voxels[voxeli].yv);
     end;

  // record center mass coordinates after CRU rotation
       x_CM:=  voxels[CM_voxel_index].xv;
       y_CM:=  voxels[CM_voxel_index].yv;


  end;// with CRUi
end;



function FindMaxSizeNonZeroBin(var ii:integer): boolean;
var i: integer;
begin
  for i := High(CRUSizeDistr) downto 0 do
      if CRUSizeDistr[i]>0 then
    begin
     ii:= i;
     result:= true;
     exit;
    end;
 result:=false;// not found;
end;





//////////////////////////////////////////////////////////////
// Main procedure set_CRUs starts here
 begin
   RandomRotation_boo:= Form1.CheckBox7.Checked;
  if  RandomRotation_boo then Randomize;
  TotalNRyRs:= round(S_cell_mkm2*NRyRs_per_mkm2);


   ReadRyRSizeDistribution_dSTORM;


  // make xy array to mark JSR locations on the grid
          SetLength(Vacant_locations, yGridLen, xGridLen);
          for xi:=0 to xGridLen-1 do
          for yi:=0 to yGridLen -1 do
          Vacant_locations[yi,xi]:= true;

     CRUi:=-1; // CRUi is index of i-th CRU

// we go through given CRU disrtibution and create respective CRUs, one by one
// in each step descrising the # of CRUs in each bin and increasing the number of created CRUs
// until the fiven distribution becomes empty but all CRUs are created
// the while loop proceeds from the highest bin to the lowest bin
// once the bin is empty it shifts to the next highest non-empty bin (from right to left)
    while  FindMaxSizeNonZeroBin(BINi) do
        begin
             CRUSizeDistr[BINi]:= CRUSizeDistr[BINi] - 1; // decrease the bin content by 1 as we are going to create next CRUi
        inc(CRUi); // create  the next CRU (next index)
        Setlength(ArCRU,CRUi+1); // expand array of CRUs to accomadate the CRUi

    with ArCRU[CRUi] do
        begin // for each CRUi
//          NRyR:= 16*(BINi +1); // set # of RyRs in this CRUi
//          NRyR:= 16*(BINi+1); // set # of RyRs in this CRUi (+1 becuase zero bin accomadates CRUs of 16 RyRs size)
          NRyR:= BINi; // set # of RyRs in this CRUi exactly as in dSTORM
            // try to accomadate this CRU size in the grid
                 Ntry:=0;
                   repeat
                        inc(Ntry); // count attempts
                      // assign starting (seeding) coordinates for this CRU
                      x_CRU:= RandomRange(0, xGridLen);
                      y_CRU:= RandomRange(0, yGridLen);
                      CreateCRUi;
                 until No_overlap(CRUi) or (Ntry>100000); // this CRU must fit vacant voxels
         // if the CRU cannot fit vacant voxels
         if Ntry>1000 then
               begin
                     Setlength(ArCRU,CRUi);  // step back
                     dec(CRUi);
     MessageDlg('Cannot create CRUs without overlap. Retry or use different parameters',mtWarning, [mbOK], 0);
                     goto AllDone;
               end;

          MarkLocations(CRUi); // mark occupied voxels to fit next CRU in the remaining empty space
        end; // for CRUi

    end; //   while  at least one CRU still remains in the histogram

      AllDone:

     Calculate_CRU_parameters;
     Vacant_locations:=nil; // free memory
  //     show_distr_of_RyRs
     Form1.button12.Click;
//     Show_distr_RyR_cluster_sizes_model;


  end;// proc


//////////////////////////////////////////////////////////////////




procedure Set_Diffusion;
var s_mkm2, distance_mkm: double;
 Tau, Tau1X, Tau1Y, DeltaT :double;
 v2_div_sum_v1_and_v2, Tau1, Tau2: double;
 Sx_mkm2, //   Sx_mkm2,  // boarding area in Y direction - around cell cross section
 Sy_mkm2:  //  Sy_mkm2,  // boarding area in X direction - along cell length
 double;
 CRUi:integer;

begin
// Diffusion within subspace cytosol: v1=v2 and τ1 = τ2
with  VoxelSub  do
  begin
   DeltaT:= TimeTick;
   // for diffusion along X, Ca crosses Y area shaped as a part of the ring
   Sy_mkm2:= (Pi*sqr(R_cell_mkm)- Pi*sqr(R_cell_mkm - Sub_depth_mkm))/ NvoxY;
   Tau1X:=  V1_mkm3 * dX_mkm / (DCyt_mkm2_per_ms * Sy_mkm2);
   FCC_CytSubX:= 0.5*(1- exp(-2*DeltaT/Tau1X));
   //  for diffusion along Y, Ca crosses X area shaped as as a rectangle
   Sx_mkm2:= Sub_depth_mkm * (SzX * GridSz_mkm); // exact
   Tau1Y:=  V1_mkm3 * dY_mkm / (DCyt_mkm2_per_ms * Sx_mkm2);
   FCC_CytSubY:= 0.5*(1- exp(-2*DeltaT/Tau1Y));
  end;


with  VoxelRing  do    // v1=v2 and τ1 = τ2,
  begin
   // Diffusion within ring cytosol
   DeltaT:= TimeTick;
  // for diffusion along X, Ca crosses Y area shaped as a part of the ring
   Sy_mkm2:= (Pi*sqr(R_cell_mkm-Sub_depth_mkm)- Pi*sqr(R_core_mkm))/ NvoxY;
   Tau1X:=  V1_mkm3 * dX_mkm / (DCyt_mkm2_per_ms * Sy_mkm2);
   FCC_CytRingX:=0.5*(1- exp(-2*DeltaT/Tau1X));
//  for diffusion along Y, Ca crosses X area shaped as as a rectangle
  Sx_mkm2:= VoxelRing_depth_mkm * SzX * GridSz_mkm;
   Tau1Y:=  V1_mkm3 * dY_mkm / (DCyt_mkm2_per_ms * Sx_mkm2);
   FCC_CytRingY:=0.5*(1- exp(-2*DeltaT/Tau1Y));

 // Diffusion within ring FSR
   DeltaT:= NTicks_Diffu2D_Ring_FSR*TimeTick;
   Tau1X:=  V1_mkm3 * dX_mkm / (DFSR_mkm2_per_ms * Sy_mkm2);
   FCC_FSRRingX:=0.5*(1- exp(-2*DeltaT/Tau1X));
   Tau1Y:=  V1_mkm3 * dY_mkm / (DFSR_mkm2_per_ms * Sx_mkm2);
   FCC_FSRRingY:=0.5*(1- exp(-2*DeltaT/Tau1Y));
  end;


// Diffusion between a subspace voxel and a ring voxel
 DeltaT:= TimeTick;
 distance_mkm:= Sub_depth_mkm/2 + VoxelRing_depth_mkm/2;
 s_mkm2:=   2*Pi*(R_cell_mkm - Sub_depth_mkm)*L_cell_mkm/(VoxelSub.NvoxX*VoxelSub.NvoxY);
 Tau1:=VoxelSub.V1_mkm3*distance_mkm/(DCyt_mkm2_per_ms * s_mkm2);
 Tau2:=VoxelRing.V1_mkm3*distance_mkm/(DCyt_mkm2_per_ms * s_mkm2);
 Tau:= (Tau1*Tau2)/(Tau1+Tau2);
 v2_div_sum_v1_and_v2:=  VoxelRing.V1_mkm3/(VoxelSub.V1_mkm3+VoxelRing.V1_mkm3);
 FCC_CytSubToRing:= v2_div_sum_v1_and_v2*(1- exp(-DeltaT/Tau));
 Volume_ratio_VoxelSub_to_VoxelRing:=  VoxelSub.V1_mkm3/VoxelRing.V1_mkm3;

// Diffusion between ring and the core
with  VoxelRing  do
  begin
   distance_mkm:= R_core_mkm + VoxelRing_depth_mkm/2;
   s_mkm2:= dX_mkm * (2*Pi*R_core_mkm)/NvoxY;
   Volume_ratio_VoxelRing_to_Core:= V1_mkm3/V_core_mkm3;
   // in cytosol
   DeltaT:=  NTicks_Diffu_Ring_to_Core_Cyt*TimeTick;
   Tau1:=V1_mkm3*distance_mkm/(DCyt_mkm2_per_ms * s_mkm2);
   Tau2:= V_core_mkm3*distance_mkm/(DCyt_mkm2_per_ms * s_mkm2);
   Tau:= (Tau1*Tau2)/(Tau1+Tau2);
   v2_div_sum_v1_and_v2:=  V_core_mkm3/(V_core_mkm3+V1_mkm3);
   FCC_CytRingToCore:= v2_div_sum_v1_and_v2*(1- exp(-DeltaT/Tau));
  // in FSR
   DeltaT:=  NTicks_Diffu_Ring_to_Core_FSR*TimeTick;
   Tau1:=V1_mkm3*distance_mkm/(DFSR_mkm2_per_ms * s_mkm2);
   Tau2:= V_core_mkm3*distance_mkm/(DFSR_mkm2_per_ms * s_mkm2);
   Tau:= (Tau1*Tau2)/(Tau1+Tau2);
   v2_div_sum_v1_and_v2:=  V_core_mkm3/(V_core_mkm3+V1_mkm3);
   FCC_FSRRingToCore:= v2_div_sum_v1_and_v2*(1- exp(-DeltaT/Tau));

  // Diffusion between FSR and JSR:
  DeltaT:=   NTicks_Diffu_FSR_to_JSR*TimeTick;
  FOR CRUi:=0 to nCRUs-1 do
with ArCRU[CRUi] do
    begin
     Volume_ratio_jSR_to_FSR_in_VoxelRing1:= JSR1_volume_mkm3/(V1_mkm3*V_fSR_part);
     v2_div_sum_v1_and_v2:=  V1_mkm3*V_fSR_part/(JSR1_volume_mkm3+V1_mkm3*V_fSR_part);
     Tau:= Tau_FSR_JSR_ML_model * v2_div_sum_v1_and_v2;
     // old formulation
     //     Tau:=  NVoxels * Tau;
     // new formulation
     Tau:=  NRyR * Tau;
     FCC_FSRtoJSR1_per_1RyR:= v2_div_sum_v1_and_v2*(1- exp(-DeltaT/Tau));
    end;
  end;
end; // proc Set_Diffusion


procedure Set_SERCA_tabulation;
var i:integer;
begin
// We use tabulated SERCA formulation because calclulation of power function is very slow
for i:=1 to SERCA_tab_max do
begin
//             SERCA_i :=  power(Ca_cytosol/Kmf, H_SERCA);
//          	 SERCA_SR := power(Ca_in_SR/Kmr, H_SERCA);
  SERCA_i_tab[i]:= power(i*1e-6/Kmf, H_SERCA);
  SERCA_SR_tab[i]:=  power(i*1e-5/Kmr, H_SERCA);
end;
end; // proc



Function Act20percent(Nryr: double): double;
// exp + liner function approximating Ca SR for 20% probability of firing spark
// as a function of sqrt of Nryr
// ClampFit fitted this function shifted (started 0 at min, i.e. at 4)
//y:= A*exp(-t/tau)+ m*t+C
const
  A = 0.138471;
  tau= 1.7294;
  m=-0.00436034;
  C= 0.142645;
var t: double;
begin
  t:= sqrt(Nryr) - 4;
  result:= A*exp(-t/tau)+ m*t+C;
end;



function psp16(t, to11: double): double;
// Using clampfit program I fitted probabily of firing spark vs SR Ca
// for a cluster of 16 RyRs
//as "Exponential, slowing baseline"
// y=a*exp(-(t-to)/tau)+b//
// in that fit to=0.24
// spark firing probabily for other cluster sizes (N>=16)
// is simply shifted along X axis
// the shift is defined using Act20percent(Nryr) that is tabulated for all Nryr
// in the model
const
 a =  -0.97;
 tau = 0.155;
 b = 0.97;
begin
result:= max(0, a*exp(-(t-to11)/tau)+b);
end;


procedure Set_CRU_activation_and_termination;
var i, CRUi: integer;
y, y144: double;
delta: double; //  used to find shift of spark activation
Scale_Ispark_Termination_for_nRyR144: double;
function FitToCaAtNearestNeighbor(Nryr1: integer):double;
begin
result:= -15.1187*EXP(-(Nryr1-9)/50.5692)+26.4344;
end;

begin

// let's find border effect
y144:=  FitToCaAtNearestNeighbor(144);
for i:=1 to 500 do
begin
    if fParams.checkbox1.Checked then // include border effect
    begin
     y:= FitToCaAtNearestNeighbor(i);
     y:= y/y144;
     y:= Power(y, 3);
    end else
     y:=1;
 BorderEffect[i]:=y;
end;


// trying to adopt PNAS for termination
 delta:=  Act20percent(16)-0.24;
for CRUi:=0 to  high(ArCRU)  do // for loop for all CRUs
    with ArCRU[CRUi] do // process CRU with index CRUi
   begin
      if NRyR>0 then
       begin
        to1:= Act20percent(NRyR)- delta;
        Scale_Ispark_Termination_for_nRyR144:=2.2271* power(NRyR, -0.598) /0.114035205;
        Ispark_Termination1:= Scale_Ispark_Termination_for_nRyR144*Ispark_Termination;
    //    fplot.series1.AddXY(NRyR, Ispark_Termination1);
    //    form1.Memo2.Lines.Add(IntToStr(CRUi) + #9+IntToStr(NRyR)+#9+
    //    floatToStrF(Ispark_Termination1, FFgeneral, 8,8));
       end;
   end;
end;





procedure Set_electrophysiology;
var r:double;
var CRUi:integer;
  begin
       // Electrical capacitance
    Cm:=  C_pF_per_mkm2 *S_cell_mkm2;

    EK:=  RTdivF * ln(Ko/Ki);   //   Equilibrium potential for K+, mV
    EKs:= RTdivF * ln((Ko + 0.12* Nao)/(Ki + 0.12 * Nai)); //   Reversal potential of IKs, mV
    ENa:= RTdivF * ln(Nao/Nai); //   Equilibrium potential for Na+, mV
    // Maximum Cav1.3 and Cav1.2 ICaL conductance of cell membrane facing the dyadic space of one CRU

        FOR CRUi:=0 to nCRUs-1 do
        with ArCRU[CRUi] do
        begin
           CRUgCav12:= Cm*gCaL*frac12_gCaL*NVoxels/NvoxelsInAllCRUs;
           CRUgCav13:= Cm*gCaL*frac13_gCaL*NVoxels/NvoxelsInAllCRUs;
        end;

    // Maximum INCX current of 1 grid area
     INCX_max_1_voxel:=kNCX*Cm/Num_Sub_voxels;
    // Constant part of INaK
    kNaK:= Cm*InaKmax /((1 + power(KmKp/Ko,1.2))*(1+ power(KmNap/Nai,1.3)));
    Iext:=0;

  with fParams do
   begin
    gCaL_Ramp_boo:= CheckBox2.checked;
    gCaL_Ramp:=0;
    gCaL_Ramp_begin_ms:= StrToFloat(edit16.text);
    gCaL_Ramp_dur_ms:= StrToFloat(edit17.text);
    gCaL_Ramp_end_ms:=   gCaL_Ramp_begin_ms + gCaL_Ramp_dur_ms;
    gCaL_Ramp_max:= StrToFloat(edit18.text);
    gCaL_Change_interval_ms:=0.75;
    gCaL_Change_i_max:=   round(gCaL_Ramp_dur_ms/gCaL_Change_interval_ms);
    gCaL_Ramp_delta:=  gCaL_Ramp_max/ gCaL_Change_i_max; // exactly
    gCaL_Change_ticks:= round(gCaL_Change_interval_ms/TimeTick);
    gCaL_Change_i:=0;
   end;


  end;

Procedure Set_Tick_Counters;
  begin
    // set tick counters for integration of slow diffusion
    iTicks_Diffu2D_Ring_fSR:=0;
    iTicks_Diffu_FSR_to_JSR:=0;
    iTicks_Diffu_Ring_to_Core_FSR:=0;
    iTicks_Diffu_Ring_to_Core_Cyt:=0;
    iTicks_SERCA:=0;
  end;

// procedure to set initial values
procedure Set_initial_values;
var CRUi:integer;
begin
// [Ca] in mM
  Initial_Ca_Cyt:= 120*1e-6; // Initial Ca concentration in cytosol
  Initial_Ca_fSR:=1; //1; // Initial  Ca concentration of free SR
  //Initial_Ca_jSR:=1; // 0.8; // Initial Ca concentration in junctional SR
  Initial_Ca_jSR:= StrToFloat(fParams.edit15.Text); // Sr_Ca_t0_mM
  Initial_fCM_cyt:= 0.0787; //Fractional occupancy of calmodulin by Ca in myoplasm
  Initial_fCM_sub:=0.0575; //Fractional occupancy of calmodulin by Ca in submembrane space
  Initial_fCQ_jsr:=0.6; //Fractional occupancy of calsequestrin by Ca in junctional SR
  Initial_fCa:=1; // ICaL availablity  via Ca-dependent inactivation


  if fParams.CheckBox7.Checked then // FCQ is balanced with Ca_jSR
  Initial_fCQ_jsr:=  kfCQ *Initial_Ca_jSR/(kfCQ *Initial_Ca_jSR+kbCQ);


// set initial values in cell compartments
  Ar2D_Set_Value(ArSubCyt, Initial_Ca_Cyt); // subspace Ca
  Ar2D_Set_Value(ArRingCyt, Initial_Ca_Cyt); // cytosol Ca
  Ar2D_Set_Value(ArRingFSR,  Initial_Ca_fSR); // free SR Ca

// set initial values in calmodulin local variables
  Ar2D_Set_Value(ArRingfCM, Initial_fCM_cyt); // Fractional occupancy of calmodulin by Ca in myoplasm
  Ar2D_Set_Value(ArSubfCM, Initial_fCM_sub); // Fractional occupancy of calmodulin by Ca in submembrane space

// set initial values in the core
  CoreCyt:= Initial_Ca_Cyt;
  CoreFSR:=Initial_Ca_fSR;
  CorefCM:=Initial_fCM_cyt;

// CRU ini values
    for CRUi:=0 to nCRUs -1 do
  with ArCRU[CRUi] do
  begin
         TimeOpen :=0;
         TimeClosed :=0;
         Open := false;
         CajSR1:=  Initial_Ca_jSR;
         fCQ :=   Initial_fCQ_jsr;
         fCa:=Initial_fCa;
         Ispark:=0;
         Ispark_before:=0;
         activation:=0;
         inactivation:=0;
  end; // with

  // set default ini values for ion currents
  Vm:=	-57.9639346865;
  dL13:=	0.000584545564405;
  fL13:=	0.862381249774;

  dL12:=dL13;
  fL12:=fL13;

  //Note: fCa is local and it is a property of the CRU object
  paF:=	0.144755091176;
  paS:=	0.453100576739;
  pi_:=	0.849409822329;
  n:=	0.0264600410928;
  y:=	0.113643187247;
  dT:=	0.00504393374639;
  fT:=	0.420757825415;
  q:=	0.694241313965;
  r:=	0.00558131733359;
  cAMP_IP3:=0;
  PKA_act_IP3:=0;
  jIP3rel_total:=0;
  ISOCE:=0;
  IPIEZO:=0;
  ISK:=0;

end; // proc set ini values



//  Model execution pocedures

procedure Do_SERCA_puming_ring;
var
xi, yi: integer;
dCa :double;
Ca_cytosol_tab, Ca_in_SR_tab:integer;
SERCA_i, SERCA_SR, Pup_now:double;
begin
Pup_now:=Pup * (1 + (PLB_phos_max - 1) * PKA_act_IP3);
with VoxelRing do
  begin
          for xi:=0 to   NvoxX -1 do
          for yi:=0 to   NvoxY -1 do
    begin
       Ca_cytosol_tab:= round(ArRingCyt[yi,xi]/1e-6);
       SERCA_i := SERCA_i_tab[Ca_cytosol_tab];
       Ca_in_SR_tab:= round( ArRingFSR[yi,xi]/1e-5);
       SERCA_SR:=  SERCA_SR_tab[Ca_in_SR_tab];
       dCa:= NTicks_SERCA*TimeTick * Pup_now *(SERCA_i - SERCA_SR)/(1+SERCA_i +SERCA_SR);
       ArRingfSR_dCa[yi,xi]:=ArRingfSR_dCa[yi,xi] + dCa;
       ArRingCyt_dCa[yi,xi]:= ArRingCyt_dCa[yi,xi] - dCa* Volume_ratio_fSR_to_cyt;
     end; // for xi... for yi
   end;// with Voxel
end; // proc


procedure Do_SERCA_pumping_core;
var
SERCA_i, SERCA_SR:double;
dCa, Pup_now:double;
  begin
     Pup_now:=Pup * (1 + (PLB_phos_max - 1) * PKA_act_IP3);
     SERCA_i :=  power(CoreCyt/Kmf, H_SERCA);
     SERCA_SR:=  power(CoreFSR/Kmr, H_SERCA);
     dCa:= NTicks_SERCA*TimeTick * Pup_now *(SERCA_i - SERCA_SR)/(1+SERCA_i +SERCA_SR);
     CoreFSR_dCa:=CoreFSR_dCa + dCa;
     CoreCyt_dCa:= CoreCyt_dCa - dCa* Volume_ratio_fSR_to_cyt;
  end; // proc


procedure Do_BufferCM(Voxel:VoxelType; Ar_Ca:Ar2Dtype; var Ar_fCM, Ar_dCa:Ar2Dtype);
var
  xi, yi: integer;
  fCMs1, dfCMsdt :double;
begin
 for xi:=0 to   Voxel.NvoxX -1 do
 for yi:=0 to   Voxel.NvoxY -1 do
  begin
      fCMs1:=Ar_fCM[yi,xi];
      dfCMsdt:= kfCM *Ar_Ca[yi,xi]*(1 - fCMs1) - kbCM * fCMs1;
      Ar_fCM[yi,xi]:=fCMs1+dfCMsdt*TimeTick;
      Ar_dCa[yi,xi]:=  Ar_dCa[yi,xi] -CM_total *dfCMsdt*TimeTick;
  end; // for xi... for yi
end; // proc


procedure Do_Buffer_CQ_jSR;
var CRUi: integer;
dfCQdt, dCadt :double;
begin
  for CRUi:=0 to  nCRUs -1 do
   begin
     with ArCRU[CRUi] do
     begin
       dfCQdt:=   kfCQ *CajSR1*(1- fCQ) -  kbCQ * fCQ;
       fCQ:=fCQ+dfCQdt*TimeTick;
       dCadt:=  - CQtot * dfCQdt;
       CajSR1:=CajSR1+ dCadt*TimeTick;
     end;// with
   end; // for
end;// proc


procedure Do_Buffer_CM_Core;
var
dfCMdt_core :double;
  begin
      dfCMdt_core:= kfCM *CoreCyt*(1 - CorefCM) - kbCM * CorefCM;
      CorefCM:=CorefCM+dfCMdt_core*TimeTick;
      CoreCyt_dCa:= CoreCyt_dCa - CM_total*dfCMdt_core*TimeTick;
  end; // proc


Procedure Do_Diffusion2D(Voxel:VoxelType;FCCx,FCCy:double;ArCa:Ar2Dtype;var ArdCa:Ar2Dtype);
var
xi, yi, xi_next, yi_next: integer;
DeltaCa:double;

begin
  with Voxel do
  begin
     for xi:=0 to   NvoxX -1 do
       begin
        // Find xi_next and  then yi_next, indexes of right and top neighboring voxels
        xi_next:=xi+1;
        if  xi_next = NvoxX then xi_next:=0;

           for yi:=0 to   NvoxY -1 do
           begin
          // diffusion along X
          // recieving voxel is [yi, xi]
              DeltaCa:= ArCa[yi,xi_next] - ArCa[yi,xi];
              ArdCa[yi,xi]:= ArdCa[yi,xi]+ DeltaCa * FCCx;
          // Because voxels are of same volume,
          // dCa value is the same for two neighboring voxels, but comes with different signs
            ArdCa[yi,xi_next]:= ArdCa[yi,xi_next] - DeltaCa * FCCx;

          // diffusion along Y
              yi_next:=yi+1;
                  if  yi_next = NvoxY then yi_next:=0;
              DeltaCa:= ArCa[yi_next,xi] - ArCa[yi,xi];
              ArdCa[yi,xi]:= ArdCa[yi,xi]+ DeltaCa *FCCy;
              ArdCa[yi_next,xi]:= ArdCa[yi_next,xi] - DeltaCa *FCCy;

           end; // for yi
         end; // for xi
   end; // with Voxel
end; // proc


//  Diffusion between Cytosol ring and cell Core
Procedure Do_Diffusion_ring_and_core_Cyt;
var xi, yi: integer;
dCa:double;
begin
  with VoxelRing do
  begin
          for xi:=0 to   NvoxX -1 do
          for yi:=0 to   NvoxY -1 do
   begin
    dCa := (CoreCyt - ArRingCyt[yi,xi])* FCC_CytRingToCore;
    ArRingCyt_dCa[yi,xi]:= ArRingCyt_dCa[yi,xi] + dCa;
    CoreCyt:= CoreCyt - dCa*Volume_ratio_VoxelRing_to_Core;
   end;  // for xi, yi
  end; // with Voxel
end; // proc


//  Diffusion between fSR ring and cell Core
Procedure Do_Diffusion_ring_and_core_fSR;
var xi, yi: integer;
dCa:double;
begin
with VoxelRing do
  begin
          for xi:=0 to   NvoxX -1 do
          for yi:=0 to   NvoxY -1 do
   begin
    dCa := (CoreFSR - ArRingFSR[yi,xi]) * FCC_FSRRingToCore;
    ArRingfSR_dCa[yi,xi]:= ArRingfSR_dCa[yi,xi] + dCa;
    CoreFSR:= CoreFSR - dCa*Volume_ratio_VoxelRing_to_Core;
   end;  // for xi, yi
  end; // with Voxel
end; // proc


Procedure Do_Diffusion_Sub_and_Ring_Cyt;
var
xi_sub, yi_sub: integer;
xi_ring, yi_ring: integer;
DifferenceCa, dCa:double;
begin
  with VoxelSub do
  begin
    for xi_sub:=0 to   NvoxX -1 do
    for yi_sub:=0 to   NvoxY -1 do
     begin
        // find receiving voxel in ring
        xi_ring:= xi_sub div VoxelRing.SzX;
        yi_ring:= yi_sub div VoxelRing.SzY;
        //find dCa
        DifferenceCa:= ArRingCyt[yi_ring,xi_ring] - ArSubCyt[yi_sub,xi_sub];
        dCa:=  DifferenceCa*FCC_CytSubToRing;
        //update Ca arrays
        ArSubCyt_dCa[yi_sub,xi_sub]:= ArSubCyt_dCa[yi_sub,xi_sub] + dCa;
        ArRingCyt_dCa[yi_ring,xi_ring]:=
        ArRingCyt_dCa[yi_ring,xi_ring]- dCa*Volume_ratio_VoxelSub_to_VoxelRing;
     end; // for xi... for yi
  end; // with VoxelSub
end; // proc


Procedure Do_Diffusion_fSR_jSR;
var CRUi:integer;
var xx, yy: integer;
var yy_Ring, xx_Ring: integer;
//CajSR1_begin :double;
dCa, DeltaCa:double;
voxeli:integer;
begin
  for CRUi:=0 to  nCRUs -1 do
     with ArCRU[CRUi], VoxelRing do
     begin
       for voxeli := 0 to NVoxels-1 do
         begin
          // FCC_FSRtoJSR1_per_1RyR describes Ca diffusion per 1 RyR of JSR volume
          // from 1 ring voxel (FSR part) to the entire JSR
          // We have NRyR total such connections
          // Each CRU voxel has nRyRv such connections. nRyRv=16 for fully filled voxels
          // Let's find the ring voxel that connected to a given CRU voxel
          // then do diffusion via nRyRv connections each of wich described
          // by FCC_FSRtoJSR1_per_1RyR

           xx:= voxels[voxeli].xv;
           yy:= voxels[voxeli].yv;
           xx_Ring:= xx div SzX;
           yy_Ring:= yy div SzY;
           IndexCircling(NvoxX,xx_Ring);
           IndexCircling(NvoxY,yy_Ring);
          // Then find the Ca gradient
            DeltaCa := ArRingFSR[yy_Ring,xx_Ring] - CajSR1;
          // find dCa during time tick in the JSR

          //old formulation was diffusion per voxel, i.e. per 16 RyRs
//            dCa:= DeltaCa*FCC_FSRtoJSR1;
//        new formulation for dSTORM (individual RyRs) is per 1 RyR
            dCa:= DeltaCa*FCC_FSRtoJSR1_per_1RyR*voxels[voxeli].nRyRv;

          // update Ca_in_JSR after the change
            CajSR1 := CajSR1 + dCa;
           // new_Ca_in_FSR:
            ArRingfSR_dCa[yy_Ring,xx_Ring]:= ArRingfSR_dCa[yy_Ring,xx_Ring]
           - dCa* Volume_ratio_jSR_to_FSR_in_VoxelRing1;
       end;
     end;// for CRUi with ArCRU[i], VoxelRing
end;// proc



// This procedure distributes injected Ca to a CRU evenly among
// voxels of subspace (dyadic space) of that CRUi
// Ca injected via either ICaL or RyRs
procedure Do_dCa_dyadic_space(CRUi: integer; inject_Ca_mM: double);
var xx_temp, yy_temp: integer;
dCa_mM_per_liter: double;
voxeli: integer;

begin
   with ArCRU[CRUi] do
  begin
    dCa_mM_per_liter:=  inject_Ca_mM / Dyadic_volume_liter;
    for voxeli := 0 to NVoxels -1 do
    begin
      xx_temp:= voxels[voxeli].xv;
      yy_temp:=voxels[voxeli].yv;
      ArSubCyt_dCa[yy_temp,xx_temp]:= ArSubCyt_dCa[yy_temp,xx_temp] + dCa_mM_per_liter
    end;
  end;
end; // proc



function Average_Subspace_Ca: double;
var
  xi, yi: integer;
begin
  Result:=0;
  for xi:=0 to VoxelSub.NvoxX -1 do
  for yi:=0 to VoxelSub.NvoxY -1 do
    Result:=Result + ArSubCyt[yi,xi];
  Result:=Result/(VoxelSub.NvoxX*VoxelSub.NvoxY);
end;

function Average_SR_Ca_for_SOCE: double;
var
  xi, yi: integer;
  N: integer;
begin
  Result:=CoreFSR;
  N:=1;
  for xi:=0 to VoxelRing.NvoxX -1 do
  for yi:=0 to VoxelRing.NvoxY -1 do
  begin
    Result:=Result + ArRingFSR[yi,xi];
    inc(N);
  end;
  Result:=Result/N;
end;

procedure Add_Current_Ca_To_Subspace(I_Ca_component: double);
var
  xi, yi: integer;
  dCa_mM_per_liter: double;
begin
  dCa_mM_per_liter:= - I_Ca_component*TimeTick/(FaradayConst_x_2*V_sub_picoliter);
  for xi:=0 to VoxelSub.NvoxX -1 do
  for yi:=0 to VoxelSub.NvoxY -1 do
    ArSubCyt_dCa[yi,xi]:=ArSubCyt_dCa[yi,xi]+dCa_mM_per_liter;
end;

procedure Do_IP3R_AC_PKA;
var
  CRUi: integer;
  Casub_local, IP3_act, IP3_Ca_act, IP3_Ca_inh, jIP3rel_local: double;
  Ca_released, Ca_available, CaM_act, AC_activity, PDE_rate: double;
  dcAMPdt, PKA_act_inf, dPKAdt, Casub_mean: double;
begin
  jIP3rel_total:=0;
  if not IP3R_current_apply then exit;

  if IP3 > 0 then
    IP3_act:=power(IP3,nIP3)/(power(IP3,nIP3)+power(KdIP3,nIP3))
  else
    IP3_act:=0;

  for CRUi:=0 to nCRUs -1 do
  with ArCRU[CRUi] do
  begin
    Casub_local:=ArSubCyt[y_CM,x_CM];
    IP3_Ca_act:=sqr(Casub_local)/(sqr(Casub_local)+sqr(KmIP3Ca));
    IP3_Ca_inh:=sqr(kiIP3Ca)/(sqr(Casub_local)+sqr(kiIP3Ca));
    jIP3rel_local:=kIP3*IP3_act*IP3_Ca_act*IP3_Ca_inh*(CajSR1-Casub_local);
    if jIP3rel_local < 0 then jIP3rel_local:=0;

    Ca_released:=jIP3rel_local*JSR1_volume_liter*TimeTick;
    Ca_available:=CajSR1*JSR1_volume_liter;
    if Ca_released > Ca_available then Ca_released:=Ca_available;

    CajSR1:=CajSR1-Ca_released/JSR1_volume_liter;
    if CajSR1 < 0 then CajSR1:=0;
    Do_dCa_dyadic_space(CRUi, Ca_released);
    jIP3rel_total:=jIP3rel_total+jIP3rel_local;
  end;

  if not IP3_AC_PKA_apply then exit;

  Casub_mean:=Average_Subspace_Ca;
  CaM_act:=power(Casub_mean,nCaM)/(power(Casub_mean,nCaM)+power(KmCaM,nCaM));
  AC_activity:=kAC*IP3_act*power(CaM_act,nAC)/
    (power(CaM_act,nAC)+power(KmAC_CaM,nAC));
  PDE_rate:=kPDE*cAMP_IP3/(cAMP_IP3+KmPDE);
  dcAMPdt:=AC_activity-PDE_rate;
  cAMP_IP3:=cAMP_IP3+dcAMPdt*TimeTick;
  if cAMP_IP3 < 0 then cAMP_IP3:=0;

  PKA_act_inf:=power(cAMP_IP3,nPKA)/(power(cAMP_IP3,nPKA)+power(KmPKA_cAMP,nPKA));
  dPKAdt:=kPKA_on*(PKA_act_inf-PKA_act_IP3);
  PKA_act_IP3:=PKA_act_IP3+dPKAdt*TimeTick;
  if PKA_act_IP3 < 0 then PKA_act_IP3:=0;
  if PKA_act_IP3 > 1 then PKA_act_IP3:=1;
end;


Procedure Do_CRUs;
var CRUi: integer;
Casub_local,
ionsCa_released_in_mM,
p, // probability of firing
random0: double;
//Ispark_previous_tick:double;
CajSR1_future: double;
Ispark_Termination_now: double;
I_one_RyR: double;
RyR_phos_factor: double;
RoundVm: integer;




// from Stern email  Thursday, December 15, 2022 10:09 AM
{Transitions of one Ryr were given by:
------------------------------------------------------------------------------------
5001  crates(ichan,1)=crr(1,2)*ccalocal**hry*(casrlocal+sloc0)
      rtot=rtot+crates(ichan,1)
      go to 101
5002  crates(ichan,1)=crr(2,1)
      rtot=rtot+crates(ichan,1)
      go to 101
------------------------------------------------------------------------------------
Where:
      crr(1,2)=ca50**(-hry)*kom
      CRR(2,1)=KOM
      kom=.117 ms^-1
     ca50=0.01 mM (10 micromolar)
     hry=3 (ryr cooperativity)
    sloc0=0.1 mM       }

//Therefore, the rate per unit time of new spark initiation should be:
//ncx^2*(cacleft/ca50)^3*(cajsr+sloc0)*kom*psp(cajsr)
// where psp is the function defined by column2 vs column3 of M<ncx> matrics, as plotted in the figure.
const
     ca50=0.01; // mM (10 micromolar)
     hry=3; // (ryr cooperativity)
    sloc0=0.1; // mM       }

var
   psp_vs_casjsr: double;

begin
RyR_phos_factor:=1 + (RyR_phos_max - 1) * PKA_act_IP3;
for CRUi:=0 to  nCRUs -1  do // for loop for all CRUs
  with ArCRU[CRUi] do // process CRU with index CRUi
     begin
       Casub_local:= ArSubCyt[y_CM,x_CM];  // voxel of Ca sensor

           if not Open then // try to open this CRU
         begin
             inc(TimeClosed);
            if not (TestCRU_boo or Apply_voltage_clamp) then
            begin


                      if CajSR1>=CaJSR_spark_activation then      // if CaJSR reaches a critical value for activation phase transition
                   begin
                      //p:= CRU_ProbConst* power((Casub_local/CRU_Casens ), CRU_ProbPower)*TimeTick;
                      p:= ScalingPobConst*(CRU_ProbConst/144) * NRyR* power((Casub_local/CRU_Casens ), CRU_ProbPower)*BorderEffect[NRyR]*TimeTick;

                     random0 := Random; // generates a random # with the range of [0, 1)
                     if (random0 < p) then
                       begin // firing begins
                          Open:=true;
                          TimeOpen:=0;
                          Ispark:=0;
                          // collect statistics
                          if Collect_CRU_fire_statistics then
                              if (Vm >=-100) and (Vm <=100) then  // check Vm range
                           begin
                               // for ech size
//                               RoundVm:= round(Vm);
//                               inc(arCRU_fire[NRyR,RoundVm]);
                               // for each CRU firing
                              inc(CRU_fire_event_number);
                              setlength(arCRU_fire_event,CRU_fire_event_number);
                              with arCRU_fire_event[CRU_fire_event_number-1] do
                               begin
                                 SimTime_fire:=SimTime;
                                 CRUi_fire:= CRUi;
                                 NRyR_fire:= NRyR;
                                 Vm_Fire:= Vm;
                               end;

                           end; // if collect and time
                       end;// if random
                   end; // id CajSR1>=CaJSR_spark_activation

            end;// if not test
         end; //if not open, i.e. if closed


           if Open then // CRU generates Ispark and may close if the current is too small
            begin
               inc(TimeOpen);
            // activation kinetics of Ispark
              activation:= 1- exp(-TimeOpen/Ispark_activation_tau_in_timeticks); // simple exponential =0 at t=0 and =1 at t=infinity
              inactivation:= exp(-TimeOpen/Ispark_inactivation_tau_in_timeticks); // simple exponential =1 at 0 and = 0 at t=infinity

              Ispark:=RyR_phos_factor*activation*inactivation*Ispark_at_1mM_CaJSR1 * (CajSR1 - Casub_local);
              I_one_RyR:= Iryr_at_1mM_CaJSR *  (CajSR1 - Casub_local);
            // Let's find released Ca ammount in mM
            // current in pA, factor e-12, and TimeTick in ms
             ionsCa_released_in_mM:= Ispark*TimeTick *(1e-12)/FaradayConst_x_2;
            // Deplete Ca JSR for the time tick
            // but not more than CaJSR realy has to avoid Ca leak from system!
            // testing if all Ca in jSR is released
             CajSR1 :=  CajSR1 - ionsCa_released_in_mM/ JSR1_volume_liter;

             // testing if all Ca in jSR is released
              if  CajSR1<0 then
              begin
                CajSR1:=0;
                ionsCa_released_in_mM :=   CajSR1*JSR1_volume_liter;
                Ispark:= ionsCa_released_in_mM/(TimeTick *(1e-12)/FaradayConst_x_2);
              end;
              Do_dCa_dyadic_space(CRUi, ionsCa_released_in_mM);

//              if CRUi=CRUi_test then
//              begin
//                I_one_RyR_in_CRUtest:=I_one_RyR; // when test CRU is closed, then it is zero
//              end;

     // Terminate spark only when Ispark becomes decaying
             // Check_trends_boo:= true;
//            if Check_trends_boo  then
//            begin

            if Ispark < Ispark_before then
                  begin

                    case fParams.RadioGroup2.ItemIndex of
                       0:  Ispark_Termination_now:=  Ispark_Termination;  // old mechanism (one tuned for 144 RyR CRU
                       1: Ispark_Termination_now:= Ispark_Termination1;  // new mechanism (for each RyR size: scaled phase transiton)
                       2: begin
                           Ispark_Termination_now:= I_one_RyR*Ispark_Termination_scale;
                          end;
                    end;

                      // try to terminate the spark
                  if  Ispark < Ispark_Termination_now then
                     begin
                       Open:=false;
                       TimeClosed:=0;
                       Ispark:=0;
                       activation:=0;
                       inactivation:=0;
                     end;

                  end; //// if Ispark < Ispark_before

             Ispark_before:=Ispark; // save current Ispark for next tendency check

//           end; // if Check_trends_boo
          end;// if open

      end; // for CRUi, with CRUi,
end; // proc


/////////////////////////////////////////////////////////////
Procedure Do_Update_Ca;
var xi, yi:  integer;
begin
 // local Ca is updated each time tick by adding dCa
          for xi:=0 to   VoxelSub.NvoxX -1 do
          for yi:=0 to   VoxelSub.NvoxY -1 do
     begin
         ArSubCyt[yi,xi]:= ArSubCyt[yi,xi] + ArSubCyt_dCa[yi,xi];
     end; // xi, yi

         for xi:=0 to   VoxelRing.NvoxX -1 do
         for yi:=0 to   VoxelRing.NvoxY -1 do
     begin
         ArRingCyt[yi,xi]:= ArRingCyt[yi,xi] + ArRingCyt_dCa[yi,xi];
         ArRingFSR[yi,xi]:= ArRingFSR[yi,xi] + ArRingfSR_dCa[yi,xi];
      end; // xi, yi

    CoreFSR:=CoreFSR + CoreFSR_dCa;
    CoreCyt:= CoreCyt+ CoreCyt_dCa;
end;// proc


// procedures for Electrophysiology in run time

// A common procedure to find ion current gating variables:
// x = dL, fL, fCa, dT, fT, etc.
procedure Find_Gating(x_inf, tau_x:double; var x:double);
var dxdt:double;
begin
  dxdt:=(x_inf - x)/tau_x;
  x:= x+ dxdt*TimeTick;
end;

procedure Find_ICaL(V:double); // total L-type Ca2+ current
var CRUi: longint;
tau_dL, tau_fL, tau_fCa :double;
DL_inf, FL_inf, fCa_inf, alfa_dL, beta_dL: double;
ICaL12_CRUi, ICaL13_CRUi :double;
inject_Ca_in_mM: double;
ICaL_phos_factor: double;

  begin
      ICaL_phos_factor:=1 + (ICaL_phos_max - 1) * PKA_act_IP3;
      ICaL12:=0;
      ICaL13:=0;
  // First calculate voltage-dependent parameters common for Cav1.3 and Cav1.2
  // Voltage-dependent activation
     if V=0 then V:=0.00001;  // avoiding 0/0
     alfa_dL:= -0.02839*(V+ 35)/ (exp(-(V+35)/2.5 )- 1)-0.0849 * V / (exp(-V/4.8)- 1);
     if V=5 then  V:=5.00001; // avoiding 0/0
     beta_dL:= 0.01143 * (V - 5)/ (exp((V- 5)/2.5) -1);
     tau_dL:=1/(alfa_dL+beta_dL);
  // Voltage-dependent inactivation
     tau_fL:=  k_TauFL*(257.1 * exp(-sqr((V+ 32.5)/13.9)) + 44.3); // sqr(x)=x*x

         // specific for Cav1.2
      // Voltage-dependent pat
         DL_inf:=1/(1+ exp(-(V+6.6)/6));   // GJP
         Find_Gating(dL_inf, tau_dL, dL12);
         FL_inf:=1/(1+exp((V +35)/7.3));
         Find_Gating(FL_inf, tau_fL, fL12);

         // specific for Cav1.3
      // Voltage-dependent part
         DL_inf:=1/(1+ exp(-(V+13.5)/6));   // M-L model
         Find_Gating(dL_inf, tau_dL, dL13);
         FL_inf:=1/(1+exp((V +35)/7.3));
         Find_Gating(FL_inf, tau_fL, fL13);

  // Cav1.2 and Cav1.3 are located in CRUs
    for CRUi:=0 to  nCRUs -1 do // for-loop to find ICaLi in each CRUi
         with ArCRU[CRUi] do
        begin
         //ArCRU[CRUi].

  // Ca-dependent inactivation of ICaL_local in each CRU
            fCa_inf:=1/(1 + ArSubCyt[y_CM,x_CM]/KmfCa);   //ArSubCyt[y,x] is the voxel of Ca sensor
            tau_fCa:= fCa_inf/alfafCa;
            Find_Gating(fCa_inf, tau_fCa, fCa);// find new fCa

            ICaL12_CRUi:=ICaL_phos_factor*CRUgCav12*(V- ECaL)* dL12*fL12 * fCa;
            ICaL13_CRUi:=ICaL_phos_factor*CRUgCav13*(V- ECaL)* dL13*fL13 * fCa;

      //integration of local currents to get whole-cell ICaL for Cav1.2 and Cav1.3
            ICaL12:= ICaL12 + ICaL12_CRUi;
            ICaL13:= ICaL13 + ICaL13_CRUi;
            // Now let's find Ca injected into CRUi via local ICaL
            // Current is in pA. With the factor 1e-12 and time in ms, [Ca] is in mM.
            // Inward ICaL is negative, and factor -1 gives positive flux
            // and increase of [Ca] in the dyadic space
            inject_Ca_in_mM := - (1e-12)*((ICaL12_CRUi + ICaL13_CRUi)/FaradayConst_x_2)*TimeTick;
            // change [Ca] in dyadic space due to Ca  influx of ICaL_local
            Do_dCa_dyadic_space(CRUi, inject_Ca_in_mM);
       end;// with

 ICaL:=  ICaL12+ICaL13;
end;





procedure Find_INCX(V:double);//  NCX current
var
  di, do_,k43,k12, k14, k41, k34, k21, k23, k32, x1, x2, x3, x4: double;
  xi, yi: integer;
  Casub_voxel, INCX_voxel :double;
  Add_Ca_mM_per_liter:double;
  di_1,  di_2,  k12_1,  k14_1: double;
begin
// NOTE   Qco =0 in Kurata model
  do_:=1+(Cao/Kco)*(1+exp(Qco * V/RTdivF))+(Nao/K1no)*
    (1+(Nao/K2no)*(1+Nao/K3no));
  k43:=Nai/(K3ni +Nai);
  k41 := exp(-Qn * V /(2*RTdivF));
  k34 :=Nao/(K3no+Nao);
  k21:=(Cao/Kco)*exp(Qco * V/RTdivF) /do_;
  k23 := (Nao/K1no)*(Nao/K2no)*(1+Nao/K3no)* exp(-Qn* V/(2*RTdivF))/do_;
  k32:=exp(Qn * V/(2*RTdivF));
  x1:= k34 * k41 *(k23 + k21) + k21 * k32 *(k43 + k41);

//let's first find  voltage dependent component common for all patches
  di_1:= (1/Kci)*(1 + exp(-Qci * V /RTdivF)+Nai/Kcni);
  di_2:= (Nai/K1ni)*(1 +(Nai/K2ni)*(1 +Nai/K3ni));
  k12_1:= (1/Kci)* exp(-Qci* V/RTdivF);
  k14_1:= (Nai/K1ni)*(Nai/K2ni)*
    (1 +Nai/K3ni)* exp(Qn * V /(2*RTdivF));

// now local Ca-dependent part
 INCX:=0;
 for xi:=0 to   VoxelSub.NvoxX -1 do
 for yi:=0 to   VoxelSub.NvoxY -1 do
 begin
  Casub_voxel:= ArSubCyt[yi,xi];

    di:=1+ Casub_voxel*di_1+di_2;
    k12:= Casub_voxel*k12_1/di;
    k14:= k14_1/di;

  x2:= k43* k32  *(k14 + k12) + k41* k12 *(k34 + k32);
  x3:= k43 * k14 *(k23 + k21) + k12 * k23*(k43 + k41);
  x4:= k34 * k23 *(k14 + k12) + k21 * k14* (k34+ k32);
  INCX_voxel:= INCX_max_1_voxel *(k21 * x2 - k12 * x1) / (x1 + x2 + x3 + x4);

//integration of whole-cell INCX from local currents
  INCX:=INCX + INCX_voxel;

 // Impact of NCX on local subspace Ca:
 // Ca current via NCX = 2*INCX because each net NCX transfer with ratio
 // of 3Na to 1Ca results in one elementary charge transfer, but
 // associated with one Ca ion transfer that has 2 elementary charges
 // Faraday constant should be doubled becuase Ca2+ has two elementary +charges
 // picoAmpers match picoliters and ms will give mM, no scaling factor is needed

 Add_Ca_mM_per_liter:=
 (2*INCX_voxel/FaradayConst_x_2)*TimeTick/(VoxelSub.V1_liters*V_cyt_part*1e12);
      ArSubCyt_dCa[yi,xi] := ArSubCyt_dCa[yi,xi] + Add_Ca_mM_per_liter;
 end; // for xi... for yi
end; // proc




// T-type Ca2+ current and background Ca current
procedure find_ICaT_and_IbCa(V:double);
var DT_inf, tau_dT, FT_inf, tau_fT:double;
dCa_mM_per_liter:double;
xi, yi:integer;
begin
// find ICaT
 DT_inf:=1/ (1 + exp(-(V + 26.3)/6.0));
 FT_inf:= 1/(1+  exp(  (V+ 61.7)/5.6));
 tau_dT:= 1/( 1.068  * exp(  (V+ 26.3)/30   ) + 1.068 * exp(-(V + 26.3)/30 ) );
 tau_fT :=1/( 0.0153 * exp(- (V + 61.7)/83.3) + 0.015 * exp( (V + 61.7)/15.38));
 Find_Gating(dT_inf, tau_dT, dT);
 Find_Gating(fT_inf, tau_fT, fT);
 ICaT:= Cm*gCaT * (V- ECaT)* dT* fT;
 // find IbCa
 IbCa:= Cm*gbCa*(V - ECaL);
// find local Ca change via ICaT and IbCa that is the same in each voxel
 dCa_mM_per_liter:= - ((ICaT+IbCa)/FaradayConst_x_2)*TimeTick/V_sub_picoliter;
 for xi:=0 to   VoxelSub.NvoxX -1 do
 for yi:=0 to   VoxelSub.NvoxY -1 do
 begin
    ArSubCyt_dCa[yi,xi]:= ArSubCyt_dCa[yi,xi]+ dCa_mM_per_liter;
 end; // for xi... for yi
end;  // proc

// Rapidly activating delayed rectifier K+ current
procedure find_IKr(V:double);
var Pa_inf, Pi_inf, tau_paF, tau_paS, tau_pi:double;
begin
  Pa_inf:=1/ (1  +  exp(-(V+23.2)/10.6));
  Pi_inf:= 1/ (1 + exp(   (V + 28.6)/17.1));
  tau_paF:= k_IKr_Tau*(0.84655354/(0.0372 * exp((V)/15.9) + 0.00096 * exp(-(V)/22.5)));
  tau_paS:= k_IKr_Tau*(0.84655354/(0.0042 * exp((V)/17.0) +  0.00015  * exp(-(V)/21.6)));
  tau_pi:= 1/(0.1 * exp(-V/54.645) + 0.656 * exp(V/106.157));
  Find_Gating(pa_inf, tau_paF, paF);
  Find_Gating(pa_inf, tau_paS, paS);
  Find_Gating(pi_inf, tau_pi, pi_);
  IKr:=Cm*gKr*(V - EK)*(0.6* paF + 0.4 * paS)*  pi_;
end;  // proc

// Slowly activating delayed rectifier K+ current
procedure find_IKs(V:double);
var n_inf, alfa_n, beta_n,tau_n:double;
begin
  alfa_n:= 0.014/ (1 + exp(-(V- 40)/9));
  beta_n:= 0.001 * exp(-V/45);
  n_inf:= alfa_n/(alfa_n +beta_n);
  tau_n:=1/(alfa_n+beta_n);
  Find_Gating(n_inf, tau_n, n);
  IKs:= Cm*gKs*(V - Eks)*sqr(n); // sqr(n)=n*n
end;   // proc

// SK Ca-activated K+ current
procedure find_ISK(V:double);
var
  Casub_mean, SK_act: double;
begin
  ISK:=0;
  if not SK_current_apply then exit;

  Casub_mean:=Average_Subspace_Ca;
  SK_act:=power(Casub_mean,nSK)/(power(Casub_mean,nSK)+power(KmSK,nSK));
  ISK:=Cm*gSK*SK_act*(V-EK);
end;   // proc

// Store-operated channel current. A fraction of this nonselective current is
// treated as Ca influx and distributed across the subspace voxels.
procedure find_ISOCE(V:double);
var
  SR_mean, SOCE_act: double;
begin
  ISOCE:=0;
  if not SOCE_current_apply then exit;

  SR_mean:=Average_SR_Ca_for_SOCE;
  SOCE_act:=power(KdSOCE,nSOCE)/(power(SR_mean,nSOCE)+power(KdSOCE,nSOCE));
  ISOCE:=Cm*gSOCE*SOCE_act*(V-ESOCE);
  Add_Current_Ca_To_Subspace(0.4*ISOCE);
end;   // proc

// PIEZO-like stretch-activated nonselective current.
procedure find_IPIEZO(V:double);
var
  PIEZO_act: double;
begin
  IPIEZO:=0;
  if not PIEZO_current_apply then exit;

  PIEZO_act:=power(stretch,nstretch)/(power(stretch,nstretch)+power(Kstretch,nstretch));
  IPIEZO:=Cm*gPIEZO*PIEZO_act*(V-EPIEZO);
  Add_Current_Ca_To_Subspace(0.4*IPIEZO);
end;   // proc

// 4-AP-sensitive currents
procedure find_Ito_and_Isus(V:double);
var q_inf, r_inf, tau_q, tau_r:double;
begin
  q_inf:=1/(1 + exp((V+ 49)/13));
  r_inf:=1/(1 + exp(-(V - 19.3)/15));
 tau_q:= 39.102/(0.57*exp(-0.08*(V+44))+0.065*exp(0.1*(V+45.93)))+ 6.06;
 tau_r:=14.40516/(1.037*exp(0.09*(V+30.61))+0.369*exp(-0.12*(V+23.84)))+2.75352;
  Find_Gating(q_inf, tau_q, q);
  Find_Gating(r_inf, tau_r, r);
  Ito:= Cm*gto*(V- EK)* q* r;
  Isus:= Cm*gsus * (V - EK)* r;
end;   // proc

// Hyperpolarization-activated current
procedure find_If(V:double);
var
IhNa,   //  Na+ part of I_f
IhK:    //  K+ part of I_f
double;
y_inf, tau_y, If_cAMP_shift, If_phos_factor, V_Ih12_shifted, gh_enhanced: double;
begin
  If_cAMP_shift:=5 * cAMP_IP3;
  If_phos_factor:=1 + (If_phos_max - 1) * PKA_act_IP3;
  V_Ih12_shifted:=V_Ih12 + If_cAMP_shift;
  gh_enhanced:=gh * If_phos_factor;
  y_inf:= 1/(1 + exp((V-V_Ih12_shifted)/13.5));
  tau_y:= 0.7166529/(exp(-(V+ 386.9)/45.302) + exp((V - 73.08)/19.231));
  Find_Gating(y_inf, tau_y, y);
  IhNa:=Cm*0.3833 * gh_enhanced *(V - ENa)*sqr(y) ; // sqr(y)=y*y
  IhK:= Cm*0.6167 * gh_enhanced *(V -  EK)*sqr(y);
  I_f:=IhNa+ IhK;
end;   // proc


//  Na+/K+ pump current
procedure find_INaK(V:double);
begin
//INaK:= Cm*InaKmax /((1 + power(KmKp/Ko,1.2))*
//  (1+ power(KmNap/Nai,1.3))*(1+ exp(-(V- ENa+ 120)/30)));
// kNaK:= Cm*InaKmax /((1 + power(KmKp/Ko,1.2))*(1+ power(KmNap/Nai,1.3)));
 INaK:= kNaK/(1+ exp(-(V- ENa+ 120)/30));
end;   // proc

procedure  Set_Iext;
begin

with fParams do
begin
// set ramp
Iext_Ramp_boo:= CheckBox13.checked;

Iext_Ramp_begin_ms:= StrToFloat(Edit37.text);
Iext_Ramp_dur_ms:= StrToFloat(Edit38.text);
Iext_Ramp_end_ms:=  Iext_Ramp_begin_ms + Iext_Ramp_dur_ms;

Iext_Ramp_max_pA:= StrToFloat(Edit39.text);
Iext_Ramp_now_pA:=0;
Iext_Ramp_delta_1tick_pA:=Iext_Ramp_max_pA * TimeTick/Iext_Ramp_dur_ms;

//Set_tonic_ext_current;
Iext_Tonic_boo:=CheckBox14.checked;;

Iext_Tonic_begin_ms:= StrToFloat(Edit40.text);
Iext_Tonic_dur_ms:= StrToFloat(Edit41.text);
Iext_Tonic_end_ms:=  Iext_Tonic_begin_ms + Iext_Tonic_dur_ms;

Iext_Tonic_max_pA:= StrToFloat(Edit42.text);

end;

end;



procedure Set_output_directory;
var CommonFolderStr: string;
begin
  with fImage do
      begin
         CommonFolderStr:= Form1.edit31.Text;
         CommonFolderStr:= IncludeTrailingPathDelimiter(CommonFolderStr);
         Form1.edit31.Text:=  CommonFolderStr;
         RunName:=  Form1.edit33.Text;
         ExportDirStr:=CommonFolderStr+ RunName;
         ExportDirStr:= IncludeTrailingPathDelimiter(ExportDirStr);

         if not DirectoryExists(ExportDirStr) then
        begin
          try
            { Create directory to specified path }
            TDirectory.CreateDirectory(ExportDirStr);
          except
            { Catch the possible exceptions }
            MessageDlg('Incorrect path', mtError, [mbOK], 0);
          end;
        end;
      end;
   Fplot.edit8.text:= ExportDirStr;
   Form1.edit5.Text:= ExportDirStr;
end;



procedure Set_CRU_firing_statistics_to_zero;
begin
  arCRU_fire_event:= nil;
  CRU_fire_event_number:=0;
end;

////////////////////////////////////////////////
procedure Model_setup;
var s: string;
begin



if Stop_simulations<>3 then // re-run with same parameters
  begin

      // free memory
    ArCRU:=nil;
    Ar2D_free_memory;

    Randomize;
  // read interface parameters including
  //bAR_stimulation_apply: boolean;
  //bAR_onset,bAR_percent: double;
  //Pup, // mM/ms: Maximal rate of  Ca uptake by SR Ca pump ***
  //gCaL,  // nS/pF: Conductance of ICaL ***
  //frac12_gCaL, // fraction of Cav1.2 in gCaL
  //frac13_gCaL, // fraction of Cav1.3 in gCaL
  //V_Ih12,  //  half activation voltage of If; mV   ***
  //gKr      // nS/pF: Conductance of delayed rectifier K current rapid component ***
    Read_Interface;


  // Randomize sets random CRU firing and CRU distribution.
  // It initiates the built-in random number generator with a random
  // value obtained from the system clock

    Set_geometry;
    Ar2D_Set_Size;
   if   Stop_simulations<> 3 then // ; // re-run
    Set_CRUs;

    Stop_simulations:=0;
  end;

  Set_Diffusion; // must be after Set_CRUs
  Set_SERCA_tabulation;
  Set_CRU_activation_and_termination;
  Set_electrophysiology;
  Set_initial_values;
  Set_Tick_Counters;
  Set_Iext;

// set output
  Set_Tests;
  Set_image;
  Set_plots;
  if Collect_CRU_fire_statistics then Set_CRU_firing_statistics_to_zero;

 // Set simulation duration and output
  SimTickNumber:=0;
  SimTime:=0;
  if Form1.CheckBox12.Checked then  SimOutputSampling_ticks:=1 // full speed
  else
  SimOutputSampling_ticks:= round(SimOutputSampling_ms/TimeTick);

  SimOutputTick_counter:=0;
//  iTicks_test_trends:=0;
//  Check_trends_boo:= false;
  Stop_simulations:=0; // new simulation


// setup output directory
   Set_output_directory;

// setup image export;
  setup_image_export;

// outpout key parameters and model state at t=0
  WriteParams;
//  Update_Plots;
  Update_Image;

  // Set controls
  Form1.Enabled:=true;
  Form1.BringToFront;
  Form1.label8.Caption:='None'; // reset file loading wit a new CRU distribution
  // specify Form caption to separate multiple parallel program runs
  if bAR_stimulation_apply then s:='bAR_' else s:='Basal';
  Form1.Caption:=s;

end; // proc

///////////////////////////////////////////

Procedure Model_Exit;
begin
// reset program for a new simulation
  Form1.Button1.Enabled:= false;
  Form1.label8.Caption:='None';
end;   // proc


///////////////// COMPUTING THE MODEL AND OUTPUT ////////////////
procedure Model_Run;
var CRUi:integer;
time_save: Ttime;
//s: string;
label Continue1;

begin

if Stop_simulations=1 then // if it was stop
begin
  Stop_simulations:=0;
  Goto  Continue1;
end;


time_save:= time;
Clock_start:= time;
gCaL_ini:=gCaL;
fPlot.Series1.Clear;


Continue1:

 repeat
   inc(SimTickNumber);
   SimTime:= SimTime+TimeTick;

//  gCaL  ramp
    if gCaL_Ramp_boo then
    if (SimTime>= gCaL_Ramp_begin_ms) then // after start
    if SimTickNumber mod gCaL_Change_ticks =0 then // only at specific tick
    if (gCaL_Change_i < gCaL_Change_i_max) then // before all done
    begin
      inc(gCaL_Change_i); // conter of increases
      gCaL_ramp:= gCaL_ramp +  gCaL_Ramp_delta;  // do increase by delta
      gCaL:=   gCaL_ini +   gCaL_ramp; // set gCaL
      FOR CRUi:=0 to nCRUs-1 do // distrubite to all CRUs
          begin
             ArCRU[CRUi].CRUgCav12:= Cm*gCaL*frac12_gCaL*ArCRU[CRUi].NVoxels/NvoxelsInAllCRUs;
             ArCRU[CRUi].CRUgCav13:= Cm*gCaL*frac13_gCaL*ArCRU[CRUi].NVoxels/NvoxelsInAllCRUs;
          end;
  end;



  // bAR stimulation
   if bAR_stimulation_apply then
    if SimTime>= bAR_onset then
      begin
        gCaL := gCaL*(1 +(1.75-1)*bAR_percent/100);

                FOR CRUi:=0 to nCRUs-1 do
        begin
           ArCRU[CRUi].CRUgCav12:= Cm*gCaL*frac12_gCaL*ArCRU[CRUi].NVoxels/NvoxelsInAllCRUs;
           ArCRU[CRUi].CRUgCav13:= Cm*gCaL*frac13_gCaL*ArCRU[CRUi].NVoxels/NvoxelsInAllCRUs;
        end;

        V_Ih12 := -64 +7.8*bAR_percent/100;    //-56.2;
        gKr := gKr*(1 + (1.5-1)*bAR_percent/100);
        Pup := Pup*(1 + (2-1)*bAR_percent/100);

        bAR_stimulation_apply:= false; // apply only once, not every timetick
      end;



  // zeroing dCa arrays
   Ar2D_Set_Value(ArSubCyt_dCa, 0);
   Ar2D_Set_Value(ArRingCyt_dCa, 0);
   Ar2D_Set_Value(ArRingfSR_dCa, 0);
   CoreCyt_dCa:=0;
   CoreFSR_dCa:=0;





// Electrophysiology
// Find all membrane currents and their respective local Ca changes, if any
//!!!
   Find_ICaL(Vm);
   Find_INCX(Vm);
   find_ICaT_and_IbCa(Vm);
   find_IKr(Vm);
   find_If(Vm);
   find_Ito_and_Isus(Vm);
   find_INaK(Vm);
   find_IKs(Vm);
   find_ISK(Vm);
   find_ISOCE(Vm);
   find_IPIEZO(Vm);

Iext:=0;
//  External current
if Iext_Ramp_boo then
    if (SimTime>= Iext_Ramp_begin_ms) and  (SimTime< Iext_Ramp_end_ms) then
   begin
    Iext_Ramp_now_pA:= Iext_Ramp_now_pA + Iext_Ramp_delta_1tick_pA;
    Iext:= Iext + Iext_Ramp_now_pA;
   end;

// external tonic current
if Iext_Tonic_boo then
    if (SimTime>= Iext_Tonic_begin_ms) and  (SimTime< Iext_Tonic_end_ms) then
   begin
    Iext:= Iext + Iext_Tonic_max_pA;
   end;

// Update total membrane current Im
      Im:=ICaL+ICaT+IKr+IKs+ISK+Ito+Isus+I_f+INaK+INCX+IbCa+ISOCE+IPIEZO+Iext;

// voltage clamp
 if Apply_voltage_clamp then
   begin
      if SimTime < V_Tbegin then Vm:= V_hold;
      if SimTime>= V_Tbegin then Vm:= V_pulse;
      if SimTime> V_Tend then Vm:= V_hold;
   end else
   begin
      dVdt:= -Im/Cm;
      Vm := Vm + dVdt * TimeTick;
   end;



// Ca buffers
// Buffer CaM in subspace
    Do_BufferCM(VoxelSub, ArSubCyt, ArSubfCM, ArSubCyt_dCa);
// Buffer CaM in ring
    Do_BufferCM(VoxelRing, ArRingCyt, ArRingfCM, ArRingCyt_dCa);
// Buffer CaM in the core
   Do_Buffer_CM_Core;

//Buffer Calsequestrin in JSR
 if fParams.CheckBox11.Checked then
   Do_Buffer_CQ_jSR;

 // Ca Diffusion within 2D layers
 // Ca Diffusion wthin subspace cytosol
  Do_Diffusion2D(VoxelSub,FCC_CytSubX, FCC_CytSubY, ArSubCyt, ArSubCyt_dCa);

  // Ca Diffusion within ring cytosol
  Do_Diffusion2D(VoxelRing,FCC_CytRingX, FCC_CytRingY, ArRingCyt, ArRingCyt_dCa);

// Ca Diffusion within ring FSR
   inc(iTicks_Diffu2D_Ring_fSR);    // tick counter
   if  iTicks_Diffu2D_Ring_fSR = NTicks_Diffu2D_Ring_FSR then
   begin
    Do_Diffusion2D(VoxelRing, FCC_FSRRingX, FCC_FSRRingY, ArRingFSR, ArRingfSR_dCa);
     iTicks_Diffu2D_Ring_fSR:=0;
     end;

// Radial Ca diffusion between layers
//Ca Diffusion Subspace - Ring in Cytosol
  Do_Diffusion_Sub_and_Ring_Cyt;

// Ca Diffusion ring - core in FSR
 inc(iTicks_Diffu_Ring_to_Core_FSR);  // tick counter
  if   iTicks_Diffu_Ring_to_Core_FSR =  NTicks_Diffu_Ring_to_Core_FSR then
 begin
  Do_Diffusion_ring_and_core_fSR;
  iTicks_Diffu_Ring_to_Core_FSR:=0;
 end;

 // Ca Diffusion ring - core in Cytosol
inc(iTicks_Diffu_Ring_to_Core_Cyt);   // tick counter
 if iTicks_Diffu_Ring_to_Core_Cyt =   NTicks_Diffu_Ring_to_Core_Cyt then
 begin
  Do_Diffusion_ring_and_core_Cyt;
  iTicks_Diffu_Ring_to_Core_Cyt:=0;
 end;

//  Ca Diffusion  FSR - JSR
 inc(iTicks_Diffu_FSR_to_JSR); // tick counter
 if  iTicks_Diffu_FSR_to_JSR= NTicks_Diffu_FSR_to_JSR then
 begin
   Do_Diffusion_fSR_jSR;
   iTicks_Diffu_FSR_to_JSR:=0;
 end;

 // Ca pumping by SERCA
 inc(iTicks_SERCA); // tick counter
if iTicks_SERCA = NTicks_SERCA then
 begin
   Do_SERCA_puming_ring;
   Do_SERCA_pumping_core;
   iTicks_SERCA:=0;
 end;

 // Ca Release
   Do_CRUs;
   Do_IP3R_AC_PKA;
 // if test, then trigger 1 openning of one CRU in the middle of the grid
  if TestCRU_trigger_boo then
  if SimTime>=TestCRU_start_ms then
    begin
     ArCRU[CRUi_test].Open:=true;
     ArCRU[CRUi_test].TimeOpen:=0;
     TestCRU_trigger_boo:=false;
    end;

// Add dCa arrays to arrays of local Ca
  Do_Update_Ca;

  // Output
        Form1.label6.Caption:= 'Compute time='+ FormatDateTime('hh:nn:ss', time-Clock_start);
        //TimeToStr(time-Clock_start, 'hh:nn:ss')

       inc(SimOutputTick_counter);
      if SimOutputTick_counter >= SimOutputSampling_ticks then // output tick counter
       begin
        SimOutputTick_counter:=0;
        Update_Plots;

        if ImageOut_t1_t2_boo then
        begin
          Export_Images_boo:= (SimTime >= ImageOut_t1-TimeTick/2) and (SimTime <= ImageOut_t2+TimeTick/2);
          if Export_Images_boo then
           begin
// when exporting images, update image each output tick
// Ticks are counted in Update_Image and written when reached ExportRate
             Update_Image;
           end;
           Export_Images_boo:= false;
        end;

//        if Form1.CheckBox2.Checked then  Update_Image;


      // keep functional interface at least once in second
          if SecondOf(time - time_save) >=1  then
            begin
            // update image only if box2 checked and no export
             if Form1.CheckBox2.Checked then
               if not Export_Images_boo then
                 Update_Image;
             Application.ProcessMessages;
             time_save:= time;
            end;
       end;


  // check trends
//   Check_trends_boo:= false;
//   inc(iTicks_test_trends);
//  if SimOutputTick_counter = NTicks_test_trends then // output tick counter   =10
//    begin
//      Check_trends_boo:= true;
//      iTicks_test_trends:=0;
//    end;

  until (SimTime >= SimTotalDuration_ms) or (Stop_simulations>0);

end; // proc


procedure TForm1.Button11Click(Sender: TObject);
begin
// stop simulations;
Stop_simulations:=1;
  Button27.Enabled:= true; //  continue
     Button11.Enabled:= false; //  stop

end;




procedure TForm1.Button13Click(Sender: TObject);
begin
// copy histo EMF to clipboard
   Chart1.CopyToClipboardMetafile(True);
end;




////////////////////////
procedure TForm1.Button16Click(Sender: TObject);
begin
    fImage.Visible:= true;
    fImage.BringToFront;
end;


procedure TForm1.Button17Click(Sender: TObject); // save text in memo4
var s :string;// F: TextFile;
begin
s:=ExportDirStr+'CL.txt';
 memo4.Lines.SaveToFile(s)
end;

procedure TForm1.Button18Click(Sender: TObject);
begin
 fParams.Visible:=true;
 fParams.BringToFront;
end;



// proc

procedure TForm1.Button1Click(Sender: TObject); // run
begin
  Form1.Button1.Enabled:= false;
  Button33.Enabled:= true; //  terminate
  Button11.Enabled:= true; //  stop
  Button32.Enabled:= true; //  re-run
  Button6.Enabled:= false; //  preview


  Model_Run;
// do after finish:
  if CheckBox6.Checked then // finish-save-exit
  begin
    Button28.Click; // save
    Button10.Click; // exit
  end;

end;


procedure TForm1.Button2Click(Sender: TObject);
begin
    Fplot.Visible:=true;
    Fplot.BringToFront;
end;



procedure TForm1.Button31Click(Sender: TObject);
begin
  Repultion_Stop_bo:= true;
end;



procedure TForm1.Button32Click(Sender: TObject);
begin
   Stop_simulations:=3; // re-run
  Button33.Enabled:= true; //  terminate
  Button11.Enabled:= true; //  stop
  Button27.Enabled:= false; //  continue
    Button6.Enabled:= false; //  preview

   model_setup;
   model_run;
end;

procedure TForm1.Button33Click(Sender: TObject);
begin
  Stop_simulations:=2; // terminate
  Button33.Enabled:= false; //  terminate
  Button11.Enabled:= false; //  stop
  Button27.Enabled:= false; //  continue
  Button6.Enabled:= true; //  preview


end;

procedure TForm1.Button34Click(Sender: TObject);
begin
// create subfolder
Set_output_directory;
end;

procedure TForm1.Button3Click(Sender: TObject);
begin
 fImage2.Visible:= true;
 fImage2.BringToFront;
end;




procedure TForm1.Button4Click(Sender: TObject);
begin
 fLoop.Visible:= true;
 fLoop.BringToFront;

end;

procedure TForm1.Button6Click(Sender: TObject); // model setup
begin
  Model_setup;
  Form1.Button1.Enabled:= true;  // allow model to run
  Button32.Enabled:= false; //  re-run
  Button33.Enabled:= false; //  terminate
  Button11.Enabled:= false; //  stop
  Button27.Enabled:= false; //  continue
  Form1.Label1.Caption:= 'SimTime=0';


// Button25.Click;
//  Button24.Click;
end;

  // Save model
procedure TForm1.Button7Click(Sender: TObject);
var s: string;
begin
 if nCRUs=0 then exit; //the CRUs are not created yet
  s:=Form1.Edit4.Text+'.txt';
  savemodel(ExportDirStr+s);
end;


// read model
procedure TForm1.Button8Click(Sender: TObject);
begin
  // the CRU model must be loaded on a CRU network with the same parameters
  if nCRUs=0 then exit; //the CRUs are not created yet
    readmodel;
end;

// nearest neighbor
procedure TForm1.Button9Click(Sender: TObject);
begin
  Make_NND_histogram;
  //  Form1.Series1.addXY(i*bin,NNDhist[i]);
end;




procedure TForm1.FormCreate(Sender: TObject);
begin
 nCRUs:=0;
 arCRU_fire_event:=nil;
end;





////////////////////////////////////////////////////////////////

procedure TForm1.Button23Click(Sender: TObject); // repulsion simulation
var
repul_strength: double;
Friction,
Integration_dist: double;
i: integer;
Nticks, ticki:integer;
//dt: double;
Fname1: string;
save_boo: boolean;



procedure find_repulsion_force;
var NVoxels1, NRyRi, NRyRii, i, ii: integer;
dist1, dist2, dist3, distX, distY: double;
F, Fx, Fy, distance, x_test, y_test: double;
begin
// repulsion
  for i := 0 to High(ArCRU) do  // find force for each CRU
  begin
      ArCRU[i].ForceX:=0;
      ArCRU[i].ForceY:=0;
      x_test:= ArCRU[i].x_exact;
      y_test:= ArCRU[i].y_exact;
      NRyRi:= ArCRU[i].NRyR; // 16*ArCRU[i].NVoxels;
     // NRyRi:= ArCRU[i].NRyR;


     for ii := 0 to High(ArCRU) do // with respect to all other CRUs
     with ArCRU[ii] do
     if ii <> i then
       begin

       // finding distance along x
       dist1:= -(x_exact-x_test); // distance directly
       dist2:= x_test+xGridLen-x_exact; // distance going around the torus right
       dist3:= -(x_exact+xGridLen-x_test); // distance going around the torus left
       if abs(dist3)<abs(dist2) then dist2:= dist3;
       if abs(dist1) < abs(dist2) then distX:=dist1 else  distX:=dist2;

       // finding distance along y
       dist1:= -(y_exact-y_test);
       dist2:= y_test+yGridLen-y_exact;
       dist3:= - (y_exact+yGridLen-y_test);
       if abs(dist3)<abs(dist2) then dist2:= dist3;
       if abs(dist1) < abs(dist2) then distY:=dist1 else  distY:=dist2;

        if not ((DistX=0) and  (DistY=0)) then // if not the same voxel
        begin
            distance:= sqrt(sqr(DistX)+sqr(DistY)); // find the distance in 2D
           if (distance <Integration_dist) then
         begin
            NRyRii:= ArCRU[ii].NRyR; //16*ArCRU[i].NVoxels;
            F:= repul_strength*NRyRi*NRyRii/(sqr(distance));  // find force
//            F:= repul_strength*NRyRi*NRyR/distance;  // find force
            Fx:= F*distX/ distance; // find x projection of force
            Fy:= F*distY/ distance; // find y projection of force
            ArCRU[i].ForceX:= ArCRU[i].ForceX + Fx; // integrate force in x
            ArCRU[i].ForceY:= ArCRU[i].ForceY + Fy;  // integrate force in y
          end;
        end
        else
        begin
//            ArCRU[i].Fused:= true;
//            ArCRU[ii].Fused:= true;
//           ye:=ye+0.1;
//           xe:=xe+0.1;
//Form1.memo3.Lines.Add('CRU#'+IntToStr(i)+':'+IntToStr(NRyRi)+' x'+ FloatToStrF(ArCRU[i].xe,ffgeneral, 8, 8)+' y'+ FloatToStrF(ArCRU[i].ye,ffgeneral, 8, 8));
//Form1.memo3.Lines.Add('CRU#'+IntToStr(ii)+':'+IntToStr(NRyR)+' x'+ FloatToStrF(ArCRU[ii].xe,ffgeneral, 8, 8)+' y'+ FloatToStrF(ArCRU[ii].ye,ffgeneral, 8, 8));
//          Form1.memo3.Lines.Add('');
        end;

          // find fource only for close neighbours for compute speed
       end; // for CRUii
  end; // for i, with
end;


procedure find_distance_travel_dt;
var NRyRi, voxeli, dx, dy, xini, yini, i : integer;
distX, distY: double;



begin

  for i := 0 to High(ArCRU) do // for each CRU
  with ArCRU[i] do
  begin
      NRyRi:= ArCRU[i].NRyR; // 16*ArCRU[i].NVoxels;
      xini:= x_CM;
      dx2dt:= (ForceX - Friction*dxdt)/nRyRi;
    // D = v*t + 1/2*a*t^2
      distX:= dxdt*dt+0.5*dx2dt*dt*dt;
      x_exact:= x_exact+distX;
// getting x corrdinate in the grid in units by truncation of the exact coordinate
      x_CM:=trunc(x_exact);
      dx:= x_CM-xini;
      indexCircling(xGridLen,x_CM);
          x_exact:= x_CM+frac(x_exact); // getting the exact coordinate after circling
      dxdt:= dxdt + dx2dt*dt;
         if dx<>0 then
        begin
         for voxeli := 0 to NVoxels -1 do
         with Voxels[voxeli] do
              begin
               xv:=xv+dx;
              IndexCircling(xGridLen,xv);
              end;
        end;

//   same for y
      yini:=y_CM;
      dy2dt:= (ForceY - Friction*dydt)/nRyRi;
      distY:= dydt*dt+0.5*dy2dt*dt*dt;
      y_exact:= y_exact+distY;
      y_CM:=trunc(y_exact);
      dy:= y_CM-yini;
        IndexCircling(yGridLen,y_CM);
        y_exact:= y_CM+frac(y_exact);
      dydt:= dydt + dy2dt*dt;
         if dy<>0 then
        begin
         for voxeli := 0 to NVoxels -1 do
         with Voxels[voxeli] do
              begin
               yv:=yv+dy;
              IndexCircling(yGridLen,yv);
              end;
        end;

  end;  // for i, with CRU
end;


begin    // MAIN PROCEDURE
 Memo3.Clear;
 if nCRUs=0 then exit; //the CRUs are not created yet

 save_boo:= fImage.checkbox3.Checked;
 fImage.checkbox3.Checked:= false;

// read parameters from interface
  repul_strength:= StrToFloat(edit13.Text);  // 0.08
  Nticks:= StrToInt(edit25.text);            // 100
  Friction:=strtofloat(Form1.Edit28.Text);   // 10
  Integration_dist:= strtofloat(Form1.Edit29.Text); // 50
//  dt:= 1; // strtofloat(Form1.Edit30.Text); // 1

  dt:= StrToFloat(Form1.Edit12.Text); // 1

  Repultion_Stop_bo:= false;

// prepare plots
  Series2.Clear;  // mean

//if checkbox5.Checked then // prepare record each image and distribution:
//   begin
//   end;

// set exact cooordinates and 0 velocity and acceleration at t=0 for each CRU
  for i := 0 to High(ArCRU) do
  with ArCRU[i] do
  begin
// xe is the exact x coordinate, x is coordinate in grid units that (120 nm/unit)
     x_exact:= x_CM;
// ye is the exact y coordinate, y is coordinate in grid units (120 nm/unit)
     y_exact:= y_CM;
     dxdt:= 0; // velocity in x direction
     dydt:=0; // velocity in y direction
     dx2dt:= 0; // acceleration in x direction
     dy2dt:=0; // acceleration in y direction
  end;

 Memo4.Clear;
 Memo4.Lines.Add('step'+#9+'mean NDD'+#9+'NDD SD');

  ticki:=0;  // set tick to 0
  repeat

   Update_Image;
   Application.ProcessMessages;  // wait until all done
   Form1.Label34.Caption:= 'Step#'+intToStr(ticki); // report the tick number


//make histogram
      Make_NND_histogram; // calculate NDD histogram
//      Form1.Chart1.Title.Caption:= 'Step #'+ IntToStr(ticki)+Form1.Chart1.Title.Caption;
//    make plot of mean NDD vs step
      Series2.AddXY(ticki, StrToFloat(edit8.text));
//    make plot of SD NDD vs step

   Memo4.Lines.Add(IntToStr(ticki) +#9+edit8.text+#9+edit9.text);



    if checkbox5.Checked then // record each image and distribution:
     begin
     // save model and CRU locations
       Fname1:=  intToStr(ticki);
       savemodel(ExportDirStr + Fname1+'.txt');
  //     SaveBitmap1(dir1+ Fname1+ '.bmp');

   // make movie form and save
     end;


  // do reulsion
    find_repulsion_force;
    find_distance_travel_dt;
  inc(ticki);
    until (ticki=Nticks+1) or Repultion_Stop_bo;

   fImage.checkbox3.Checked:= save_boo;

end;  // proc







/////////////////////////////////////////////
procedure TForm1.Button26Click(Sender: TObject); // data analysis (CL)
var arX1, arY1: array of double;
Vm_index, N, i: integer;
x, y: double;
s: string;
BeginAnalysis: double;
CL_data: array of double;
CL_data_count: integer;
Mean1, SD1: double;

Label Next1;

begin
// find peaks
// procedure FindPeaks(Peak_detect, NoiseMs:double; var arX, arY: array of double);

if ItemsOutCount1 = 0 then exit; // no plot
BeginAnalysis:= StrToFloat(edit32.Text);

// find the first checked plot
  for I := 1 to ItemsOutCount1 do
    if PNam[i].PCheck.Checked then
    begin
     Vm_index:=i;
     goto Next1;
    end;
exit;// no pot is checked
Next1:

Series2.Clear;
Chart1.BottomAxis.Automatic:= true;

    N:= FLS[Vm_index].Count;
setlength(arX1,N);
setlength(arY1,N);

  for I := 0 to N-1  do
  begin
    arX1[i]:= FLS[Vm_index].XValue[i];
    arY1[i]:= FLS[Vm_index].YValue[i];
  end;

FindPeaks(0, 20, arX1, arY1);
arX1:= nil;
arY1:= nil;
memo4.Clear;

CL_data:= nil;
CL_data_count:= 0;

for I := 0 to CycleCount-1  do
if Cycle[i].Complete then
  begin
  x:=Cycle[i].TMaxV1;
  y:= Cycle[i].CL;
  memo4.Lines.Add(FloatToStrF(x, FFgeneral, 8, 8)+#9+FloatToStrF(y, FFgeneral, 8, 8));
  Series2.AddXY(x,y);
  if Cycle[i].TMaxV1>= BeginAnalysis then
     begin
        inc(CL_data_count);
        setLength(CL_data,CL_data_count);
        CL_data[CL_data_count-1]:= y;
     end;
  end;

  if CL_data_count >1 then
  begin
    MeanAndStdDev(CL_data, mean1, SD1);
    edit35.Text:= FloatToStrF(mean1, ffgeneral, 8, 8); // mean CL
    edit36.Text:= FloatToStrF(SD1, ffgeneral, 8, 8); // SD of CL
  end
  else
  begin
    edit35.Text:= 'No data';
  end;

  CL_data:= nil;
//memo5.Clear;


end; // proc



/////////////////////////////

procedure TForm1.Button28Click(Sender: TObject);  // make and save report
var s, s_add, model_str_save: string;
Fparam_vis_boo_save: boolean;
//i: integer;
begin

  s_add:=  '_'+RunName;
  if Pos('\',  RunName) <>0 then   s_add:= '_'+ CharStr('\', s_add, 2);


 if nCRUs=0 then exit; //the CRUs are not created yet

//Button9.Click; // calculate NDD histogram
Make_NND_histogram;
// save image
Chart1.TeeCreateBitmap.SaveToFile(ExportDirStr+'NDD_histogram'+s_add+'.bmp');  // save to file
Application.ProcessMessages;

// save model
model_str_save:= edit4.text;
edit4.text:=  'model_CRU_distribution';
Button7.Click; // save model
edit4.text:=  model_str_save;


// SAVE ALL PLOTS
// mark all plots
fPlot.Button9.Click;
// plot all
fPlot.Plot1.Click;
// do save data, text
WriteFvsTtoASCIIfiles; // export full x range
// do save image  of all plots
Fplot.EasyChart.TeeCreateBitmap.SaveToFile(ExportDirStr+'ALL_plots'+s_add+'.bmp');

// SAVE CRU image
Bitmap1.SaveToFile(ExportDirStr+'CRUs'+s_add+'.bmp');

// SAVE image of parameter form
 Fparam_vis_boo_save:=  fParams.Visible;
 fParams.Visible:=true;
 fParams.BringToFront;
Application.ProcessMessages;
fParams.GetFormImage.SaveToFile(ExportDirStr+'Parameters'+s_add+'.bmp');
Application.ProcessMessages;
fParams.Visible:= Fparam_vis_boo_save; // return param form where it was
// save parameters, text
fParams.Memo4.Lines.SaveToFile(ExportDirStr+'Memo1'+s_add+'.txt');

// save RyR distribution in original dSTORM data, text
Memo1.Lines.SaveToFile(ExportDirStr+'Distr_RyR_Data'+s_add+'.txt');

// save RyR distribution in the model, text
Memo3.Lines.SaveToFile(ExportDirStr+'Distr_RyR_model'+s_add+'.txt');

// Calculate and SAVE CL
Button26.Click; // calculate CL (intervalogram)
Application.ProcessMessages;

// save CL image of intervalogram
Chart2.TeeCreateBitmap.SaveToFile(ExportDirStr+'CL'+s_add+'.bmp');  // save to file

// save CL data, text
// save results of CL analysis
memo4.Lines.Add('');
memo4.Lines.Add('Analaysis for t>'+ edit32.Text+' ms');
memo4.Lines.Add('CL Mean, ms = '+ edit35.Text);
memo4.Lines.Add('CL SD, ms = '+ edit36.Text);
Memo4.Lines.Add('NDD histogram mean = '+ edit8.Text);
Memo4.Lines.Add('NDD histogram SD = '+ edit9.Text);
// report data in one line ready for excel import
s:='Results:'+#9;
s:= s+  edit35.Text +#9;
s:= s+  edit36.Text +#9;
s:= s+  edit8.Text +#9;
s:= s+  edit9.Text;
Memo4.Lines.Add(s);
Memo4.Lines.SaveToFile(ExportDirStr+'CL(t)'+s_add+'.txt');

// SAVE IMAGE OF THE ENTIRE MODEL FORM
Form1.GetFormImage.SaveToFile(ExportDirStr+'MainForm'+s_add+'.bmp');  // save to file

// Save CRU firing statistics
Form1.Button19.Click;
end;



procedure TForm1.Button27Click(Sender: TObject);
begin
 Stop_simulations:=1;// stop
   Button27.Enabled:= false; //  stop
   Button11.Enabled:= true; //  continue
 model_run;

end;



Procedure FreeMemory1;
begin
 Stop_simulations:=2; // terminate
 Sleep(100);
// CRU network
 if ArCRU<>nil then ArCRU:=nil;
// Image
 Free_Memory_image;
 CRUSizeDistr:=nil;
 CRUSizeDistrRead:= nil;
 arCRU_fire_event:= nil;
end;



//procedure FreeMemory and halt
procedure TForm1.Button10Click(Sender: TObject); // halt program
begin
 FreeMemory1;
// Form1.Close;
 Application.Terminate;
// halt;
end;


procedure TForm1.FormDestroy(Sender: TObject);
begin
 FreeMemory1;
end;


procedure TForm1.Button19Click(Sender: TObject); // Save all CRU firing statistics
var s, s_add: string;
F: textFile;
//TotalCount,
//Vmi, RyRi: integer;
eventi: integer;
begin
  s_add:=  '_'+RunName;
  if Pos('\',  RunName) <>0 then   s_add:= '_'+ CharStr('\', s_add, 2);

 if arCRU_fire_event=nil then exit; //no stattistics collected

     s:= ExportDirStr+'RyRs_cluster_fire_statistics'+s_add+'.txt';
     AssignFile(F,s);
     rewrite(F);
 for eventi := 0 to CRU_fire_event_number-1 do
 with arCRU_fire_event[eventi] do
 begin
   Writeln(F,
   IntToStr(NRyR_fire)+#9+
   IntToStr(round(Vm_fire))+#9+
   IntToStr(CRUi_fire)+#9+
   FloatToStrF(SimTime_fire,ffGeneral,8,8));
 end;
     CloseFile(F);
end;// proc




procedure TForm1.Button15Click(Sender: TObject); // save one histo of CRU firing stat
var RyRi1, RyRi2, RyRi:integer;
Vm1, Vm2, VMi: integer;
CRUi:integer;
var s, s_add: string;
F: textFile;

begin
    if arCRU_fire_event = nil then exit; // no statistic, the exit
// interface
   RyRi1:= StrToInt(Form1.edit14.Text);
   RyRi2:= StrToInt(Form1.edit15.Text);
   Vm1:=StrToInt(Form1.edit16.Text);
   Vm2:=StrToInt(Form1.edit17.Text);

// do save to file
    s_add:=  '_'+RunName;
    if Pos('\',  RunName) <>0 then   s_add:= '_'+ CharStr('\', s_add, 2);
    s:= ExportDirStr+IntToStr(RyRi1)+'_to_'+ IntToStr(RyRi2)+'_RyRs_cluster_fire_statistics'+s_add+'.txt';
     AssignFile(F,s);
     rewrite(F);
    for Vmi := Vm1 to Vm2 do  Writeln(F,intToStr(Vmi),#9,Histo_sum[Vmi]);
    CloseFile(F);
end;

/////////////////////

procedure TForm1.Button20Click(Sender: TObject);  // read CRU firing statistics
var Fn, s, s1, s2: string;
F: textfile;
//MaxRyRNcluster_test,
Vmi, y, RyRi, NRyR_i, i: integer;
NRyR_fire_test: integer;

begin
  OpenDialog1.Filter:=
   'Text and Excel files (*.txt;*.csv)|*.txt;*.csv';

  if OpenDialog1.Execute then
 begin

// reserve and zero array
     arCRU_fire_event:= nil;
     CRU_fire_event_number:=0;

     MinRyRNcluster:=MaxInt;
     MaxRyRNcluster:=-MaxInt;

      Fn:=OpenDialog1.FileName;
      AssignFile(F,Fn);
      Reset(F);
        While not eof(F) do
    begin
      readln(F,s);
      if s<>'' then
       if TryStrToInt(TabStr(s,1),NRyR_fire_test) then
        begin
          inc(CRU_fire_event_number);
          setlength(arCRU_fire_event,CRU_fire_event_number);
          with arCRU_fire_event[CRU_fire_event_number-1] do
           begin
             NRyR_fire:= NRyR_fire_test;
             Vm_Fire:= StrToInt(TabStr(s,2));
             CRUi_fire:= StrToInt(TabStr(s,3));
             SimTime_fire:=StrToFloat(TabStr(s,4));
             if MinRyRNcluster>NRyR_fire then MinRyRNcluster:= NRyR_fire;
             if MaxRyRNcluster<NRyR_fire then MaxRyRNcluster:= NRyR_fire;
           end;


        end;
    end; // while

    CloseFile(F);
 end;// if


end;


procedure TForm1.Button21Click(Sender: TObject);
begin
// repaint
Show_CRUs_close_to_big_neihgbors:= true;
Update_image;
end;







procedure TForm1.Button14Click(Sender: TObject);
// show CRU fire statistics
var Y, RyRi1, RyRi2, RyRi:integer;
Vm1, Vm2, VMi: integer;
CRUi:integer;
var s, s_add: string;
F: textFile;
eventi: integer;
Only_for_checked_CRUs: boolean;

begin
if arCRU_fire_event = nil then exit; // no data

// interface
   Only_for_checked_CRUs:=  checkbox9.Checked;

// read and check if indeed integer type in the text box
    if not TryStrToInt(Form1.edit14.Text,RyRi1) then exit;
    if Form1.edit15.Text='max' then RyRi2:=MaxRyRNcluster else
    if not TryStrToInt(Form1.edit15.Text, RyRi2) then exit;
    if not TryStrToInt(Form1.edit16.Text, Vm1) then exit;
    if not TryStrToInt(Form1.edit17.Text, Vm2) then exit;

// read time range
    if not TryStrToFloat(Form1.edit18.Text, TimeBeginCRUAnalysis) then exit;


// check ranges
    if (Vm1<-100) or (Vm1>100) then exit;
    if (Vm2<-100) or (Vm2>100) then exit;
    if Vm1>Vm2 then exit;

    if (RyRi1<MinRyRNcluster) or (RyRi1>MaxRyRNcluster) then exit;
    if (RyRi2<MinRyRNcluster) or (RyRi2>MaxRyRNcluster) then exit;
    if RyRi1 > RyRi2 then exit;

//   RyRi1:= StrToInt(Form1.edit14.Text);
//   RyRi2:= StrToInt(Form1.edit15.Text);
//   Vm1:=StrToInt(Form1.edit16.Text);
//   Vm2:=StrToInt(Form1.edit17.Text);

// zero counter
  for Vmi := Vm1 to Vm2 do Histo_sum[Vmi]:=0;

// make histogram
  for eventi := 0 to CRU_fire_event_number-1 do
  with arCRU_fire_event[eventi] do
  begin
      if (not Only_for_checked_CRUs) or (Only_for_checked_CRUs and ArCRU[CRUi_fire].labeled) then
          if (NRyR_fire >= RyRi1) and (NRyR_fire <= RyRi2)  then
      begin
         if SimTime_fire >= TimeBeginCRUAnalysis then // start analysis after reaching steady-state
         inc(Histo_sum[round(Vm_fire)]);
      end;
  end;


//  Plot histogram
   Form1.Series1.clear;
   if Form1.CheckBox11.checked then
   Form1.Chart1.leftAxis.Automatic:= true;

   Form1.Chart1.BottomAxis.Automatic:= false;
   Form1.Chart1.BottomAxis.Maximum:= Vm2;
   Form1.Chart1.BottomAxis.Minimum:= Vm1;

for Vmi := Vm1 to Vm2 do
  Form1.Series1.addXY(Vmi,Histo_sum[Vmi]);
end;
      /////////////////////////////////////////////


procedure TForm1.Button22Click(Sender: TObject); // find CRUs with big neighbors
var i, ii, NRyRi, NRyRii : integer;
NRyRbig1,NRyRbig2: integer;
distance, x_test, y_test: double;
Integration_dist_um, Integration_dist_voxels,
distY, distX, dist1, dist2, dist3: double;
RyRi1, RyRi2: integer;
CountTotal,CountClose: integer;

begin

CountTotal:=0;
CountClose:=0;

// interface
    if not TryStrToInt(Form1.edit19.Text,NRyRbig1) then exit;
    if Form1.edit20.Text='max' then NRyRbig2:=MaxRyRNcluster else
    if not TryStrToInt(Form1.edit20.Text,NRyRbig2) then exit;
    Integration_dist_um:= StrToFloat(edit21.Text);
    Integration_dist_voxels:= Integration_dist_um/GridSz_mkm;

    if not TryStrToInt(Form1.edit14.Text,RyRi1) then exit;
    if not TryStrToInt(Form1.edit15.Text, RyRi2) then exit;


// set exact centers
  for i := 0 to High(ArCRU) do
  with ArCRU[i] do
  begin
// xe is the exact x coordinate, x is coordinate in grid units that (120 nm/unit)
     x_exact:= x_CM;
// ye is the exact y coordinate, y is coordinate in grid units (120 nm/unit)
     y_exact:= y_CM;
  end;


// find
 for i := 0 to High(ArCRU) do  // find force for each CRU
  begin
   ArCRU[i].labeled:= false;
   NRyRi:= ArCRU[i].NRyR;
  if (NRyRi>=RyRi1) and (NRyRi<=RyRi2) then
   begin
      inc(CountTotal);
      x_test:= ArCRU[i].x_exact;
      y_test:= ArCRU[i].y_exact;
     for ii := 0 to High(ArCRU) do // with respect to all other CRUs
      with ArCRU[ii] do
          if ii <> i then
       begin
       // finding distance along x
       dist1:= -(x_exact-x_test); // distance directly
       dist2:= x_test+xGridLen-x_exact; // distance going around the torus right
       dist3:= -(x_exact+xGridLen-x_test); // distance going around the torus left
       if abs(dist3)<abs(dist2) then dist2:= dist3;
       if abs(dist1) < abs(dist2) then distX:=dist1 else  distX:=dist2;

       // finding distance along y
       dist1:= -(y_exact-y_test);
       dist2:= y_test+yGridLen-y_exact;
       dist3:= - (y_exact+yGridLen-y_test);
       if abs(dist3)<abs(dist2) then dist2:= dist3;
       if abs(dist1) < abs(dist2) then distY:=dist1 else  distY:=dist2;

       if not ArCRU[i].labeled then
        if not ((DistX=0) and  (DistY=0)) then // if not the same voxel
        begin
            distance:= sqrt(sqr(DistX)+sqr(DistY)); // find the distance in 2D
           if (distance <Integration_dist_voxels) then
         begin
            NRyRii:= ArCRU[ii].NRyR;
            if (NRyRii>= NRyRbig1) and (NRyRii<= NRyRbig2) then
             begin
               ArCRU[i].labeled:= true;
               inc(CountClose);
             end;
          end;
        end // not the same voxel
      end; // for ii
     end; //if size ok
   end; // for i

   edit23.Text:= IntToStr(CountTotal);
   edit24.Text:= IntToStr(CountClose);
   edit26.Text:= FloatToStrF(100*CountClose/CountTotal, ffgeneral, 8, 8);


end; // proc

end.

