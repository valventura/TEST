% runMaltsev_extended.m
%
% Extended version of the Maltsev 2009 SANC model with all 7 signaling modules:
%   1. Behar-Yaniv cAMP-PKA cascade (Phase 1)
%   2. CaMKII signaling pathway (Phase 2)
%   3. Enhanced SOCE with STIM1 dynamics (Phase 3)
%   4. Full IP3R gating with AC1/AC8 coupling (Phase 4)
%   5. PIEZO1 Markov model (Phase 5)
%   6. Cholinergic (ACh/IKACh) pathway (Phase 6)
%
% Total: 53 state variables (up from 31 in previous version)
%
% References:
%   - Maltsev & Lakatta 2009 (base model)
%   - Behar & Yaniv 2016 (cAMP-PKA)
%   - Hund-Rudy/Soltis-Saucerman (CaMKII)
%   - Li-Rinzel (IP3R gating)
%
% Extended: January 14, 2026

% =====================================================
% FIXED ION CONCENTRATIONS
% =====================================================
Cao = 2;        % mM
Ko = 5.4;       % mM
Ki = 140;       % mM
Nao = 140;      % mM
Nai = 10;       % mM
Mgi = 2.5;      % mM

% =====================================================
% CELL COMPARTMENTS
% =====================================================
Cm = 32;                % pF, overwritten below when Delphi CRU geometry is available
C_pF_per_mkm2 = 0.0172059397937;  % Delphi/Kurata specific membrane capacitance
CmVoltageScale = 1.0;   % Reductionist voltage-denominator scale; 1 = normal Cm
Lcell = 70e-6;          % m
Rcell = 4e-6;           % m
Lsub = 0.02e-6;         % m
Vcell = pi*Rcell^2*Lcell*1e12*1e3;  % pL
Vsub = 2*pi*Lsub*(Rcell-Lsub/2)*Lcell*1e12*1e3;  % pL
VjSR_part = 0.0012;
VjSR = VjSR_part*Vcell;
Vi_part = 0.46;
Vi = Vi_part*Vcell - Vsub;
VnSR_part = 0.0116;
VnSR = VnSR_part*Vcell;

% =====================================================
% THE NERNST EQUATION
% =====================================================
ET = 26.72655;  % mV (RT/F at 37C)
F = 96485;      % C/mol (Faraday's constant)

% =====================================================
% ELECTRIC POTENTIALS (mV)
% =====================================================
ENa = ET*log(Nao/Nai);
EK = ET*log(Ko/Ki);
EKs = ET*log((Ko+0.12*Nao)/(Ki+0.12*Nai));
ECaL = 45;
ECaT = 45;
Est = 37.4;

% =====================================================
% SARCOLEMMAL ION CURRENTS - CONDUCTANCES (nS/pF)
% =====================================================
gCaL = 0.464;            % Original Maltsev 2009 value
gCaT = 0.1832;
gIf = 0.15;              % Original Maltsev 2009 value
VIfhalf = -64;
gst = 0.003;
gKr = 0.08113973;
gKs = 0.0259;
gto = 0.252;
gsus = 0.02;
INaKmax = 2.88;
kNCX = 187.5;
gbCa = 0.0006;
gbNa = 0.00486;

% =====================================================
% MODULATION OF SARCOLEMMAL ION CURRENTS BY IONS
% =====================================================
KmfCa = 0.00035;
KmKp = 1.4;
KmNap = 14;
BfCa = 60;
afCa = 0.021;

% =====================================================
% NCX FUNCTION (mM)
% =====================================================
K1ni = 395.3;
K2ni = 2.289;
K3ni = 26.44;
K1no = 1628;
K2no = 561.4;
K3no = 4.663;
Kci = 0.0207;
Kco = 3.663;
Kcni = 26.44;
Qci = 0.1369;
Qco = 0;
Qn = 0.4315;

% =====================================================
% Ca DIFFUSION
% =====================================================
taudifCa = 0.04;  % ms
tautr = 40;       % ms

% =====================================================
% SR Ca ATPase (SERCA) FUNCTION
% =====================================================
Kup = 0.6e-3;   % mM
Pup = 0.012;    % mM/ms

% =====================================================
% RyR FUNCTION
% =====================================================
koCa = 10;
kom = 0.06;
kiCa = 0.5;
kim = 0.005;
EC50_SR = 0.45;
ks = 250e3;
MaxSR = 15;
MinSR = 1;
HSR = 2.5;

% =====================================================
% Ca AND Mg BUFFERING
% =====================================================
kbCM = 0.542;
kbCQ = 0.445;
kbTC = 0.446;
kbTMC = 0.00751;
kbTMM = 0.751;
kfCM = 227.7;
kfCQ = 0.534;
kfTC = 88.8;
kfTMC = 227.7;
kfTMM = 2.277;
TCtot = 0.031;
TMCtot = 0.062;
CQtot = 10;
CMtot = 0.045;

% =====================================================
% PHASE 1: BEHAR-YANIV cAMP-PKA SIGNALING MODULE
% Reference: Behar & Yaniv, Front Physiol 2016
% =====================================================

% Beta-Adrenergic Receptor Pathway
ISO_nM = 0;              % Isoproterenol concentration (nM)
ISO_EC50 = 48.12;        % ISO half-activation (nM)
ISO_hill = 0.8664;       % ISO Hill coefficient
k_ISO_max = 0.1181;      % Max ISO activation rate (1/ms)
k_ISO_basal = 0.0;       % Basal activation rate (1/ms) - set to 0 for no basal tone

% Muscarinic/Cholinergic Pathway (inhibits AC via Gi)
CCh_nM = 0;              % Carbachol concentration (nM)
CCh_EC50 = 51.73;        % CCh half-activation (nM)
CCh_hill = 1.4402;       % CCh Hill coefficient
k_CCh_max = 0.0146;      % Max CCh inhibition rate (1/ms)

% Gs/Gi protein dynamics
tau_Gs = 100;            % Gs activation/deactivation tau (ms)
tau_Gi = 100;            % Gi activation/deactivation tau (ms)

% Adenylyl Cyclase
k_AC_Ca = 0.002;         % Ca/CaM-dependent AC rate (uM/ms) - reduced for basal balance
Km_AC_CaM = 0.0003;      % CaM EC50 for AC (mM) = 0.3 uM
AC_basal = 0.0005;       % Basal AC activity (uM/ms) - reduced for lower baseline rate

% Phosphodiesterase
Vmax_PDE = 0.02;         % Max PDE rate (uM/ms) - tuned for steady state ~0.3 uM
Km_PDE = 0.5;            % PDE Km for cAMP (uM)
PDE_basal = 1.0;         % Basal PDE activity multiplier
kPDE_lin = 0.001;        % Linear clearance rate (1/ms) - prevents runaway cAMP

% PKA Activation
PKA_tot = 1.0;           % Total PKA (normalized)
Km_PKA_cAMP = 0.5;       % cAMP EC50 for PKA (uM)
n_PKA = 1.5;             % PKA Hill coefficient
k_PKA_f = 0.001;         % PKA forward rate (1/ms)
k_PKA_b = 0.0005;        % PKA backward rate (1/ms)

% PLB Phosphorylation (PKA site - Ser16)
k_PLB_PKA = 0.005;       % PKA phosphorylation rate (1/ms) - reduced
k_PLB_PP1 = 0.003;       % PP1 dephosphorylation rate (1/ms) - increased
PLB_tot = 1.0;           % Total PLB (normalized)

% PLB Effect on SERCA (piecewise Hill - Behar 2016)
PLB_steep_threshold = 0.23;  % Threshold for piecewise function
PLB_hill1 = 13.584;          % Hill coeff below threshold
PLB_Km1 = 0.2240;            % Km below threshold
PLB_scale1 = 1.0;            % Scale factor below threshold - restored
PLB_hill2 = 4.0695;          % Hill coeff above threshold
PLB_Km2 = 0.2805;            % Km above threshold
PLB_scale2 = 2.5;            % Scale factor above threshold
PLB_offset2 = 0.0952;        % Offset above threshold

% RyR Phosphorylation (PKA site - Ser2808)
k_RyR_PKA = 0.005;       % PKA phosphorylation rate (1/ms)
k_RyR_PP1 = 0.003;       % PP1 dephosphorylation rate (1/ms)
RyR_phos_effect = 2.5;   % Max fold-increase in ks - increased for ISO response

% ICaL Phosphorylation
k_ICaL_PKA = 0.008;      % PKA phosphorylation rate (1/ms)
k_ICaL_PP = 0.004;       % Phosphatase rate (1/ms)
ICaL_phos_effect = 3.0;  % Max fold-increase in gCaL - increased for ISO response

% If Direct cAMP Modulation (NOT PKA-dependent!)
If_cAMP_shift_max = 15.0; % Max voltage shift (mV) - increased for ISO response
Km_If_cAMP = 0.3;        % cAMP EC50 for If shift (uM)

% =====================================================
% PHASE 2: CaMKII SIGNALING MODULE
% Reference: Hund-Rudy/Soltis-Saucerman adapted for SAN
% =====================================================

% CaMKII Activation
CaMKII_tot = 1.0;        % Total CaMKII (normalized)
Km_CaM = 0.00015;        % CaM EC50 for CaMKII (mM) = 0.15 uM
alpha_CaMK = 0.005;      % CaMKII activation rate (1/ms) - reduced
beta_CaMK = 0.01;        % CaMKII deactivation rate (1/ms) - increased for balance
k_CaMK_trap = 0.001;     % Autophosphorylation rate (1/ms)
CaMKII_basal = 0.05;     % Basal CaMKII activity in SANC (elevated vs ventricle)

% CaMKII Effects on PLB (Thr17)
k_PLB_CaMK = 0.002;      % CaMKII phosphorylation rate (1/ms) - reduced
k_PLB_PP1_CaMK = 0.002;  % PP1 dephosphorylation of Thr17 (1/ms) - increased

% CaMKII Effects on RyR (Ser2814)
k_RyR_CaMK = 0.003;      % CaMKII phosphorylation rate (1/ms)
k_RyR_PP1_CaMK = 0.002;  % PP1 dephosphorylation rate (1/ms)
RyR_CaMK_effect = 2.0;   % Max fold-increase in ks from CaMKII

% CaMKII Effects on ICaL (facilitation)
k_ICaL_CaMK_f = 0.002;   % Facilitation rate (1/ms)
k_ICaL_CaMK_b = 0.001;   % Recovery rate (1/ms)
ICaL_CaMK_effect = 1.4;  % Max fold-increase in gCaL from CaMKII

% CaMKII Effects on SERCA
SERCA_CaMK_Vmax = 1.5;   % Max fold-increase in Vmax
SERCA_CaMK_Km = 0.83;    % Fold-change in Km (decrease)

% =====================================================
% PHASE 3: ENHANCED SOCE WITH STIM1 DYNAMICS
% Reference: Liu et al. 2015, Ju et al. 2007
% =====================================================

% STIM1 SR Ca2+ sensing
Kd_STIM1 = 0.25;         % STIM1 EF-hand Kd (mM) = 250 uM
n_STIM1 = 2;             % STIM1 Hill coefficient
tau_STIM1 = 50;          % STIM1 activation time constant (ms)

% Orai1/CRAC channel
g_Orai = 0.005;          % Orai conductance (nS/pF)
Km_Orai_STIM = 0.5;      % STIM1 EC50 for Orai activation
n_Orai = 2;              % Orai Hill coefficient for STIM1
E_Orai = 50;             % Orai reversal potential (mV) - Ca2+ selective
tau_Orai = 20;           % Orai gating time constant (ms)

% TRPC channels (DAG/store-operated)
g_TRPC = 0.01;           % TRPC conductance (nS/pF)
Km_TRPC_Ca = 0.0005;     % Ca2+ EC50 for TRPC (mM) = 0.5 uM
E_TRPC = 0;              % TRPC reversal (mV) - nonselective

% =====================================================
% PHASE 4: FULL IP3R MODEL WITH AC1/AC8 COUPLING
% Reference: Li-Rinzel model, Kapoor et al. 2015
% =====================================================

% IP3 Production (alpha1-AR / Gq / PLCbeta pathway)
phenylephrine_uM = 0;    % alpha1-AR agonist concentration
Km_PE = 1.0;             % PE EC50 (uM)
v_PLCb = 0.0005;         % PLCbeta IP3 production rate (mM/ms)
v_PLCd = 0.0001;         % PLCdelta Ca2+-dependent production (mM/ms)
Km_PLCd_Ca = 0.0003;     % PLCdelta Ca2+ EC50 (mM) = 0.3 uM

% IP3 Degradation
v_3K = 0.001;            % IP3-3K degradation rate (mM/ms)
v_5P = 0.0005;           % IP3-5P degradation rate (mM/ms)
Km_3K_Ca = 0.0004;       % 3K Ca2+ EC50 (mM)
Km_3K_IP3 = 0.001;       % 3K IP3 Km (mM)

% IP3R Gating (Li-Rinzel model)
d1_IP3R = 0.00013;       % IP3 dissociation constant (mM) = 0.13 uM
d2_IP3R = 0.001049;      % Ca2+ inhibition constant (mM) = 1.049 uM
d3_IP3R = 0.0009434;     % IP3 dissociation (inhibited) (mM)
d5_IP3R = 0.00008234;    % Ca2+ activation constant (mM) = 82.34 nM
a2_IP3R = 0.0002;        % Inactivation rate (1/ms)
k_IP3R_flux = 0.2;       % IP3R flux rate constant (1/ms)

% AC1 (Ca2+/CaM-stimulated)
Vmax_AC1 = 0.002;        % Max AC1 rate (uM cAMP/ms) - reduced for balance
Km_AC1_Ca = 0.00015;     % AC1 Ca2+ EC50 (mM) = 150 nM
n_AC1 = 2;               % AC1 Hill coefficient

% AC8 (Ca2+/CaM-stimulated, lower affinity)
Vmax_AC8 = 0.003;        % Max AC8 rate (uM cAMP/ms) - reduced for balance
Km_AC8_Ca = 0.0006;      % AC8 Ca2+ EC50 (mM) = 600 nM
n_AC8 = 2;               % AC8 Hill coefficient

% =====================================================
% PHASE 5: PIEZO1 THREE-STATE MARKOV MODEL
% Reference: Ogiermann et al. 2025
% =====================================================

% PIEZO1 Channel Properties
g_PIEZO1 = 0.01;         % PIEZO1 conductance (nS/pF)
E_PIEZO = -5;            % PIEZO1 reversal potential (mV)
P_Ca_PIEZO = 0.4;        % Ca2+ permeability fraction

% Stretch Activation
stretch = 1.0;           % Membrane stretch factor (1.0 = rest)
P50_PIEZO = 1.1;         % Half-activation stretch (10% above rest)
k_stretch = 0.05;        % Stretch sensitivity slope

% Markov Transition Rates
alpha_PIEZO_max = 0.1;   % Max C->O rate (1/ms)
beta_PIEZO = 0.02;       % O->C rate (1/ms)
gamma_PIEZO = 0.015;     % O->I rate (inactivation) (1/ms)
delta_PIEZO = 0.002;     % I->C rate (recovery) (1/ms)

% Voltage Dependence
V_half_PIEZO = -20;      % Voltage half-activation (mV)
k_V_PIEZO = 15;          % Voltage sensitivity (mV)

% =====================================================
% PHASE 6: CHOLINERGIC PATHWAY (IKACh)
% Reference: Lyashkov et al., DiFrancesco et al.
% =====================================================

% IKACh (Muscarinic K+ current)
g_KACh = 0.020;          % Max IKACh conductance (nS/pF) - tuned for ~10-20% rate reduction
ACh_nM = 0;              % Acetylcholine concentration (nM)
Km_KACh_ACh = 200;       % ACh EC50 for IKACh (nM) - increased to allow higher ACh doses
n_KACh = 1.5;            % IKACh Hill coefficient
tau_KACh_act = 50;       % IKACh activation time constant (ms)
tau_KACh_deact = 200;    % IKACh deactivation time constant (ms)

% =====================================================
% SK CHANNEL PARAMETERS (from previous version)
% =====================================================
gSK = 0.008;             % Max conductance (nS/pF)
KmSK = 0.0005;           % Ca EC50 (mM) = 0.5 uM
nSK = 4;                 % Hill coefficient (calmodulin cooperativity)

% =====================================================
% SPATIAL CRU / INDIVIDUAL RyR PLACEMENT
% Ported from Delphi SANC_CRU_EachRyR Set_CRUs.
% =====================================================
localCruHistogramFile = fullfile(fileparts(mfilename('fullpath')), 'experimental_data', 'Distributions.xlsx');
downloadCruHistogramFile = fullfile(getenv('USERPROFILE'), 'Downloads', 'Distributions.xlsx');
if exist(localCruHistogramFile, 'file')
    cruHistogramFile = localCruHistogramFile;
else
    cruHistogramFile = downloadCruHistogramFile;
end
cruHistogramSheet = 'control c21';
cruOptions = struct( ...
    'L_cell_approx_mkm', 54, ...
    'R_cell_approx_mkm', 3.5, ...
    'ryrDensity_per_mkm2', 67.65, ...
    'fixRyRDensity', true, ...
    'randomRotation', true, ...
    'randomSeed', 1);

if exist(cruHistogramFile, 'file')
    spatialCRU = buildDelphiCRUNetwork(cruHistogramFile, cruHistogramSheet, cruOptions);
    delphiGeom = spatialCRU.geometry;
    Lcell = delphiGeom.L_cell_mkm * 1e-6;
    Rcell = delphiGeom.R_cell_mkm * 1e-6;
    Vcell = delphiGeom.V_cell_mkm3 * 1e-3;
    Vsub = delphiGeom.V_sub_pL;
    VjSR = spatialCRU.V_JSR_total_pL;
    Vi = Vi_part * Vcell - Vsub;
    VnSR = VnSR_part * Vcell;
    Cm = C_pF_per_mkm2 * delphiGeom.S_cell_mkm2;
else
    warning('Spatial CRU histogram file not found. Using common-pool VjSR only.');
    spatialCRU = struct('enabled', false, ...
        'source', struct('file', cruHistogramFile, 'sheet', cruHistogramSheet));
end

% =====================================================
% BUILD PARAMETER STRUCTURE
% =====================================================
params = struct(...
    ... % Fixed Ion Concentrations
    'Cao', Cao, 'Ko', Ko, 'Nao', Nao, 'Nai', Nai, 'Mgi', Mgi, ...
    ... % Cell Compartments
    'Cm', Cm, 'CmVoltageScale', CmVoltageScale, ...
    'C_pF_per_mkm2', C_pF_per_mkm2, ...
    'Vcell', Vcell, 'Vsub', Vsub, 'VjSR', VjSR, 'Vi', Vi, 'VnSR', VnSR, ...
    ... % Nernst/Physical Constants
    'ET', ET, 'F', F, ...
    ... % Electric Potentials
    'ENa', ENa, 'EK', EK, 'EKs', EKs, 'ECaL', ECaL, 'ECaT', ECaT, 'Est', Est, ...
    ... % Conductances
    'gCaL', gCaL, 'gCaT', gCaT, 'gIf', gIf, 'VIfhalf', VIfhalf, 'gst', gst, ...
    'gKr', gKr, 'gKs', gKs, 'gto', gto, 'gsus', gsus, 'INaKmax', INaKmax, ...
    'kNCX', kNCX, 'gbCa', gbCa, 'gbNa', gbNa, ...
    ... % Ion Current Modulation
    'KmfCa', KmfCa, 'KmKp', KmKp, 'KmNap', KmNap, 'BfCa', BfCa, 'afCa', afCa, ...
    ... % NCX
    'K1ni', K1ni, 'K2ni', K2ni, 'K3ni', K3ni, 'K1no', K1no, 'K2no', K2no, ...
    'K3no', K3no, 'Kci', Kci, 'Kco', Kco, 'Kcni', Kcni, 'Qci', Qci, 'Qco', Qco, 'Qn', Qn, ...
    ... % Ca Diffusion
    'taudifCa', taudifCa, 'tautr', tautr, ...
    ... % SERCA
    'Kup', Kup, 'Pup', Pup, ...
    ... % RyR
    'koCa', koCa, 'kom', kom, 'kiCa', kiCa, 'kim', kim, 'EC50_SR', EC50_SR, ...
    'ks', ks, 'MaxSR', MaxSR, 'MinSR', MinSR, 'HSR', HSR, ...
    ... % Buffering
    'kbCM', kbCM, 'kbCQ', kbCQ, 'kbTC', kbTC, 'kbTMC', kbTMC, 'kbTMM', kbTMM, ...
    'kfCM', kfCM, 'kfCQ', kfCQ, 'kfTC', kfTC, 'kfTMC', kfTMC, 'kfTMM', kfTMM, ...
    'TCtot', TCtot, 'TMCtot', TMCtot, 'CQtot', CQtot, 'CMtot', CMtot, ...
    ... % PHASE 1: Behar-Yaniv cAMP-PKA
    'ISO_nM', ISO_nM, 'ISO_EC50', ISO_EC50, 'ISO_hill', ISO_hill, ...
    'k_ISO_max', k_ISO_max, 'k_ISO_basal', k_ISO_basal, ...
    'CCh_nM', CCh_nM, 'CCh_EC50', CCh_EC50, 'CCh_hill', CCh_hill, 'k_CCh_max', k_CCh_max, ...
    'tau_Gs', tau_Gs, 'tau_Gi', tau_Gi, ...
    'k_AC_Ca', k_AC_Ca, 'Km_AC_CaM', Km_AC_CaM, 'AC_basal', AC_basal, ...
    'Vmax_PDE', Vmax_PDE, 'Km_PDE', Km_PDE, 'PDE_basal', PDE_basal, 'kPDE_lin', kPDE_lin, ...
    'PKA_tot', PKA_tot, 'Km_PKA_cAMP', Km_PKA_cAMP, 'n_PKA', n_PKA, ...
    'k_PKA_f', k_PKA_f, 'k_PKA_b', k_PKA_b, ...
    'k_PLB_PKA', k_PLB_PKA, 'k_PLB_PP1', k_PLB_PP1, 'PLB_tot', PLB_tot, ...
    'PLB_steep_threshold', PLB_steep_threshold, 'PLB_hill1', PLB_hill1, 'PLB_Km1', PLB_Km1, ...
    'PLB_scale1', PLB_scale1, 'PLB_hill2', PLB_hill2, 'PLB_Km2', PLB_Km2, ...
    'PLB_scale2', PLB_scale2, 'PLB_offset2', PLB_offset2, ...
    'k_RyR_PKA', k_RyR_PKA, 'k_RyR_PP1', k_RyR_PP1, 'RyR_phos_effect', RyR_phos_effect, ...
    'k_ICaL_PKA', k_ICaL_PKA, 'k_ICaL_PP', k_ICaL_PP, 'ICaL_phos_effect', ICaL_phos_effect, ...
    'If_cAMP_shift_max', If_cAMP_shift_max, 'Km_If_cAMP', Km_If_cAMP, ...
    ... % PHASE 2: CaMKII
    'CaMKII_tot', CaMKII_tot, 'Km_CaM', Km_CaM, 'alpha_CaMK', alpha_CaMK, ...
    'beta_CaMK', beta_CaMK, 'k_CaMK_trap', k_CaMK_trap, 'CaMKII_basal', CaMKII_basal, ...
    'k_PLB_CaMK', k_PLB_CaMK, 'k_PLB_PP1_CaMK', k_PLB_PP1_CaMK, ...
    'k_RyR_CaMK', k_RyR_CaMK, 'k_RyR_PP1_CaMK', k_RyR_PP1_CaMK, 'RyR_CaMK_effect', RyR_CaMK_effect, ...
    'k_ICaL_CaMK_f', k_ICaL_CaMK_f, 'k_ICaL_CaMK_b', k_ICaL_CaMK_b, 'ICaL_CaMK_effect', ICaL_CaMK_effect, ...
    'SERCA_CaMK_Vmax', SERCA_CaMK_Vmax, 'SERCA_CaMK_Km', SERCA_CaMK_Km, ...
    ... % PHASE 3: SOCE/STIM1/Orai
    'Kd_STIM1', Kd_STIM1, 'n_STIM1', n_STIM1, 'tau_STIM1', tau_STIM1, ...
    'g_Orai', g_Orai, 'Km_Orai_STIM', Km_Orai_STIM, 'n_Orai', n_Orai, 'E_Orai', E_Orai, 'tau_Orai', tau_Orai, ...
    'g_TRPC', g_TRPC, 'Km_TRPC_Ca', Km_TRPC_Ca, 'E_TRPC', E_TRPC, ...
    ... % PHASE 4: IP3R/AC1/AC8
    'phenylephrine_uM', phenylephrine_uM, 'Km_PE', Km_PE, 'v_PLCb', v_PLCb, 'v_PLCd', v_PLCd, 'Km_PLCd_Ca', Km_PLCd_Ca, ...
    'v_3K', v_3K, 'v_5P', v_5P, 'Km_3K_Ca', Km_3K_Ca, 'Km_3K_IP3', Km_3K_IP3, ...
    'd1_IP3R', d1_IP3R, 'd2_IP3R', d2_IP3R, 'd3_IP3R', d3_IP3R, 'd5_IP3R', d5_IP3R, ...
    'a2_IP3R', a2_IP3R, 'k_IP3R_flux', k_IP3R_flux, ...
    'Vmax_AC1', Vmax_AC1, 'Km_AC1_Ca', Km_AC1_Ca, 'n_AC1', n_AC1, ...
    'Vmax_AC8', Vmax_AC8, 'Km_AC8_Ca', Km_AC8_Ca, 'n_AC8', n_AC8, ...
    ... % PHASE 5: PIEZO1
    'g_PIEZO1', g_PIEZO1, 'E_PIEZO', E_PIEZO, 'P_Ca_PIEZO', P_Ca_PIEZO, ...
    'stretch', stretch, 'P50_PIEZO', P50_PIEZO, 'k_stretch', k_stretch, ...
    'alpha_PIEZO_max', alpha_PIEZO_max, 'beta_PIEZO', beta_PIEZO, ...
    'gamma_PIEZO', gamma_PIEZO, 'delta_PIEZO', delta_PIEZO, ...
    'V_half_PIEZO', V_half_PIEZO, 'k_V_PIEZO', k_V_PIEZO, ...
    ... % PHASE 6: IKACh
    'g_KACh', g_KACh, 'ACh_nM', ACh_nM, 'Km_KACh_ACh', Km_KACh_ACh, ...
    'n_KACh', n_KACh, 'tau_KACh_act', tau_KACh_act, 'tau_KACh_deact', tau_KACh_deact, ...
    ... % SK Channels
    'gSK', gSK, 'KmSK', KmSK, 'nSK', nSK, ...
    ... % Spatial CRU network
    'CRU', spatialCRU);

% =====================================================
% INITIAL CONDITIONS (53 states)
% =====================================================
y0 = zeros(53, 1);

% Original 29 states from Maltsev 2009
y0(1) = 0.0001;      % Cai (mM)
y0(2) = 0.000223;    % Casub (mM)
y0(3) = 0.029;       % CajSR (mM)
y0(4) = 1.35;        % CanSR (mM)
y0(5) = 0.02;        % fTC
y0(6) = 0.22;        % fTMC
y0(7) = 0.69;        % fTMM
y0(8) = 0.042;       % fCMi
y0(9) = 0.089;       % fCMs
y0(10) = 0.032;      % fCQ
y0(11) = 0.7499955;  % R (RyR)
y0(12) = 3.4e-6;     % O (RyR)
y0(13) = 1.1e-6;     % I (RyR)
y0(14) = 0.25;       % RI (RyR)
y0(15) = -65;        % Vm (mV)
y0(16) = 0;          % dL
y0(17) = 1;          % fL
y0(18) = 1;          % fCa
y0(19) = 0;          % paF
y0(20) = 0;          % paS
y0(21) = 1;          % pi
y0(22) = 0;          % n
y0(23) = 1;          % y (If)
y0(24) = 0;          % dT
y0(25) = 1;          % fT
y0(26) = 1;          % q
y0(27) = 0;          % r
y0(28) = 0;          % qa
y0(29) = 1;          % qi

% New Phase 1: cAMP-PKA states (y30-y38)
y0(30) = 0.2;        % cAMP (uM)
y0(31) = 0.1;        % PKA_act (fraction)
y0(32) = 0.1;        % PLB_PKAp (fraction)
y0(33) = 0.05;       % RyR_PKAp (fraction)
y0(34) = 0.05;       % ICaL_PKAp (fraction)
y0(35) = 0.05;       % Gs_act (fraction)
y0(36) = 0.0;        % Gi_act (fraction)
y0(37) = 0.01;       % AC_act (uM/ms)
y0(38) = 1.0;        % PDE_act (relative)

% New Phase 2: CaMKII states (y39-y44)
y0(39) = 0.05;       % CaMKII_act (fraction)
y0(40) = 0.02;       % CaMKII_trap (fraction)
y0(41) = 0.1;        % PLB_CaMKp (fraction)
y0(42) = 0.1;        % RyR_CaMKp (fraction)
y0(43) = 0.05;       % ICaL_CaMKp (fraction)
y0(44) = 0.0;        % INa_CaMKp (fraction)

% New Phase 3: SOCE/STIM1 states (y45-y46)
y0(45) = 0.1;        % STIM1_act (fraction)
y0(46) = 0.05;       % Orai_open (fraction)

% New Phase 4: IP3R states (y47-y50)
y0(47) = 0.0001;     % IP3 (mM)
y0(48) = 0.8;        % h_IP3R (fraction)
y0(49) = 0.1;        % AC1_act (fraction)
y0(50) = 0.1;        % AC8_act (fraction)

% New Phase 5: PIEZO1 states (y51-y52)
y0(51) = 0.0;        % PIEZO_O (fraction)
y0(52) = 0.0;        % PIEZO_I (fraction)

% New Phase 6: IKACh state (y53)
y0(53) = 0.0;        % IKACh_act (fraction)

% =====================================================
% STEADY STATE INITIAL CONDITIONS (approximate)
% =====================================================
y0SS = y0;  % Use default for now; can be updated after reaching steady state

% =====================================================
% RUN THE SIMULATION
% =====================================================
if ~strcmpi(getenv('MALTSEV_SETUP_ONLY'), '1')
    [t, y] = ode15s(@(t,y) Maltsev2009ODE_extended(t, y, params), [0 1000*5], y0);

    % =====================================================
    % OPTIONAL: PLOT RESULTS
    % =====================================================
    figure;
    subplot(3,1,1);
    plot(t, y(:,15));
    xlabel('Time (ms)');
    ylabel('Vm (mV)');
    title('Membrane Potential');

    subplot(3,1,2);
    plot(t, y(:,2)*1e6);
    xlabel('Time (ms)');
    ylabel('Casub (nM)');
    title('Subsarcolemmal Ca2+');

    subplot(3,1,3);
    plot(t, y(:,30), t, y(:,31), t, y(:,39));
    xlabel('Time (ms)');
    ylabel('Activity');
    legend('cAMP (uM)', 'PKA act', 'CaMKII act');
    title('Signaling Molecules');
end
