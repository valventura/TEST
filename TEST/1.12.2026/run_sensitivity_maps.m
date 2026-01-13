% run_sensitivity_maps.m
% Comprehensive sensitivity analysis for SAN model parameters
% Outputs both firing rate (bpm) and cycle length (ms)
%
% Protocol:
% - Run each simulation for 20 seconds (tspan = [0 20000] ms)
% - Discard first 15 seconds as transient
% - Compute firing rate using only last 5 seconds of Vm
%
% Outputs saved to "sensitivity_maps/" folder with subfolders for each analysis

clear; clc; close all;

fprintf('=======================================================\n');
fprintf('SENSITIVITY MAP ANALYSIS\n');
fprintf('Protocol: 20s sim, discard 15s, analyze last 5s\n');
fprintf('=======================================================\n\n');

%% Setup - Load baseline parameters
run('runMaltsev.m');
close all;

% Simulation protocol
tspan = [0 20000];      % 20 seconds total
transient_time = 15000; % Discard first 15 seconds
analysis_window = 5000; % Use last 5 seconds

%% Create output folder structure
base_folder = 'sensitivity_maps';
if ~exist(base_folder, 'dir')
    mkdir(base_folder);
end

%% Helper function for analysis
% (defined at end of script)

%% =========================================================
%% SENSITIVITY MAP 1: ISO Dose Response
%% =========================================================
fprintf('1. ISO DOSE RESPONSE\n');
fprintf('-------------------\n');

folder_ISO = fullfile(base_folder, '01_ISO_dose_response');
if ~exist(folder_ISO, 'dir')
    mkdir(folder_ISO);
end

ISO_values = [0, 0.001, 0.003, 0.01, 0.03, 0.1, 0.3, 1.0];
n_ISO = length(ISO_values);
rates_ISO = zeros(1, n_ISO);
CL_ISO = zeros(1, n_ISO);

for i = 1:n_ISO
    fprintf('   ISO = %.3f uM... ', ISO_values(i));

    params_test = params;
    params_test.ISO_uM = ISO_values(i);

    [t, y] = ode15s(@(t,y) Maltsev2009ODE(t,y,params_test), tspan, y0);

    % Extract last 5 seconds
    idx_analysis = t > transient_time;
    t_analysis = t(idx_analysis);
    Vm_analysis = y(idx_analysis, 15);

    [rates_ISO(i), CL_ISO(i)] = calculate_firing_rate(t_analysis, Vm_analysis);
    fprintf('Rate = %.1f bpm, CL = %.1f ms\n', rates_ISO(i), CL_ISO(i));
end

% Save results
save(fullfile(folder_ISO, 'ISO_sensitivity_data.mat'), 'ISO_values', 'rates_ISO', 'CL_ISO');

% Create figures
figure('Position', [100 100 1200 500]);

subplot(1,2,1);
semilogx(ISO_values(2:end), rates_ISO(2:end), 'b-o', 'LineWidth', 2, 'MarkerSize', 8);
hold on;
yline(rates_ISO(1), 'k--', 'LineWidth', 1.5);
text(0.002, rates_ISO(1)+2, 'Baseline', 'FontSize', 10);
xlabel('ISO Concentration (uM)');
ylabel('Firing Rate (bpm)');
title('ISO Sensitivity - Firing Rate');
grid on;

subplot(1,2,2);
semilogx(ISO_values(2:end), CL_ISO(2:end), 'r-o', 'LineWidth', 2, 'MarkerSize', 8);
hold on;
yline(CL_ISO(1), 'k--', 'LineWidth', 1.5);
text(0.002, CL_ISO(1)-5, 'Baseline', 'FontSize', 10);
xlabel('ISO Concentration (uM)');
ylabel('Cycle Length (ms)');
title('ISO Sensitivity - Cycle Length');
grid on;

sgtitle('ISO Dose Response Sensitivity', 'FontSize', 14, 'FontWeight', 'bold');
saveas(gcf, fullfile(folder_ISO, 'ISO_sensitivity_map.png'));

% Write text summary
fid = fopen(fullfile(folder_ISO, 'ISO_sensitivity_results.txt'), 'w');
fprintf(fid, 'ISO DOSE RESPONSE SENSITIVITY\n');
fprintf(fid, '=============================\n\n');
fprintf(fid, 'ISO (uM)  |  Rate (bpm)  |  CL (ms)  |  Rate Change\n');
fprintf(fid, '----------|--------------|-----------|-------------\n');
for i = 1:n_ISO
    pct = (rates_ISO(i) - rates_ISO(1)) / rates_ISO(1) * 100;
    fprintf(fid, '  %.3f   |    %6.1f    |   %5.1f   |   %+.1f%%\n', ...
        ISO_values(i), rates_ISO(i), CL_ISO(i), pct);
end
fclose(fid);
fprintf('   Saved to: %s\n\n', folder_ISO);

%% =========================================================
%% SENSITIVITY MAP 2: gCaL (L-type Ca channel conductance)
%% =========================================================
fprintf('2. gCaL SENSITIVITY\n');
fprintf('-------------------\n');

folder_gCaL = fullfile(base_folder, '02_gCaL_sensitivity');
if ~exist(folder_gCaL, 'dir')
    mkdir(folder_gCaL);
end

gCaL_baseline = params.gCaL;
gCaL_factors = [0.5, 0.7, 0.85, 1.0, 1.15, 1.3, 1.5];
n_gCaL = length(gCaL_factors);
rates_gCaL = zeros(1, n_gCaL);
CL_gCaL = zeros(1, n_gCaL);

for i = 1:n_gCaL
    fprintf('   gCaL = %.0f%% baseline... ', gCaL_factors(i)*100);

    params_test = params;
    params_test.gCaL = gCaL_baseline * gCaL_factors(i);

    [t, y] = ode15s(@(t,y) Maltsev2009ODE(t,y,params_test), tspan, y0);

    idx_analysis = t > transient_time;
    t_analysis = t(idx_analysis);
    Vm_analysis = y(idx_analysis, 15);

    [rates_gCaL(i), CL_gCaL(i)] = calculate_firing_rate(t_analysis, Vm_analysis);
    fprintf('Rate = %.1f bpm, CL = %.1f ms\n', rates_gCaL(i), CL_gCaL(i));
end

% Save results
save(fullfile(folder_gCaL, 'gCaL_sensitivity_data.mat'), 'gCaL_factors', 'gCaL_baseline', 'rates_gCaL', 'CL_gCaL');

% Create figures
figure('Position', [100 100 1200 500]);

subplot(1,2,1);
plot(gCaL_factors*100, rates_gCaL, 'b-o', 'LineWidth', 2, 'MarkerSize', 8);
hold on;
xline(100, 'k--', 'LineWidth', 1.5);
xlabel('gCaL (% of baseline)');
ylabel('Firing Rate (bpm)');
title('gCaL Sensitivity - Firing Rate');
grid on;

subplot(1,2,2);
plot(gCaL_factors*100, CL_gCaL, 'r-o', 'LineWidth', 2, 'MarkerSize', 8);
hold on;
xline(100, 'k--', 'LineWidth', 1.5);
xlabel('gCaL (% of baseline)');
ylabel('Cycle Length (ms)');
title('gCaL Sensitivity - Cycle Length');
grid on;

sgtitle('ICaL Conductance Sensitivity', 'FontSize', 14, 'FontWeight', 'bold');
saveas(gcf, fullfile(folder_gCaL, 'gCaL_sensitivity_map.png'));

% Write text summary
fid = fopen(fullfile(folder_gCaL, 'gCaL_sensitivity_results.txt'), 'w');
fprintf(fid, 'gCaL SENSITIVITY\n');
fprintf(fid, '================\n');
fprintf(fid, 'Baseline gCaL = %.4f nS/pF\n\n', gCaL_baseline);
fprintf(fid, 'gCaL (%%)  |  Rate (bpm)  |  CL (ms)  |  Rate Change\n');
fprintf(fid, '----------|--------------|-----------|-------------\n');
baseline_idx = find(gCaL_factors == 1.0);
for i = 1:n_gCaL
    pct = (rates_gCaL(i) - rates_gCaL(baseline_idx)) / rates_gCaL(baseline_idx) * 100;
    fprintf(fid, '   %3.0f    |    %6.1f    |   %5.1f   |   %+.1f%%\n', ...
        gCaL_factors(i)*100, rates_gCaL(i), CL_gCaL(i), pct);
end
fclose(fid);
fprintf('   Saved to: %s\n\n', folder_gCaL);

%% =========================================================
%% SENSITIVITY MAP 3: gIf (Funny current conductance)
%% =========================================================
fprintf('3. gIf SENSITIVITY\n');
fprintf('-------------------\n');

folder_gIf = fullfile(base_folder, '03_gIf_sensitivity');
if ~exist(folder_gIf, 'dir')
    mkdir(folder_gIf);
end

gIf_baseline = params.gIf;
gIf_factors = [0.5, 0.7, 0.85, 1.0, 1.15, 1.3, 1.5];
n_gIf = length(gIf_factors);
rates_gIf = zeros(1, n_gIf);
CL_gIf = zeros(1, n_gIf);

for i = 1:n_gIf
    fprintf('   gIf = %.0f%% baseline... ', gIf_factors(i)*100);

    params_test = params;
    params_test.gIf = gIf_baseline * gIf_factors(i);

    [t, y] = ode15s(@(t,y) Maltsev2009ODE(t,y,params_test), tspan, y0);

    idx_analysis = t > transient_time;
    t_analysis = t(idx_analysis);
    Vm_analysis = y(idx_analysis, 15);

    [rates_gIf(i), CL_gIf(i)] = calculate_firing_rate(t_analysis, Vm_analysis);
    fprintf('Rate = %.1f bpm, CL = %.1f ms\n', rates_gIf(i), CL_gIf(i));
end

% Save results
save(fullfile(folder_gIf, 'gIf_sensitivity_data.mat'), 'gIf_factors', 'gIf_baseline', 'rates_gIf', 'CL_gIf');

% Create figures
figure('Position', [100 100 1200 500]);

subplot(1,2,1);
plot(gIf_factors*100, rates_gIf, 'b-o', 'LineWidth', 2, 'MarkerSize', 8);
hold on;
xline(100, 'k--', 'LineWidth', 1.5);
xlabel('gIf (% of baseline)');
ylabel('Firing Rate (bpm)');
title('gIf Sensitivity - Firing Rate');
grid on;

subplot(1,2,2);
plot(gIf_factors*100, CL_gIf, 'r-o', 'LineWidth', 2, 'MarkerSize', 8);
hold on;
xline(100, 'k--', 'LineWidth', 1.5);
xlabel('gIf (% of baseline)');
ylabel('Cycle Length (ms)');
title('gIf Sensitivity - Cycle Length');
grid on;

sgtitle('If Conductance Sensitivity', 'FontSize', 14, 'FontWeight', 'bold');
saveas(gcf, fullfile(folder_gIf, 'gIf_sensitivity_map.png'));

% Write text summary
fid = fopen(fullfile(folder_gIf, 'gIf_sensitivity_results.txt'), 'w');
fprintf(fid, 'gIf SENSITIVITY\n');
fprintf(fid, '===============\n');
fprintf(fid, 'Baseline gIf = %.4f nS/pF\n\n', gIf_baseline);
fprintf(fid, 'gIf (%%)   |  Rate (bpm)  |  CL (ms)  |  Rate Change\n');
fprintf(fid, '----------|--------------|-----------|-------------\n');
baseline_idx = find(gIf_factors == 1.0);
for i = 1:n_gIf
    pct = (rates_gIf(i) - rates_gIf(baseline_idx)) / rates_gIf(baseline_idx) * 100;
    fprintf(fid, '   %3.0f    |    %6.1f    |   %5.1f   |   %+.1f%%\n', ...
        gIf_factors(i)*100, rates_gIf(i), CL_gIf(i), pct);
end
fclose(fid);
fprintf('   Saved to: %s\n\n', folder_gIf);

%% =========================================================
%% SENSITIVITY MAP 4: SERCA (Pup - SR Ca uptake)
%% =========================================================
fprintf('4. SERCA (Pup) SENSITIVITY\n');
fprintf('--------------------------\n');

folder_SERCA = fullfile(base_folder, '04_SERCA_sensitivity');
if ~exist(folder_SERCA, 'dir')
    mkdir(folder_SERCA);
end

Pup_baseline = params.Pup;
Pup_factors = [0.3, 0.5, 0.7, 0.85, 1.0, 1.15, 1.3, 1.5];
n_Pup = length(Pup_factors);
rates_Pup = zeros(1, n_Pup);
CL_Pup = zeros(1, n_Pup);

for i = 1:n_Pup
    fprintf('   Pup = %.0f%% baseline... ', Pup_factors(i)*100);

    params_test = params;
    params_test.Pup = Pup_baseline * Pup_factors(i);

    [t, y] = ode15s(@(t,y) Maltsev2009ODE(t,y,params_test), tspan, y0);

    idx_analysis = t > transient_time;
    t_analysis = t(idx_analysis);
    Vm_analysis = y(idx_analysis, 15);

    [rates_Pup(i), CL_Pup(i)] = calculate_firing_rate(t_analysis, Vm_analysis);
    fprintf('Rate = %.1f bpm, CL = %.1f ms\n', rates_Pup(i), CL_Pup(i));
end

% Save results
save(fullfile(folder_SERCA, 'SERCA_sensitivity_data.mat'), 'Pup_factors', 'Pup_baseline', 'rates_Pup', 'CL_Pup');

% Create figures
figure('Position', [100 100 1200 500]);

subplot(1,2,1);
plot(Pup_factors*100, rates_Pup, 'b-o', 'LineWidth', 2, 'MarkerSize', 8);
hold on;
xline(100, 'k--', 'LineWidth', 1.5);
xlabel('SERCA (% of baseline)');
ylabel('Firing Rate (bpm)');
title('SERCA Sensitivity - Firing Rate');
grid on;

subplot(1,2,2);
plot(Pup_factors*100, CL_Pup, 'r-o', 'LineWidth', 2, 'MarkerSize', 8);
hold on;
xline(100, 'k--', 'LineWidth', 1.5);
xlabel('SERCA (% of baseline)');
ylabel('Cycle Length (ms)');
title('SERCA Sensitivity - Cycle Length');
grid on;

sgtitle('SERCA Pump Rate Sensitivity', 'FontSize', 14, 'FontWeight', 'bold');
saveas(gcf, fullfile(folder_SERCA, 'SERCA_sensitivity_map.png'));

% Write text summary
fid = fopen(fullfile(folder_SERCA, 'SERCA_sensitivity_results.txt'), 'w');
fprintf(fid, 'SERCA (Pup) SENSITIVITY\n');
fprintf(fid, '=======================\n');
fprintf(fid, 'Baseline Pup = %.4f mM/ms\n\n', Pup_baseline);
fprintf(fid, 'Pup (%%)   |  Rate (bpm)  |  CL (ms)  |  Rate Change\n');
fprintf(fid, '----------|--------------|-----------|-------------\n');
baseline_idx = find(Pup_factors == 1.0);
for i = 1:n_Pup
    pct = (rates_Pup(i) - rates_Pup(baseline_idx)) / rates_Pup(baseline_idx) * 100;
    fprintf(fid, '   %3.0f    |    %6.1f    |   %5.1f   |   %+.1f%%\n', ...
        Pup_factors(i)*100, rates_Pup(i), CL_Pup(i), pct);
end
fclose(fid);
fprintf('   Saved to: %s\n\n', folder_SERCA);

%% =========================================================
%% SENSITIVITY MAP 5: SK Channel (gSK)
%% =========================================================
fprintf('5. SK CHANNEL (gSK) SENSITIVITY\n');
fprintf('-------------------------------\n');

folder_SK = fullfile(base_folder, '05_SK_sensitivity');
if ~exist(folder_SK, 'dir')
    mkdir(folder_SK);
end

gSK_baseline = params.gSK;
gSK_factors = [0, 0.5, 0.7, 1.0, 1.3, 1.5, 2.0];
n_SK = length(gSK_factors);
rates_SK = zeros(1, n_SK);
CL_SK = zeros(1, n_SK);

for i = 1:n_SK
    fprintf('   gSK = %.0f%% baseline... ', gSK_factors(i)*100);

    params_test = params;
    params_test.gSK = gSK_baseline * gSK_factors(i);

    [t, y] = ode15s(@(t,y) Maltsev2009ODE(t,y,params_test), tspan, y0);

    idx_analysis = t > transient_time;
    t_analysis = t(idx_analysis);
    Vm_analysis = y(idx_analysis, 15);

    [rates_SK(i), CL_SK(i)] = calculate_firing_rate(t_analysis, Vm_analysis);
    fprintf('Rate = %.1f bpm, CL = %.1f ms\n', rates_SK(i), CL_SK(i));
end

% Save results
save(fullfile(folder_SK, 'SK_sensitivity_data.mat'), 'gSK_factors', 'gSK_baseline', 'rates_SK', 'CL_SK');

% Create figures
figure('Position', [100 100 1200 500]);

subplot(1,2,1);
plot(gSK_factors*100, rates_SK, 'b-o', 'LineWidth', 2, 'MarkerSize', 8);
hold on;
xline(100, 'k--', 'LineWidth', 1.5);
xlabel('gSK (% of baseline)');
ylabel('Firing Rate (bpm)');
title('SK Channel Sensitivity - Firing Rate');
grid on;

subplot(1,2,2);
plot(gSK_factors*100, CL_SK, 'r-o', 'LineWidth', 2, 'MarkerSize', 8);
hold on;
xline(100, 'k--', 'LineWidth', 1.5);
xlabel('gSK (% of baseline)');
ylabel('Cycle Length (ms)');
title('SK Channel Sensitivity - Cycle Length');
grid on;

sgtitle('SK Channel Conductance Sensitivity', 'FontSize', 14, 'FontWeight', 'bold');
saveas(gcf, fullfile(folder_SK, 'SK_sensitivity_map.png'));

% Write text summary
fid = fopen(fullfile(folder_SK, 'SK_sensitivity_results.txt'), 'w');
fprintf(fid, 'SK CHANNEL (gSK) SENSITIVITY\n');
fprintf(fid, '============================\n');
fprintf(fid, 'Baseline gSK = %.4f nS/pF\n\n', gSK_baseline);
fprintf(fid, 'gSK (%%)   |  Rate (bpm)  |  CL (ms)  |  Rate Change\n');
fprintf(fid, '----------|--------------|-----------|-------------\n');
baseline_idx = find(gSK_factors == 1.0);
for i = 1:n_SK
    pct = (rates_SK(i) - rates_SK(baseline_idx)) / rates_SK(baseline_idx) * 100;
    fprintf(fid, '   %3.0f    |    %6.1f    |   %5.1f   |   %+.1f%%\n', ...
        gSK_factors(i)*100, rates_SK(i), CL_SK(i), pct);
end
fclose(fid);
fprintf('   Saved to: %s\n\n', folder_SK);

%% =========================================================
%% SENSITIVITY MAP 6: IP3R (kIP3)
%% =========================================================
fprintf('6. IP3 RECEPTOR (kIP3) SENSITIVITY\n');
fprintf('----------------------------------\n');

folder_IP3 = fullfile(base_folder, '06_IP3R_sensitivity');
if ~exist(folder_IP3, 'dir')
    mkdir(folder_IP3);
end

% Test with different IP3 concentrations (activate receptor)
IP3_values = [0, 0.1, 0.5, 1.0, 2.0, 5.0, 10.0];  % uM
n_IP3 = length(IP3_values);
rates_IP3 = zeros(1, n_IP3);
CL_IP3 = zeros(1, n_IP3);

for i = 1:n_IP3
    fprintf('   IP3 = %.1f uM... ', IP3_values(i));

    params_test = params;
    params_test.IP3 = IP3_values(i) * 1e-3;  % Convert to mM

    [t, y] = ode15s(@(t,y) Maltsev2009ODE(t,y,params_test), tspan, y0);

    idx_analysis = t > transient_time;
    t_analysis = t(idx_analysis);
    Vm_analysis = y(idx_analysis, 15);

    [rates_IP3(i), CL_IP3(i)] = calculate_firing_rate(t_analysis, Vm_analysis);
    fprintf('Rate = %.1f bpm, CL = %.1f ms\n', rates_IP3(i), CL_IP3(i));
end

% Save results
save(fullfile(folder_IP3, 'IP3R_sensitivity_data.mat'), 'IP3_values', 'rates_IP3', 'CL_IP3');

% Create figures
figure('Position', [100 100 1200 500]);

subplot(1,2,1);
plot(IP3_values, rates_IP3, 'b-o', 'LineWidth', 2, 'MarkerSize', 8);
hold on;
yline(rates_IP3(1), 'k--', 'LineWidth', 1.5);
xlabel('IP3 Concentration (uM)');
ylabel('Firing Rate (bpm)');
title('IP3R Sensitivity - Firing Rate');
grid on;

subplot(1,2,2);
plot(IP3_values, CL_IP3, 'r-o', 'LineWidth', 2, 'MarkerSize', 8);
hold on;
yline(CL_IP3(1), 'k--', 'LineWidth', 1.5);
xlabel('IP3 Concentration (uM)');
ylabel('Cycle Length (ms)');
title('IP3R Sensitivity - Cycle Length');
grid on;

sgtitle('IP3 Receptor Activation Sensitivity', 'FontSize', 14, 'FontWeight', 'bold');
saveas(gcf, fullfile(folder_IP3, 'IP3R_sensitivity_map.png'));

% Write text summary
fid = fopen(fullfile(folder_IP3, 'IP3R_sensitivity_results.txt'), 'w');
fprintf(fid, 'IP3 RECEPTOR SENSITIVITY\n');
fprintf(fid, '========================\n\n');
fprintf(fid, 'IP3 (uM)  |  Rate (bpm)  |  CL (ms)  |  Rate Change\n');
fprintf(fid, '----------|--------------|-----------|-------------\n');
for i = 1:n_IP3
    pct = (rates_IP3(i) - rates_IP3(1)) / rates_IP3(1) * 100;
    fprintf(fid, '  %5.1f   |    %6.1f    |   %5.1f   |   %+.1f%%\n', ...
        IP3_values(i), rates_IP3(i), CL_IP3(i), pct);
end
fclose(fid);
fprintf('   Saved to: %s\n\n', folder_IP3);

%% =========================================================
%% SENSITIVITY MAP 7: NCX (kNCX)
%% =========================================================
fprintf('7. NCX (kNCX) SENSITIVITY\n');
fprintf('-------------------------\n');

folder_NCX = fullfile(base_folder, '07_NCX_sensitivity');
if ~exist(folder_NCX, 'dir')
    mkdir(folder_NCX);
end

kNCX_baseline = params.kNCX;
kNCX_factors = [0.5, 0.7, 0.85, 1.0, 1.15, 1.3, 1.5];
n_NCX = length(kNCX_factors);
rates_NCX = zeros(1, n_NCX);
CL_NCX = zeros(1, n_NCX);

for i = 1:n_NCX
    fprintf('   kNCX = %.0f%% baseline... ', kNCX_factors(i)*100);

    params_test = params;
    params_test.kNCX = kNCX_baseline * kNCX_factors(i);

    [t, y] = ode15s(@(t,y) Maltsev2009ODE(t,y,params_test), tspan, y0);

    idx_analysis = t > transient_time;
    t_analysis = t(idx_analysis);
    Vm_analysis = y(idx_analysis, 15);

    [rates_NCX(i), CL_NCX(i)] = calculate_firing_rate(t_analysis, Vm_analysis);
    fprintf('Rate = %.1f bpm, CL = %.1f ms\n', rates_NCX(i), CL_NCX(i));
end

% Save results
save(fullfile(folder_NCX, 'NCX_sensitivity_data.mat'), 'kNCX_factors', 'kNCX_baseline', 'rates_NCX', 'CL_NCX');

% Create figures
figure('Position', [100 100 1200 500]);

subplot(1,2,1);
plot(kNCX_factors*100, rates_NCX, 'b-o', 'LineWidth', 2, 'MarkerSize', 8);
hold on;
xline(100, 'k--', 'LineWidth', 1.5);
xlabel('kNCX (% of baseline)');
ylabel('Firing Rate (bpm)');
title('NCX Sensitivity - Firing Rate');
grid on;

subplot(1,2,2);
plot(kNCX_factors*100, CL_NCX, 'r-o', 'LineWidth', 2, 'MarkerSize', 8);
hold on;
xline(100, 'k--', 'LineWidth', 1.5);
xlabel('kNCX (% of baseline)');
ylabel('Cycle Length (ms)');
title('NCX Sensitivity - Cycle Length');
grid on;

sgtitle('NCX Scaling Factor Sensitivity', 'FontSize', 14, 'FontWeight', 'bold');
saveas(gcf, fullfile(folder_NCX, 'NCX_sensitivity_map.png'));

% Write text summary
fid = fopen(fullfile(folder_NCX, 'NCX_sensitivity_results.txt'), 'w');
fprintf(fid, 'NCX (kNCX) SENSITIVITY\n');
fprintf(fid, '======================\n');
fprintf(fid, 'Baseline kNCX = %.1f\n\n', kNCX_baseline);
fprintf(fid, 'kNCX (%%)  |  Rate (bpm)  |  CL (ms)  |  Rate Change\n');
fprintf(fid, '----------|--------------|-----------|-------------\n');
baseline_idx = find(kNCX_factors == 1.0);
for i = 1:n_NCX
    pct = (rates_NCX(i) - rates_NCX(baseline_idx)) / rates_NCX(baseline_idx) * 100;
    fprintf(fid, '   %3.0f    |    %6.1f    |   %5.1f   |   %+.1f%%\n', ...
        kNCX_factors(i)*100, rates_NCX(i), CL_NCX(i), pct);
end
fclose(fid);
fprintf('   Saved to: %s\n\n', folder_NCX);

%% =========================================================
%% SENSITIVITY MAP 8: 2D Map - ISO vs gCaL
%% =========================================================
fprintf('8. 2D SENSITIVITY MAP: ISO vs gCaL\n');
fprintf('----------------------------------\n');

folder_2D = fullfile(base_folder, '08_ISO_gCaL_2D_map');
if ~exist(folder_2D, 'dir')
    mkdir(folder_2D);
end

ISO_2D = [0, 0.01, 0.1, 1.0];
gCaL_2D = [0.7, 0.85, 1.0, 1.15, 1.3];
n_ISO_2D = length(ISO_2D);
n_gCaL_2D = length(gCaL_2D);

rates_2D = zeros(n_gCaL_2D, n_ISO_2D);
CL_2D = zeros(n_gCaL_2D, n_ISO_2D);

for i = 1:n_gCaL_2D
    for j = 1:n_ISO_2D
        fprintf('   gCaL=%.0f%%, ISO=%.2f uM... ', gCaL_2D(i)*100, ISO_2D(j));

        params_test = params;
        params_test.gCaL = gCaL_baseline * gCaL_2D(i);
        params_test.ISO_uM = ISO_2D(j);

        [t, y] = ode15s(@(t,y) Maltsev2009ODE(t,y,params_test), tspan, y0);

        idx_analysis = t > transient_time;
        t_analysis = t(idx_analysis);
        Vm_analysis = y(idx_analysis, 15);

        [rates_2D(i,j), CL_2D(i,j)] = calculate_firing_rate(t_analysis, Vm_analysis);
        fprintf('Rate = %.1f bpm\n', rates_2D(i,j));
    end
end

% Save results
save(fullfile(folder_2D, 'ISO_gCaL_2D_data.mat'), 'ISO_2D', 'gCaL_2D', 'rates_2D', 'CL_2D');

% Create 2D heatmap figures
figure('Position', [100 100 1200 500]);

subplot(1,2,1);
imagesc(ISO_2D, gCaL_2D*100, rates_2D);
colorbar;
colormap(jet);
xlabel('ISO Concentration (uM)');
ylabel('gCaL (% of baseline)');
title('Firing Rate (bpm)');
set(gca, 'YDir', 'normal');
% Add text annotations
for i = 1:n_gCaL_2D
    for j = 1:n_ISO_2D
        text(j, i, sprintf('%.0f', rates_2D(i,j)), 'HorizontalAlignment', 'center', 'Color', 'w', 'FontWeight', 'bold');
    end
end
set(gca, 'XTick', 1:n_ISO_2D, 'XTickLabel', arrayfun(@(x) sprintf('%.2f', x), ISO_2D, 'UniformOutput', false));
set(gca, 'YTick', 1:n_gCaL_2D, 'YTickLabel', arrayfun(@(x) sprintf('%.0f', x), gCaL_2D*100, 'UniformOutput', false));

subplot(1,2,2);
imagesc(ISO_2D, gCaL_2D*100, CL_2D);
colorbar;
colormap(jet);
xlabel('ISO Concentration (uM)');
ylabel('gCaL (% of baseline)');
title('Cycle Length (ms)');
set(gca, 'YDir', 'normal');
% Add text annotations
for i = 1:n_gCaL_2D
    for j = 1:n_ISO_2D
        text(j, i, sprintf('%.0f', CL_2D(i,j)), 'HorizontalAlignment', 'center', 'Color', 'w', 'FontWeight', 'bold');
    end
end
set(gca, 'XTick', 1:n_ISO_2D, 'XTickLabel', arrayfun(@(x) sprintf('%.2f', x), ISO_2D, 'UniformOutput', false));
set(gca, 'YTick', 1:n_gCaL_2D, 'YTickLabel', arrayfun(@(x) sprintf('%.0f', x), gCaL_2D*100, 'UniformOutput', false));

sgtitle('2D Sensitivity Map: ISO vs gCaL', 'FontSize', 14, 'FontWeight', 'bold');
saveas(gcf, fullfile(folder_2D, 'ISO_gCaL_2D_map.png'));
fprintf('   Saved to: %s\n\n', folder_2D);

%% =========================================================
%% MASTER SUMMARY
%% =========================================================
fprintf('=======================================================\n');
fprintf('SENSITIVITY ANALYSIS COMPLETE\n');
fprintf('=======================================================\n');
fprintf('All results saved to: %s/\n\n', base_folder);
fprintf('Folder structure:\n');
fprintf('  01_ISO_dose_response/\n');
fprintf('  02_gCaL_sensitivity/\n');
fprintf('  03_gIf_sensitivity/\n');
fprintf('  04_SERCA_sensitivity/\n');
fprintf('  05_SK_sensitivity/\n');
fprintf('  06_IP3R_sensitivity/\n');
fprintf('  07_NCX_sensitivity/\n');
fprintf('  08_ISO_gCaL_2D_map/\n');
fprintf('=======================================================\n');

% Create master summary file
fid = fopen(fullfile(base_folder, 'MASTER_SUMMARY.txt'), 'w');
fprintf(fid, 'SENSITIVITY MAP ANALYSIS - MASTER SUMMARY\n');
fprintf(fid, '=========================================\n');
fprintf(fid, 'Date: %s\n\n', datestr(now));
fprintf(fid, 'Protocol:\n');
fprintf(fid, '  - Simulation time: 20 seconds\n');
fprintf(fid, '  - Transient discarded: 15 seconds\n');
fprintf(fid, '  - Analysis window: last 5 seconds\n\n');
fprintf(fid, 'Baseline values:\n');
fprintf(fid, '  - Firing rate: %.1f bpm\n', rates_ISO(1));
fprintf(fid, '  - Cycle length: %.1f ms\n\n', CL_ISO(1));
fprintf(fid, 'Parameters tested:\n');
fprintf(fid, '  1. ISO (beta-adrenergic): 0-1 uM\n');
fprintf(fid, '  2. gCaL (L-type Ca): 50-150%% baseline\n');
fprintf(fid, '  3. gIf (funny current): 50-150%% baseline\n');
fprintf(fid, '  4. SERCA (Pup): 30-150%% baseline\n');
fprintf(fid, '  5. SK channel (gSK): 0-200%% baseline\n');
fprintf(fid, '  6. IP3 receptor: 0-10 uM IP3\n');
fprintf(fid, '  7. NCX (kNCX): 50-150%% baseline\n');
fprintf(fid, '  8. 2D map: ISO vs gCaL\n\n');
fprintf(fid, 'Key findings:\n');
fprintf(fid, '  - ISO 1 uM: +%.1f%% rate increase\n', (rates_ISO(end)-rates_ISO(1))/rates_ISO(1)*100);
fprintf(fid, '  - gCaL 150%%: %+.1f%% rate change\n', (rates_gCaL(end)-rates_gCaL(baseline_idx))/rates_gCaL(baseline_idx)*100);
fprintf(fid, '  - gIf 150%%: %+.1f%% rate change\n', (rates_gIf(end)-rates_gIf(baseline_idx))/rates_gIf(baseline_idx)*100);
fprintf(fid, '  - SERCA 30%%: %+.1f%% rate change\n', (rates_Pup(1)-rates_Pup(find(Pup_factors==1)))/rates_Pup(find(Pup_factors==1))*100);
fprintf(fid, '  - SK block (0%%): %+.1f%% rate change\n', (rates_SK(1)-rates_SK(find(gSK_factors==1)))/rates_SK(find(gSK_factors==1))*100);
fclose(fid);

fprintf('\nMaster summary saved to: %s/MASTER_SUMMARY.txt\n', base_folder);
