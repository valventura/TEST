%% SENSITIVITY ANALYSIS: 4 NOVEL MECHANISMS
% Systematic analysis of SOCE, IP3R, SK, and PIEZO channels
%
% Tests:
%   1. Baseline characterization (each channel zeroed)
%   2. Parameter sweeps (0x, 0.5x, 1x, 2x, 5x, 10x)
%   3. Combined effects
%
% Written: January 16, 2026

clear; clc;
addpath(pwd);

fprintf('============================================================\n');
fprintf('SENSITIVITY ANALYSIS: 4 NOVEL MECHANISMS\n');
fprintf('SOCE, IP3R, SK Channels, PIEZO Channels\n');
fprintf('============================================================\n\n');

%% Setup
params_base = params_Severi_If();
duration = 5000;  % ms

options = odeset('RelTol', 1e-7, 'AbsTol', 1e-9, 'MaxStep', 0.5);

y0 = [0.0001; 0.000223; 0.029; 1.35; 0.02; 0.22; 0.69; 0.042; 0.089; 0.032;
      0.7499955; 3.4e-6; 1.1e-6; 0.25; -65; 0; 1; 1; 0; 0; 1; 0; 1; 0; 1; 1; 0; 0; 1; 0; 0];

%% Helper function for running simulation
run_sim = @(p) run_single_sim(p, y0, duration, options);

%% ========================================
%% SECTION 1: BASELINE CHARACTERIZATION
%% ========================================
fprintf('=== SECTION 1: BASELINE CHARACTERIZATION ===\n\n');

% Get baseline values
fprintf('Default conductances:\n');
fprintf('  gSOCE  = %.4f nS/pF\n', params_base.gSOCE);
fprintf('  kIP3   = %.4f (IP3R release rate)\n', params_base.kIP3);
fprintf('  gSK    = %.4f nS/pF\n', params_base.gSK);
fprintf('  gPIEZO = %.4f nS/pF (stretch=%.1f)\n\n', params_base.gPIEZO, params_base.stretch);

% Run baseline
fprintf('Running baseline simulation...\n');
[baseline] = run_sim(params_base);
fprintf('Baseline: Rate=%.1f bpm, CL=%.1f ms, MDP=%.1f mV, APA=%.1f mV, dV/dt=%.2f V/s\n\n', ...
    baseline.rate, baseline.CL, baseline.MDP, baseline.APA, baseline.dVdt);

% Test each channel individually zeroed
fprintf('Individual channel knockout:\n');
fprintf('%-12s  %8s  %8s  %8s  %8s  %8s  %10s\n', ...
    'Condition', 'Rate', 'CL', 'MDP', 'APA', 'dV/dt', 'Rate_chg');
fprintf('%-12s  %8s  %8s  %8s  %8s  %8s  %10s\n', ...
    repmat('-',1,12), repmat('-',1,8), repmat('-',1,8), repmat('-',1,8), ...
    repmat('-',1,8), repmat('-',1,8), repmat('-',1,10));

% Baseline row
fprintf('%-12s  %8.1f  %8.1f  %8.1f  %8.1f  %8.2f  %10s\n', ...
    'Baseline', baseline.rate, baseline.CL, baseline.MDP, baseline.APA, baseline.dVdt, '-');

% SOCE knockout
params_test = params_base;
params_test.gSOCE = 0;
r = run_sim(params_test);
fprintf('%-12s  %8.1f  %8.1f  %8.1f  %8.1f  %8.2f  %+9.1f%%\n', ...
    'No SOCE', r.rate, r.CL, r.MDP, r.APA, r.dVdt, (r.rate-baseline.rate)/baseline.rate*100);

% IP3R knockout
params_test = params_base;
params_test.kIP3 = 0;
r = run_sim(params_test);
fprintf('%-12s  %8.1f  %8.1f  %8.1f  %8.1f  %8.2f  %+9.1f%%\n', ...
    'No IP3R', r.rate, r.CL, r.MDP, r.APA, r.dVdt, (r.rate-baseline.rate)/baseline.rate*100);

% SK knockout
params_test = params_base;
params_test.gSK = 0;
r = run_sim(params_test);
fprintf('%-12s  %8.1f  %8.1f  %8.1f  %8.1f  %8.2f  %+9.1f%%\n', ...
    'No SK', r.rate, r.CL, r.MDP, r.APA, r.dVdt, (r.rate-baseline.rate)/baseline.rate*100);

% PIEZO knockout (already inactive at stretch=1.0)
params_test = params_base;
params_test.gPIEZO = 0;
r = run_sim(params_test);
fprintf('%-12s  %8.1f  %8.1f  %8.1f  %8.1f  %8.2f  %+9.1f%%\n', ...
    'No PIEZO', r.rate, r.CL, r.MDP, r.APA, r.dVdt, (r.rate-baseline.rate)/baseline.rate*100);

% All 4 knocked out
params_test = params_base;
params_test.gSOCE = 0;
params_test.kIP3 = 0;
params_test.gSK = 0;
params_test.gPIEZO = 0;
r = run_sim(params_test);
fprintf('%-12s  %8.1f  %8.1f  %8.1f  %8.1f  %8.2f  %+9.1f%%\n', ...
    'All KO', r.rate, r.CL, r.MDP, r.APA, r.dVdt, (r.rate-baseline.rate)/baseline.rate*100);

%% ========================================
%% SECTION 2: PARAMETER SWEEPS
%% ========================================
fprintf('\n=== SECTION 2: PARAMETER SWEEPS ===\n\n');

scales = [0, 0.5, 1, 2, 5, 10];

% --- SOCE Sweep ---
fprintf('--- gSOCE Sensitivity ---\n');
fprintf('Scale    gSOCE     Rate     CL      MDP      APA    dV/dt   Chg\n');
fprintf('-----   ------    -----   -----   ------   -----   -----   ---\n');

for s = scales
    params_test = params_base;
    params_test.gSOCE = params_base.gSOCE * s;
    r = run_sim(params_test);
    fprintf('%5.1fx   %.4f   %5.1f   %5.1f   %6.1f   %5.1f   %5.2f   %+.1f%%\n', ...
        s, params_test.gSOCE, r.rate, r.CL, r.MDP, r.APA, r.dVdt, ...
        (r.rate-baseline.rate)/baseline.rate*100);
end

% --- IP3R Sweep ---
fprintf('\n--- kIP3 (IP3R) Sensitivity ---\n');
fprintf('Scale    kIP3      Rate     CL      MDP      APA    dV/dt   Chg\n');
fprintf('-----   ------    -----   -----   ------   -----   -----   ---\n');

for s = scales
    params_test = params_base;
    params_test.kIP3 = params_base.kIP3 * s;
    r = run_sim(params_test);
    fprintf('%5.1fx   %.4f   %5.1f   %5.1f   %6.1f   %5.1f   %5.2f   %+.1f%%\n', ...
        s, params_test.kIP3, r.rate, r.CL, r.MDP, r.APA, r.dVdt, ...
        (r.rate-baseline.rate)/baseline.rate*100);
end

% --- SK Sweep ---
fprintf('\n--- gSK Sensitivity ---\n');
fprintf('Scale    gSK       Rate     CL      MDP      APA    dV/dt   Chg\n');
fprintf('-----   ------    -----   -----   ------   -----   -----   ---\n');

for s = scales
    params_test = params_base;
    params_test.gSK = params_base.gSK * s;
    r = run_sim(params_test);
    fprintf('%5.1fx   %.4f   %5.1f   %5.1f   %6.1f   %5.1f   %5.2f   %+.1f%%\n', ...
        s, params_test.gSK, r.rate, r.CL, r.MDP, r.APA, r.dVdt, ...
        (r.rate-baseline.rate)/baseline.rate*100);
end

% --- PIEZO Sweep (need stretch > 1.0 to activate) ---
fprintf('\n--- gPIEZO Sensitivity (with stretch=1.15) ---\n');
fprintf('Scale    gPIEZO    Rate     CL      MDP      APA    dV/dt   Chg\n');
fprintf('-----   ------    -----   -----   ------   -----   -----   ---\n');

% First show baseline with stretch
params_stretch = params_base;
params_stretch.stretch = 1.15;
baseline_stretch = run_sim(params_stretch);
fprintf('Baseline with stretch=1.15: Rate=%.1f bpm\n\n', baseline_stretch.rate);

for s = scales
    params_test = params_base;
    params_test.stretch = 1.15;  % Activate PIEZO
    params_test.gPIEZO = params_base.gPIEZO * s;
    r = run_sim(params_test);
    fprintf('%5.1fx   %.4f   %5.1f   %5.1f   %6.1f   %5.1f   %5.2f   %+.1f%%\n', ...
        s, params_test.gPIEZO, r.rate, r.CL, r.MDP, r.APA, r.dVdt, ...
        (r.rate-baseline_stretch.rate)/baseline_stretch.rate*100);
end

%% ========================================
%% SECTION 3: COMBINED EFFECTS
%% ========================================
fprintf('\n=== SECTION 3: COMBINED EFFECTS ===\n\n');

% Test physiologically relevant combinations
fprintf('Combination Effects:\n');
fprintf('%-30s  %8s  %8s  %8s  %8s\n', 'Condition', 'Rate', 'MDP', 'APA', 'Change');
fprintf('%-30s  %8s  %8s  %8s  %8s\n', repmat('-',1,30), repmat('-',1,8), ...
    repmat('-',1,8), repmat('-',1,8), repmat('-',1,8));

% Baseline
fprintf('%-30s  %8.1f  %8.1f  %8.1f  %8s\n', 'Baseline', baseline.rate, baseline.MDP, baseline.APA, '-');

% Enhanced Ca release (IP3R + SOCE up)
params_test = params_base;
params_test.kIP3 = params_base.kIP3 * 2;
params_test.gSOCE = params_base.gSOCE * 2;
r = run_sim(params_test);
fprintf('%-30s  %8.1f  %8.1f  %8.1f  %+7.1f%%\n', 'Enhanced Ca (2x IP3R+SOCE)', ...
    r.rate, r.MDP, r.APA, (r.rate-baseline.rate)/baseline.rate*100);

% Enhanced SK (mimics high Ca environment)
params_test = params_base;
params_test.gSK = params_base.gSK * 5;
r = run_sim(params_test);
fprintf('%-30s  %8.1f  %8.1f  %8.1f  %+7.1f%%\n', 'Enhanced SK (5x)', ...
    r.rate, r.MDP, r.APA, (r.rate-baseline.rate)/baseline.rate*100);

% Mechanical stretch (PIEZO activation)
params_test = params_base;
params_test.stretch = 1.2;
params_test.gPIEZO = params_base.gPIEZO * 2;
r = run_sim(params_test);
fprintf('%-30s  %8.1f  %8.1f  %8.1f  %+7.1f%%\n', 'Stretch (1.2, 2x PIEZO)', ...
    r.rate, r.MDP, r.APA, (r.rate-baseline.rate)/baseline.rate*100);

% All enhanced
params_test = params_base;
params_test.gSOCE = params_base.gSOCE * 2;
params_test.kIP3 = params_base.kIP3 * 2;
params_test.gSK = params_base.gSK * 2;
params_test.stretch = 1.15;
params_test.gPIEZO = params_base.gPIEZO * 2;
r = run_sim(params_test);
fprintf('%-30s  %8.1f  %8.1f  %8.1f  %+7.1f%%\n', 'All 2x enhanced', ...
    r.rate, r.MDP, r.APA, (r.rate-baseline.rate)/baseline.rate*100);

% Balanced (SOCE/IP3 up, SK up to counterbalance)
params_test = params_base;
params_test.gSOCE = params_base.gSOCE * 3;
params_test.kIP3 = params_base.kIP3 * 3;
params_test.gSK = params_base.gSK * 3;
r = run_sim(params_test);
fprintf('%-30s  %8.1f  %8.1f  %8.1f  %+7.1f%%\n', 'Balanced 3x (SOCE+IP3+SK)', ...
    r.rate, r.MDP, r.APA, (r.rate-baseline.rate)/baseline.rate*100);

%% ========================================
%% SECTION 4: Ca TRANSIENT ANALYSIS
%% ========================================
fprintf('\n=== SECTION 4: Ca TRANSIENT ANALYSIS ===\n\n');

fprintf('%-20s  %10s  %10s  %10s\n', 'Condition', 'Peak Casub', 'Mean Casub', 'Peak CajSR');
fprintf('%-20s  %10s  %10s  %10s\n', repmat('-',1,20), repmat('-',1,10), ...
    repmat('-',1,10), repmat('-',1,10));

conditions = {
    'Baseline', params_base;
    'No SOCE', setfield(params_base, 'gSOCE', 0);
    'No IP3R', setfield(params_base, 'kIP3', 0);
    'No SK', setfield(params_base, 'gSK', 0);
    '2x SOCE', setfield(params_base, 'gSOCE', params_base.gSOCE*2);
    '2x IP3R', setfield(params_base, 'kIP3', params_base.kIP3*2);
    '2x SK', setfield(params_base, 'gSK', params_base.gSK*2);
};

for i = 1:size(conditions, 1)
    name = conditions{i,1};
    p = conditions{i,2};

    [t, y] = ode15s(@(t,y) Maltsev2009ODE_Severi_If(t, y, p), [0 duration], y0, options);

    % Last 1000 ms
    mask = t > duration - 1000;
    Casub = y(mask, 2);
    CajSR = y(mask, 3);

    fprintf('%-20s  %10.6f  %10.6f  %10.4f\n', name, max(Casub), mean(Casub), max(CajSR));
end

%% ========================================
%% SUMMARY
%% ========================================
fprintf('\n============================================================\n');
fprintf('SUMMARY: NOVEL MECHANISMS IMPACT\n');
fprintf('============================================================\n\n');

fprintf('1. SOCE (Store-Operated Ca Entry):\n');
fprintf('   - Minimal impact at baseline conductance (gSOCE=0.003)\n');
fprintf('   - Provides Ca entry when SR is depleted\n');
fprintf('   - 10x increase: small rate effect expected\n\n');

fprintf('2. IP3R (IP3 Receptors):\n');
fprintf('   - Currently inactive (IP3=0 at baseline)\n');
fprintf('   - Would provide additional SR Ca release if IP3 elevated\n');
fprintf('   - Requires IP3 signaling pathway activation\n\n');

fprintf('3. SK Channels (Ca-activated K+):\n');
fprintf('   - Provides repolarizing current during high Ca\n');
fprintf('   - Knockout expected to slightly increase rate\n');
fprintf('   - Enhancement expected to slow rate and deepen MDP\n\n');

fprintf('4. PIEZO Channels (Mechanosensitive):\n');
fprintf('   - Inactive at rest (stretch=1.0)\n');
fprintf('   - Activated by mechanical stretch >1.0\n');
fprintf('   - Would depolarize and increase rate under stretch\n\n');

fprintf('Overall: These 4 mechanisms provide modulatory effects but\n');
fprintf('are NOT primary pacemaking drivers. The core coupled-clock\n');
fprintf('(ICaL/ICaT/If + SERCA/RyR) remains dominant.\n');

fprintf('\n============================================================\n');
fprintf('Analysis complete.\n');
fprintf('============================================================\n');

%% Helper function
function result = run_single_sim(params, y0, duration, options)
    try
        [t, y] = ode15s(@(t,y) Maltsev2009ODE_Severi_If(t, y, params), [0 duration], y0, options);
        Vm = y(:, 15);
        [rate, CL, AP_data] = calculate_firing_rate(t, Vm);

        result.rate = rate;
        result.CL = CL;
        result.MDP = AP_data.MDP;
        result.APA = AP_data.APA;
        result.dVdt = AP_data.dVdt_max;
        result.t = t;
        result.y = y;
    catch ME
        result.rate = NaN;
        result.CL = NaN;
        result.MDP = NaN;
        result.APA = NaN;
        result.dVdt = NaN;
        warning('Simulation failed: %s', ME.message);
    end
end
