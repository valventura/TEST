unit uCheck;

interface

uses
System.SysUtils,
System.UITypes,
Vcl.Dialogs,
//VCLTee.Chart,
//VCLTee.Series,
Math,
  uPlot2,
  uImage,
  myMath,
  uParams,
Parameters;




Procedure WriteParams;
function  Get_N_CRUfire:integer;
function  Get_average_fCa:double;
procedure readmodel;
function AverageAr(ar:Ar2Dtype):double;
function  Get_Av_JSR:double;
function  Get_Av_Ispark:double;
function  Get_Av_fCQ:double;
procedure Set_plots;
Procedure Update_Plots;
procedure Make_NND_histogram;
procedure savemodel(DirAndFnameStr: string);


// real time analysis



implementation
uses
uSANCmodel;




procedure Set_plots;
begin
  ChartClean;
if Plot_only_Ispark_boo then
begin
 AddNewName('1CRU_Ispark');
 AddNewName('1CRU_jSR');
 AddNewName('1SubCyt');
// AddNewName('1Iryr');
 AddNewName('1activation');
 AddNewName('1inactivation');

 exit;
end;

AddNewName('Vm');

AddNewName('Av_sub');
AddNewName('Av_sub_fCM');
AddNewName('Av_Ring_Cyt');
AddNewName('Av_Ring_FSR');
AddNewName('Av_Ring_fCM');
AddNewName('Av_jSR');
AddNewName('Av_Ispark');
AddNewName('Av_fCa%');
AddNewName('Av_fCQ');

AddNewName('Core_Cyt');
AddNewName('Core_FSR');
AddNewName('Core_fCM');



AddNewName('INCX');
AddNewName('ICaL13');
AddNewName('ICaL12');
AddNewName('ICaL');

AddNewName('I_f');
AddNewName('IKr');
AddNewName('ICaT');
AddNewName('IKs');
AddNewName('INaK');
AddNewName('Ito_sus');
AddNewName('IbCa');

AddNewName('N_CRUfire');
AddNewName('1CRU_Ispark');
AddNewName('1CRU_jSR');
AddNewName('1RingFSR');
AddNewName('1RingCyt');
AddNewName('1SubCyt');
AddNewName('gCaL+gCaL_ramp');
AddNewName('zN_RyRfire');

//AddNewName('1Iryr');

//AddNewName('1CRU_ICaL');
//AddNewName('1CRU_fCa%');

end;




function  Get_Av_fCQ:double;
 var CRUi: integer;
 sum1: double;
begin
 sum1:=0;
  for CRUi:=0 to  nCRUs -1 do sum1:=sum1 +ArCRU[CRUi].fCQ;
  Result := sum1/nCRUs;
end;// proc


function  Get_Av_Ispark:double;
 var CRUi: integer;
 sum1: double;
begin
 sum1:=0;
  for CRUi:=0 to  nCRUs -1 do sum1:=sum1 +ArCRU[CRUi].Ispark;
  Result := sum1/nCRUs;
end;// proc


function  Get_Av_JSR:double;
 var CRUi: integer;
 sum1: double;
begin
 sum1:=0;
  for CRUi:=0 to  nCRUs -1 do sum1:=sum1 +ArCRU[CRUi].CajSR1;
  Result := sum1/nCRUs;
end;// proc


function AverageAr(ar:Ar2Dtype):double;
var sum1:double;
var yi:integer;
begin
 sum1:=0;
  for yi:=0 to High(Ar) do sum1 := sum1 + sum(ar[yi]);
  AverageAr:= sum1/((High(Ar[0])+1)*(High(Ar)+1));
end;



 //output
function  Get_N_CRUfire:integer;
 var CRUi: integer;
 N: integer;
begin
 N:=0;
  for CRUi:=0 to  nCRUs -1 do if ArCRU[CRUi].Open then inc(N);
  Result := N;
end;// proc



function  Get_N_RyRfire:integer;
 var CRUi: integer;
 N: integer;
begin
 N:=0;
  for CRUi:=0 to  nCRUs -1 do if ArCRU[CRUi].Open then N:= N+ArCRU[CRUi].NRyR;
  Result := N;
end;// proc


function  Get_average_fCa:double;
 var CRUi: integer;
 sum1: double;
begin
 sum1:=0;
  for CRUi:=0 to  nCRUs -1 do   sum1:= sum1 + ArCRU[CRUi].fCa;
  Result := sum1/nCRUs;
end;// proc



Procedure Update_Plots;
var s: string;
begin
        // Plots
      s:=FloatToStrF(SimTime, FFgeneral, 8, 8);
      Form1.Label1.Caption:= 'SimTime='+s;
ItemsOutCount1:=0;
  if Plot_only_Ispark_boo then
  begin
      inc(ItemsOutCount1); Add1XYToPlot(SimTime,ArCRU[CRUi_test].Ispark);//('1CRU_Ispark');
      inc(ItemsOutCount1); Add1XYToPlot(SimTime,1000*ArCRU[CRUi_test].CajSR1);// ('1CRU_jSR');
      inc(ItemsOutCount1); Add1XYToPlot(SimTime,1000*ArSubCyt[y_test_sub,x_test_sub]);
//      inc(ItemsOutCount1); Add1XYToPlot(SimTime,I_one_RyR_in_CRUtest);
      inc(ItemsOutCount1); Add1XYToPlot(SimTime,ArCRU[CRUi_test].activation);
      inc(ItemsOutCount1); Add1XYToPlot(SimTime,ArCRU[CRUi_test].inactivation);
    exit;
  end;

    inc(ItemsOutCount1); Add1XYToPlot(SimTime,Vm);// ('Vm'); // OK
    inc(ItemsOutCount1); Add1XYToPlot(SimTime,1000*AverageAr(ArSubCyt));//('Av_sub');
    inc(ItemsOutCount1); Add1XYToPlot(SimTime,AverageAr(ArSubfCM));//('Av_sub_fCM');
    inc(ItemsOutCount1); Add1XYToPlot(SimTime,1000*AverageAr(ArRingCyt));// ('Av_Ring_Cyt');
    inc(ItemsOutCount1); Add1XYToPlot(SimTime,1000*AverageAr(ArRingFSR));//('Av_Ring_FSR');
    inc(ItemsOutCount1); Add1XYToPlot(SimTime,1000*AverageAr(ArRingfCM));//('Av_Ring_fCM');
    inc(ItemsOutCount1); Add1XYToPlot(SimTime,1000*Get_Av_JSR);//('Av_jSR');
    inc(ItemsOutCount1); Add1XYToPlot(SimTime,Get_Av_Ispark); //('Av_Ispark');
    inc(ItemsOutCount1); Add1XYToPlot(SimTime,100*Get_average_fCa);//('Av_fCa%');   // OK
    inc(ItemsOutCount1); Add1XYToPlot(SimTime,Get_Av_fCQ);//('Av_fCQ');

    inc(ItemsOutCount1); Add1XYToPlot(SimTime,1000*CoreCyt);//('Core_Cyt');
    inc(ItemsOutCount1); Add1XYToPlot(SimTime,1000*CoreFSR);//('Core_FSR');
    inc(ItemsOutCount1); Add1XYToPlot(SimTime,CorefCM);//('Core_fCM');

    //!!!
    inc(ItemsOutCount1); Add1XYToPlot(SimTime,INCX);// ('INCX');

// !!!
    inc(ItemsOutCount1); Add1XYToPlot(SimTime,ICaL13);// ('ICaL');  // Ok
    inc(ItemsOutCount1); Add1XYToPlot(SimTime,ICaL12);// ('ICaL');  // Ok
    inc(ItemsOutCount1); Add1XYToPlot(SimTime,ICaL);// ('ICaL');  // Ok


    inc(ItemsOutCount1); Add1XYToPlot(SimTime,I_f);//('If');
    inc(ItemsOutCount1); Add1XYToPlot(SimTime,IKr);//('IKr');
    inc(ItemsOutCount1); Add1XYToPlot(SimTime,ICaT);//('ICaT');
    inc(ItemsOutCount1); Add1XYToPlot(SimTime,IKs);//('IKs');
    inc(ItemsOutCount1); Add1XYToPlot(SimTime,INaK);//('INaK');
    inc(ItemsOutCount1); Add1XYToPlot(SimTime,Ito+Isus);//('Ito_sus');
    inc(ItemsOutCount1); Add1XYToPlot(SimTime,IbCa);//('IbCa');

    inc(ItemsOutCount1); Add1XYToPlot(SimTime,Get_N_CRUfire);//('N_CRUfire');// Ok
    inc(ItemsOutCount1); Add1XYToPlot(SimTime,ArCRU[CRUi_test].Ispark);//('1CRU_Ispark');
    inc(ItemsOutCount1); Add1XYToPlot(SimTime,1000*ArCRU[CRUi_test].CajSR1);// ('1CRU_jSR');
    inc(ItemsOutCount1); Add1XYToPlot(SimTime,1000*ArRingFSR[y_test_ring,x_test_ring]);
    inc(ItemsOutCount1); Add1XYToPlot(SimTime,1000*ArRingCyt[y_test_ring,x_test_ring]);
    inc(ItemsOutCount1); Add1XYToPlot(SimTime,1000*ArSubCyt[y_test_sub,x_test_sub]);

//    inc(ItemsOutCount1); Add1XYToPlot(SimTime,Iext);
    inc(ItemsOutCount1); Add1XYToPlot(SimTime,gCaL);
//    inc(ItemsOutCount1); Add1XYToPlot(SimTime,I_one_RyR_in_CRUtest);
    inc(ItemsOutCount1); Add1XYToPlot(SimTime,Get_N_RyRfire);//('N_CRUfire');// Ok

end;








Procedure WriteParams;
var ave1, sum1, y1,y2: double;
CRUi:integer;

begin
with fParams.Memo4.Lines do
begin
 clear;
 add('Cell Geometry:');
 add('Cm (pF) = ' + FloatToStrF(Cm,ffGeneral,7,9));
 add('L_cell (mkm) = ' + FloatToStrF(L_cell_mkm, ffGeneral,7,9));
 add('R_cell (mkm) = ' + FloatToStrF(R_cell_mkm, ffGeneral,7,9));
 add('L_cross (mkm) = ' + FloatToStrF(L_cross_mkm,ffGeneral,7,9));
 add('S_cell_mkm2 = ' + FloatToStrF(S_cell_mkm2,ffGeneral,7,9));
 add('V_cyt_part = ' + FloatToStrF(V_cyt_part, ffGeneral,8,9));
 add('V_fSR_part = ' + FloatToStrF(V_fSR_part, ffGeneral,8,9));

 add('');
  add('Cell surface grid:');
 add('Grid unit, mkm = '+ FloatToStrF(GridSz_mkm,ffGeneral,7,9));
 add('Grid length in X = ' + IntToStr(xGridLen));
 add('Grid length in Y = ' + IntToStr(yGridLen));

add('');
add('Subspace:');
 add('Num_Sub_voxels = ' + IntToStr(Num_Sub_voxels));
 add('Sub_depth_mkm = ' + FloatToStrF(Sub_depth_mkm, ffGeneral,8,9));
 add('xGridLen = ' + IntToStr(xGridLen));
 add('yGridLen = ' + IntToStr(yGridLen));

with VoxelSub do
begin
 add('Voxel dX, mkm = ' + FloatToStrF(dX_mkm, ffGeneral,9,9));
 add('Voxel dY, mkm = ' + FloatToStrF(dY_mkm, ffGeneral,9,9));
end;

add('');
add('Ring:');
add('Num_Ring_voxels = ' + IntToStr(Num_Ring_voxels));
 add('VoxelRing_depth_mkm = ' + FloatToStrF(VoxelRing_depth_mkm, ffGeneral,8,9));
with VoxelRing do
begin
 add('V1_liters = ' + FloatToStrF(V1_liters, ffGeneral,9,9));
 add('Voxel dX, mkm = ' + FloatToStrF(dX_mkm, ffGeneral,9,9));
 add('Voxel dY, mkm = ' + FloatToStrF(dY_mkm, ffGeneral,9,9));
end;
add('R_cyt_core_mkm = ' + FloatToStrF(R_core_mkm, ffGeneral,8,9));

 add('');
 add('CRU[0]:');
 CRUi:=0;
 With ArCRU[CRUi] do
 begin
 add('NRyR = ' + IntToStr(NRyR));
 add('NVoxels = ' +  IntToStr(NVoxels));
 add('JSR1_volume_liter = ' + FloatToStrF(JSR1_volume_liter,ffGeneral,7,9));
 add('FCC_FSRtoJSR1_per_1RyR = ' + FloatToStrF(FCC_FSRtoJSR1_per_1RyR,ffGeneral,7,9));
 add('Volume_ratio_jSR_to_FSR_in_VoxelRing1 = ' + FloatToStrF(Volume_ratio_jSR_to_FSR_in_VoxelRing1,ffGeneral,7,9));
 end;

  sum1:=0;
  for CRUi:=0 to  nCRUs -1 do sum1:= sum1+ ArCRU[CRUi].NRyR;
  ave1:= sum1/nCRUs;
 add('Average CRU size = ' + FloatToStrF(ave1,ffGeneral,7,9)+' RyRs');


 add('');
 add('Whole-cell volumes, in femtoliter (10^-15 liter) ');
 add('V_cell= ' + FloatToStrF(V_cell_mkm3, ffGeneral,7,9));
 add('V_sub_total = ' + FloatToStrF(V_sub_mkm3, ffGeneral,7,9));
 add('V_jSR_total = ' + FloatToStrF(V_JSR_total_mkm3, ffGeneral,7,9));
 add('V_ring_total = ' + FloatToStrF(V_ring_mkm3, ffGeneral,7,9));
 add('V_core = ' + FloatToStrF(V_core_mkm3, ffGeneral,7,9));
 add('V_ring_FSR = ' + FloatToStrF(V_ring_mkm3*V_fSR_part, ffGeneral,7,9));
 add('V_core_FSR = ' + FloatToStrF(V_core_mkm3*V_fSR_part, ffGeneral,7,9));

 add('');
 add('Local volumes, in atoliter (10^-18 liter):');
 add('1Voxel_subspace = ' + FloatToStrF(VoxelSub.V1_liters*1e18, ffGeneral,7,9));
 add('1Voxel_Ring = ' + FloatToStrF(VoxelRing.V1_liters*1e18, ffGeneral,7,9));
 add('average 1jSR = ' + FloatToStrF((V_JSR_total_mkm3/nCRUs) *1e3, ffGeneral,7,9));

// add('1Dyadic space = ' +
// FloatToStrF(Dyadic_space_voxels*VoxelSub.V1_liters*1e18, ffGeneral,7,9));

 add('');

add('TimeTick='+#9+FloatToStrF(TimeTick,ffGeneral,7,9));
// ion currents;
 add('');
 add('Ca release:');
 add('TotalNRyRs = ' + IntToStr(TotalNRyRs));
 add('TotalNCRUs  = ' + IntToStr(nCRUs));
 add('Average CRU size = ' + FloatToStrF(TotalNRyRs/nCRUs, ffgeneral, 8, 8));

  Add('MaxVoxelsN =  ' + IntToStr(MaxVoxelsN)+' MaxRyRinCRU(real) = ' + IntToStr(MaxVoxelsN*16));
  Add('MinVoxelsN =  ' + IntToStr(MinVoxelsN)+' MinRyRinCRU(real) = ' + IntToStr(MinVoxelsN*16));

 add('Iryr_at_1mM_CaJSR, pA = '+#9+FloatToStrF(Iryr_at_1mM_CaJSR,ffGeneral,7,9));
// add('Icru_at_1mM_CaJSR, pA = ' + FloatToStrF( Ispark_at_1mM_CaJSR,ffGeneral,7,9));
 add('CRU_firing_ProbConst = '+#9+FloatToStrF(CRU_ProbConst,ffGeneral,7,9));
 add('CRU_firing_ProbPower = '+#9+FloatToStrF(CRU_ProbPower,ffGeneral,7,9));
 add('CRU_firing_sensitivity, mM = '+#9+FloatToStrF(CRU_Casens,ffGeneral,7,9));
 add('CaJSR_spark_activation = '+#9+FloatToStrF(CaJSR_spark_activation,ffGeneral,7,9));
 add('Ispark_Termination ='+#9+FloatToStrF(Ispark_Termination,ffGeneral,7,9));
 add('Ispark_activation_tau_ms = '+#9+FloatToStrF(Ispark_activation_tau_ms,ffGeneral,7,9));


 add('');
 add('Membrane currents:');
add('C_pF_per_mkm2='+#9+FloatToStrF(C_pF_per_mkm2,ffGeneral,7,9));
add('gCaL'+#9+FloatToStrF(gCaL,ffGeneral,7,9));
add('Cav1.3%='+#9+fParams.Edit4.Text);
add('kNCX'+#9+FloatToStrF(kNCX,ffGeneral,7,9));
add('gKr'+#9+FloatToStrF(gKr,ffGeneral,7,9));
add('gh'+#9+FloatToStrF(gh,ffGeneral,7,9));
add('gto'+#9+FloatToStrF(gto,ffGeneral,7,9));
add('gsus'+#9+FloatToStrF(gsus,ffGeneral,7,9));
add('gCaT'+#9+FloatToStrF(gCaT,ffGeneral,7,9));
add('INaKmax'+#9+FloatToStrF(INaKmax,ffGeneral,7,9));
add('gbCa'+#9+FloatToStrF(gbCa,ffGeneral,7,9));
add('gKs'+#9+FloatToStrF(gKs,ffGeneral,7,9));
if SK_current_apply then
  add('SK current'+#9+'On'+#9+'gSK='+FloatToStrF(gSK,ffGeneral,7,9)+#9+
    'KmSK='+FloatToStrF(KmSK,ffGeneral,7,9)+#9+'nSK='+FloatToStrF(nSK,ffGeneral,7,9))
else
  add('SK current'+#9+'Off');
if SOCE_current_apply then
  add('SOCE current'+#9+'On'+#9+'gSOCE='+FloatToStrF(gSOCE,ffGeneral,7,9)+#9+
    'KdSOCE='+FloatToStrF(KdSOCE,ffGeneral,7,9))
else
  add('SOCE current'+#9+'Off');
if PIEZO_current_apply then
  add('PIEZO current'+#9+'On'+#9+'gPIEZO='+FloatToStrF(gPIEZO,ffGeneral,7,9)+#9+
    'stretch='+FloatToStrF(stretch,ffGeneral,7,9))
else
  add('PIEZO current'+#9+'Off');
if IP3R_current_apply then
  add('IP3R'+#9+'On'+#9+'IP3='+FloatToStrF(IP3,ffGeneral,7,9)+#9+
    'kIP3='+FloatToStrF(kIP3,ffGeneral,7,9)+#9+
    'AC_PKA='+BoolToStr(IP3_AC_PKA_apply,True))
else
  add('IP3R'+#9+'Off');
add('Membrane currents TUNING:');
add('KmfCa = '+#9+FloatToStrF(KmfCa  ,ffGeneral,7,9));
add('alfafCa='+#9+FloatToStrF(alfafCa   ,ffGeneral,7,9));
add('k_TauFL = '+#9+FloatToStrF(k_TauFL ,ffGeneral,7,9));
add('k_IKr_Tau = '+#9+FloatToStrF(k_IKr_Tau,ffGeneral,7,9));
add('V_Ih12 = '+#9+FloatToStrF(V_Ih12  ,ffGeneral,7,9));
 if fParams.CheckBox3.Checked then
   add('bAR stim%,ms'+#9+fParams.Edit23.Text+#9+fParams.Edit22.Text)
 else
 add('bAR stim'+#9+'No');

add('');
add('Ca diffusion, pumping, and buffering:');
add('Dcyt = '+#9+FloatToStrF(DCyt_mkm2_per_ms   ,ffGeneral,7,9));
add('DFSR = '+#9+FloatToStrF(DFSR_mkm2_per_ms   ,ffGeneral,7,9));
add('Tau_FSR_JSR_ML = '+#9+FloatToStrF(Tau_FSR_JSR_ML_model  ,ffGeneral,7,9));
add('Pup = '+#9+FloatToStrF(Pup   ,ffGeneral,7,9));
add('CQtot = '+#9+FloatToStrF(CQtot   ,ffGeneral,7,9));
add('CM_total = '+FloatToStrF(CM_total   ,ffGeneral,7,9));

add('');
   add('VoxelSub Cytosol');
    add('DeltaT='+ FloatToStrF(TimeTick, FFgeneral, 8,8));
    add('FCC_CytSubX='+ FloatToStrF(FCC_CytSubX, FFgeneral, 8,8));
    add('FCC_CytSubY='+ FloatToStrF(FCC_CytSubY, FFgeneral, 8,8));
 add('');
    add('VoxelRing Cytosol');
    add('DeltaT='+ FloatToStrF(TimeTick, FFgeneral, 8,8));
    add('FCC_CytRingX='+ FloatToStrF(FCC_CytRingX, FFgeneral, 8,8));
    add('FCC_CytRingY='+ FloatToStrF(FCC_CytRingY, FFgeneral, 8,8));
 add('');
    add('VoxelRing FSR');
    add('DeltaT='+ FloatToStrF(TimeTick*NTicks_Diffu2D_Ring_FSR, FFgeneral, 8,8));
    add('FCC_FSRRingX='+ FloatToStrF(FCC_FSRRingX, FFgeneral, 8,8));
    add('FCC_FSRRingY='+ FloatToStrF(FCC_FSRRingY, FFgeneral, 8,8));
add('');
  add('subspace - ring Cyt, v2=voxel ring');
  add('DeltaT='+ FloatToStrF(TimeTick, FFgeneral, 8,8));
  add('FCC_CytSubToRing='+ FloatToStrF(FCC_CytSubToRing, FFgeneral, 8,8));
add('');
  add('Ring and Core, v2 is the core');
  add('In cytosol');
  add('DeltaT='+ FloatToStrF(NTicks_Diffu_Ring_to_Core_Cyt*TimeTick, FFgeneral, 8,8));
  add('FCC_CytRingToCore='+ FloatToStrF(FCC_CytRingToCore, FFgeneral, 8,8));
add('');
add('In FSR');
add('DeltaT='+ FloatToStrF(NTicks_Diffu_Ring_to_Core_FSR*TimeTick, FFgeneral, 8,8));
add('FCC_FSRRingToCore='+ FloatToStrF(FCC_FSRRingToCore, FFgeneral, 8,8));
add('');
add('FSR - JSR, v2 is ring voxel');
add('DeltaT='+ FloatToStrF(NTicks_Diffu_FSR_to_JSR*TimeTick, FFgeneral, 8,8));
add('FCC_FSRtoJSR='+ FloatToStrF(FCC_FSRtoJSR, FFgeneral, 8,8));


  end;// with memo1

end;







/////////////////////////////////////////
procedure Make_NND_histogram; //NDD histogram
var i,j:integer;
d, dmin: double;
bin: double;
Max, Min: integer;
CRUi:integer;
// histogram;
Ar: array of double;
Hist:  array of integer;


begin
 Ar:=nil;
 Hist:=nil;
 setlength(Ar,nCRUs);
 for i:= 0 to nCRUs-1 do
  begin
  dmin:=1e100;
  for j:= 0 to nCRUs-1 do
  if i<>j then
  begin
   d:= sqrt(sqr(GridSz_mkm*(ArCRU[i].x_CM-ArCRU[j].x_CM))
   +sqr(GridSz_mkm*(ArCRU[i].y_CM - ArCRU[j].y_CM)));
   if d<dmin then dmin:=d;
  end;  // for j
   Ar[i]:=dmin;
 end;// for i

//  calculate histogram
 max:=-maxint; min:=maxint;
 bin:=StrToFloat(Form1.edit7.text);
 setlength(Hist, round(L_cell_mkm/bin));
 for CRUi := 0 to nCRUs-1 do
 begin
  i:= trunc(Ar[CRUi]/bin);
  inc(Hist[i]);
  if i>max then max:=i;
  if i<min then min:=i;

 end;

// write mean and SD
   Form1.Edit8.text:= FloatToStrF(mean(Ar), FFgeneral, 8,8);
   Form1.Edit9.text:= FloatToStrF(StdDev(Ar), FFgeneral, 8,8);

 Form1.Chart1.Title.Caption:= 'Mean='+ Form1.Edit8.text+' SD='+ Form1.Edit9.text;

//  Plot histogram
   Form1.Series1.clear;
   if Form1.CheckBox11.checked then
   Form1.Chart1.leftAxis.Automatic:= true
   else
   begin
   Form1.Chart1.LeftAxis.Automatic:= false;
   Form1.Chart1.LeftAxis.Maximum:= StrToFloat(Form1.Edit34.Text);
   Form1.Chart1.LeftAxis.Minimum:=0;
   end;

   Form1.Chart1.BottomAxis.Automatic:= false;
   Form1.Chart1.BottomAxis.Maximum:= 1.5;
   Form1.Chart1.BottomAxis.Minimum:=0;


for i := 0 to max do
  Form1.Series1.addXY(i*bin,Hist[i]);

  // clear memory
 Ar:=nil;
 Hist:=nil;
end;

///////////////////////////
procedure savemodel(DirAndFnameStr: string);
var F: TextFile;
voxeli, CRUi:integer;
begin
if nCRUs=0 then exit;
AssignFile(F,DirAndFnameStr);
rewrite(F);
writeln(F,'nCRUs');
writeln(F,nCRUs);
writeln(F,'TotalNRyRs');
writeln(F,TotalNRyRs);
//writeln(F,'MaxNRyRsInCRU');
//writeln(F,MaxNRyRsInCRU);
//writeln(F,'MinNRyRsInCRU');
//writeln(F,MinNRyRsInCRU);
writeln(F,'NvoxelsInAllCRUs');
writeln(F,NvoxelsInAllCRUs);
writeln(F,'Parameters of CRUs');

for CRUi:=0 to nCRUs-1 do
with ArCRU[CRUi] do
 Begin
   Writeln(F,'CRU #'+#9+ intTostr(CRUi));
   Writeln(F,'x'+#9+intTostr(x_CM));
   Writeln(F,'y'+#9+ intTostr(y_CM));
   Writeln(F,'NRyR'+#9+intTostr(NRyR));
   Writeln(F,'NVoxels'+#9+intTostr(NVoxels));
//   ArCRU[CRUi].voxels
//   xv, yv: integer; // voxel's xy coordinates on the grid
//   nRyRv: integer; // N of RyRs in the voxel  (up to 16)
  for voxeli := 0 to NVoxels-1 do
  with Voxels[voxeli] do
  begin
   Writeln(F,'Voxel#'+#9+intTostr(voxeli));
   Writeln(F,'xv'+#9+intTostr(xv));
   Writeln(F,'yv'+#9+intTostr(yv));
   Writeln(F,'nRyRv'+#9+intTostr(nRyRv));
   Writeln(F,'Rotationv'+#9+intTostr(Rotationv));

  end; // for voxeli
 end; // for CRUi
CloseFile(F);

end;



procedure readmodel;
var s:string; F: TextFile;
number_jSRs_X_read, number_jSRs_Y_read,
voxeli, CRUi:integer;
SD1: double;
nCRUs_test, TotalNRyRs_test:integer;
s1: string;

begin
// load model
//  OpenDialog1.InitialDir:='C:\users\Public\';
  Form1.OpenDialog1.Filter:=  'CRU file(*.txt)|*.txt';


  if Form1.OpenDialog1.Execute then
   begin
     s := Form1.OpenDialog1.FileName;
         AssignFile(F,s);
         Reset(F);
    readln(F,s); readln(F,nCRUs_test);
    readln(F,s); readln(F,TotalNRyRs_test);

     if (nCRUs_test<>nCRUs) or  (TotalNRyRs_test <>TotalNRyRs)
     then
      begin
       MessageDlg('You are loading a different model', mtError, [mbOK], 0);
             CloseFile(F);
       exit;
      end;


//    readln(F,s); readln(F,MaxNRyRsInCRU);
//    readln(F,s); readln(F,MinNRyRsInCRU);
    readln(F,s); readln(F,NvoxelsInAllCRUs);
    readln(F,s);
//     ArCRU:= nil;
//     setlength(ArCRU, nCRUs);
    for CRUi:=0 to nCRUs-1 do
      with ArCRU[CRUi] do
       begin
        readln(F,s);
        readln(F,s); s:= Tabstr(s,2); x_CM:= StrToInt(s);
        readln(F,s); s:= Tabstr(s,2); y_CM:= StrToInt(s);
        readln(F,s); s:= Tabstr(s,2); NRyR:= StrToInt(s);
        readln(F,s); s:= Tabstr(s,2); NVoxels:= StrToInt(s);
            setlength(Voxels, NVoxels);
          for voxeli := 0 to NVoxels-1 do
          with Voxels[voxeli] do
          begin
            readln(F,s);
            readln(F,s); s:= Tabstr(s,2); xv:= StrToInt(s);
            readln(F,s); s:= Tabstr(s,2); yv:= StrToInt(s);
            readln(F,s); s:= Tabstr(s,2); nRyRv:= StrToInt(s);
            readln(F,s); s:= Tabstr(s,2); Rotationv:= StrToInt(s);
          end;

         // parameters

        // ini values
         TimeOpen :=0;
         TimeClosed :=0;
         Open := false;
         CajSR1:=  Initial_Ca_jSR;
         fCQ :=   Initial_fCQ_jsr;
         fCa:=Initial_fCa;
         Ispark:=0;
         Ispark_before:=0;
         activation:=0;



     end; // with, for CRUi

         Calculate_CRU_parameters;

//    begin
//     MessageDlg('The model is for different #CRUs',mtWarning, [mbOK], 0);
//     exit;
//    end;

     Ispark_activation_tau_in_timeticks:=  Ispark_activation_tau_ms/TimeTick;


       s:=ExtractFileName(Form1.OpenDialog1.FileName);
       Form1.label8.Caption:=s;

      CloseFile(F);
     Update_Image;
   end;// if Open

end; // proc




end.
