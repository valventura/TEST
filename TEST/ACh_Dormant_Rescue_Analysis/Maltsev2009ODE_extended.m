% Maltsev2009ODE_extended.m
%
% Extended SANC model with 53 state variables implementing 7 signaling modules:
%   1. Behar-Yaniv cAMP-PKA cascade (Phase 1)
%   2. CaMKII signaling pathway (Phase 2)
%   3. Enhanced SOCE with STIM1 dynamics (Phase 3)
%   4. Full IP3R gating with AC1/AC8 coupling (Phase 4)
%   5. PIEZO1 Markov model (Phase 5)
%   6. Cholinergic (ACh/IKACh) pathway (Phase 6)
%   7. SK channels (previously implemented)
%
% Based on:
%   - Maltsev & Lakatta 2009 (base model, 29 states)
%   - Behar & Yaniv 2016 (cAMP-PKA)
%   - Hund-Rudy/Soltis-Saucerman (CaMKII)
%   - Li-Rinzel (IP3R gating)
%
% State Variables (53 total):
%   y1-y29:  Original Maltsev 2009 states
%   y30-y38: Phase 1 - cAMP-PKA signaling
%   y39-y44: Phase 2 - CaMKII signaling
%   y45-y46: Phase 3 - SOCE/STIM1/Orai
%   y47-y50: Phase 4 - IP3R/AC1/AC8
%   y51-y52: Phase 5 - PIEZO1 Markov
%   y53:     Phase 6 - IKACh
%
% Extended: January 14, 2026

function dy0dt = Maltsev2009ODE_extended(t, y0, x)

% =====================================================
% EXTRACT STATE VARIABLES
% =====================================================

% Original 29 states
Cai = y0(1);
Casub = y0(2);
CajSR = y0(3);
CanSR = y0(4);
fTC = y0(5);
fTMC = y0(6);
fTMM = y0(7);
fCMi = y0(8);
fCMs = y0(9);
fCQ = y0(10);
R = y0(11);
O = y0(12);
I = y0(13);
RI = y0(14);
Vm = y0(15);
dL = y0(16);
fL = y0(17);
fCa = y0(18);
paF = y0(19);
paS = y0(20);
pi_var = y0(21);  % renamed to avoid conflict with pi constant
n = y0(22);
y_If = y0(23);    % renamed to avoid conflict with y vector
dT = y0(24);
fT = y0(25);
q = y0(26);
r = y0(27);
qa = y0(28);
qi = y0(29);

% Phase 1: cAMP-PKA states
cAMP = y0(30);
PKA_act = y0(31);
PLB_PKAp = y0(32);
RyR_PKAp = y0(33);
ICaL_PKAp = y0(34);
Gs_act = y0(35);
Gi_act = y0(36);
AC_act = y0(37);
PDE_act = y0(38);

% Phase 2: CaMKII states
CaMKII_act = y0(39);
CaMKII_trap = y0(40);
PLB_CaMKp = y0(41);
RyR_CaMKp = y0(42);
ICaL_CaMKp = y0(43);
INa_CaMKp = y0(44);

% Phase 3: SOCE/STIM1 states
STIM1_act = y0(45);
Orai_open = y0(46);

% Phase 4: IP3R states
IP3 = y0(47);
h_IP3R = y0(48);
AC1_act = y0(49);
AC8_act = y0(50);

% Phase 5: PIEZO1 states
PIEZO_O = y0(51);
PIEZO_I = y0(52);

% Phase 6: IKACh state
IKACh_act = y0(53);

if isfield(x, 'CmVoltageScale')
    Cm_voltage = x.Cm * x.CmVoltageScale;
else
    Cm_voltage = x.Cm;
end

% =====================================================
% PHASE 1: BEHAR-YANIV cAMP-PKA SIGNALING
% =====================================================

% === Beta-AR / ISO activation ===
k_ISO = x.k_ISO_basal + x.k_ISO_max * x.ISO_nM^x.ISO_hill / ...
        (x.ISO_EC50^x.ISO_hill + x.ISO_nM^x.ISO_hill);

% === Muscarinic / CCh inhibition ===
k_CCh = x.k_CCh_max * x.CCh_nM^x.CCh_hill / ...
        (x.CCh_EC50^x.CCh_hill + x.CCh_nM^x.CCh_hill + 1e-10);

% === Gs/Gi protein dynamics ===
Gs_inf = k_ISO / (k_ISO + 0.01);
dGs_act_dt = (Gs_inf - Gs_act) / x.tau_Gs;

Gi_inf = k_CCh / (k_CCh + 0.01);
dGi_act_dt = (Gi_inf - Gi_act) / x.tau_Gi;

% === Adenylyl Cyclase activity ===
% Ca/CaM component (AC1/AC8 - calculated later in Phase 4)
CaM_bound = Casub^4 / (Casub^4 + x.Km_AC_CaM^4);
AC_CaM = x.k_AC_Ca * CaM_bound;

% GPCR component - coefficients scaled for physiological cAMP levels
% At max Gs (1.0), contribution should be ~0.01 uM/ms
AC_GPCR = x.AC_basal + Gs_act * 0.01 - Gi_act * 0.005;
AC_GPCR = max(AC_GPCR, 0);  % Ensure non-negative

% === cAMP dynamics ===
% Will add AC1/AC8 contribution after Phase 4 calculations
% PDE Option B: Michaelis-Menten + linear clearance (prevents runaway cAMP)
PDE_mm = x.Vmax_PDE * x.PDE_basal * cAMP / (cAMP + x.Km_PDE);
PDE_rate = PDE_mm + x.kPDE_lin * cAMP;

% === PKA activation ===
PKA_inf = cAMP^x.n_PKA / (cAMP^x.n_PKA + x.Km_PKA_cAMP^x.n_PKA);
dPKA_act_dt = x.k_PKA_f * (PKA_inf - PKA_act);

% === PLB PKA-phosphorylation (Ser16) ===
dPLB_PKAp_dt = x.k_PLB_PKA * PKA_act * (1 - PLB_PKAp) - ...
               x.k_PLB_PP1 * PLB_PKAp;

% === PLB effect on SERCA (piecewise Hill - Behar 2016) ===
if PLB_PKAp <= x.PLB_steep_threshold
    F_PLB_PKA = x.PLB_scale1 * PLB_PKAp^x.PLB_hill1 / ...
                (x.PLB_Km1^x.PLB_hill1 + PLB_PKAp^x.PLB_hill1 + 1e-10);
else
    F_PLB_PKA = x.PLB_scale2 * PLB_PKAp^x.PLB_hill2 / ...
                (x.PLB_Km2^x.PLB_hill2 + PLB_PKAp^x.PLB_hill2 + 1e-10) - x.PLB_offset2;
end

% === RyR PKA-phosphorylation (Ser2808) ===
dRyR_PKAp_dt = x.k_RyR_PKA * PKA_act * (1 - RyR_PKAp) - ...
               x.k_RyR_PP1 * RyR_PKAp;
ks_PKA_factor = 1 + (x.RyR_phos_effect - 1) * RyR_PKAp;

% === ICaL PKA-phosphorylation ===
dICaL_PKAp_dt = x.k_ICaL_PKA * PKA_act * (1 - ICaL_PKAp) - ...
                x.k_ICaL_PP * ICaL_PKAp;
gCaL_PKA_factor = 1 + (x.ICaL_phos_effect - 1) * ICaL_PKAp;

% === If direct cAMP modulation ===
If_Vshift = x.If_cAMP_shift_max * cAMP / (cAMP + x.Km_If_cAMP);
VIfhalf_effective = x.VIfhalf + If_Vshift;

% =====================================================
% PHASE 2: CaMKII SIGNALING
% =====================================================

% === Calmodulin-Ca2+ binding ===
CaM_4Ca = Casub^4 / (Casub^4 + x.Km_CaM^4);

% === CaMKII activation with autophosphorylation ===
CaMKII_bound = max(CaMKII_act - CaMKII_trap, 0);  % Ca/CaM-bound fraction

dCaMKII_act_dt = x.alpha_CaMK * CaM_4Ca * (x.CaMKII_tot - CaMKII_act) - ...
                 x.beta_CaMK * CaMKII_bound;

dCaMKII_trap_dt = x.k_CaMK_trap * CaMKII_bound^2 - ...
                  x.beta_CaMK * CaMKII_trap;

% === CaMKII effective activity (includes basal) ===
CaMKII_eff = x.CaMKII_basal + (1 - x.CaMKII_basal) * CaMKII_act;

% === PLB CaMKII-phosphorylation (Thr17) ===
dPLB_CaMKp_dt = x.k_PLB_CaMK * CaMKII_eff * (1 - PLB_CaMKp) - ...
                x.k_PLB_PP1_CaMK * PLB_CaMKp;

% === RyR CaMKII-phosphorylation (Ser2814) ===
dRyR_CaMKp_dt = x.k_RyR_CaMK * CaMKII_eff * (1 - RyR_CaMKp) - ...
                x.k_RyR_PP1_CaMK * RyR_CaMKp;
ks_CaMK_factor = 1 + (x.RyR_CaMK_effect - 1) * RyR_CaMKp;

% === ICaL CaMKII facilitation ===
dICaL_CaMKp_dt = x.k_ICaL_CaMK_f * CaMKII_eff * (1 - ICaL_CaMKp) - ...
                 x.k_ICaL_CaMK_b * ICaL_CaMKp;
gCaL_CaMK_factor = 1 + (x.ICaL_CaMK_effect - 1) * ICaL_CaMKp;

% === INa CaMKII (placeholder - set to 0 for now) ===
dINa_CaMKp_dt = 0;

% === Combined phosphorylation effects ===
ks_total = x.ks * ks_PKA_factor * ks_CaMK_factor;
gCaL_total = x.gCaL * gCaL_PKA_factor * gCaL_CaMK_factor;

% === SERCA modulation by CaMKII (PLB-Thr17) ===
Pup_CaMK_factor = 1 + (x.SERCA_CaMK_Vmax - 1) * PLB_CaMKp;
Kup_CaMK_factor = 1 - (1 - x.SERCA_CaMK_Km) * PLB_CaMKp;

% === Combined PLB effect on SERCA ===
Pup_effective = x.Pup * (1 + F_PLB_PKA) * Pup_CaMK_factor;
Kup_effective = x.Kup * Kup_CaMK_factor;

% =====================================================
% PHASE 3: ENHANCED SOCE WITH STIM1 DYNAMICS
% =====================================================

% === STIM1 activation by SR depletion ===
STIM1_inf = x.Kd_STIM1^x.n_STIM1 / ...
            (CanSR^x.n_STIM1 + x.Kd_STIM1^x.n_STIM1);
dSTIM1_act_dt = (STIM1_inf - STIM1_act) / x.tau_STIM1;

% === Orai channel gating ===
Orai_inf = STIM1_act^x.n_Orai / ...
           (STIM1_act^x.n_Orai + x.Km_Orai_STIM^x.n_Orai + 1e-10);
dOrai_open_dt = (Orai_inf - Orai_open) / x.tau_Orai;

% === SOCE current (Orai-mediated) ===
I_Orai = x.Cm * x.g_Orai * Orai_open * (Vm - x.E_Orai);

% === TRPC current (Ca2+-activated component) ===
TRPC_act = Casub^2 / (Casub^2 + x.Km_TRPC_Ca^2);
I_TRPC = x.Cm * x.g_TRPC * TRPC_act * STIM1_act * (Vm - x.E_TRPC);

% === Total SOCE ===
I_SOCE = I_Orai + I_TRPC;

% =====================================================
% PHASE 4: FULL IP3R MODEL WITH AC1/AC8 COUPLING
% =====================================================

% === IP3 production ===
% alpha1-AR/PLCbeta pathway
PE_act = x.phenylephrine_uM / (x.phenylephrine_uM + x.Km_PE + 1e-10);
v_IP3_PLCb = x.v_PLCb * PE_act;

% Ca2+-dependent PLCdelta
v_IP3_PLCd = x.v_PLCd * Casub^2 / (Casub^2 + x.Km_PLCd_Ca^2);

% === IP3 degradation ===
% IP3-3K (Ca2+-dependent)
v_deg_3K = x.v_3K * Casub^4 / (Casub^4 + x.Km_3K_Ca^4) * ...
           IP3 / (IP3 + x.Km_3K_IP3);
% IP3-5P
v_deg_5P = x.v_5P * IP3;

dIP3_dt = v_IP3_PLCb + v_IP3_PLCd - v_deg_3K - v_deg_5P;

% === IP3R gating (Li-Rinzel) ===
m_IP3R = IP3 / (IP3 + x.d1_IP3R + 1e-10);
n_IP3R = Casub / (Casub + x.d5_IP3R);
Q2 = x.d2_IP3R * (IP3 + x.d1_IP3R) / (IP3 + x.d3_IP3R + 1e-10);
h_IP3R_inf = Q2 / (Q2 + Casub + 1e-10);
tau_h_IP3R = 1 / (x.a2_IP3R * (Q2 + Casub) + 1e-10);

dh_IP3R_dt = (h_IP3R_inf - h_IP3R) / tau_h_IP3R;

% === IP3R Ca2+ flux ===
P_open_IP3R = m_IP3R^3 * n_IP3R^3 * h_IP3R^3;
j_IP3R = x.k_IP3R_flux * P_open_IP3R * (CajSR - Casub);

% === AC1 activation (high Ca2+ affinity) ===
AC1_inf = Casub^x.n_AC1 / (Casub^x.n_AC1 + x.Km_AC1_Ca^x.n_AC1);
dAC1_act_dt = 0.01 * (AC1_inf - AC1_act);
v_AC1 = x.Vmax_AC1 * AC1_act;

% === AC8 activation (lower Ca2+ affinity) ===
AC8_inf = Casub^x.n_AC8 / (Casub^x.n_AC8 + x.Km_AC8_Ca^x.n_AC8);
dAC8_act_dt = 0.01 * (AC8_inf - AC8_act);
v_AC8 = x.Vmax_AC8 * AC8_act;

% === Total AC activity (now complete) ===
AC_total = AC_CaM + AC_GPCR + v_AC1 + v_AC8;

% === cAMP dynamics (complete with AC1/AC8) ===
dcAMP_dt = AC_total - PDE_rate;

% === AC_act state (tracks total AC for output) ===
dAC_act_dt = 0.01 * (AC_total - AC_act);

% === PDE_act state (placeholder - constant for now) ===
dPDE_act_dt = 0;

% =====================================================
% PHASE 5: PIEZO1 THREE-STATE MARKOV MODEL
% =====================================================

% === Stretch-dependent activation rate ===
% Only activate when stretch exceeds resting level (1.0)
if x.stretch > 1.0
    stretch_factor = 1 / (1 + exp(-(x.stretch - x.P50_PIEZO) / x.k_stretch));
else
    stretch_factor = 0;  % No activation at rest or compression
end
V_factor = 1 / (1 + exp(-(Vm - x.V_half_PIEZO) / x.k_V_PIEZO));
alpha_PIEZO = x.alpha_PIEZO_max * stretch_factor * V_factor;

% === Three-state Markov model ===
% C (closed) <-> O (open) -> I (inactivated) -> C
PIEZO_C = max(1 - PIEZO_O - PIEZO_I, 0);

dPIEZO_O_dt = alpha_PIEZO * PIEZO_C - ...
              (x.beta_PIEZO + x.gamma_PIEZO) * PIEZO_O;

dPIEZO_I_dt = x.gamma_PIEZO * PIEZO_O - x.delta_PIEZO * PIEZO_I;

% === PIEZO1 current ===
I_PIEZO1 = x.Cm * x.g_PIEZO1 * PIEZO_O * (Vm - x.E_PIEZO);

% === Ca2+ flux through PIEZO1 ===
I_PIEZO_Ca = x.P_Ca_PIEZO * I_PIEZO1;

% =====================================================
% PHASE 6: CHOLINERGIC PATHWAY (IKACh)
% =====================================================

% === IKACh activation ===
IKACh_inf = x.ACh_nM^x.n_KACh / (x.ACh_nM^x.n_KACh + x.Km_KACh_ACh^x.n_KACh + 1e-10);

if IKACh_inf > IKACh_act
    tau_IKACh = x.tau_KACh_act;
else
    tau_IKACh = x.tau_KACh_deact;
end
dIKACh_act_dt = (IKACh_inf - IKACh_act) / tau_IKACh;

% === IKACh current ===
I_KACh = x.Cm * x.g_KACh * IKACh_act * (Vm - x.EK);

% =====================================================
% SK CHANNELS (Ca-ACTIVATED K+ CURRENT)
% =====================================================

% Ca activation via Hill equation (calmodulin cooperativity, n=4)
SK_act = Casub^x.nSK / (Casub^x.nSK + x.KmSK^x.nSK);
% SK current (K+ selective)
ISK = x.Cm * x.gSK * SK_act * (Vm - x.EK);

% =====================================================
% ORIGINAL ION CURRENTS (with modifications)
% =====================================================

% L-type Ca current (pA) - with phosphorylation
ICaL = x.Cm * gCaL_total * (Vm - x.ECaL) * dL * fL * fCa;
dLInf = 1/(1+exp(-(Vm+13.5)/6));
fLInf = 1/(1+exp((Vm+35)/7.3));
if Vm == 0
    alphadL = -0.02839*(Vm+35)/(exp(-(Vm+35)/2.5)-1) + 4.8*0.0849;
elseif Vm == -35
    alphadL = 0.02839*2.5 - 0.0849*Vm/(exp(-Vm/4.8)-1);
else
    alphadL = -0.02839*(Vm+35)/(exp(-(Vm+35)/2.5)-1) - 0.0849*Vm/(exp(-Vm/4.8)-1);
end
if Vm == 5
    betadL = 0.01143*2.5;
else
    betadL = 0.01143*(Vm-5)/(exp((Vm-5)/2.5)-1);
end
taudL = 1/(alphadL+betadL);
taufL = 257.1*exp(-((Vm+32.5)/13.9)^2) + 44.3;
fCaInf = x.KmfCa/(x.KmfCa+Casub);
taufCa = fCaInf/x.afCa;

ddLdt = (dLInf-dL)/taudL;
dfLdt = (fLInf-fL)/taufL;
dfCadt = (fCaInf-fCa)/taufCa;

% T-type Ca current (pA)
ICaT = x.Cm*x.gCaT*(Vm-x.ECaT)*dT*fT;
dTInf = 1/(1+exp(-(Vm+26.3)/6.0));
fTInf = 1/(1+exp((Vm+61.7)/5.6));
taudT = 1/(1.068*exp((Vm+26.3)/30)+1.068*exp(-(Vm+26.3)/30));
taufT = 1/(0.0153*exp(-(Vm+61.7)/83.3)+0.015*exp((Vm+61.7)/15.38));

ddTdt = (dTInf-dT)/taudT;
dfTdt = (fTInf-fT)/taufT;

% Rapidly activating delayed rectifier K current (IKr) (pA)
IKr = x.Cm*x.gKr*(Vm-x.EK)*(0.6*paF+0.4*paS)*pi_var;
paInf = 1/(1+exp(-(Vm+23.2)/10.6));
piInf = 1/(1+exp((Vm+28.6)/17.1));
taupaF = 0.84655354/(0.0372*exp(Vm/15.9)+0.00096*exp(-Vm/22.5));
taupaS = 0.84655354/(0.0042*exp(Vm/17.0)+0.00015*exp(-Vm/21.6));
taupi = 1/(0.1*exp(-Vm/54.645)+0.656*exp(Vm/106.157));

dpaFdt = (paInf-paF)/taupaF;
dpaSdt = (paInf-paS)/taupaS;
dpidt = (piInf-pi_var)/taupi;

% Slowly activating delayed rectifier K current (IKs) (pA)
IKs = x.Cm*x.gKs*(Vm-x.EKs)*n^2;
alphan = 0.014/(1+exp(-(Vm-40)/9));
betan = 0.001*exp(-Vm/45);
nInf = alphan/(alphan+betan);
taun = 1/(alphan+betan);

dndt = (nInf-n)/taun;

% 4-aminopyridine-sensitive currents (I4AP=Ito+Isus) (pA)
Ito = x.Cm*x.gto*(Vm-x.EK)*q*r;
Isus = x.Cm*x.gsus*(Vm-x.EK)*r;
qInf = 1/(1+exp((Vm+49)/13));
rInf = 1/(1+exp(-(Vm-19.3)/15));
tauq = 39.102/(0.57*exp(-0.08*(Vm+44))+0.065*exp(0.1*(Vm+45.93)))+6.06;
taur = 14.40516/(1.037*exp(0.09*(Vm+30.61))+0.369*exp(-0.12*(Vm+23.84)))+2.75352;

dqdt = (qInf-q)/tauq;
drdt = (rInf-r)/taur;

% Hyperpolarization-activated, "funny" current (If) (pA)
% With cAMP-dependent voltage shift
yInf = 1 / (1 + exp((Vm - VIfhalf_effective) / 13.5));
tauy = 0.7166529/(exp(-(Vm+386.9)/45.302)+exp((Vm-73.08)/19.231));
IfNa = x.Cm * 0.3833 * x.gIf * (Vm - x.ENa) * y_If^2;
IfK = x.Cm * 0.6167 * x.gIf * (Vm - x.EK) * y_If^2;
If = IfNa + IfK;

dydt = (yInf-y_If)/tauy;

% Sustained inward current (Ist) (pA)
Ist = x.Cm*x.gst*(Vm-x.Est)*qa*qi;
qaInf = 1/(1+exp(-(Vm+57)/5));
alphaqa = 1/(0.15*exp(-Vm/11)+0.2*exp(-Vm/700));
betaqa = 1/(16*exp(Vm/8)+15*exp(Vm/50));
tauqa = 1/(alphaqa+betaqa);
alphaqi = 1/(3100*exp(Vm/13)+700*exp(Vm/70));
betaqi = 1/(95*exp(-Vm/10)+50*exp(-Vm/700))+0.000229/(1+exp(-Vm/5));
tauqi = 6.65/(alphaqi+betaqi);
qiInf_calc = alphaqi/(alphaqi+betaqi);

dqadt = (qaInf-qa)/tauqa;
dqidt = (qiInf_calc-qi)/tauqi;

% Na dependent background current (IbNa) (pA)
IbNa = x.Cm*x.gbNa*(Vm-x.ENa);

% Na-K pump current (INaK) (pA)
INaK = x.Cm*x.INaKmax/((1+(x.KmKp/x.Ko)^1.2)*(1+(x.KmNap/x.Nai)^1.3)*...
    (1+exp(-(Vm-x.ENa+120)/30)));

% Ca background current (IbCa) (pA)
IbCa = x.Cm*x.gbCa*(Vm-x.ECaL);

% Na-Ca exchanger current (INCX) (pA)
do = 1+(x.Cao/x.Kco)*(1+exp(x.Qco*Vm/x.ET))+(x.Nao/x.K1no)*(1+(x.Nao/x.K2no)*(1+x.Nao/x.K3no));
k43 = x.Nai/(x.K3ni+x.Nai);
k41 = exp(-x.Qn*Vm/(2*x.ET));
k34 = x.Nao/(x.K3no+x.Nao);
k21 = (x.Cao/x.Kco)*exp(x.Qco*Vm/x.ET)/do;
k23 = (x.Nao/x.K1no)*(x.Nao/x.K2no)*(1+x.Nao/x.K3no)*exp(-x.Qn*Vm/(2*x.ET))/do;
k32 = exp(x.Qn*Vm/(2*x.ET));
x1 = k34*k41*(k23+k21)+k21*k32*(k43+k41);
di = 1+(Casub/x.Kci)*(1+exp(-x.Qci*Vm/x.ET)+x.Nai/x.Kcni)+(x.Nai/x.K1ni)*(1+(x.Nai/x.K2ni)*(1+x.Nai/x.K3ni));
k12 = (Casub/x.Kci)*exp(-x.Qci*Vm/x.ET)/di;
k14 = (x.Nai/x.K1ni)*(x.Nai/x.K2ni)*(1+x.Nai/x.K3ni)*exp(x.Qn*Vm/(2*x.ET))/di;
x2 = k43*k32*(k14+k12)+k41*k12*(k34+k32);
x3 = k43*k14*(k23+k21)+k12*k23*(k43+k41);
x4 = k34*k23*(k14+k12)+k21*k14*(k34+k32);

INCX = x.Cm*x.kNCX*(k21*x2-k12*x1)/(x1+x2+x3+x4);
extraINCX_stochastic = 0;

% =====================================================
% RyR Ca RELEASE (with phosphorylation)
% =====================================================

jSRCarel = ks_total * O * (CajSR - Casub);  % mM/ms

if isfield(x, 'StochasticCRU') && isfield(x.StochasticCRU, 'enabled') && x.StochasticCRU.enabled
    stoch = x.StochasticCRU;
    idx = floor((t - stoch.t0_ms) / stoch.dt_ms) + 1;
    idx = min(max(idx, 1), numel(stoch.jSRCarel_mM_per_ms));
    jSRCarel = stoch.jSRCarel_mM_per_ms(idx);
    extraINCX_stochastic = stoch.extraINCX_pA(idx);
end

kCaSR = x.MaxSR - (x.MaxSR-x.MinSR)/(1+(x.EC50_SR/CajSR)^x.HSR);
koSRCa = x.koCa/kCaSR;
kiSRCa = x.kiCa*kCaSR;

dRdt = (x.kim*RI-kiSRCa*Casub*R) - (koSRCa*Casub^2*R-x.kom*O);
dOdt = (koSRCa*Casub^2*R-x.kom*O) - (kiSRCa*Casub*O-x.kim*I);
dIdt = (kiSRCa*Casub*O-x.kim*I) - (x.kom*I-koSRCa*Casub^2*RI);
dRIdt = (x.kom*I-koSRCa*Casub^2*RI) - (x.kim*RI-kiSRCa*Casub*R);

% =====================================================
% INTRACELLULAR Ca FLUXES
% =====================================================

jCa_dif = (Casub-Cai)/x.taudifCa;
jup = Pup_effective / (1 + Kup_effective/Cai);
jtr = (CanSR-CajSR)/x.tautr;

% =====================================================
% Ca BUFFERING
% =====================================================

dfTCdt = x.kfTC*Cai*(1-fTC) - x.kbTC*fTC;
dfTMCdt = x.kfTMC*Cai*(1-fTMC-fTMM) - x.kbTMC*fTMC;
dfTMMdt = x.kfTMM*x.Mgi*(1-fTMC-fTMM) - x.kbTMM*fTMM;
dfCMidt = x.kfCM*Cai*(1-fCMi) - x.kbCM*fCMi;
dfCMsdt = x.kfCM*Casub*(1-fCMs) - x.kbCM*fCMs;
dfCQdt = x.kfCQ*CajSR*(1-fCQ) - x.kbCQ*fCQ;

% =====================================================
% Ca CONCENTRATION DYNAMICS
% =====================================================

% Cytosolic Ca
dCaidt = (jCa_dif*x.Vsub - jup*x.VnSR)/x.Vi - ...
         (x.CMtot*dfCMidt + x.TCtot*dfTCdt + x.TMCtot*dfTMCdt);

% Subsarcolemmal Ca (includes RyR + IP3R + SOCE + PIEZO Ca fluxes)
% SOCE and PIEZO are nonselective cation channels - assume ~40% Ca permeability
dCasubdt = (jSRCarel + j_IP3R)*x.VjSR/x.Vsub - ...
           (ICaL + ICaT + IbCa - 2*(INCX + extraINCX_stochastic) - 0.4*I_SOCE - 0.4*I_PIEZO1)/(2*x.F*x.Vsub) - ...
           (jCa_dif + x.CMtot*dfCMsdt);

% Junctional SR Ca (depleted by RyR + IP3R)
dCajSRdt = jtr - (jSRCarel + j_IP3R) - x.CQtot*dfCQdt;

% Network SR Ca
dCanSRdt = jup - jtr*x.VjSR/x.VnSR;

% =====================================================
% MEMBRANE POTENTIAL
% =====================================================

% All currents: original + new (SOCE, SK, PIEZO, IKACh)
dVmdt = -(ICaL + ICaT + If + Ist + IKr + IKs + Ito + Isus + INaK + INCX + extraINCX_stochastic + IbCa + IbNa ...
         + I_SOCE + ISK + I_PIEZO1 + I_KACh)/Cm_voltage;

% =====================================================
% ASSEMBLE OUTPUT VECTOR (53 states)
% =====================================================

dy0dt = zeros(53, 1);

% Original 29 states
dy0dt(1) = dCaidt;
dy0dt(2) = dCasubdt;
dy0dt(3) = dCajSRdt;
dy0dt(4) = dCanSRdt;
dy0dt(5) = dfTCdt;
dy0dt(6) = dfTMCdt;
dy0dt(7) = dfTMMdt;
dy0dt(8) = dfCMidt;
dy0dt(9) = dfCMsdt;
dy0dt(10) = dfCQdt;
dy0dt(11) = dRdt;
dy0dt(12) = dOdt;
dy0dt(13) = dIdt;
dy0dt(14) = dRIdt;
dy0dt(15) = dVmdt;
dy0dt(16) = ddLdt;
dy0dt(17) = dfLdt;
dy0dt(18) = dfCadt;
dy0dt(19) = dpaFdt;
dy0dt(20) = dpaSdt;
dy0dt(21) = dpidt;
dy0dt(22) = dndt;
dy0dt(23) = dydt;
dy0dt(24) = ddTdt;
dy0dt(25) = dfTdt;
dy0dt(26) = dqdt;
dy0dt(27) = drdt;
dy0dt(28) = dqadt;
dy0dt(29) = dqidt;

% Phase 1: cAMP-PKA states
dy0dt(30) = dcAMP_dt;
dy0dt(31) = dPKA_act_dt;
dy0dt(32) = dPLB_PKAp_dt;
dy0dt(33) = dRyR_PKAp_dt;
dy0dt(34) = dICaL_PKAp_dt;
dy0dt(35) = dGs_act_dt;
dy0dt(36) = dGi_act_dt;
dy0dt(37) = dAC_act_dt;
dy0dt(38) = dPDE_act_dt;

% Phase 2: CaMKII states
dy0dt(39) = dCaMKII_act_dt;
dy0dt(40) = dCaMKII_trap_dt;
dy0dt(41) = dPLB_CaMKp_dt;
dy0dt(42) = dRyR_CaMKp_dt;
dy0dt(43) = dICaL_CaMKp_dt;
dy0dt(44) = dINa_CaMKp_dt;

% Phase 3: SOCE/STIM1 states
dy0dt(45) = dSTIM1_act_dt;
dy0dt(46) = dOrai_open_dt;

% Phase 4: IP3R states
dy0dt(47) = dIP3_dt;
dy0dt(48) = dh_IP3R_dt;
dy0dt(49) = dAC1_act_dt;
dy0dt(50) = dAC8_act_dt;

% Phase 5: PIEZO1 states
dy0dt(51) = dPIEZO_O_dt;
dy0dt(52) = dPIEZO_I_dt;

% Phase 6: IKACh state
dy0dt(53) = dIKACh_act_dt;

end
