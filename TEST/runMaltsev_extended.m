% runMaltsev_extended
%
% This function runs the Maltsev 2009 ODE file with all parameters in the
% basal state. Parameters are modified in this file and passed to the ODE
% file in the struct called params.
%
% EXTENDED VERSION: Includes 8 new ion channels from implementation plan
% - Phase 1: IKACh (acetylcholine-activated K+)
% - Phase 2: If update (Severi 2012 formulation)
% - Phase 3: TRPM4 (Ca2+-activated nonselective cation)
% - Phase 4: ISK (small-conductance Ca2+-activated K+)
% - Phase 5: ICaL update (Cav1.3 formulation)
% - Phase 6: SK4/IKCa (intermediate Ca2+-activated K+)
% - Phase 7: INa (fast TTX-sensitive sodium)
% - Phase 8: IKATP (ATP-sensitive K+)
%
% Original: Danilo Scepanovic 4/10/2009
% Extended: January 2025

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
F=96485; % faraday's constant in C/mol

% Electric potentials in mV
ENa=ET*log(Nao/Nai);
EK=ET*log(Ko/Ki);
EKs=ET*log((Ko+0.12*Nao)/(Ki+0.12*Nai));
ECaL=45;
ECaT=45;
Est=37.4;

% =====================================================
% ORIGINAL Sarcolemmal Ion Currents (nS/pF)
% =====================================================
gCaL=0.464;
gCaT=0.1832;
gIf=0.15;
VIfhalf=-64;  % Used in original, kept for compatibility
gst=0.003;
gKr=0.08113973;
gKs=0.0259;
gto=0.252;
gsus=0.02;
INaKmax=2.88;
kNCX=187.5;
gbCa=0.0006;
gbNa=0.00486;

% =====================================================
% PHASE 1: IKACh - Acetylcholine-Activated K+ Current
% Based on Noma & Trautwein 1978, DiFrancesco et al. 1989
% =====================================================
gKACh = 0.03;        % Max conductance (nS/pF) - fully activated
KdACh = 0.0001;      % ACh dissociation constant (mM) = 0.1 uM
nACh = 2;            % Hill coefficient
ACh = 0;             % ACh concentration (mM) - model input (0 = no vagal tone)

% =====================================================
% PHASE 3: TRPM4 - Ca2+-Activated Nonselective Cation Current
% Based on Demion et al. 2007, Hof et al. 2013
% =====================================================
gTRPM4 = 0.005;      % Max conductance (nS/pF) - conservative for stability
KmTRPM4 = 0.005;     % Ca2+ EC50 (mM) = 5 uM (whole-cell estimate)
nTRPM4 = 2;          % Hill coefficient

% =====================================================
% PHASE 4: ISK - Small-Conductance Ca2+-Activated K+ Current
% Based on Zhang et al. 2005
% =====================================================
gSK = 0.002;         % Max conductance (nS/pF) - reduced for balance
KmSK = 0.0005;       % Ca2+ EC50 (mM) = 0.5 uM
nSK = 4;             % Hill coefficient (calmodulin cooperativity)

% =====================================================
% PHASE 6: SK4/IKCa - Intermediate Ca2+-Activated K+ Current
% Based on Haron-Khun et al. 2017
% =====================================================
gKCa = 0.002;        % Max conductance (nS/pF) - reduced for balance
KdSK4 = 0.0004;      % Ca2+ EC50 (mM) = 0.4 uM

% =====================================================
% PHASE 7: INa - Fast Sodium Current
% Based on Honjo et al. 1996
% =====================================================
gNa = 0.05;          % Max conductance (nS/pF) - very low in central SAN

% =====================================================
% PHASE 8: IKATP - ATP-Sensitive K+ Current
% Based on Han et al. 1996
% =====================================================
gKATP = 0.1;         % Max conductance (nS/pF) - reduced for physiological conditions
KiATP = 0.016;       % ATP IC50 (mM) = 16 uM
ATP = 5;             % Intracellular ATP (mM) - normal conditions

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

% Build params struct with all parameters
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
    ... % NEW CHANNEL PARAMETERS
    'gKACh',gKACh,'KdACh',KdACh,'nACh',nACh,'ACh',ACh,...        % Phase 1
    'gTRPM4',gTRPM4,'KmTRPM4',KmTRPM4,'nTRPM4',nTRPM4,...        % Phase 3
    'gSK',gSK,'KmSK',KmSK,'nSK',nSK,...                          % Phase 4
    'gKCa',gKCa,'KdSK4',KdSK4,...                                 % Phase 6
    'gNa',gNa,...                                                 % Phase 7
    'gKATP',gKATP,'KiATP',KiATP,'ATP',ATP);                      % Phase 8

% =====================================================
% INITIAL CONDITIONS
% =====================================================
% Original 29 state variables + 2 new for INa (Phase 7)

% This converges to steady state within 1-2 beats
y0=[0.0001;...      % 1: Cai
    0.000223;...    % 2: Casub
    0.029;...       % 3: CajSR
    1.35;...        % 4: CanSR
    0.02;...        % 5: fTC
    0.22;...        % 6: fTMC
    0.69;...        % 7: fTMM
    0.042;...       % 8: fCMi
    0.089;...       % 9: fCMs
    0.032;...       % 10: fCQ
    0.7499955;...   % 11: R (RyR)
    3.4e-6;...      % 12: O (RyR)
    1.1e-6;...      % 13: I (RyR)
    0.25;...        % 14: RI (RyR)
    -65;...         % 15: Vm
    0;...           % 16: dL
    1;...           % 17: fL
    1;...           % 18: fCa
    0;...           % 19: paF
    0;...           % 20: paS
    1;...           % 21: pi
    0;...           % 22: n
    1;...           % 23: y
    0;...           % 24: dT
    1;...           % 25: fT
    1;...           % 26: q
    0;...           % 27: r
    0;...           % 28: qa
    1;...           % 29: qi
    0.01;...        % 30: mNa (Phase 7 - Na activation)
    0.9];           % 31: hNa (Phase 7 - Na inactivation)

% Steady state solution (extended with INa gates)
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
    0.01;...        % 30: mNa (approximate steady state)
    0.9];           % 31: hNa (approximate steady state)

% Run the simulation (5 seconds)
[t,y]=ode15s(@(t,y) Maltsev2009ODE_extended(t,y,params), [0 1000*5], y0);
