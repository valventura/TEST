program AJP2009H594;
{AJP2009H594.dpr is a single file program created
by Victor Maltsev to simply reproduce in Delphi-7 code the equations and parameters
listed in the On-line supplement of the paper (pages S1 to S6):
Maltsev VA, Lakatta EG. Synergism of coupled subsarcolemmal Ca2+ clocks
and sarcolemmal voltage clocks confers robust and flexible pacemaker function
in a novel pacemaker cell model. Am J Physiol Heart Circ Physiol. 2009
Mar;296(3):H594-615
This set of equations and parameters defines "Basal Firing Model" in the paper.
Procedure Set_Initial_Values_steady_state sets the initial conditions to a steady firing.
The small execution part of the program integrates the equation for dVm/dt
presented in the Online supplement on page S3 (Membrane potential).
The program writes a text file of 10 s Vm dynamics to a C hard drive folder
'C:\Users\Public\ just to illustrate its functionality.
}



{$APPTYPE CONSOLE}
uses
  SysUtils,
  Math;

// ====== Units of Measurement used in the model =================
{mM = mmol/L: concentration,
ms: time,
mV: voltage,
pA: electric current,
pF: electric capacitance,
nS: electric conductance
picoliters: volumes of cell compartments.
}

// output
var
Fname: string;
FolderName:string;

// ============== CONSTANTS and VARIABLES =========================

// -------------- ELECTROPHYSIOLOGY ---------------------
const
Cm=32;  //  Cell membrane electric capacitance, pF
var
Vm,     // Membrane potential, mV
Im,     // Net membrane current, pA
dVdt,   // dV/dt, mV/ms

// Membrane ion currents, pA
ICaL,   //  L-type Ca2+  current
ICaT,   //  T-type Ca2+  current
I_f,     //  Hyperpolarization-activated "funny" current: I_f = IhNa + IhK:
IKr,    //  Rapid component of the delayed rectifier K+ current
IKs,    //  Slow component of the delayed rectifier K+ current
INCX,   //  Na+/Ca2+ exchanger current
INaK,   //  Na+-K+ pump current
Ist,    //  Sustained inward current
Isus,   //  Sustained component of the 4-AP-sensitive current
Ito,    //  Transient component of the 4-AP-sensitive current
IbNa,   //  Background Na+ current
IbCa,    //  Background Ca2+ current

// membrane current components and combinations
IhNa,   //  Na+ part of I_f
IhK,    //  K+ part of I_f
ItoIsus,//  Ito + Isus

// Voltage dependent activation of I_f
V_Ih12   // half activation voltage for I_f, mV
:double;


//  Gating variables for membrane currents:
dL,     // Activation gating variable for ICaL
dT,     // Activation gating variable for ICaT
fCa_,   // Ca2+ dependent inactivation gating variable for ICaL
fL,     // Voltage-dependent inactivation gating variable for ICaL
fT,     // Inactivation gating variable for ICaT
n,      // Activation gating variable for IKs
paF,    // Fast activation gating variable for IKr
paS,    // Slow activation gating variable for IKr
pi_,    // Inactivation gating variable for IKr
q,      // Inactivation gating variable for Ito
qi,     // Inactivation gating variable for Ist
r,      // Activation gating variable for Ito and Isus
y,      // Activation gating variable for Ih
qa,     // Activation gating variable for Ist

// Time constants for gating variables
tau_dL,  tau_dT,  tau_fCa,   tau_fL,  tau_fT,  tau_n,
tau_paF,   tau_paS,   tau_pi,  tau_q,  tau_qa,  tau_qi,  tau_r,  tau_y,

// Opening and closing rates for channel gating
alfa_dL, alfa_qa, alfa_qi, alfa_n, beta_dL, beta_n, beta_qa, beta_qi,

// steady state curves
dL_inf, dT_inf, fCa_inf, fL_inf, fT_inf, n_inf, pa_inf,
pi_inf, q_inf, qa_inf, qi_inf, r_inf, y_inf,

//  ion conductances, nS/pF
gbNa, // Background Na+ conductance
gCaL, // Maximum ICaL conductance
gCaT, // Maximum ICaT conductance
GbCa, // Conductance for background Ca2+ current
gh,   // Maximum Ih conductance
gKr,  // Maximum IKr conductance
gKs,  // Maximum IKs conductance
gst,  // Maximum Ist conductance
gsus, // Maximum Isus conductance
gto,  // Maximum Ito conductance

// ion currents scaling factors
INaKmax,//  Maximum INaK, pA/pF
kNCX: //Scaling factor for INCX, pA/pF

double;

// ---------------- IP3R -> AC/cAMP/PKA extension ----------------
var
IP3,          // IP3 concentration, mM; 0 disables the added pathway
kIP3,         // IP3R Ca release rate constant, 1/ms
KdIP3,        // IP3 binding affinity, mM
KmIP3Ca,      // Ca activation EC50 for IP3R, mM
kiIP3Ca,      // Ca-dependent IP3R inhibition constant, mM
nIP3,         // Hill coefficient for IP3 binding
cAMP_IP3,     // y30: IP3-pathway induced cAMP, micromolar
PKA_act_IP3,  // y31: IP3-pathway induced PKA activity, 0..1
KmCaM,        // Ca/CaM activation EC50, mM
nCaM,         // Ca/CaM Hill coefficient
kAC,          // AC1/AC8 maximal cAMP production, micromolar/ms
KmAC_CaM,     // AC activation EC50, CaM activation fraction
nAC,          // AC activation Hill coefficient
kPDE,         // cAMP degradation rate, micromolar/ms
KmPDE,        // PDE Km for cAMP, micromolar
kPKA_on,      // PKA activation rate, 1/ms
KmPKA_cAMP,   // cAMP EC50 for PKA activation, micromolar
nPKA,         // PKA activation Hill coefficient
PLB_phos_max, // maximal SERCA fold increase
RyR_phos_max, // maximal RyR release fold increase
ICaL_phos_max,// maximal ICaL conductance fold increase
If_phos_max,  // maximal If conductance fold increase
jIP3rel       // IP3R Ca release flux, mM/ms
:double;
// ----------- Modulation of ion currents by ions ------------------
const
KmfCa=0.00035;// Dissociation constant of Ca-dependent ICaL inactivation, mM
KmKp=1.4;     // Half-maximal [K+]o for INaK, mM
KmNap=14;     // Half-maximal [Na+]i for INaK, mM
beta_fCa=60;  // Ca2+ association rate constant for ICaL,  mM^-1 � ms^-1
alfa_fCa=0.021; // Ca2+ dissociation rate constant for ICaL, 1/ms

// Dissociation constants for NCX, mM:
const
K1ni=395.3; //intracellular Na+ binding to first site on NCX
K2ni=2.289; //intracellular Na+ binding to second site on NCX
K3ni=26.44; //intracellular Na+ binding to third site on NCX
K1no=1628;  //extracellular Na+ binding to first site on NCX
K2no=561.4; //extracellular Na+ binding to second site on NCX
K3no=4.663; //extracellular Na+ binding to third site on NCX
Kci=0.0207; //intracellular Ca2+ binding to NCX transporter
Kco=3.663;  //extracellular Ca2+ binding to NCX transporter
Kcni=26.44; //intracellular Na+ and Ca2+ simultaneous binding to NCX

// Fractional charge movement:
Const
Qci= 0.1369; // intracellular Ca2+ occlusion reaction of NCX
Qco=0; // extracellular Ca2+ occlusion reaction of NCX
Qn= 0.4315;  // Na+ occlusion reactions of NCX transporter


// ----------------- Ion concentrations, mM -----------------------
const
Cao=2;   // Extracellular Ca2+ concentration
Ko=5.4;  // Extracellular K+ concentration
Mgi=2.5; // Intracellular Mg2+ concentration
Nao=140; // Extracellular Na+ concentration
Ki=140; //  Intracellular K+ concentration
Nai=10; //  Intracellular Na+ concentration
Var
Cai   , //  Myoplasmic Ca2+ concentration
CajSR , //  Ca2+ concentration in the junctional SR
Casub , //  Subspace Ca2+ concentration
CanSR //  Ca2+ concentration in the network SR
:double;

//Equilibrium (reversal) potentials
const
FaradayConst=96485; // C � M^-1
Temperature=310.15; // K
Rconst=8.3144;      // J � M^-1 � K^-1
RTdivF=1000*Rconst* Temperature  / FaradayConst; // RT/F, mV
ECaL=45;  // Apparent reversal potential of ICaL, mV
ECaT=45;  // Apparent reversal potential of ICaT, mV
Est=37.4; // Apparent reversal potential of Ist, mV
var
EK, //   Equilibrium potential for K+, mV
EKs,//   Reversal potential of IKs, mV
ENa //   Equilibrium potential for Na+, mV
:double;

// -------------------Ca2+ diffusion ---------------------------
jCa_dif,    //Ca2+ diffusion flux from subspace to myoplasm, mM/ms
tau_difCa //Time constant of Ca2+ diffusion from the subspace to myoplasm, ms
:double;

// ------------------ SR function -----------------------------
// Ca2+ fluxes  mM/ms
jrel,  //Ca2+ release flux from the junctional SR to subspace
jtr,   //Ca2+ transfer flux from the network to junctional SR
jup,   //Ca2+ uptake flux from the myoplasm to network SR
// Ca2+ pump function
Kup,   //Half-maximal [Ca2+]i for Ca2+ uptake in the network SR, mM
Pup,   //Rate constant for Ca2+ uptake by the Ca2+ pump in the network SR, mM/ms
tau_tr,//Time constant for Ca2+ transfer from the network to junctional SR, ms

// RyR kinetic variables in Shannon 2004 model
R_RyR,O_RyR,I_RyR,RI_RyR,
// parameters of Ca release from junctional SR;
ks,       // 1/ms
koCa,     // mM^-2� ms^-1
kom,      // 1/ms
kiCa,     // mM^-1� ms^-1
kim,      // 1/ms
EC50_SR,  // mM
MaxSR,MinSR,HSR
:double;

// ------------------- Ca2+ and Mg2+ buffering ------------------
const
kbCM=0.542;    // Ca2+ dissociation constant for calmodulin, 1/ms
kbCQ=0.445;    // Ca2+ dissociation constant for calsequestrin, 1/ms
kbTC=0.446;    // Ca2+ dissociation constant for the troponin-Ca site, 1/ms
kbTMC=0.00751; // Ca2+ dissociation constant for the troponin-Mg site, 1/ms
kbTMM=0.751;   // Mg2+ dissociation constant for the troponin-Mg site, 1/ms
kfCM=227.7;    // Ca2+ association constant for calmodulin, mM^-1� ms^-1
kfCQ=0.534;    // Ca2+ association constant for calsequestrin, mM^-1� ms^-1
kfTC=88.8;     // Ca2+ association constant for troponin, mM/ms
kfTMC=227.7;   // Ca2+ association constant for the troponin-Mg site, mM/ms
kfTMM=2.277;   // Mg2+ association constant for the troponin-Mg site, mM/ms
TC_tot=0.031;  // Total concentration of the troponin-Ca site, mM
TMC_tot=0.062; // Total concentration of the troponin-Mg site, mM
CQtot=10;      // Total calsequestrin concentration, mM
CM_tot=0.045;  // Total calmodulin concentration, mM
var
fCMi,  //Fractional occupancy of calmodulin by Ca2+ in myoplasm
fCMs,  //Fractional occupancy of calmodulin by Ca2+ in subspace
fCQ,   //Fractional occupancy of calsequestrin by Ca2+
fTC,   //Fractional occupancy of the troponin-Ca site by Ca2+
fTMC,  //Fractional occupancy of the troponin-Mg site by Ca2+
fTMM:  //Fractional occupancy of the troponin-Mg site by Mg2+
double;
// ----------------- CELL GEOMETRY -------------------------
Lcell,    // Cell length, mkm
Rcell,    // Cell radius, mkm
Lsub,     // Distance between jSR and surface membrane (submembrane space), mkm
Vcell,    // Cell volume, pL
Vi,       // Myoplasmic volume, pL
Vrel,     // Volume of junctional SR (Ca2+ release store), pL
Vsub,     // Submembrane space volume, pL
Vup,      // Volume of network SR (Ca2+ uptake store), pL
Vrel_part,// Part of cell volume occupied by junctional SR
Vup_part, // Part of cell volume occupied by network SR
Vi_part   // Part of cell volume occupied with myoplasm
: double;
// ----------- Simulation variables -----------------------
var
duration,          // total duration of simulation, ms
deltatime:double;  // time step in numerical integration, ms
OutputSampling,    // Output sampling
SamplingCount,     // counter to add one sample
i:integer;         // simulation for-loop index
DataFile:textfile; // file to save simulation data

// ================ PROCEDURES ===============================

// -----------------Sarcolemmal ion currents -----------------
// Finding Gating variables: x = dL, fL, fCa, dT, fT, paF, paS, etc.
procedure FindX(x_inf, tau_x:double; var x:double);
var dxdt:double;
begin
  dxdt:=(x_inf - x)/tau_x;
  x:= x+ dxdt*deltatime;
end;

procedure find_ICaL(V:double); // L-type Ca2+ current
var
  ICaL_phos_factor: double;
begin
  DL_inf:=1/(1+ exp(-(V+13.5)/6));
  FL_inf:=1/(1+exp((V +35)/7.3));
  if V=-35 then V:=-35.00001; // avoiding 0/0
  if V=0 then V:=0.00001;  // avoiding 0/0
    alfa_dL:= -0.02839*(V+ 35)/ (exp(-(V+35)/2.5 )- 1)-0.0849 * V / (exp(-V/4.8)- 1);
  if V=5 then  V:=5.00001; // avoiding 0/0
  beta_dL:= 0.01143 * (V - 5)/ (exp((V- 5)/2.5) -1);
  tau_dL:=1/(alfa_dL+beta_dL);
  tau_fL := 257.1 * exp(-sqr((V+ 32.5)/13.9)) + 44.3; // sqr(x)=x*x
  FindX(dL_inf, tau_dL, dL);
  FindX(fL_inf, tau_fL, fL);
  Fca_inf:=KmfCa / (KmfCa + Casub);
  tau_fCa:= fCa_inf / alfa_fCa;
  FindX(fCa_inf, tau_fCa, fCa_);
  ICaL_phos_factor:=1 + (ICaL_phos_max - 1) * PKA_act_IP3;
  ICaL:=Cm*gCaL*ICaL_phos_factor*(V- EcaL)* dL*fL*fCa_;
end;

procedure find_ICaT(V:double); // T-type Ca2+ current
begin
 DT_inf:=1/ (1 + exp(-(V + 26.3)/6.0));
 FT_inf:= 1/(1+  exp(  (V+ 61.7)/5.6));
 tau_dT:= 1/( 1.068  * exp(  (V+ 26.3)/30   ) + 1.068 * exp(-(V + 26.3)/30 ) );
 tau_fT :=1/( 0.0153 * exp(- (V + 61.7)/83.3) + 0.015 * exp( (V+  61.7)/15.38));
 FindX(dT_inf, tau_dT, dT);
 FindX(fT_inf, tau_fT, fT);
 ICaT:= Cm*gCaT * (V- ECaT)* dT* fT;
end;

procedure find_IKr(V:double); // Rapidly activating delayed rectifier K+ current
begin
  Pa_inf:=1/ (1  +  exp(-(V+23.2)/10.6));
  Pi_inf:= 1/ (1 + exp(   (V + 28.6)/17.1));
  tau_paF:= 0.84655354/(0.0372 * exp((V)/15.9) +
    0.00096 * exp(-(V)/22.5));
  tau_paS:= 0.84655354/(0.0042 * exp((V)/17.0) +
    0.00015  * exp(-(V)/21.6));
  tau_pi:= 1/(0.1 * exp(-V/54.645) + 0.656 * exp(V/106.157));
  FindX(pa_inf, tau_paF, paF);
  FindX(pa_inf, tau_paS, paS);
  FindX(pi_inf, tau_pi, pi_);
  IKr:=Cm*gKr*(V - EK)*(0.6* paF + 0.4 * paS)*  pi_;
end;

procedure find_IKs(V:double); // Slowly activating delayed rectifier K+ current
begin
  alfa_n:= 0.014/ (1 + exp(-(V- 40)/9));
  beta_n:= 0.001 * exp(-V/45);
  n_inf:= alfa_n/(alfa_n +beta_n);
  tau_n:=1/(alfa_n+beta_n);
  FindX(n_inf, tau_n, n);
  IKs:= Cm*gKs*(V - Eks)*sqr(n); // sqr(n)=n*n
end;

procedure find_ItoIsus(V:double); // 4-AP-sensitive currents
begin
  q_inf:=1/(1 + exp((V+ 49)/13));
  r_inf:=1/(1 + exp(-(V - 19.3)/15));
 tau_q:= 39.102/(0.57*exp(-0.08*(V+44))+0.065*exp(0.1*(V+45.93)))+ 6.06;
 tau_r:=14.40516/(1.037*exp(0.09*(V+30.61))+0.369*exp(-0.12*(V+23.84)))+2.75352;
  FindX(q_inf, tau_q, q);
  FindX(r_inf, tau_r, r);
  Ito:= Cm*gto*(V- EK)* q* r;
  Isus:= Cm*gsus * (V - EK)* r;
  ItoIsus:=Ito+Isus;
end;

procedure find_If(V:double); // Hyperpolarization-activated current
var
  If_cAMP_shift, If_phos_factor, V_Ih12_shifted, gh_enhanced: double;
begin
  If_cAMP_shift:=5 * cAMP_IP3;
  If_phos_factor:=1 + (If_phos_max - 1) * PKA_act_IP3;
  V_Ih12_shifted:=V_Ih12 + If_cAMP_shift;
  gh_enhanced:=gh * If_phos_factor;
  y_inf:= 1/(1 + exp((V-V_Ih12_shifted)/13.5));
  tau_y:= 0.7166529/(exp(-(V+ 386.9)/45.302) + exp((V - 73.08)/19.231));
  FindX(y_inf, tau_y, y);
  IhNa:=Cm*0.3833 * gh_enhanced *(V - ENa)*sqr(y) ; // sqr(y)=y*y
  IhK:= Cm*0.6167 * gh_enhanced *(V -  EK)*sqr(y);
  I_f:=IhNa+ IhK;
end;

procedure find_Ist(V:double); // Sustained inward current
begin
  qa_inf:=1/(1 + exp(-(V + 57)/5));
  alfa_qa:=1/(0.15 * exp(-V/11) + 0.2 * exp(-V/700));
  beta_qa :=1/(16 * exp(V/8) + 15 * exp(V/50));
  tau_qa:=1/(alfa_qa + beta_qa);
  alfa_qi :=1/ (3100 * exp(V/13) + 700 *exp(V/70)) ;
  beta_qi:=1/(95* exp(-V/10) + 50 *exp(-V/700)) + 0.000229/(1 + exp(-V/5));
  tau_qi:=6.65/(alfa_qi +beta_qi);
  qi_inf:=alfa_qi/ (alfa_qi + beta_qi);
  FindX(qa_inf, tau_qa, qa);
  FindX(qi_inf, tau_qi, qi);
  Ist :=Cm*gst* (V - Est)* qa* qi;
end;

procedure find_IbNa(V:double); // Na+ background current
begin
  IbNa:=Cm*gbNa*(V - ENa);
end;

procedure find_INaK(V:double); //  Na+/K+ pump current
begin
  INaK:= Cm*InaKmax /((1 + power(KmKp/Ko,1.2))*
  (1+ power(KmNap/Nai,1.3))*(1+ exp(-(V- ENa+ 120)/30)));
end;

Procedure find_IbCa(V:double); // Ca2+ background current
begin
  IbCa:= Cm*gbCa*(V - ECaL);
end;

procedure find_INCX(V:double); //  NCX current
var
  di, do_,k43,k12, k14, k41, k34, k21, k23, k32, x1, x2, x3, x4: double;
begin
  do_:=1+(Cao/Kco)*(1+exp(Qco * V/RTdivF))+(Nao/K1no)*
    (1+(Nao/K2no)*(1+Nao/K3no));
  k43:=Nai/(K3ni +Nai);
  k41 := exp(-Qn * V /(2*RTdivF));
  k34 :=Nao/(K3no+Nao);
  k21:=(Cao/Kco)*exp(Qco * V/RTdivF) /do_;
  k23 := (Nao/K1no)*(Nao/K2no)*(1+Nao/K3no)* exp(-Qn* V/(2*RTdivF))/do_;
  k32:=exp(Qn * V/(2*RTdivF));
  x1:= k34 * k41 *(k23 + k21) + k21 * k32 *(k43 + k41);
  di:=1+(Casub/Kci)*(1 + exp(-Qci * V /RTdivF)+Nai/Kcni)+
    (Nai/K1ni)*(1 +(Nai/K2ni)*(1 +Nai/K3ni));
  k12:=(Casub/Kci)* exp(-Qci* V/RTdivF)/di;
  k14:=(Nai/K1ni)*(Nai/K2ni)*
    (1 +Nai/K3ni)* exp(Qn * V /(2*RTdivF))/di;
  x2:= k43* k32  *(k14 + k12) + k41* k12 *(k34 + k32);
  x3:= k43 * k14 *(k23 + k21) + k12 * k23*(k43 + k41);
  x4:= k34 * k23 *(k14 + k12) + k21 * k14* (k34+ k32);
  INCX:= Cm*kNCX *(k21 * x2 - k12 * x1) / (x1 + x2 + x3 + x4);
end;

procedure Update_Currents(V:double);
begin
// Finding all currents
  find_ICaL(V); find_ICaT(V); find_IKr(V); find_IKs(V); find_ItoIsus(V);
  find_If(V); find_Ist(V); find_IbNa(V); find_INaK(V);
  find_INCX(V); find_IbCa(V);
end;// proc

// --------------- ION DYNAMICS -------------------------
function SR_Ca_release_via_RyRs:double;
var
  dRdt, dOdt, dIdt, dRIdt, kCaSR, koSRCa, kiSRCa, Casub_2, ks_enhanced:double;
begin
// Shannon's type of Ca release; Bioph.J.2004:87:3351-3371
  Casub_2:=sqr(Casub); // sqr(Casub)= Casub*Casub
  kCaSR:=MaxSR-(MaxSR-MinSR)/ (1+power((EC50_SR/CajSR),HSR));
  koSRCa:=koCa/kCaSR;
  kiSRCa:=kiCa*kCaSR;
  dRdt:=(kim*RI_RyR-kiSRCa*Casub*R_RyR)-(koSRCa*Casub_2*R_RyR - kom*O_RyR);
  dOdt:=(koSRCa*Casub_2*R_RyR-kom*O_RyR) - (kiSRCa* Casub *O_RyR - kim*I_RyR);
  dIdt:= (kiSRCa* Casub*O_RyR-kim*I_RyR)-(kom*I_RyR - koSRCa*Casub_2*RI_RyR);
  dRIdt:=(kom*I_RyR - koSRCa* Casub_2*RI_RyR)-(kim*RI_RyR - kiSRCa*Casub*R_RyR);
  R_RyR:=R_RyR+ dRdt*deltatime;
  O_RyR:=O_RyR+ dOdt*deltatime;
  I_RyR:=I_RyR+ dIdt*deltatime;
  RI_RyR:=RI_RyR+ dRIdt*deltatime;
  ks_enhanced:=ks * (1 + (RyR_phos_max - 1) * PKA_act_IP3);
  SR_Ca_release_via_RyRs:=ks_enhanced*O_RyR*(CajSR-Casub);
end;

procedure Update_IP3R_AC_PKA;
var
  IP3_act, IP3_Ca_act, IP3_Ca_inh, CaM_act, AC_activity,
  PDE_rate, dcAMPdt, PKA_act_inf, dPKAdt: double;
begin
  if IP3 > 0 then
    IP3_act:=power(IP3,nIP3)/(power(IP3,nIP3)+power(KdIP3,nIP3))
  else
    IP3_act:=0;

  IP3_Ca_act:=sqr(Casub)/(sqr(Casub)+sqr(KmIP3Ca));
  IP3_Ca_inh:=sqr(kiIP3Ca)/(sqr(Casub)+sqr(kiIP3Ca));
  jIP3rel:=kIP3*IP3_act*IP3_Ca_act*IP3_Ca_inh*(CajSR-Casub);

  CaM_act:=power(Casub,nCaM)/(power(Casub,nCaM)+power(KmCaM,nCaM));
  AC_activity:=kAC*IP3_act*power(CaM_act,nAC)/
    (power(CaM_act,nAC)+power(KmAC_CaM,nAC));
  PDE_rate:=kPDE*cAMP_IP3/(cAMP_IP3+KmPDE);
  dcAMPdt:=AC_activity-PDE_rate;
  cAMP_IP3:=cAMP_IP3+dcAMPdt*deltatime;
  if cAMP_IP3 < 0 then cAMP_IP3:=0;

  PKA_act_inf:=power(cAMP_IP3,nPKA)/(power(cAMP_IP3,nPKA)+power(KmPKA_cAMP,nPKA));
  dPKAdt:=kPKA_on*(PKA_act_inf-PKA_act_IP3);
  PKA_act_IP3:=PKA_act_IP3+dPKAdt*deltatime;
  if PKA_act_IP3 < 0 then PKA_act_IP3:=0;
  if PKA_act_IP3 > 1 then PKA_act_IP3:=1;
end;

procedure Update_Ion_Concentrations;
var
  dCaidt,dfCMidt,dfTCdt,dfTMCdt,dCasubdt,
  dfCMsdt,dCajSRdt,dfCQdt,dCanSRdt,dfTMMdt,Pup_enhanced:double;
begin
//----------- Calcium fluxes ------------------
  jCa_dif:=(Casub - Cai)/tau_difCa;
  jtr:=(CanSR - CajSR)/tau_tr;
  jrel:=SR_Ca_release_via_RyRs;
  Update_IP3R_AC_PKA;
  Pup_enhanced:=Pup * (1 + (PLB_phos_max - 1) * PKA_act_IP3);
  jup:= Pup_enhanced/(1 + Kup/Cai);
// ---------------- Ca2+ buffering --------------------------
  DfTCdt:= kfTC*Cai*(1 -fTC) - kbTC* fTC;
  dfTMCdt:=  kfTMC *Cai*(1- fTMC - fTMM) - kbTMC * fTMC;
  dfTMMdt:= kfTMM *Mgi*(1-fTMC -  fTMM)- KbTMM * fTMM;
  dfCMidt:=   kfCM *Cai*(1- fCMi) -  kbCM * fCMi;
  dfCMsdt:=  kfCM *Casub*(1 - fCMs) - kbCM * fCMs;
  dfCQdt:=   kfCQ *CajSR*(1- fCQ) -  kbCQ * fCQ;
  fTC:=fTC+DfTCdt*deltatime;
  fTMC:=fTMC+dfTMCdt*deltatime;
  fTMM:=fTMM+dfTMMdt*deltatime;
  fCMi:=fCMi+dfCMidt*deltatime;
  fCMs:=fCMs+dfCMsdt*deltatime;
  fCQ:=fCQ+dfCQdt*deltatime;
//------------- Ca2+ dynamics --------------------------------
  dCaidt:=(jCa_dif * Vsub - jup * Vup) /Vi -
    (CM_tot *dfCMidt + TC_tot *dfTCdt + TMC_tot*dfTMCdt);
  Cai:=Cai+ dCaidt*deltatime;
  dCasubdt:= (jrel+jIP3rel)*Vrel/Vsub -(ICaL+ICaT+IbCa-2*INCX)/(2*FaradayConst*Vsub)-
    (jCa_dif + CM_tot *dfCMsdt);
  Casub:=Casub + dCasubdt*deltatime;
  dCajSRdt:= jtr - (jrel+jIP3rel) - CQtot * dfCQdt;
  CajSR:=CajSR+ dCajSRdt*deltatime;
  dCanSRdt:= jup - jtr *Vrel/Vup;
  CanSR:=CanSR+dCanSRdt* deltatime;
end;


//----------- Setting model parameters  ------------------------
procedure Set_Parameters;
begin

EK:=  RTdivF * ln(Ko/Ki);   //   Equilibrium potential for K+, mV
EKs:= RTdivF * ln((Ko + 0.12* Nao)/(Ki + 0.12 * Nai)); //   Reversal potential of IKs, mV
ENa:= RTdivF * ln(Nao/Nai); //   Equilibrium potential for Na+, mV

// sarcolemmal ionic currents
    gCaL:=0.464; //  nS/pF  //!!! ~~~~
    gbNa:=0.00486; // nS/pF
    gh:=0.15; //     // nS/pF    ~~~
    V_Ih12:=-64; // mV
    gCaT:=0.1832; // nS/pF
    gst:=0.003; // nS/pF
    gKs:=0.0259;  // nS/pF
    gto:=0.252; // nS/pF
    gsus:=0.02; // nS/pF
    INaKmax:= 2.88; // pA/pF
    kNCX:=187.5; //pA/pF  ~~~~
    gbCa:=0.0006; //nS/pF
    gKr:= 0.08113973; //  i.e. 0.03* power(Ko,0.59); // nS/pF    ~~~

  //SR Ca2+ handling:
    Pup:=	0.012	;// mM/ms //!!!   ~~~
    tau_difCa:=	0.04 ;	// ms
    tau_tr:=	40 ;	// ms
    Kup	:= 0.6 /1000 ;// 	mM
    ks := 250000; // 1/ms that is 250 1/mks
    koCa:=10; // mM^-2� ms^-1
    kiCa:=0.5; // mM^-1� ms^-1
    EC50_SR:= 0.45;   // mM
    kom	:=0.06; // 1/ms
    kim	:=0.005; // 1/ms
    MaxSR:=15; 
    MinSR:=1;
    HSR	:=2.5;

  // IP3R -> AC/cAMP/PKA extension. Set IP3 to 0.01 for 10 uM stimulation.
    IP3:=0;
    kIP3:=0.08;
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
    jIP3rel:=0;

// cell cylinder dimentions, mkm
    Lsub := 0.02;
    Rcell	:= 4;
    Lcell	:= 70;

// relative sizes of cell Ca2+ compartments (compared to total cell volume)
    Vi_part:=	0.46 ;
    Vup_part:=	0.0116 ;
    Vrel_part	:=0.0012 ;

// volumes of cell Ca2+ compartments, picoliters (pL);
// 1 pL = 1000 mkm^3, therefore, the coefficient below = 0.001
  Vcell:=0.001*pi*Rcell*Rcell*Lcell;
  Vsub:=0.001*2*pi*lsub*(Rcell-lsub/2)*Lcell;
  Vi:=Vi_part*Vcell-Vsub;
  Vrel:=Vrel_part*Vcell;
  Vup:=Vup_part*Vcell;

// model integration and output
  deltatime:=0.01 ; //  ms
  duration:=10000; ; //  ms
  OutputSampling:= 100; // sampling ratio
  SamplingCount:=0;
end; // proc



// The procedure below can be used to set initial values to a steady state firing
procedure Set_Initial_Values_steady_state;
begin
// Kurata model SR function
Cai:=	0.000150018670943;//	y1
Casub:=	0.000138112560112;//	y2
CajSR:=	0.316762674605;//	y3
CanSR:=	1.49348117734;//	y4
ftc:=	0.0291316176172;//	y5
ftmc:=	0.432694959597;//	y6
ftmm:=	0.501049376634;//	y7
fcmi:=	0.0594880901438;//	y8
fcms:=	0.054381370046;//	y9
fcq:=	0.273207128393;//	y10
// Shannon model RyR function
R_RyR:=	0.688047760973;//	y11
O_RyR:=	1.7340201253E-7;//	y12
I_RyR:=	7.86181717518E-8;//	y13
RI_RyR:=	0.311951987007;//	y14
// Kurata model ion currents
Vm:=	-57.9639346865;//	y15
dL:=	0.000584545564405;//	y16
fL:=	0.862381249774;//	y17
fCa_:=	0.711395919653;//	y18
paF:=	0.144755091176;//	y19
paS:=	0.453100576739;//	y20
pi_:=	0.849409822329;//	y21
n:=	0.0264600410928;//	y22
y:=	0.113643187247;//	y23
dT:=	0.00504393374639;//	y24
fT:=	0.420757825415;//	y25
q:=	0.694241313965;//	y26
r:=	0.00558131733359;//	y27
qa:=	0.42380243163;//	y28
qi:=	0.447294008304;//	y29
cAMP_IP3:=0;       // y30
PKA_act_IP3:=0;    // y31
end;

//================= SIMULATIONS=====================
begin
   Set_Parameters;
   if ParamCount >= 1 then
      IP3:=StrToFloat(ParamStr(1));
   if ParamCount >= 2 then
      kAC:=StrToFloat(ParamStr(2));
   if ParamCount >= 3 then
      kPKA_on:=StrToFloat(ParamStr(3));

// set the initial values to a steady state firing
   Set_Initial_Values_steady_state;

// assign text file
   FolderName:=  'C:\Users\Public\';
   Fname:= 'Vm.txt';
   AssignFile(DataFile,FolderName+Fname);

// Saving initial Vm value at t=0
   rewrite(DataFile);
   writeln(DataFile,'time_ms',#9,'Vm_mV',#9,'cAMP_IP3_uM',#9,'PKA_act_IP3',#9,'jIP3rel_mM_per_ms');
   writeln(DataFile,0,#9,Vm,#9,cAMP_IP3,#9,PKA_act_IP3,#9,jIP3rel);

// simulation loop
   writeln('perfomimg simulations');
   for i:=1 to round(duration/deltatime) do
    BEGIN
      Update_Ion_Concentrations;
      Update_Currents(Vm);
      Im:=ICaL+ICaT+IKr+IKs+ItoIsus+I_f+Ist+IbNa+INaK+INCX+IbCa;
      dVdt:= -Im/Cm;
      Vm := Vm + dVdt * deltatime;
      inc(SamplingCount);
      if SamplingCount=OutputSampling then  // output
        begin
          writeln(DataFile,i*deltatime,#9,Vm,#9,cAMP_IP3,#9,PKA_act_IP3,#9,jIP3rel); // saving result into text file
          SamplingCount:=0; // zeroing sampling counter
       end;
   END;
  closeFile(DataFile);
  writeln('simulations completed');

end.

