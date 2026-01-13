% runMaltsev
%
% this function runs the Maltsev 2009 ODE file with all parameters in the
% basal state. parameters are modified in this file and passed to the ODE
% file in the struct called params.

% written by Danilo Scepanovic 4/10/2009

% Fixed Ion Concentrations
Cao=2;
Ko=5.4;
Ki=140;
Nao=140;
Nai=10;
Mgi=2.5;

% Cell compartments
Cm=32; %pF
Lcell=70e-6; %m
Rcell=4e-6; %m
Lsub=0.02e-6; %m
Vcell=pi*Rcell^2*Lcell*1e12*1e3; % *1e12 to make it pm^3 and *1e3 to make it pL
Vsub=2*pi*Lsub*(Rcell-Lsub/2)*Lcell*1e12*1e3; % *1e12 to make it pm^3 and *1e3 to make it pL
VjSR_part=0.0012;
VjSR=VjSR_part*Vcell;
Vi_part=0.46;
Vi=Vi_part*Vcell-Vsub;
VnSR_part=0.0116;
VnSR=VnSR_part*Vcell;

% The Nernst Equation
ET=26.72655;
F=96485; % faraday's constant in C/mol. it should be this way to work with the dCasubdt equation

% Electric potentials in mV
ENa=ET*log(Nao/Nai);
EK=ET*log(Ko/Ki);
EKs=ET*log((Ko+0.12*Nao)/(Ki+0.12*Nai));
ECaL=45;
ECaT=45;
Est=37.4;

% Sarcolemmal Ion Currents and their normalized conductances nS/pF
gCaL=0.464;
gCaT=0.1832;
gIf=0.15;
VIfhalf=-64;
gst=0.003;
gKr=0.08113973;
gKs=0.0259;
gto=0.252;
gsus=0.02;
INaKmax=2.88;
kNCX=187.5;
gbCa=0.0006;
gbNa=0.00486;

% Modulation of sarcolemmal ion currents by ions
KmfCa=0.00035;
KmKp=1.4;
KmNap=14;
BfCa=60;
afCa=0.021;

% NCX function, mM
K1ni=395.3;
K2ni=2.289;
K3ni=26.44;
K1no=1628;
K2no=561.4;
K3no=4.663;
Kci=0.0207;
Kco=3.663;
Kcni=26.44;
Qci=0.1369;
Qco=0;
Qn=0.4315;

% Ca diffusion
taudifCa=0.04;
tautr=40;

% SR Ca ATPase function
Kup=0.6e-3;
Pup=0.012;

% RyR function
koCa=10;
kom=0.06;
kiCa=0.5;
kim=0.005;
EC50_SR=0.45;
ks=250e3;
MaxSR=15;
MinSR=1;
HSR=2.5;

% Ca and Mg buffering
kbCM=0.542;
kbCQ=0.445;
kbTC=0.446;
kbTMC=0.00751;
kbTMM=0.751;
kfCM=227.7;
kfCQ=0.534;
kfTC=88.8;
kfTMC=227.7;
kfTMM=2.277;
TCtot=0.031;
TMCtot=0.062;
CQtot=10;
CMtot=0.045;

% =====================================================
% NEW MECHANISM 1: STORE-OPERATED CHANNELS (SOCE)
% Based on Section 5.8: TRPC/STIM/Orai mediated Ca entry
% References: Ju et al. 2007, Liu et al. 2015
% =====================================================
gSOCE = 0.003;       % Max conductance (nS/pF) - conservative
KdSOCE = 0.3;        % SR Ca threshold for activation (mM) - activates when CanSR < KdSOCE
nSOCE = 2;           % Hill coefficient for store depletion sensing
ESOCE = 0;           % Reversal potential (mV) - nonselective cation

% =====================================================
% NEW MECHANISM 2: IP3 RECEPTORS (IP3R)
% Based on Section 5.8: Second Ca release mechanism from SR
% References: Ju et al. 2011, Kapoor et al. 2015
% "Stimulation of IP3Rs accelerates spontaneous beating rate"
% FIXED: Raised KmIP3Ca to prevent continuous diastolic SR leak
% =====================================================
kIP3 = 0.08;         % IP3R release rate constant (1/ms) - tuned for ~1-3% rate increase
KdIP3 = 0.0001;      % IP3 affinity (mM) = 0.1 uM
IP3 = 0;             % IP3 concentration (mM) - model input (0 = basal)
KmIP3Ca = 0.0006;    % Ca activation EC50 (mM) = 0.6 uM - higher threshold prevents diastolic leak
kiIP3Ca = 0.003;     % Ca inhibition constant (mM) = 3 uM - more inhibition at high Ca
nIP3 = 2;            % Hill coefficient for IP3 binding

% =====================================================
% NEW MECHANISM 3: SK CHANNELS (Ca-Activated K+)
% Based on Section 5.8: SK1-3 channels in SAN
% References: Torrente et al. 2017, Haron-Khun et al. 2017
% Validated: Chen et al. 2013 shows 12-25% rate reduction with apamin
% =====================================================
gSK = 0.008;         % Max conductance (nS/pF) - balanced: -4% SK block, +5% PIEZO
KmSK = 0.0005;       % Ca EC50 (mM) = 0.5 uM
nSK = 4;             % Hill coefficient (calmodulin cooperativity)

% =====================================================
% NEW MECHANISM 4: PIEZO CHANNELS (Mechano-Sensitive)
% Based on mentor's Google search: Fast kinetics, beat-to-beat regulation
% =====================================================
gPIEZO = 0.005;      % Max conductance (nS/pF) - conservative
stretch = 1.0;       % Membrane stretch factor (model input, 1.0 = resting)
Kstretch = 1.1;      % Half-activation stretch (10% above resting)
nstretch = 3;        % Hill coefficient for stretch activation
EPIEZO = 0;          % Reversal potential (mV) - nonselective cation

% =====================================================
% IP3-AC1/AC8-cAMP-PKA SIGNALING CASCADE (Option A)
% Full pathway: IP3R Ca release → Ca/CaM → AC1/AC8 → cAMP → PKA
% Target: 15-30% rate increase with IP3 stimulation
% =====================================================

% Calmodulin activation by Ca
CaM_tot = 0.006;      % Total calmodulin concentration (mM) = 6 µM
KmCaM = 0.0003;       % Ca EC50 for CaM activation (mM) = 0.3 µM
nCaM = 4;             % Hill coefficient (4 Ca binding sites)

% AC1/AC8 activation by Ca/CaM
kAC = 0.05;           % Max AC activity (µM cAMP/ms) - tuned for 15-20% effect
KmAC_CaM = 0.3;       % CaM EC50 for AC activation (fraction of CaM_tot)
nAC = 2;              % Hill coefficient for AC activation

% cAMP dynamics
kPDE = 0.05;          % PDE degradation rate (1/ms) - adjusted for balance
KmPDE = 0.5;          % PDE Km for cAMP (µM)

% PKA activation by cAMP
kPKA_on = 0.005;      % PKA activation rate (1/ms) - slower for stability
kPKA_off = 0.01;      % PKA deactivation rate (1/ms)
KmPKA_cAMP = 0.3;     % cAMP EC50 for PKA activation (µM) - lowered
nPKA = 2;             % Hill coefficient

% Phosphorylation effects (fold-increase at max PKA activity)
% Tuned for ~15-20% rate increase per literature
PLB_phos_max = 2.0;   % Max fold-increase in SERCA rate
RyR_phos_max = 1.6;   % Max fold-increase in RyR sensitivity
ICaL_phos_max = 1.4;  % Max fold-increase in ICaL conductance
If_phos_max = 1.25;   % Max fold-increase in If

% Time constant for phosphorylation
tau_phos = 100;       % Phosphorylation time constant (ms)

% =====================================================
% PHASE 1: β-ADRENERGIC (ISO) SIGNALING
% ISO → AC → cAMP → PKA → phosphorylation targets
% References: Behar & Yaniv 2016, DiFrancesco & Tortora 1991
% =====================================================
ISO_uM = 0.0;         % ISO concentration (µM) - default baseline; overwritten in tests
KISO_uM = 0.05;       % Half-activation for ISO (µM)
nISO = 1;             % Hill coefficient for ISO receptor activation

kAC_basal = 0.0;      % Basal AC production (keep 0 to preserve baseline)
kAC_ISO_max = 0.1;    % Max ISO-driven AC production (µM cAMP/ms)

% If shift saturation parameters (DiFrancesco & Tortora 1991)
If_shift_max_mV = 5.6;  % Max If Vhalf shift (mV) - rabbit ~5-8 mV
KIf_cAMP = 0.3;         % cAMP EC50 for If shift (µM)

params=struct('Cao',Cao,'Ko',Ko,'Nao',Nao,'Nai',Nai,'Mgi',Mgi,...
    'Cm',Cm,'Vsub',Vsub,'VjSR',VjSR,'Vi',Vi,'VnSR',VnSR,...
    'ET',ET,'F',F,...
    'ENa',ENa,'EK',EK,'EKs',EKs,'ECaL',ECaL,'ECaT',ECaT,'Est',Est,...
    'gCaL',gCaL,'gCaT',gCaT,'gIf',gIf,'VIfhalf',VIfhalf,'gst',gst,...
    'gKr',gKr,'gKs',gKs,'gto',gto,'gsus',gsus,'INaKmax',INaKmax,...
    'kNCX',kNCX,'gbCa',gbCa,'gbNa',gbNa,...
    'KmfCa',KmfCa,'KmKp',KmKp,'KmNap',KmNap,'BfCa',BfCa,'afCa',afCa,...
    'K1ni',K1ni,'K2ni',K2ni,'K3ni',K3ni,'K1no',K1no,'K2no',K2no,...
    'K3no',K3no,'Kci',Kci,'Kco',Kco,'Kcni',Kcni,'Qci',Qci,'Qco',Qco,...
    'Qn',Qn,...
    'taudifCa',taudifCa,'tautr',tautr,...
    'Kup',Kup,'Pup',Pup,...
    'koCa',koCa,'kom',kom,'kiCa',kiCa,'kim',kim,'EC50_SR',EC50_SR,...
    'ks',ks,'MaxSR',MaxSR,'MinSR',MinSR,'HSR',HSR,...
    'kbCM',kbCM,'kbCQ',kbCQ,'kbTC',kbTC,'kbTMC',kbTMC,'kbTMM',kbTMM,...
    'kfCM',kfCM,'kfCQ',kfCQ,'kfTC',kfTC,'kfTMC',kfTMC,'kfTMM',kfTMM,...
    'TCtot',TCtot,'TMCtot',TMCtot,'CQtot',CQtot,'CMtot',CMtot,...
    ... % NEW MECHANISM PARAMETERS (Section 5.8)
    'gSOCE',gSOCE,'KdSOCE',KdSOCE,'nSOCE',nSOCE,'ESOCE',ESOCE,...       % SOCE
    'kIP3',kIP3,'KdIP3',KdIP3,'IP3',IP3,'KmIP3Ca',KmIP3Ca,...           % IP3R
    'kiIP3Ca',kiIP3Ca,'nIP3',nIP3,...
    'gSK',gSK,'KmSK',KmSK,'nSK',nSK,...                                  % SK channels
    'gPIEZO',gPIEZO,'stretch',stretch,'Kstretch',Kstretch,...           % PIEZO
    'nstretch',nstretch,'EPIEZO',EPIEZO,...
    ... % IP3-AC-cAMP-PKA pathway parameters
    'CaM_tot',CaM_tot,'KmCaM',KmCaM,'nCaM',nCaM,...
    'kAC',kAC,'KmAC_CaM',KmAC_CaM,'nAC',nAC,...
    'kPDE',kPDE,'KmPDE',KmPDE,...
    'kPKA_on',kPKA_on,'kPKA_off',kPKA_off,'KmPKA_cAMP',KmPKA_cAMP,'nPKA',nPKA,...
    'PLB_phos_max',PLB_phos_max,'RyR_phos_max',RyR_phos_max,...
    'ICaL_phos_max',ICaL_phos_max,'If_phos_max',If_phos_max,...
    'tau_phos',tau_phos,...
    ... % Phase 1: β-AR / ISO signaling parameters
    'ISO_uM',ISO_uM,'KISO_uM',KISO_uM,'nISO',nISO,...
    'kAC_basal',kAC_basal,'kAC_ISO_max',kAC_ISO_max,...
    'If_shift_max_mV',If_shift_max_mV,'KIf_cAMP',KIf_cAMP);
% this is a nice-looking set of initial params that converges to the steady
% state values within one or two beats
y0=[0.0001;...
    0.000223;...
    0.029;...
    1.35;...
    0.02;...
    0.22;...
    0.69;...
    0.042;...
    0.089;...
    0.032;...
    0.7499955;...
    3.4e-6;...
    1.1e-6;...
    0.25;...
    -65;...
    0;...
    1;...
    1;...
    0;...
    0;...
    1;...
    0;...
    1;...
    0;...
    1;...
    1;...
    0;...
    0;...
    1;...
    0;...      % State 30: cAMP_IP3 - no IP3 stimulation initially
    0];        % State 31: PKA_act_IP3 - no IP3-induced PKA activity
% this is one set of values from the steady state solution:
y0SS=[0.000150018670943;...
	0.000138112560112;...
	0.316762674605;...
	1.49348117734;...
	0.0291316176172;...
	0.432694959597;...
	0.501049376634;...
	0.0594880901438;...
	0.054381370046;...
	0.273207128393;...
	0.688047760973;...
	1.7340201253E-7;...
	7.86181717518E-8;...
	0.311951987007;...
	-57.9639346865;...
	0.000584545564405;...
	0.862381249774;...
	0.711395919653;...
	0.144755091176;...
	0.453100576739;...
	0.849409822329;...
	0.0264600410928;...
	0.113643187247;...
	0.00504393374639;...
	0.420757825415;...
	0.694241313965;...
	0.00558131733359;...
	0.42380243163;...
    0.447294008304;...
    0;...      % State 30: cAMP_IP3
    0];        % State 31: PKA_act_IP3

% run the simulation
[t,y]=ode15s(@(t,y) Maltsev2009ODE(t,y,params) ,[0 1000*5],y0);

