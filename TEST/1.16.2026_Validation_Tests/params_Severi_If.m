function params = params_Severi_If(modifications)
% PARAMS_SEVERI_IF - Parameters with Severi 2012 If formulation
%
% Updated If parameters based on:
%   Severi et al. (2012) J Physiol 590.18: 4483-4499
%
% Key changes from original Maltsev:
%   - gIf increased to produce realistic If contribution
%   - VIfhalf now handled internally in ODE (Severi uses -52.5 mV)
%   - If accounts for ~20% rate reduction when blocked (vs 5% in ML)
%
% Written: January 16, 2026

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

% =====================================================
% SARCOLEMMAL ION CURRENTS - SEVERI 2012 VALUES
% =====================================================
% L-type Ca current - adjusted for better upstroke
gCaL=0.58;              % Increased from 0.464 (Severi uses PCaL=0.2 nA/mM)

% T-type Ca current - KEPT ACTIVE for robustness
gCaT=0.15;              % Reduced slightly (Severi: PCaT=0.02 nA/mM)

% FUNNY CURRENT (If) - SEVERI 2012 FORMULATION
% Severi: gf_Na = gf_K = 0.03 uS each = 0.06 uS total
% For 32 pF cell: 0.06 uS / 32 pF = 0.001875 nS/pF
% But Severi model uses absolute conductance, so we scale
gIf=0.19;               % Increased to match Severi total If density
VIfhalf=-52.5;          % Severi half-activation (NOT used - hardcoded in ODE)
                        % Kept for backwards compatibility

% Sustained inward current
gst=0.003;

% Delayed rectifier K currents
gKr=0.08;               % Rapid component
gKs=0.025;              % Slow component

% Transient outward and sustained K currents
gto=0.25;
gsus=0.02;

% Na/K pump
INaKmax=2.88;

% NCX
kNCX=187.5;

% Background currents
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

% NEW MECHANISM 1: STORE-OPERATED CHANNELS (SOCE)
gSOCE = 0.003;
KdSOCE = 0.3;
nSOCE = 2;
ESOCE = 0;

% NEW MECHANISM 2: IP3 RECEPTORS (IP3R)
kIP3 = 0.08;
KdIP3 = 0.0001;
IP3 = 0;
KmIP3Ca = 0.0006;
kiIP3Ca = 0.003;
nIP3 = 2;

% NEW MECHANISM 3: SK CHANNELS (Ca-Activated K+)
gSK = 0.008;
KmSK = 0.0005;
nSK = 4;

% NEW MECHANISM 4: PIEZO CHANNELS (Mechano-Sensitive)
gPIEZO = 0.005;
stretch = 1.0;
Kstretch = 1.1;
nstretch = 3;
EPIEZO = 0;

% IP3-AC-cAMP-PKA SIGNALING CASCADE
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

% ISO SIGNALING (Corrected based on 2014 Yaniv Paper)
ISO_uM = 0.0;
KISO_uM = 0.0005;      % EC50 = 0.5 nM
nISO = 1;

% Basal AC activity
kAC_basal = 0.01;
kAC_ISO_max = 0.1;

% If shift parameters (Severi: max shift ~7.5 mV with ISO)
If_shift_max_mV = 7.5;  % Severi uses +7.5 mV shift with 1 uM ISO
KIf_cAMP = 0.3;

% Phosphorylation Effects
PLB_phos_max = 2.5;
RyR_phos_max = 1.2;
ICaL_phos_max = 1.8;
If_phos_max = 1.25;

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
