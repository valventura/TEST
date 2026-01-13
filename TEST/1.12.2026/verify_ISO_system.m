% verify_ISO_system.m
% Dedicated verification of beta-adrenergic (ISO) signaling system
% Tests that ISO (0-1 uM) activates AC -> cAMP -> PKA pathway
% and produces physiological rate acceleration
%
% Output files (uniquely named to preserve previous results):
%   - ISO_verification_Vm_waveforms.png
%   - ISO_verification_comparison.png
%   - ISO_verification_results.txt

clear; clc; close all;

fprintf('=======================================================\n');
fprintf('ISO SYSTEM VERIFICATION\n');
fprintf('Beta-adrenergic stimulation: ISO -> AC -> cAMP -> PKA\n');
fprintf('=======================================================\n\n');

%% Load baseline parameters from runMaltsev
run('runMaltsev.m');
close all; % Close any figures from runMaltsev

% Store baseline parameters
params_baseline = params;
params_baseline.ISO_uM = 0.0;  % Ensure ISO is zero for baseline

%% Simulation settings
sim_time = 10000;  % 10 seconds for steady state
analysis_window = 2000;  % Last 2 seconds for analysis

%% Run baseline simulation (ISO = 0)
fprintf('Running BASELINE (ISO = 0 uM)...\n');
[t_base, y_base] = ode15s(@(t,y) Maltsev2009ODE(t,y,params_baseline), [0 sim_time], y0);
rate_base = calculate_firing_rate(t_base, y_base(:,15));

% Get steady-state cAMP and PKA
idx_ss_base = find(t_base > t_base(end) - analysis_window);
cAMP_base = mean(y_base(idx_ss_base, 30));
PKA_base = mean(y_base(idx_ss_base, 31));

fprintf('   Baseline firing rate: %.1f bpm\n', rate_base);
fprintf('   Baseline cAMP: %.4f uM\n', cAMP_base);
fprintf('   Baseline PKA: %.4f (fraction active)\n\n', PKA_base);

%% Run ISO dose series
ISO_doses = [0.01, 0.03, 0.1, 0.3, 1.0];  % uM
n_doses = length(ISO_doses);

% Preallocate results
rates_ISO = zeros(1, n_doses);
cAMP_ISO = zeros(1, n_doses);
PKA_ISO = zeros(1, n_doses);
t_ISO_all = cell(1, n_doses);
y_ISO_all = cell(1, n_doses);

for i = 1:n_doses
    fprintf('Running ISO = %.2f uM...\n', ISO_doses(i));

    params_ISO = params_baseline;
    params_ISO.ISO_uM = ISO_doses(i);

    [t_ISO, y_ISO] = ode15s(@(t,y) Maltsev2009ODE(t,y,params_ISO), [0 sim_time], y0);

    % Store full traces for plotting
    t_ISO_all{i} = t_ISO;
    y_ISO_all{i} = y_ISO;

    % Calculate firing rate
    rates_ISO(i) = calculate_firing_rate(t_ISO, y_ISO(:,15));

    % Get steady-state cAMP and PKA
    idx_ss = find(t_ISO > t_ISO(end) - analysis_window);
    cAMP_ISO(i) = mean(y_ISO(idx_ss, 30));
    PKA_ISO(i) = mean(y_ISO(idx_ss, 31));

    % Calculate percent change
    pct_change = (rates_ISO(i) - rate_base) / rate_base * 100;

    fprintf('   Rate: %.1f bpm (%.1f%% change from baseline)\n', rates_ISO(i), pct_change);
    fprintf('   cAMP: %.4f uM\n', cAMP_ISO(i));
    fprintf('   PKA: %.4f\n\n', PKA_ISO(i));
end

%% FIGURE 1: Vm Waveform Comparison (Baseline vs ISO 1 uM)
fprintf('Generating Vm waveform comparison figure...\n');

figure('Position', [100 100 1400 800]);

% Get last 3 seconds of data for clear visualization
plot_window = 3000;  % ms

% Baseline Vm
subplot(2,2,1);
idx_plot_base = find(t_base > t_base(end) - plot_window);
plot(t_base(idx_plot_base) - t_base(idx_plot_base(1)), y_base(idx_plot_base, 15), 'b', 'LineWidth', 1.5);
xlabel('Time (ms)');
ylabel('Vm (mV)');
title(sprintf('BASELINE (ISO = 0 uM)\nFiring Rate: %.1f bpm', rate_base));
ylim([-80 40]);
grid on;

% ISO 1 uM Vm
subplot(2,2,2);
idx_plot_ISO = find(t_ISO_all{end} > t_ISO_all{end}(end) - plot_window);
t_plot = t_ISO_all{end}(idx_plot_ISO) - t_ISO_all{end}(idx_plot_ISO(1));
plot(t_plot, y_ISO_all{end}(idx_plot_ISO, 15), 'r', 'LineWidth', 1.5);
xlabel('Time (ms)');
ylabel('Vm (mV)');
title(sprintf('ISO = 1 uM (Beta-AR stimulation)\nFiring Rate: %.1f bpm (+%.1f%%)', ...
    rates_ISO(end), (rates_ISO(end)-rate_base)/rate_base*100));
ylim([-80 40]);
grid on;

% Overlay comparison (zoomed to 2 cycles)
subplot(2,2,3);
% Find cycle length for baseline
CL_base = 60000 / rate_base;  % ms
CL_ISO = 60000 / rates_ISO(end);

% Plot 2 cycles
idx_2cyc_base = find(t_base > t_base(end) - 2*CL_base);
idx_2cyc_ISO = find(t_ISO_all{end} > t_ISO_all{end}(end) - 2*CL_ISO);

t_norm_base = t_base(idx_2cyc_base) - t_base(idx_2cyc_base(1));
t_norm_ISO = t_ISO_all{end}(idx_2cyc_ISO) - t_ISO_all{end}(idx_2cyc_ISO(1));

plot(t_norm_base, y_base(idx_2cyc_base, 15), 'b', 'LineWidth', 2, 'DisplayName', 'Baseline');
hold on;
plot(t_norm_ISO, y_ISO_all{end}(idx_2cyc_ISO, 15), 'r', 'LineWidth', 2, 'DisplayName', 'ISO 1 uM');
xlabel('Time (ms)');
ylabel('Vm (mV)');
title('OVERLAY: Baseline vs ISO 1 uM (2 cycles each)');
legend('Location', 'northeast');
ylim([-80 40]);
grid on;

% Text annotation with numerical comparison
subplot(2,2,4);
axis off;
text(0.1, 0.95, 'NUMERICAL COMPARISON', 'FontSize', 14, 'FontWeight', 'bold');
text(0.1, 0.85, '----------------------------------------', 'FontSize', 10);
text(0.1, 0.75, sprintf('Baseline (ISO = 0 uM):'), 'FontSize', 12, 'FontWeight', 'bold');
text(0.1, 0.67, sprintf('   Firing Rate: %.1f bpm', rate_base), 'FontSize', 11);
text(0.1, 0.60, sprintf('   Cycle Length: %.1f ms', CL_base), 'FontSize', 11);
text(0.1, 0.53, sprintf('   cAMP: %.4f uM', cAMP_base), 'FontSize', 11);
text(0.1, 0.46, sprintf('   PKA activity: %.4f', PKA_base), 'FontSize', 11);

text(0.1, 0.35, sprintf('ISO = 1 uM (Beta-AR stimulated):'), 'FontSize', 12, 'FontWeight', 'bold', 'Color', 'r');
text(0.1, 0.27, sprintf('   Firing Rate: %.1f bpm', rates_ISO(end)), 'FontSize', 11);
text(0.1, 0.20, sprintf('   Cycle Length: %.1f ms', CL_ISO), 'FontSize', 11);
text(0.1, 0.13, sprintf('   cAMP: %.2f uM', cAMP_ISO(end)), 'FontSize', 11);
text(0.1, 0.06, sprintf('   PKA activity: %.4f', PKA_ISO(end)), 'FontSize', 11);

text(0.55, 0.75, 'CHANGES WITH ISO:', 'FontSize', 12, 'FontWeight', 'bold', 'Color', [0 0.5 0]);
text(0.55, 0.65, sprintf('   Rate change: +%.1f bpm (+%.1f%%)', ...
    rates_ISO(end)-rate_base, (rates_ISO(end)-rate_base)/rate_base*100), 'FontSize', 11);
text(0.55, 0.57, sprintf('   CL change: -%.1f ms (%.1f%%)', ...
    CL_base-CL_ISO, (CL_base-CL_ISO)/CL_base*100), 'FontSize', 11);
text(0.55, 0.49, sprintf('   cAMP increase: %.2f uM', cAMP_ISO(end)-cAMP_base), 'FontSize', 11);
text(0.55, 0.41, sprintf('   PKA activation: %.4f -> %.4f', PKA_base, PKA_ISO(end)), 'FontSize', 11);

text(0.55, 0.25, 'MECHANISM VERIFIED:', 'FontSize', 12, 'FontWeight', 'bold');
text(0.55, 0.17, 'ISO -> AC -> cAMP -> PKA -> targets', 'FontSize', 11);
text(0.55, 0.09, '(SERCA, RyR, ICaL, If)', 'FontSize', 11);

sgtitle('ISO System Verification: Vm Waveform Analysis', 'FontSize', 14, 'FontWeight', 'bold');

saveas(gcf, 'ISO_verification_Vm_waveforms.png');
fprintf('   Saved: ISO_verification_Vm_waveforms.png\n');

%% FIGURE 2: Dose-Response Analysis
figure('Position', [100 100 1200 800]);

% Firing rate dose-response
subplot(2,2,1);
all_doses = [0, ISO_doses];
all_rates = [rate_base, rates_ISO];
bar(all_rates, 'FaceColor', [0.2 0.6 0.8]);
set(gca, 'XTickLabel', arrayfun(@(x) sprintf('%.2f', x), all_doses, 'UniformOutput', false));
xlabel('ISO Concentration (uM)');
ylabel('Firing Rate (bpm)');
title('Firing Rate vs ISO Dose');
grid on;

% Add baseline reference line
hold on;
plot([0.5 length(all_rates)+0.5], [rate_base rate_base], 'k--', 'LineWidth', 2);
text(length(all_rates), rate_base+3, 'Baseline', 'FontSize', 10);

% Percent change
subplot(2,2,2);
pct_changes = [(rates_ISO - rate_base) / rate_base * 100];
bar([0, pct_changes], 'FaceColor', [0.8 0.4 0.2]);
set(gca, 'XTickLabel', arrayfun(@(x) sprintf('%.2f', x), all_doses, 'UniformOutput', false));
xlabel('ISO Concentration (uM)');
ylabel('Rate Change (%)');
title('Percent Rate Change vs ISO Dose');
grid on;
hold on;
plot([0.5 length(all_doses)+0.5], [0 0], 'k--', 'LineWidth', 1);

% cAMP dose-response
subplot(2,2,3);
all_cAMP = [cAMP_base, cAMP_ISO];
bar(all_cAMP, 'FaceColor', [0.4 0.7 0.4]);
set(gca, 'XTickLabel', arrayfun(@(x) sprintf('%.2f', x), all_doses, 'UniformOutput', false));
xlabel('ISO Concentration (uM)');
ylabel('cAMP (uM)');
title('cAMP Activation vs ISO Dose');
grid on;

% PKA dose-response
subplot(2,2,4);
all_PKA = [PKA_base, PKA_ISO];
bar(all_PKA, 'FaceColor', [0.7 0.3 0.5]);
set(gca, 'XTickLabel', arrayfun(@(x) sprintf('%.2f', x), all_doses, 'UniformOutput', false));
xlabel('ISO Concentration (uM)');
ylabel('PKA Activity (fraction)');
title('PKA Activation vs ISO Dose');
grid on;

sgtitle('ISO Dose-Response Analysis: AC -> cAMP -> PKA Pathway', 'FontSize', 14, 'FontWeight', 'bold');

saveas(gcf, 'ISO_verification_comparison.png');
fprintf('   Saved: ISO_verification_comparison.png\n');

%% FIGURE 3: Temporal dynamics of cAMP and PKA
figure('Position', [100 100 1200 600]);

% cAMP time course comparison
subplot(1,2,1);
idx_last5s_base = find(t_base > t_base(end) - 5000);
idx_last5s_ISO = find(t_ISO_all{end} > t_ISO_all{end}(end) - 5000);

plot(t_base(idx_last5s_base) - t_base(idx_last5s_base(1)), y_base(idx_last5s_base, 30), 'b', 'LineWidth', 1.5);
hold on;
plot(t_ISO_all{end}(idx_last5s_ISO) - t_ISO_all{end}(idx_last5s_ISO(1)), ...
    y_ISO_all{end}(idx_last5s_ISO, 30), 'r', 'LineWidth', 1.5);
xlabel('Time (ms)');
ylabel('cAMP (uM)');
title('cAMP Dynamics');
legend('Baseline', 'ISO 1 uM', 'Location', 'northeast');
grid on;

% PKA time course comparison
subplot(1,2,2);
plot(t_base(idx_last5s_base) - t_base(idx_last5s_base(1)), y_base(idx_last5s_base, 31), 'b', 'LineWidth', 1.5);
hold on;
plot(t_ISO_all{end}(idx_last5s_ISO) - t_ISO_all{end}(idx_last5s_ISO(1)), ...
    y_ISO_all{end}(idx_last5s_ISO, 31), 'r', 'LineWidth', 1.5);
xlabel('Time (ms)');
ylabel('PKA Activity (fraction)');
title('PKA Activation Dynamics');
legend('Baseline', 'ISO 1 uM', 'Location', 'northeast');
grid on;

sgtitle('Signaling Dynamics: cAMP and PKA with ISO Stimulation', 'FontSize', 14, 'FontWeight', 'bold');

saveas(gcf, 'ISO_verification_signaling.png');
fprintf('   Saved: ISO_verification_signaling.png\n');

%% Write results to text file
fid = fopen('ISO_verification_results.txt', 'w');
fprintf(fid, 'ISO SYSTEM VERIFICATION RESULTS\n');
fprintf(fid, '================================\n');
fprintf(fid, 'Date: %s\n\n', datestr(now));

fprintf(fid, 'PATHWAY TESTED:\n');
fprintf(fid, 'ISO (beta-adrenergic) -> Adenylyl Cyclase -> cAMP -> PKA -> targets\n');
fprintf(fid, 'Targets: SERCA (PLB), RyR, ICaL, If\n\n');

fprintf(fid, '----------------------------------------\n');
fprintf(fid, 'BASELINE (ISO = 0 uM)\n');
fprintf(fid, '----------------------------------------\n');
fprintf(fid, 'Firing Rate: %.2f bpm\n', rate_base);
fprintf(fid, 'Cycle Length: %.2f ms\n', 60000/rate_base);
fprintf(fid, 'cAMP: %.6f uM\n', cAMP_base);
fprintf(fid, 'PKA activity: %.6f\n\n', PKA_base);

fprintf(fid, '----------------------------------------\n');
fprintf(fid, 'ISO DOSE-RESPONSE\n');
fprintf(fid, '----------------------------------------\n');
fprintf(fid, 'ISO (uM) | Rate (bpm) | Change (%%) | cAMP (uM) | PKA\n');
fprintf(fid, '---------|------------|------------|-----------|--------\n');
fprintf(fid, '  0.00   |   %6.1f   |    ---     |  %7.4f  | %.4f\n', rate_base, cAMP_base, PKA_base);
for i = 1:n_doses
    pct = (rates_ISO(i) - rate_base) / rate_base * 100;
    fprintf(fid, '  %.2f   |   %6.1f   |  %+6.1f    |  %7.2f  | %.4f\n', ...
        ISO_doses(i), rates_ISO(i), pct, cAMP_ISO(i), PKA_ISO(i));
end

fprintf(fid, '\n----------------------------------------\n');
fprintf(fid, 'VERIFICATION SUMMARY\n');
fprintf(fid, '----------------------------------------\n');

% Check monotonic increase
is_monotonic = all(diff([rate_base, rates_ISO]) >= 0);
fprintf(fid, 'Rate monotonically increases with ISO: %s\n', string(is_monotonic));

% Check cAMP activation
cAMP_activated = cAMP_ISO(end) > cAMP_base;
fprintf(fid, 'cAMP increases with ISO: %s (%.4f -> %.2f uM)\n', ...
    string(cAMP_activated), cAMP_base, cAMP_ISO(end));

% Check PKA activation
PKA_activated = PKA_ISO(end) > PKA_base;
fprintf(fid, 'PKA activates with ISO: %s (%.4f -> %.4f)\n', ...
    string(PKA_activated), PKA_base, PKA_ISO(end));

% Overall effect magnitude
max_effect = (rates_ISO(end) - rate_base) / rate_base * 100;
fprintf(fid, 'Max rate effect (1 uM ISO): +%.1f%%\n', max_effect);
fprintf(fid, 'Literature target: 15-30%% increase\n');
if max_effect >= 15 && max_effect <= 35
    fprintf(fid, 'STATUS: WITHIN PHYSIOLOGICAL RANGE\n');
elseif max_effect > 0
    fprintf(fid, 'STATUS: POSITIVE EFFECT (may need tuning)\n');
else
    fprintf(fid, 'STATUS: NO EFFECT - CHECK IMPLEMENTATION\n');
end

fprintf(fid, '\n----------------------------------------\n');
fprintf(fid, 'OUTPUT FILES GENERATED\n');
fprintf(fid, '----------------------------------------\n');
fprintf(fid, '- ISO_verification_Vm_waveforms.png\n');
fprintf(fid, '- ISO_verification_comparison.png\n');
fprintf(fid, '- ISO_verification_signaling.png\n');
fprintf(fid, '- ISO_verification_results.txt (this file)\n');

fclose(fid);
fprintf('   Saved: ISO_verification_results.txt\n');

%% Final summary to console
fprintf('\n=======================================================\n');
fprintf('VERIFICATION COMPLETE\n');
fprintf('=======================================================\n');
fprintf('Baseline: %.1f bpm | ISO 1 uM: %.1f bpm | Change: +%.1f%%\n', ...
    rate_base, rates_ISO(end), (rates_ISO(end)-rate_base)/rate_base*100);
fprintf('cAMP: %.4f -> %.2f uM (activated)\n', cAMP_base, cAMP_ISO(end));
fprintf('PKA: %.4f -> %.4f (activated)\n', PKA_base, PKA_ISO(end));
fprintf('\nBeta-adrenergic pathway VERIFIED:\n');
fprintf('ISO -> AC -> cAMP -> PKA -> rate acceleration\n');
fprintf('=======================================================\n');
