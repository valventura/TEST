%% SENSITIVITY ANALYSIS FOR AP CHARACTERISTICS
% Tests how key parameters affect AP morphology using Severi 2012 If
%
% Based on Severi et al. 2012 J Physiol 590.18:4483-4499
% - More depolarized If activation (V1/2 = -52.5 mV)
% - Produces CL: 352 ms, MDP: -58 mV, APA: 80 mV, dV/dt: 7.1 V/s
%
% Sensitivity analysis parameters:
%   1. gIf - Funny current conductance
%   2. gCaL - L-type Ca current
%   3. gCaT - T-type Ca current (robustness)
%   4. gKr - Delayed rectifier
%   5. Pup - SR Ca pump (affects Ca clock)
%
% Written: January 16, 2026

clear; clc; close all;

%% Setup
fprintf('============================================\n');
fprintf('SENSITIVITY ANALYSIS - AP CHARACTERISTICS\n');
fprintf('Using Severi 2012 If Formulation\n');
fprintf('============================================\n\n');

% Create results directory
results_dir = fullfile(pwd, 'results_sensitivity');
if ~exist(results_dir, 'dir')
    mkdir(results_dir);
end

% Target experimental values from Severi 2012 Table 2
target = struct();
target.CL = 352;        % ms (325 +/- 42)
target.MDP = -58;       % mV (-56 +/- 6)
target.APA = 80;        % mV (87 +/- 6)
target.dVdt_max = 7.1;  % V/s (11.3 +/- 6.5)
target.APD50 = 108;     % ms (93 +/- 12)

%% ========================================================================
%% BASELINE SIMULATION WITH SEVERI If
%% ========================================================================
fprintf('Running baseline simulation with Severi If...\n');

params_base = params_Severi_If();
[t_base, y_base, res_base] = run_simulation_Severi(params_base, 'duration', 10000);

fprintf('Baseline Results:\n');
fprintf('  Rate:      %.1f bpm (target: 170 bpm)\n', res_base.rate_bpm);
fprintf('  CL:        %.1f ms (target: %.0f ms)\n', res_base.cycle_length_ms, target.CL);
fprintf('  MDP:       %.1f mV (target: %.0f mV)\n', res_base.MDP, target.MDP);
fprintf('  APA:       %.1f mV (target: %.0f mV)\n', res_base.APA, target.APA);
fprintf('  dV/dt max: %.2f V/s (target: %.1f V/s)\n', res_base.dVdt_max, target.dVdt_max);
fprintf('\n');

%% ========================================================================
%% SENSITIVITY ANALYSIS: gIf
%% ========================================================================
fprintf('SENSITIVITY 1: gIf (Funny Current Conductance)\n');
fprintf('------------------------------------------------\n');

gIf_values = linspace(0.05, 0.35, 7);  % Range around baseline 0.19
results_gIf = struct('gIf', [], 'rate', [], 'CL', [], 'MDP', [], 'APA', [], 'dVdt', []);

for i = 1:length(gIf_values)
    params_test = params_Severi_If();
    params_test.gIf = gIf_values(i);

    try
        [~, ~, res] = run_simulation_Severi(params_test, 'duration', 5000);
        results_gIf.gIf(i) = gIf_values(i);
        results_gIf.rate(i) = res.rate_bpm;
        results_gIf.CL(i) = res.cycle_length_ms;
        results_gIf.MDP(i) = res.MDP;
        results_gIf.APA(i) = res.APA;
        results_gIf.dVdt(i) = res.dVdt_max;
        fprintf('  gIf = %.3f: Rate = %.1f bpm, CL = %.1f ms, dV/dt = %.2f\n', ...
            gIf_values(i), res.rate_bpm, res.cycle_length_ms, res.dVdt_max);
    catch
        results_gIf.gIf(i) = gIf_values(i);
        results_gIf.rate(i) = NaN;
        results_gIf.CL(i) = NaN;
        results_gIf.MDP(i) = NaN;
        results_gIf.APA(i) = NaN;
        results_gIf.dVdt(i) = NaN;
        fprintf('  gIf = %.3f: FAILED\n', gIf_values(i));
    end
end

%% ========================================================================
%% SENSITIVITY ANALYSIS: gCaL
%% ========================================================================
fprintf('\nSENSITIVITY 2: gCaL (L-type Ca Current)\n');
fprintf('----------------------------------------\n');

gCaL_values = linspace(0.3, 0.8, 6);  % Range around baseline 0.58
results_gCaL = struct('gCaL', [], 'rate', [], 'CL', [], 'MDP', [], 'APA', [], 'dVdt', []);

for i = 1:length(gCaL_values)
    params_test = params_Severi_If();
    params_test.gCaL = gCaL_values(i);

    try
        [~, ~, res] = run_simulation_Severi(params_test, 'duration', 5000);
        results_gCaL.gCaL(i) = gCaL_values(i);
        results_gCaL.rate(i) = res.rate_bpm;
        results_gCaL.CL(i) = res.cycle_length_ms;
        results_gCaL.MDP(i) = res.MDP;
        results_gCaL.APA(i) = res.APA;
        results_gCaL.dVdt(i) = res.dVdt_max;
        fprintf('  gCaL = %.3f: Rate = %.1f bpm, APA = %.1f mV, dV/dt = %.2f\n', ...
            gCaL_values(i), res.rate_bpm, res.APA, res.dVdt_max);
    catch
        results_gCaL.gCaL(i) = gCaL_values(i);
        results_gCaL.rate(i) = NaN;
        results_gCaL.CL(i) = NaN;
        results_gCaL.MDP(i) = NaN;
        results_gCaL.APA(i) = NaN;
        results_gCaL.dVdt(i) = NaN;
    end
end

%% ========================================================================
%% SENSITIVITY ANALYSIS: gCaT
%% ========================================================================
fprintf('\nSENSITIVITY 3: gCaT (T-type Ca Current)\n');
fprintf('----------------------------------------\n');

gCaT_values = linspace(0, 0.3, 7);  % Range including 0 (knockout)
results_gCaT = struct('gCaT', [], 'rate', [], 'CL', [], 'MDP', [], 'APA', [], 'dVdt', []);

for i = 1:length(gCaT_values)
    params_test = params_Severi_If();
    params_test.gCaT = gCaT_values(i);

    try
        [~, ~, res] = run_simulation_Severi(params_test, 'duration', 5000);
        results_gCaT.gCaT(i) = gCaT_values(i);
        results_gCaT.rate(i) = res.rate_bpm;
        results_gCaT.CL(i) = res.cycle_length_ms;
        results_gCaT.MDP(i) = res.MDP;
        results_gCaT.APA(i) = res.APA;
        results_gCaT.dVdt(i) = res.dVdt_max;
        fprintf('  gCaT = %.3f: Rate = %.1f bpm, MDP = %.1f mV\n', ...
            gCaT_values(i), res.rate_bpm, res.MDP);
    catch
        results_gCaT.gCaT(i) = gCaT_values(i);
        results_gCaT.rate(i) = NaN;
        results_gCaT.CL(i) = NaN;
        results_gCaT.MDP(i) = NaN;
        results_gCaT.APA(i) = NaN;
        results_gCaT.dVdt(i) = NaN;
    end
end

%% ========================================================================
%% SENSITIVITY ANALYSIS: gKr
%% ========================================================================
fprintf('\nSENSITIVITY 4: gKr (Delayed Rectifier K+)\n');
fprintf('------------------------------------------\n');

gKr_values = linspace(0.04, 0.12, 5);
results_gKr = struct('gKr', [], 'rate', [], 'CL', [], 'MDP', [], 'APA', [], 'dVdt', []);

for i = 1:length(gKr_values)
    params_test = params_Severi_If();
    params_test.gKr = gKr_values(i);

    try
        [~, ~, res] = run_simulation_Severi(params_test, 'duration', 5000);
        results_gKr.gKr(i) = gKr_values(i);
        results_gKr.rate(i) = res.rate_bpm;
        results_gKr.CL(i) = res.cycle_length_ms;
        results_gKr.MDP(i) = res.MDP;
        results_gKr.APA(i) = res.APA;
        results_gKr.dVdt(i) = res.dVdt_max;
        fprintf('  gKr = %.3f: Rate = %.1f bpm, MDP = %.1f mV, CL = %.1f\n', ...
            gKr_values(i), res.rate_bpm, res.MDP, res.cycle_length_ms);
    catch
        results_gKr.gKr(i) = gKr_values(i);
        results_gKr.rate(i) = NaN;
        results_gKr.CL(i) = NaN;
        results_gKr.MDP(i) = NaN;
        results_gKr.APA(i) = NaN;
        results_gKr.dVdt(i) = NaN;
    end
end

%% ========================================================================
%% SENSITIVITY ANALYSIS: Pup (SERCA)
%% ========================================================================
fprintf('\nSENSITIVITY 5: Pup (SR Ca Pump)\n');
fprintf('--------------------------------\n');

Pup_values = linspace(0.006, 0.024, 7);
results_Pup = struct('Pup', [], 'rate', [], 'CL', [], 'MDP', [], 'APA', [], 'dVdt', []);

for i = 1:length(Pup_values)
    params_test = params_Severi_If();
    params_test.Pup = Pup_values(i);

    try
        [~, ~, res] = run_simulation_Severi(params_test, 'duration', 5000);
        results_Pup.Pup(i) = Pup_values(i);
        results_Pup.rate(i) = res.rate_bpm;
        results_Pup.CL(i) = res.cycle_length_ms;
        results_Pup.MDP(i) = res.MDP;
        results_Pup.APA(i) = res.APA;
        results_Pup.dVdt(i) = res.dVdt_max;
        fprintf('  Pup = %.4f: Rate = %.1f bpm, CL = %.1f ms\n', ...
            Pup_values(i), res.rate_bpm, res.cycle_length_ms);
    catch
        results_Pup.Pup(i) = Pup_values(i);
        results_Pup.rate(i) = NaN;
        results_Pup.CL(i) = NaN;
        results_Pup.MDP(i) = NaN;
        results_Pup.APA(i) = NaN;
        results_Pup.dVdt(i) = NaN;
    end
end

%% ========================================================================
%% If BLOCK COMPARISON: SEVERI vs ORIGINAL
%% ========================================================================
fprintf('\nIf BLOCK TEST (Severi vs Original)\n');
fprintf('-----------------------------------\n');

% Severi model: 66% block should give ~22% rate reduction
If_block_levels = [0, 0.3, 0.66, 0.9, 1.0];  % 0%, 30%, 66%, 90%, 100% block

rates_Severi = zeros(size(If_block_levels));
rates_Original = zeros(size(If_block_levels));

for i = 1:length(If_block_levels)
    block = If_block_levels(i);

    % Severi If model
    params_Sev = params_Severi_If();
    params_Sev.gIf = params_Sev.gIf * (1 - block);
    try
        [~, ~, res] = run_simulation_Severi(params_Sev, 'duration', 5000);
        rates_Severi(i) = res.rate_bpm;
    catch
        rates_Severi(i) = 0;
    end

    % Original Maltsev If model
    params_Orig = params_corrected();
    params_Orig.gIf = params_Orig.gIf * (1 - block);
    try
        [~, ~, res] = run_simulation(params_Orig, 'duration', 5000);
        rates_Original(i) = res.rate_bpm;
    catch
        rates_Original(i) = 0;
    end

    pct_Sev = (rates_Severi(1) - rates_Severi(i)) / rates_Severi(1) * 100;
    pct_Orig = (rates_Original(1) - rates_Original(i)) / rates_Original(1) * 100;

    fprintf('  %.0f%% If block: Severi %.1f bpm (-%0.1f%%), Original %.1f bpm (-%.1f%%)\n', ...
        block*100, rates_Severi(i), pct_Sev, rates_Original(i), pct_Orig);
end

%% ========================================================================
%% VISUALIZATIONS
%% ========================================================================
fprintf('\nGenerating figures...\n');

% Figure 1: Baseline AP comparison
figure('Position', [50, 50, 1200, 400]);

subplot(1,3,1);
idx = find(t_base > t_base(end) - 1500);
plot(t_base(idx) - t_base(idx(1)), y_base(idx, 15), 'b', 'LineWidth', 1.5);
xlabel('Time (ms)');
ylabel('Vm (mV)');
title('Baseline AP with Severi If');
grid on;
text(50, 10, sprintf('Rate: %.0f bpm', res_base.rate_bpm), 'FontSize', 10);
text(50, 0, sprintf('CL: %.0f ms', res_base.cycle_length_ms), 'FontSize', 10);
text(50, -10, sprintf('MDP: %.1f mV', res_base.MDP), 'FontSize', 10);
text(50, -20, sprintf('dV/dt: %.1f V/s', res_base.dVdt_max), 'FontSize', 10);

subplot(1,3,2);
% Bar comparison with targets
model_vals = [res_base.cycle_length_ms, abs(res_base.MDP), res_base.APA, res_base.dVdt_max*10];
target_vals = [target.CL, abs(target.MDP), target.APA, target.dVdt_max*10];
bar_data = [model_vals; target_vals]';
b = bar(bar_data);
set(gca, 'XTickLabel', {'CL (ms)', '|MDP| (mV)', 'APA (mV)', 'dVdt*10'});
legend('Model', 'Target (Severi)', 'Location', 'northeast');
title('AP Characteristics vs Target');
grid on;

subplot(1,3,3);
% If block comparison
pct_reduction_Sev = (rates_Severi(1) - rates_Severi) / rates_Severi(1) * 100;
pct_reduction_Orig = (rates_Original(1) - rates_Original) / rates_Original(1) * 100;
plot(If_block_levels*100, pct_reduction_Sev, 'b-o', 'LineWidth', 2, 'MarkerSize', 8);
hold on;
plot(If_block_levels*100, pct_reduction_Orig, 'r--s', 'LineWidth', 2, 'MarkerSize', 8);
yline(22, 'g:', 'LineWidth', 1.5);  % Severi paper: 22% at 66% block
xlabel('If Block (%)');
ylabel('Rate Reduction (%)');
title('If Block Effect');
legend('Severi If', 'Original Maltsev If', 'Target (22%)', 'Location', 'northwest');
grid on;
xlim([-5 105]);

sgtitle('SEVERI 2012 If MODEL - BASELINE VALIDATION');
saveas(gcf, fullfile(results_dir, 'Severi_Baseline_Validation.png'));
saveas(gcf, fullfile(results_dir, 'Severi_Baseline_Validation.fig'));

% Figure 2: Sensitivity analysis - Rate
figure('Position', [50, 100, 1200, 800]);

subplot(2,3,1);
plot(results_gIf.gIf, results_gIf.rate, 'b-o', 'LineWidth', 2, 'MarkerSize', 8);
xlabel('gIf (nS/pF)');
ylabel('Rate (bpm)');
title('gIf Sensitivity');
grid on;

subplot(2,3,2);
plot(results_gCaL.gCaL, results_gCaL.rate, 'r-o', 'LineWidth', 2, 'MarkerSize', 8);
xlabel('gCaL (nS/pF)');
ylabel('Rate (bpm)');
title('gCaL Sensitivity');
grid on;

subplot(2,3,3);
plot(results_gCaT.gCaT, results_gCaT.rate, 'g-o', 'LineWidth', 2, 'MarkerSize', 8);
xlabel('gCaT (nS/pF)');
ylabel('Rate (bpm)');
title('gCaT Sensitivity');
grid on;

subplot(2,3,4);
plot(results_gKr.gKr, results_gKr.rate, 'm-o', 'LineWidth', 2, 'MarkerSize', 8);
xlabel('gKr (nS/pF)');
ylabel('Rate (bpm)');
title('gKr Sensitivity');
grid on;

subplot(2,3,5);
plot(results_Pup.Pup*1000, results_Pup.rate, 'c-o', 'LineWidth', 2, 'MarkerSize', 8);
xlabel('Pup (mM/s x10^3)');
ylabel('Rate (bpm)');
title('Pup (SERCA) Sensitivity');
grid on;

subplot(2,3,6);
% Summary: Normalized sensitivity
baseline_rate = res_base.rate_bpm;
sens_gIf = (max(results_gIf.rate) - min(results_gIf.rate)) / baseline_rate * 100;
sens_gCaL = (max(results_gCaL.rate) - min(results_gCaL.rate)) / baseline_rate * 100;
sens_gCaT = (max(results_gCaT.rate) - min(results_gCaT.rate)) / baseline_rate * 100;
sens_gKr = (max(results_gKr.rate) - min(results_gKr.rate)) / baseline_rate * 100;
sens_Pup = (max(results_Pup.rate) - min(results_Pup.rate)) / baseline_rate * 100;
bar([sens_gIf, sens_gCaL, sens_gCaT, sens_gKr, sens_Pup]);
set(gca, 'XTickLabel', {'gIf', 'gCaL', 'gCaT', 'gKr', 'Pup'});
ylabel('Rate Range (% of baseline)');
title('Rate Sensitivity Summary');
grid on;

sgtitle('SENSITIVITY ANALYSIS - FIRING RATE');
saveas(gcf, fullfile(results_dir, 'Sensitivity_Rate.png'));
saveas(gcf, fullfile(results_dir, 'Sensitivity_Rate.fig'));

% Figure 3: Sensitivity analysis - AP characteristics
figure('Position', [50, 150, 1200, 800]);

subplot(2,3,1);
plot(results_gIf.gIf, results_gIf.dVdt, 'b-o', 'LineWidth', 2);
xlabel('gIf');
ylabel('dV/dt_{max} (V/s)');
title('gIf effect on Upstroke');
yline(target.dVdt_max, 'g--', 'Target');
grid on;

subplot(2,3,2);
plot(results_gCaL.gCaL, results_gCaL.dVdt, 'r-o', 'LineWidth', 2);
xlabel('gCaL');
ylabel('dV/dt_{max} (V/s)');
title('gCaL effect on Upstroke');
yline(target.dVdt_max, 'g--', 'Target');
grid on;

subplot(2,3,3);
plot(results_gCaL.gCaL, results_gCaL.APA, 'r-o', 'LineWidth', 2);
xlabel('gCaL');
ylabel('APA (mV)');
title('gCaL effect on Amplitude');
yline(target.APA, 'g--', 'Target');
grid on;

subplot(2,3,4);
plot(results_gKr.gKr, results_gKr.MDP, 'm-o', 'LineWidth', 2);
xlabel('gKr');
ylabel('MDP (mV)');
title('gKr effect on MDP');
yline(target.MDP, 'g--', 'Target');
grid on;

subplot(2,3,5);
plot(results_gCaT.gCaT, results_gCaT.MDP, 'g-o', 'LineWidth', 2);
xlabel('gCaT');
ylabel('MDP (mV)');
title('gCaT effect on MDP');
yline(target.MDP, 'g--', 'Target');
grid on;

subplot(2,3,6);
plot(results_Pup.Pup*1000, results_Pup.CL, 'c-o', 'LineWidth', 2);
xlabel('Pup (mM/s x10^3)');
ylabel('CL (ms)');
title('Pup effect on Cycle Length');
yline(target.CL, 'g--', 'Target');
grid on;

sgtitle('SENSITIVITY ANALYSIS - AP CHARACTERISTICS');
saveas(gcf, fullfile(results_dir, 'Sensitivity_AP_Characteristics.png'));
saveas(gcf, fullfile(results_dir, 'Sensitivity_AP_Characteristics.fig'));

%% Save results
all_sensitivity = struct();
all_sensitivity.baseline = res_base;
all_sensitivity.gIf = results_gIf;
all_sensitivity.gCaL = results_gCaL;
all_sensitivity.gCaT = results_gCaT;
all_sensitivity.gKr = results_gKr;
all_sensitivity.Pup = results_Pup;
all_sensitivity.If_block.levels = If_block_levels;
all_sensitivity.If_block.rates_Severi = rates_Severi;
all_sensitivity.If_block.rates_Original = rates_Original;
all_sensitivity.target = target;

save(fullfile(results_dir, 'sensitivity_results.mat'), 'all_sensitivity');

fprintf('\n============================================\n');
fprintf('SENSITIVITY ANALYSIS COMPLETE\n');
fprintf('Results saved to: %s\n', results_dir);
fprintf('============================================\n');

%% ========================================================================
%% HELPER FUNCTION: Run simulation with Severi If ODE
%% ========================================================================
function [t, y, results] = run_simulation_Severi(params, varargin)
    p = inputParser;
    addParameter(p, 'duration', 5000, @isnumeric);
    addParameter(p, 'y0', [], @isnumeric);
    parse(p, varargin{:});

    duration = p.Results.duration;
    y0_input = p.Results.y0;

    if isempty(y0_input)
        y0=[0.0001; 0.000223; 0.029; 1.35; 0.02; 0.22; 0.69; 0.042; 0.089; 0.032;...
            0.7499955; 3.4e-6; 1.1e-6; 0.25; -65; 0; 1; 1; 0; 0; 1; 0; 1; 0; 1;...
            1; 0; 0; 1; 0; 0];
    else
        y0 = y0_input;
    end

    options = odeset('RelTol', 1e-6, 'AbsTol', 1e-8);
    [t, y] = ode15s(@(t,y) Maltsev2009ODE_Severi_If(t, y, params), [0 duration], y0, options);

    Vm = y(:, 15);
    [rate_bpm, cycle_length_ms, AP_data] = calculate_firing_rate(t, Vm);

    results = struct();
    results.rate_bpm = rate_bpm;
    results.cycle_length_ms = cycle_length_ms;
    results.MDP = AP_data.MDP;
    results.APA = AP_data.APA;
    results.dVdt_max = AP_data.dVdt_max;
    results.num_APs = AP_data.num_APs;
    results.AP_data = AP_data;
    results.final_state = y(end, :)';
end
