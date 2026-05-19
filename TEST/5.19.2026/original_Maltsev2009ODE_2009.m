% Maltsev SANC model 2009 ODE file
%
% This m-file reflects the 29 ODEs in the order listed in table 1 of the
% Maltsev and Lakatta 2009 paper. The calculations are laid out exactly
% like the oneline supplement for that paper. full paper info below:
%
% Maltsev, V.A. and E.G. Lakatta, Synergism of coupled subsarcolemmal 
% Ca2+ clocks and sarcolemmal voltage clocks confers robust and flexible 
% pacemaker function in a novel pacemaker cell model. Am J Physiol Heart 
% Circ Physiol, 2009.
%
% errata in paper online data supplement: variable F (Faraday's constant)
% is not defined in the "parameters" section. in "dynamics of Ca2+
% concentrations in cell compartments", the equation for dCai/dt should
% have VnSR instead of Vup. in "L-type Ca2+ current (ICaL)", there are 4
% instances of a variable V that should be replaced with Vm.

% written by Danilo Scepanovic 4/7/2009

function dy0dt=Maltsev2009ODE(t,y0,x)

% get meaningful variable names from the vector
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

% L-type Ca current (pA)
ICaL=x.Cm*x.gCaL*(Vm-x.ECaL)*dL*fL*fCa;
dLInf=1/(1+exp(-(Vm+13.5)/6));
fLInf=1/(1+exp((Vm+35)/7.3));
if Vm==0
    alphadL=-0.02839*(Vm+35)/(exp(-(Vm+35)/2.5)-1)+4.8*0.0849; % l'hopital's rule on last term
elseif Vm==-35
    alphadL=0.02839*2.5-0.0849*Vm/(exp(-Vm/4.8)-1); % l'hopital's rule on first term
else % the default equation
    alphadL=-0.02839*(Vm+35)/(exp(-(Vm+35)/2.5)-1)-0.0849*Vm/(exp(-Vm/4.8)-1);    
end
if Vm==5
    betadL=0.01143*2.5; %l'hopital's rule
else % the default equation
    betadL=0.01143*(Vm-5)/(exp((Vm-5)/2.5)-1);
end
taudL=1/(alphadL+betadL);
taufL=257.1*exp(-((Vm+32.5)/13.9)^2)+44.3;
fCaInf=x.KmfCa/(x.KmfCa+Casub);
taufCa=fCaInf/x.afCa;

ddLdt=(dLInf-dL)/taudL;
dfLdt=(fLInf-fL)/taufL;
dfCadt=(fCaInf-fCa)/taufCa;

% T-type Ca current (pA)
ICaT=x.Cm*x.gCaT*(Vm-x.ECaT)*dT*fT;
dTInf=1/(1+exp(-(Vm+26.3)/6.0));
fTInf=1/(1+exp((Vm+61.7)/5.6));
taudT=1/(1.068*exp((Vm+26.3)/30)+1.068*exp(-(Vm+26.3)/30));
taufT=1/(0.0153*exp(-(Vm+61.7)/83.3)+0.015*exp((Vm+61.7)/15.38));

ddTdt=(dTInf-dT)/taudT;
dfTdt=(fTInf-fT)/taufT;

% Rapidly activating delayed rectifier K current (IKr) (pA)
IKr=x.Cm*x.gKr*(Vm-x.EK)*(0.6*paF+0.4*paS)*pi;
paInf=1/(1+exp(-(Vm+23.2)/10.6));
piInf=1/(1+exp((Vm+28.6)/17.1));
taupaF=0.84655354/(0.0372*exp(Vm/15.9)+0.00096*exp(-Vm/22.5));
taupaS=0.84655354/(0.0042*exp(Vm/17.0)+0.00015*exp(-Vm/21.6));
taupi=1/(0.1*exp(-Vm/54.645)+0.656*exp(Vm/106.157));

dpaFdt=(paInf-paF)/taupaF;
dpaSdt=(paInf-paS)/taupaS;
dpidt=(piInf-pi)/taupi;

% Slowly activating delayed rectifier K current (IKs) (pA)
IKs=x.Cm*x.gKs*(Vm-x.EKs)*n^2;
alphan=0.014/(1+exp(-(Vm-40)/9));
betan=0.001*exp(-Vm/45);
nInf=alphan/(alphan+betan);
taun=1/(alphan+betan);

dndt=(nInf-n)/taun;

% 4-aminipyridine-sensitive currents (I4AP=Ito+Isus) (pA)
Ito=x.Cm*x.gto*(Vm-x.EK)*q*r;
Isus=x.Cm*x.gsus*(Vm-x.EK)*r;
qInf=1/(1+exp((Vm+49)/13));
rInf=1/(1+exp(-(Vm-19.3)/15));
tauq=39.102/(0.57*exp(-0.08*(Vm+44))+0.065*exp(0.1*(Vm+45.93)))+6.06;
taur=14.40516/(1.037*exp(0.09*(Vm+30.61))+0.369*exp(-0.12*(Vm+23.84)))+2.75352;

dqdt=(qInf-q)/tauq;
drdt=(rInf-r)/taur;

% Hyperpolarization-activated, "funny" current (If) (pA)
yInf=1/(1+exp((Vm-x.VIfhalf)/13.5));
tauy=0.7166529/(exp(-(Vm+386.9)/45.302)+exp((Vm-73.08)/19.231));
IfNa=x.Cm*0.3833*x.gIf*(Vm-x.ENa)*y^2;
IfK=x.Cm*0.6167*x.gIf*(Vm-x.EK)*y^2;
If=IfNa+IfK;

dydt=(yInf-y)/tauy;

% Sustained inward current (Ist) (pA)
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

% Na dependent background current (Ibna) (pA)
IbNa=x.Cm*x.gbNa*(Vm-x.ENa);

% Na-K pump current (INak) (pA)
INaK=x.Cm*x.INaKmax/((1+(x.KmKp/x.Ko)^1.2)*(1+(x.KmNap/x.Nai)^1.3)*...
    (1+exp(-(Vm-x.ENa+120)/30)));

% Ca background current (IbCa) (pA)
IbCa=x.Cm*x.gbCa*(Vm-x.ECaL);

%Na-Ca exchanger current (INCX) (pA)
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

% Ca release flux (jSRCarel) from SR via RyRs
jSRCarel=x.ks*O*(CajSR-Casub); %(mM/ms)
kCaSR=x.MaxSR-(x.MaxSR-x.MinSR)/(1+(x.EC50_SR/CajSR)^x.HSR);
koSRCa=x.koCa/kCaSR;
kiSRCa=x.kiCa*kCaSR;

dRdt=(x.kim*RI-kiSRCa*Casub*R)-(koSRCa*Casub^2*R-x.kom*O);
dOdt=(koSRCa*Casub^2*R-x.kom*O)-(kiSRCa*Casub*O-x.kim*I);
dIdt=(kiSRCa*Casub*O-x.kim*I)-(x.kom*I-koSRCa*Casub^2*RI);
dRIdt=(x.kom*I-koSRCa*Casub^2*RI)-(x.kim*RI-kiSRCa*Casub*R);

% Intracellular Ca fluxes (mM/ms)
jCa_dif=(Casub-Cai)/x.taudifCa;
jup=x.Pup/(1+x.Kup/Cai);
jtr=(CanSR-CajSR)/x.tautr;

% Ca buffering (1/ms)
dfTCdt=x.kfTC*Cai*(1-fTC)-x.kbTC*fTC;
dfTMCdt=x.kfTMC*Cai*(1-fTMC-fTMM)-x.kbTMC*fTMC;
dfTMMdt=x.kfTMM*x.Mgi*(1-fTMC-fTMM)-x.kbTMM*fTMM;
dfCMidt=x.kfCM*Cai*(1-fCMi)-x.kbCM*fCMi;
dfCMsdt=x.kfCM*Casub*(1-fCMs)-x.kbCM*fCMs;
dfCQdt=x.kfCQ*CajSR*(1-fCQ)-x.kbCQ*fCQ;

% Dynamics of Ca concentrations in cell compartments (mM/ms = mol/(L*s))
dCaidt=(jCa_dif*x.Vsub-jup*x.VnSR)/x.Vi-(x.CMtot*dfCMidt+x.TCtot*dfTCdt+x.TMCtot*dfTMCdt); % typo: Vup in supplement is replaced by VnSR
dCasubdt=jSRCarel*x.VjSR/x.Vsub-(ICaL+ICaT+IbCa-2*INCX)/(2*x.F*x.Vsub)-(jCa_dif+x.CMtot*dfCMsdt); % F is faraday's constant
dCajSRdt=jtr-jSRCarel-x.CQtot*dfCQdt;
dCanSRdt=jup-jtr*x.VjSR/x.VnSR;

% membrane potential (mV/ms)
dVmdt=-(ICaL+ICaT+If+Ist+IKr+IKs+Ito+Isus+INaK+INCX+IbCa+IbNa)/x.Cm;

% put all the derivatives into the dydt vector
dy0dt=zeros(29,1);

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

