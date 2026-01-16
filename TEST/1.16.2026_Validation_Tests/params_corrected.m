function params = params_corrected(modifications)
% PARAMS_CORRECTED - Returns parameter struct with paper-based corrections
%
% Parameters have been adjusted based on:
%   - 2013 Maltsev & Lakatta "Occam's Razor" paper
%   - 2014/2015 Yaniv et al. PKA dynamics paper
%   - 2016 Behar et al. ANS regulation paper
%
% Usage:
%   params = params_corrected();           % Default corrected parameters
%   params = params_corrected(mods);       % With custom modifications
%
% Input:
%   modifications - struct with field names matching parameter names
%                   to override default values

% Written: January 16, 2026
% For validation testing against published literature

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
Vcell=pi*Rcell^2*Lcell*1e12*1e3;
Vsub=2*pi*Lsub*(Rcell-Lsub/2)*Lcell*1e12*1e3;
VjSR_part=0.0012;
VjSR=VjSR_part*Vcell;
Vi_part=0.46;
Vi=Vi_part*Vcell-Vsub;
VnSR_part=0.0116;
VnSR=VnSR_part*Vcell;

% The Nernst Equation
ET=26.72655;
F=96485;

% Electric potentials in mV
ENa=ET*log(Nao/Nai);
EK=ET*log(Ko/Ki);
EKs=ET*log((Ko+0.12*Nao)/(Ki+0.12*Nai));
ECaL=45;
ECaT=45;
Est=37.4;

% Sarcolemmal Ion Currents - normalized conductances nS/pF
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
% =====================================================
gSOCE = 0.003;
KdSOCE = 0.3;
nSOCE = 2;
ESOCE = 0;

% =====================================================
% NEW MECHANISM 2: IP3 RECEPTORS (IP3R)
% =====================================================
kIP3 = 0.08;
KdIP3 = 0.0001;
IP3 = 0;
KmIP3Ca = 0.0006;
kiIP3Ca = 0.003;
nIP3 = 2;

% =====================================================
% NEW MECHANISM 3: SK CHANNELS (Ca-Activated K+)
% =====================================================
gSK = 0.008;
KmSK = 0.0005;
nSK = 4;

% =====================================================
% NEW MECHANISM 4: PIEZO CHANNELS (Mechano-Sensitive)
% =====================================================
gPIEZO = 0.005;
stretch = 1.0;
Kstretch = 1.1;
nstretch = 3;
EPIEZO = 0;

% =====================================================
% IP3-AC-cAMP-PKA SIGNALING CASCADE
% =====================================================
CaM_tot = 0.006;
KmCaM = 0.0003;
nCaM = 4;
kAC = 0.05;
KmAC_CaM = 0.3;
nAC = 2;
kPDE = 0.05;
KmPDE = 0.5;
kPKA_on = 0.005;
kPKA_off = 0.01;
KmPKA_cAMP = 0.3;
nPKA = 2;
tau_phos = 100;

% =====================================================
% CORRECTED: ISO SIGNALING (Based on 2014 Yaniv Paper)
% CRITICAL FIX: EC50 was 100x too high!
% Paper shows EC50 = 0.4-0.6 nM, was set to 50 nM
% =====================================================
ISO_uM = 0.0;
KISO_uM = 0.0005;         % CORRECTED: Was 0.05, now 0.5 nM = 0.0005 uM
nISO = 1;

% =====================================================
% CORRECTED: Basal AC activity (from 2014 Yaniv)
% SANC have HIGH basal PKA activity
% =====================================================
kAC_basal = 0.01;         % CORRECTED: Was 0, now non-zero

kAC_ISO_max = 0.1;

% =====================================================
% CORRECTED: If shift parameters (matches DiFrancesco)
% =====================================================
If_shift_max_mV = 5.6;
KIf_cAMP = 0.3;

% =====================================================
% CORRECTED: Phosphorylation Effects
% Based on 2014 Yaniv + 2016 Behar consensus:
%   - PLB is DOMINANT (increase effect)
%   - RyR is MINOR (decrease effect)
%   - ICaL should be +80% max (increase effect)
% =====================================================
PLB_phos_max = 2.5;       % CORRECTED: Was 2.0, increased (dominant)
RyR_phos_max = 1.2;       % CORRECTED: Was 1.6, decreased (minor)
ICaL_phos_max = 1.8;      % CORRECTED: Was 1.4, increased (80% per Behar)
If_phos_max = 1.25;       % Kept similar

% Build the params struct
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
    'gSOCE',gSOCE,'KdSOCE',KdSOCE,'nSOCE',nSOCE,'ESOCE',ESOCE,...
    'kIP3',kIP3,'KdIP3',KdIP3,'IP3',IP3,'KmIP3Ca',KmIP3Ca,...
    'kiIP3Ca',kiIP3Ca,'nIP3',nIP3,...
    'gSK',gSK,'KmSK',KmSK,'nSK',nSK,...
    'gPIEZO',gPIEZO,'stretch',stretch,'Kstretch',Kstretch,...
    'nstretch',nstretch,'EPIEZO',EPIEZO,...
    'CaM_tot',CaM_tot,'KmCaM',KmCaM,'nCaM',nCaM,...
    'kAC',kAC,'KmAC_CaM',KmAC_CaM,'nAC',nAC,...
    'kPDE',kPDE,'KmPDE',KmPDE,...
    'kPKA_on',kPKA_on,'kPKA_off',kPKA_off,'KmPKA_cAMP',KmPKA_cAMP,'nPKA',nPKA,...
    'PLB_phos_max',PLB_phos_max,'RyR_phos_max',RyR_phos_max,...
    'ICaL_phos_max',ICaL_phos_max,'If_phos_max',If_phos_max,...
    'tau_phos',tau_phos,...
    'ISO_uM',ISO_uM,'KISO_uM',KISO_uM,'nISO',nISO,...
    'kAC_basal',kAC_basal,'kAC_ISO_max',kAC_ISO_max,...
    'If_shift_max_mV',If_shift_max_mV,'KIf_cAMP',KIf_cAMP);

% Apply custom modifications if provided
if nargin > 0 && ~isempty(modifications)
    fields = fieldnames(modifications);
    for i = 1:length(fields)
        if isfield(params, fields{i})
            params.(fields{i}) = modifications.(fields{i});
        else
            warning('Unknown parameter: %s', fields{i});
        end
    end
end

end
