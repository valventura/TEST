% Maltsev SANC model 2009 ODE file - EXTENDED VERSION
%
% This m-file reflects the 29 ODEs in the order listed in table 1 of the
% Maltsev and Lakatta 2009 paper, PLUS 2 additional ODEs for INa gating.
%
% EXTENDED VERSION includes 8 new ion channels:
% - Phase 1: IKACh (acetylcholine-activated K+)
% - Phase 2: If update (Severi 2012 formulation)
% - Phase 3: TRPM4 (Ca2+-activated nonselective cation)
% - Phase 4: ISK (small-conductance Ca2+-activated K+)
% - Phase 5: ICaL update (Cav1.3 formulation)
% - Phase 6: SK4/IKCa (intermediate Ca2+-activated K+)
% - Phase 7: INa (fast TTX-sensitive sodium)
% - Phase 8: IKATP (ATP-sensitive K+)
%
% Reference: Maltsev, V.A. and E.G. Lakatta, Synergism of coupled
% subsarcolemmal Ca2+ clocks and sarcolemmal voltage clocks confers robust
% and flexible pacemaker function in a novel pacemaker cell model.
% Am J Physiol Heart Circ Physiol, 2009.
%
% Original: Danilo Scepanovic 4/7/2009
% Extended: January 2025

function dy0dt=Maltsev2009ODE_extended(t,y0,x)

% =====================================================
% Extract state variables from input vector
% =====================================================
Cai=y0(1);
Casub=y0(2);
CajSR=y0(3);
CanSR=y0(4);
fTC=y0(5);
fTMC=y0(6);
fTMM=y0(7);
fCMi=y0(8);
fCMs=y0(9);
fCQ=y0(10);
R=y0(11);
O=y0(12);
I=y0(13);
RI=y0(14);
Vm=y0(15);
dL=y0(16);
fL=y0(17);
fCa=y0(18);
paF=y0(19);
paS=y0(20);
pi=y0(21);
n=y0(22);
y=y0(23);
dT=y0(24);
fT=y0(25);
q=y0(26);
r=y0(27);
qa=y0(28);
qi=y0(29);

% Phase 7: INa gating variables
mNa=y0(30);
hNa=y0(31);

% =====================================================
% L-type Ca2+ current (ICaL) (pA)
% PHASE 5: Updated with Cav1.3 formulation (more negative activation)
% =====================================================
ICaL=x.Cm*x.gCaL*(Vm-x.ECaL)*dL*fL*fCa;

% PHASE 5: Cav1.3 activation - shifted ~8 mV negative (conservative)
% Original: dLInf=1/(1+exp(-(Vm+13.5)/6));
dLInf=1/(1+exp(-(Vm+21)/6));  % Cav1.3 formulation (moderate shift)

fLInf=1/(1+exp((Vm+35)/7.3));
if Vm==0
    alphadL=-0.02839*(Vm+35)/(exp(-(Vm+35)/2.5)-1)+4.8*0.0849;
elseif Vm==-35
    alphadL=0.02839*2.5-0.0849*Vm/(exp(-Vm/4.8)-1);
else
    alphadL=-0.02839*(Vm+35)/(exp(-(Vm+35)/2.5)-1)-0.0849*Vm/(exp(-Vm/4.8)-1);
end
if Vm==5
    betadL=0.01143*2.5;
else
    betadL=0.01143*(Vm-5)/(exp((Vm-5)/2.5)-1);
end
taudL=1/(alphadL+betadL);
taufL=257.1*exp(-((Vm+32.5)/13.9)^2)+44.3;
fCaInf=x.KmfCa/(x.KmfCa+Casub);
taufCa=fCaInf/x.afCa;

ddLdt=(dLInf-dL)/taudL;
dfLdt=(fLInf-fL)/taufL;
dfCadt=(fCaInf-fCa)/taufCa;

% =====================================================
% T-type Ca2+ current (ICaT) (pA)
% =====================================================
ICaT=x.Cm*x.gCaT*(Vm-x.ECaT)*dT*fT;
dTInf=1/(1+exp(-(Vm+26.3)/6.0));
fTInf=1/(1+exp((Vm+61.7)/5.6));
taudT=1/(1.068*exp((Vm+26.3)/30)+1.068*exp(-(Vm+26.3)/30));
taufT=1/(0.0153*exp(-(Vm+61.7)/83.3)+0.015*exp((Vm+61.7)/15.38));

ddTdt=(dTInf-dT)/taudT;
dfTdt=(fTInf-fT)/taufT;

% =====================================================
% Rapidly activating delayed rectifier K+ current (IKr) (pA)
% =====================================================
IKr=x.Cm*x.gKr*(Vm-x.EK)*(0.6*paF+0.4*paS)*pi;
paInf=1/(1+exp(-(Vm+23.2)/10.6));
piInf=1/(1+exp((Vm+28.6)/17.1));
taupaF=0.84655354/(0.0372*exp(Vm/15.9)+0.00096*exp(-Vm/22.5));
taupaS=0.84655354/(0.0042*exp(Vm/17.0)+0.00015*exp(-Vm/21.6));
taupi=1/(0.1*exp(-Vm/54.645)+0.656*exp(Vm/106.157));

dpaFdt=(paInf-paF)/taupaF;
dpaSdt=(paInf-paS)/taupaS;
dpidt=(piInf-pi)/taupi;

% =====================================================
% Slowly activating delayed rectifier K+ current (IKs) (pA)
% =====================================================
IKs=x.Cm*x.gKs*(Vm-x.EKs)*n^2;
alphan=0.014/(1+exp(-(Vm-40)/9));
betan=0.001*exp(-Vm/45);
nInf=alphan/(alphan+betan);
taun=1/(alphan+betan);

dndt=(nInf-n)/taun;

% =====================================================
% 4-aminopyridine-sensitive currents (I4AP=Ito+Isus) (pA)
% =====================================================
Ito=x.Cm*x.gto*(Vm-x.EK)*q*r;
Isus=x.Cm*x.gsus*(Vm-x.EK)*r;
qInf=1/(1+exp((Vm+49)/13));
rInf=1/(1+exp(-(Vm-19.3)/15));
tauq=39.102/(0.57*exp(-0.08*(Vm+44))+0.065*exp(0.1*(Vm+45.93)))+6.06;
taur=14.40516/(1.037*exp(0.09*(Vm+30.61))+0.369*exp(-0.12*(Vm+23.84)))+2.75352;

dqdt=(qInf-q)/tauq;
drdt=(rInf-r)/taur;

% =====================================================
% Hyperpolarization-activated "funny" current (If) (pA)
% PHASE 2: Updated with Severi 2012 formulation
% =====================================================
% Original formulation (commented out):
% yInf=1/(1+exp((Vm-x.VIfhalf)/13.5));
% tauy=0.7166529/(exp(-(Vm+386.9)/45.302)+exp((Vm-73.08)/19.231));

% PHASE 2: Severi 2012 formulation - improved kinetics
yInf = 1 / (1 + exp((Vm + 64) / 13.5));
tauy = 1 / (0.00035 * exp(-Vm/14.5) + 0.00028 * exp(Vm/9.0));

IfNa=x.Cm*0.3833*x.gIf*(Vm-x.ENa)*y^2;
IfK=x.Cm*0.6167*x.gIf*(Vm-x.EK)*y^2;
If=IfNa+IfK;

dydt=(yInf-y)/tauy;

% =====================================================
% Sustained inward current (Ist) (pA)
% =====================================================
Ist=x.Cm*x.gst*(Vm-x.Est)*qa*qi;
qaInf=1/(1+exp(-(Vm+57)/5));
alphaqa=1/(0.15*exp(-Vm/11)+0.2*exp(-Vm/700));
betaqa=1/(16*exp(Vm/8)+15*exp(Vm/50));
tauqa=1/(alphaqa+betaqa);
alphaqi=1/(3100*exp(Vm/13)+700*exp(Vm/70));
betaqi=1/(95*exp(-Vm/10)+50*exp(-Vm/700))+0.000229/(1+exp(-Vm/5));
tauqi=6.65/(alphaqi+betaqi);
qiInf=alphaqi/(alphaqi+betaqi);

dqadt=(qaInf-qa)/tauqa;
dqidt=(qiInf-qi)/tauqi;

% =====================================================
% PHASE 1: Acetylcholine-Activated K+ Current (IKACh) (pA)
% Based on Noma & Trautwein 1978, DiFrancesco et al. 1989
% =====================================================
if x.ACh > 0
    aACh = x.ACh^x.nACh / (x.ACh^x.nACh + x.KdACh^x.nACh);
else
    aACh = 0;
end
rectKACh = 1 / (1 + exp((Vm - x.EK + 20) / 20));
IKACh = x.Cm * x.gKACh * aACh * rectKACh * (Vm - x.EK);

% =====================================================
% PHASE 3: TRPM4 Ca2+-Activated Nonselective Cation Current (pA)
% Based on Demion et al. 2007, Hof et al. 2013
% =====================================================
TRPM4_Ca_act = Casub^x.nTRPM4 / (Casub^x.nTRPM4 + x.KmTRPM4^x.nTRPM4);
TRPM4_V_act = 1 / (1 + exp(-(Vm + 40) / 20));
ITRPM4 = x.Cm * x.gTRPM4 * Vm * TRPM4_Ca_act * TRPM4_V_act;

% =====================================================
% PHASE 4: ISK - Small-Conductance Ca2+-Activated K+ Current (pA)
% Based on Zhang et al. 2005
% =====================================================
SK_act = Casub^x.nSK / (Casub^x.nSK + x.KmSK^x.nSK);
ISK = x.Cm * x.gSK * SK_act * (Vm - x.EK);

% =====================================================
% PHASE 6: SK4/IKCa - Intermediate Ca2+-Activated K+ Current (pA)
% Based on Haron-Khun et al. 2017
% =====================================================
SK4_act = Casub^4 / (Casub^4 + x.KdSK4^4);
IKCa = x.Cm * x.gKCa * SK4_act * (Vm - x.EK);

% =====================================================
% PHASE 7: INa - Fast Sodium Current (pA)
% Based on Honjo et al. 1996
% =====================================================
mNaInf = 1 / (1 + exp(-(Vm + 35) / 7.0));
taumNa = 0.05 + 0.1 / (1 + exp((Vm + 35) / 10));

hNaInf = 1 / (1 + exp((Vm + 70) / 6.0));
tauhNa = 0.5 + 10 / (1 + exp((Vm + 40) / 10));

INa = x.Cm * x.gNa * mNa^3 * hNa * (Vm - x.ENa);

dmNadt = (mNaInf - mNa) / taumNa;
dhNadt = (hNaInf - hNa) / tauhNa;

% =====================================================
% PHASE 8: IKATP - ATP-Sensitive K+ Current (pA)
% Based on Han et al. 1996
% =====================================================
fATP = 1 / (1 + (x.ATP / x.KiATP));
IKATP = x.Cm * x.gKATP * fATP * sqrt(x.Ko / 5.4) * (Vm - x.EK);

% =====================================================
% Na-dependent background current (IbNa) (pA)
% =====================================================
IbNa=x.Cm*x.gbNa*(Vm-x.ENa);

% =====================================================
% Na-K pump current (INaK) (pA)
% =====================================================
INaK=x.Cm*x.INaKmax/((1+(x.KmKp/x.Ko)^1.2)*(1+(x.KmNap/x.Nai)^1.3)*...
    (1+exp(-(Vm-x.ENa+120)/30)));

% =====================================================
% Ca background current (IbCa) (pA)
% =====================================================
IbCa=x.Cm*x.gbCa*(Vm-x.ECaL);

% =====================================================
% Na-Ca exchanger current (INCX) (pA)
% =====================================================
do=1+(x.Cao/x.Kco)*(1+exp(x.Qco*Vm/x.ET))+(x.Nao/x.K1no)*(1+(x.Nao/x.K2no)*(1+x.Nao/x.K3no));
k43=x.Nai/(x.K3ni+x.Nai);
k41=exp(-x.Qn*Vm/(2*x.ET));
k34=x.Nao/(x.K3no+x.Nao);
k21=(x.Cao/x.Kco)*exp(x.Qco*Vm/x.ET)/do;
k23=(x.Nao/x.K1no)*(x.Nao/x.K2no)*(1+x.Nao/x.K3no)*exp(-x.Qn*Vm/(2*x.ET))/do;
k32=exp(x.Qn*Vm/(2*x.ET));
x1=k34*k41*(k23+k21)+k21*k32*(k43+k41);
di=1+(Casub/x.Kci)*(1+exp(-x.Qci*Vm/x.ET)+x.Nai/x.Kcni)+(x.Nai/x.K1ni)*(1+(x.Nai/x.K2ni)*(1+x.Nai/x.K3ni));
k12=(Casub/x.Kci)*exp(-x.Qci*Vm/x.ET)/di;
k14=(x.Nai/x.K1ni)*(x.Nai/x.K2ni)*(1+x.Nai/x.K3ni)*exp(x.Qn*Vm/(2*x.ET))/di;
x2=k43*k32*(k14+k12)+k41*k12*(k34+k32);
x3=k43*k14*(k23+k21)+k12*k23*(k43+k41);
x4=k34*k23*(k14+k12)+k21*k14*(k34+k32);

INCX=x.Cm*x.kNCX*(k21*x2-k12*x1)/(x1+x2+x3+x4);

% =====================================================
% Ca release flux (jSRCarel) from SR via RyRs
% =====================================================
jSRCarel=x.ks*O*(CajSR-Casub);
kCaSR=x.MaxSR-(x.MaxSR-x.MinSR)/(1+(x.EC50_SR/CajSR)^x.HSR);
koSRCa=x.koCa/kCaSR;
kiSRCa=x.kiCa*kCaSR;

dRdt=(x.kim*RI-kiSRCa*Casub*R)-(koSRCa*Casub^2*R-x.kom*O);
dOdt=(koSRCa*Casub^2*R-x.kom*O)-(kiSRCa*Casub*O-x.kim*I);
dIdt=(kiSRCa*Casub*O-x.kim*I)-(x.kom*I-koSRCa*Casub^2*RI);
dRIdt=(x.kom*I-koSRCa*Casub^2*RI)-(x.kim*RI-kiSRCa*Casub*R);

% =====================================================
% Intracellular Ca fluxes (mM/ms)
% =====================================================
jCa_dif=(Casub-Cai)/x.taudifCa;
jup=x.Pup/(1+x.Kup/Cai);
jtr=(CanSR-CajSR)/x.tautr;

% =====================================================
% Ca buffering (1/ms)
% =====================================================
dfTCdt=x.kfTC*Cai*(1-fTC)-x.kbTC*fTC;
dfTMCdt=x.kfTMC*Cai*(1-fTMC-fTMM)-x.kbTMC*fTMC;
dfTMMdt=x.kfTMM*x.Mgi*(1-fTMC-fTMM)-x.kbTMM*fTMM;
dfCMidt=x.kfCM*Cai*(1-fCMi)-x.kbCM*fCMi;
dfCMsdt=x.kfCM*Casub*(1-fCMs)-x.kbCM*fCMs;
dfCQdt=x.kfCQ*CajSR*(1-fCQ)-x.kbCQ*fCQ;

% =====================================================
% Dynamics of Ca concentrations in cell compartments (mM/ms)
% =====================================================
dCaidt=(jCa_dif*x.Vsub-jup*x.VnSR)/x.Vi-(x.CMtot*dfCMidt+x.TCtot*dfTCdt+x.TMCtot*dfTMCdt);
dCasubdt=jSRCarel*x.VjSR/x.Vsub-(ICaL+ICaT+IbCa-2*INCX)/(2*x.F*x.Vsub)-(jCa_dif+x.CMtot*dfCMsdt);
dCajSRdt=jtr-jSRCarel-x.CQtot*dfCQdt;
dCanSRdt=jup-jtr*x.VjSR/x.VnSR;

% =====================================================
% Membrane potential (mV/ms)
% UPDATED: Includes all new currents from Phases 1-8
% =====================================================
dVmdt=-(ICaL + ICaT + If + Ist + IKr + IKs + Ito + Isus + INaK + INCX + IbCa + IbNa ...
        + IKACh + ITRPM4 + ISK + IKCa + INa + IKATP) / x.Cm;

% =====================================================
% Assemble output derivative vector (31 ODEs)
% =====================================================
dy0dt=zeros(31,1);

% Original 29 state variables
dy0dt(1)=dCaidt;
dy0dt(2)=dCasubdt;
dy0dt(3)=dCajSRdt;
dy0dt(4)=dCanSRdt;
dy0dt(5)=dfTCdt;
dy0dt(6)=dfTMCdt;
dy0dt(7)=dfTMMdt;
dy0dt(8)=dfCMidt;
dy0dt(9)=dfCMsdt;
dy0dt(10)=dfCQdt;
dy0dt(11)=dRdt;
dy0dt(12)=dOdt;
dy0dt(13)=dIdt;
dy0dt(14)=dRIdt;
dy0dt(15)=dVmdt;
dy0dt(16)=ddLdt;
dy0dt(17)=dfLdt;
dy0dt(18)=dfCadt;
dy0dt(19)=dpaFdt;
dy0dt(20)=dpaSdt;
dy0dt(21)=dpidt;
dy0dt(22)=dndt;
dy0dt(23)=dydt;
dy0dt(24)=ddTdt;
dy0dt(25)=dfTdt;
dy0dt(26)=dqdt;
dy0dt(27)=drdt;
dy0dt(28)=dqadt;
dy0dt(29)=dqidt;

% Phase 7: INa gating variables
dy0dt(30)=dmNadt;
dy0dt(31)=dhNadt;
