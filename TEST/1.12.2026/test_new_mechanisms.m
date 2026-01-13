% test_new_mechanisms.m
% Test script for the 4 new mechanisms added based on Section 5.8
% Date: January 9, 2026

clear; clc;
fprintf('=======================================================\n');
fprintf('TESTING NEW MECHANISMS (Section 5.8 Implementations)\n');
fprintf('=======================================================\n\n');

%% Baseline
fprintf('1. BASELINE MODEL\n');
fprintf('-------------------\n');
runMaltsev;
baseline_rate = calculate_firing_rate(t, y(:,15));
baseline_MDP = min(y(end-1000:end,15));
fprintf('   Firing rate: %.1f bpm\n', baseline_rate);
fprintf('   MDP: %.1f mV\n', baseline_MDP);
fprintf('   (Note: SK current active, hyperpolarizes MDP)\n\n');

%% Test 1: SK Channel Block (Apamin effect)
fprintf('2. SK CHANNEL BLOCK (simulating apamin)\n');
fprintf('   From Section 5.8: "Inhibition with apamin prolonged APs,\n');
fprintf('   slowed diastolic depolarization, and reduced pacemaker rate"\n');
fprintf('-------------------\n');
params_SK = params;
params_SK.gSK = 0;  % Block SK channels
[t_SK, y_SK] = ode15s(@(t,y) Maltsev2009ODE(t,y,params_SK), [0 5000], y0);
SK_block_rate = calculate_firing_rate(t_SK, y_SK(:,15));
SK_block_MDP = min(y_SK(end-1000:end,15));
fprintf('   Firing rate: %.1f bpm (%.1f%% change)\n', SK_block_rate, ...
    100*(SK_block_rate-baseline_rate)/baseline_rate);
fprintf('   MDP: %.1f mV (%.1f mV change)\n', SK_block_MDP, SK_block_MDP-baseline_MDP);
if SK_block_rate < baseline_rate
    fprintf('   Result: CONSISTENT with literature (rate reduced)\n\n');
else
    fprintf('   Result: May need parameter tuning\n\n');
end

%% Test 2: IP3 Stimulation (multiple concentrations)
fprintf('3. IP3 RECEPTOR STIMULATION\n');
fprintf('   From Section 5.8: "Stimulation of IP3Rs accelerates\n');
fprintf('   spontaneous beating rate"\n');
fprintf('-------------------\n');

% Test multiple IP3 concentrations
IP3_concs = [0.001, 0.005, 0.01];  % 1, 5, 10 uM
IP3_rates = zeros(size(IP3_concs));

for i = 1:length(IP3_concs)
    params_IP3_test = params;
    params_IP3_test.IP3 = IP3_concs(i);
    [t_test, y_test] = ode15s(@(t,y) Maltsev2009ODE(t,y,params_IP3_test), [0 5000], y0);
    IP3_rates(i) = calculate_firing_rate(t_test, y_test(:,15));
    fprintf('   IP3 = %.0f uM: %.1f bpm (%+.1f%%)\n', IP3_concs(i)*1000, IP3_rates(i), ...
        100*(IP3_rates(i)-baseline_rate)/baseline_rate);
end

% Use highest concentration for plotting
params_IP3 = params;
params_IP3.IP3 = 0.01;  % 10 uM IP3 for clearer effect
[t_IP3, y_IP3] = ode15s(@(t,y) Maltsev2009ODE(t,y,params_IP3), [0 5000], y0);
IP3_rate = calculate_firing_rate(t_IP3, y_IP3(:,15));
IP3_MDP = min(y_IP3(end-1000:end,15));  % MDP for IP3 condition

if IP3_rate > baseline_rate
    fprintf('   Result: CONSISTENT with literature (rate increased)\n\n');
else
    fprintf('   Result: May need parameter tuning\n\n');
end

%% Test 3: SOCE activation (SR depletion)
fprintf('4. SOCE ACTIVATION (via reduced SR Ca load)\n');
fprintf('   From Section 5.8: "Store-operated Ca entry may represent\n');
fprintf('   an additional pathway for Ca entry upon Ca store depletion"\n');
fprintf('-------------------\n');
% Simulate SR depletion by reducing SERCA
params_SOCE = params;
params_SOCE.Pup = params.Pup * 0.3;  % Reduce SERCA to deplete SR
[t_SOCE, y_SOCE] = ode15s(@(t,y) Maltsev2009ODE(t,y,params_SOCE), [0 8000], y0);
SOCE_rate = calculate_firing_rate(t_SOCE, y_SOCE(:,15));
SOCE_CanSR = mean(y_SOCE(end-500:end,4));
fprintf('   SERCA reduced to 30%% (depletes SR)\n');
fprintf('   Network SR Ca: %.3f mM (baseline ~1.5 mM)\n', SOCE_CanSR);
fprintf('   Firing rate: %.1f bpm (%.1f%% change)\n', SOCE_rate, ...
    100*(SOCE_rate-baseline_rate)/baseline_rate);
fprintf('   SOCE provides compensatory Ca influx when SR depleted\n\n');
SOCE_MDP = min(y_SOCE(end-1000:end,15));  % MDP for SOCE condition

% SOCE Verification: Compare with gSOCE = 0
fprintf('   --- SOCE VERIFICATION ---\n');
params_noSOCE = params;
params_noSOCE.Pup = params.Pup * 0.3;  % SERCA 30%
params_noSOCE.gSOCE = 0;               % Block SOCE
[t_noSOCE, y_noSOCE] = ode15s(@(t,y) Maltsev2009ODE(t,y,params_noSOCE), [0 8000], y0);
noSOCE_rate = calculate_firing_rate(t_noSOCE, y_noSOCE(:,15));
fprintf('   SERCA 30%% + SOCE blocked: %.1f bpm (%.1f%% vs baseline)\n', noSOCE_rate, ...
    100*(noSOCE_rate-baseline_rate)/baseline_rate);
fprintf('   SERCA 30%% + SOCE active:  %.1f bpm (%.1f%% vs baseline)\n', SOCE_rate, ...
    100*(SOCE_rate-baseline_rate)/baseline_rate);
if noSOCE_rate < SOCE_rate
    fprintf('   CONFIRMED: SOCE provides %.1f bpm compensation\n\n', SOCE_rate - noSOCE_rate);
else
    fprintf('   Note: SOCE effect may need parameter tuning\n\n');
end

%% Test 4: PIEZO activation (Stretch)
fprintf('5. PIEZO CHANNEL ACTIVATION (membrane stretch)\n');
fprintf('   From mentor search: "Mechano-sensitive channels crucial\n');
fprintf('   for heart rate regulation, responding to mechanical forces"\n');
fprintf('-------------------\n');
params_stretch = params;
params_stretch.stretch = 1.15;  % 15% stretch
[t_stretch, y_stretch] = ode15s(@(t,y) Maltsev2009ODE(t,y,params_stretch), [0 5000], y0);
stretch_rate = calculate_firing_rate(t_stretch, y_stretch(:,15));
fprintf('   Stretch = 1.15 (15%% above resting)\n');
fprintf('   Firing rate: %.1f bpm (%.1f%% change)\n', stretch_rate, ...
    100*(stretch_rate-baseline_rate)/baseline_rate);
stretch_MDP = min(y_stretch(end-1000:end,15));  % MDP for stretch condition
if stretch_rate > baseline_rate
    fprintf('   Result: Stretch increases rate (positive chronotropic)\n\n');
else
    fprintf('   Result: May need parameter tuning\n\n');
end

%% Test 5: β-AR ISO Dose Response (Phase 1)
fprintf('6. β-ADRENERGIC (ISO) DOSE RESPONSE\n');
fprintf('   Phase 1: ISO → AC → cAMP → PKA → targets\n');
fprintf('   References: Behar & Yaniv 2016, DiFrancesco & Tortora 1991\n');
fprintf('-------------------\n');

% ISO dose sweep
ISO_doses = [0, 0.01, 0.03, 0.1, 0.3, 1.0];  % µM
ISO_rates = zeros(size(ISO_doses));
ISO_cAMP = zeros(size(ISO_doses));
ISO_PKA = zeros(size(ISO_doses));

fprintf('   ISO (µM)  |  Rate (bpm)  |  cAMP (µM)  |  PKA (frac)\n');
fprintf('   ----------|--------------|-------------|-------------\n');

for i = 1:length(ISO_doses)
    params_ISO = params;
    params_ISO.ISO_uM = ISO_doses(i);
    [t_ISO, y_ISO] = ode15s(@(t,y) Maltsev2009ODE(t,y,params_ISO), [0 8000], y0);

    ISO_rates(i) = calculate_firing_rate(t_ISO, y_ISO(:,15));
    % Mean cAMP and PKA over last 2 seconds
    last_idx = find(t_ISO > t_ISO(end) - 2000);
    ISO_cAMP(i) = mean(y_ISO(last_idx, 30));
    ISO_PKA(i) = mean(y_ISO(last_idx, 31));

    if i == 1
        fprintf('   %6.2f    |   %6.1f     |   %6.4f    |   %6.4f  (baseline)\n', ...
            ISO_doses(i), ISO_rates(i), ISO_cAMP(i), ISO_PKA(i));
    else
        pct_change = 100*(ISO_rates(i) - ISO_rates(1))/ISO_rates(1);
        fprintf('   %6.2f    |   %6.1f     |   %6.4f    |   %6.4f  (%+.1f%%)\n', ...
            ISO_doses(i), ISO_rates(i), ISO_cAMP(i), ISO_PKA(i), pct_change);
    end
end

% Store ISO=1µM results for plotting
params_ISO_max = params;
params_ISO_max.ISO_uM = 1.0;
[t_ISO_max, y_ISO_max] = ode15s(@(t,y) Maltsev2009ODE(t,y,params_ISO_max), [0 8000], y0);
ISO_max_rate = ISO_rates(end);
ISO_max_MDP = min(y_ISO_max(end-1000:end, 15));

% Validation checks
fprintf('\n   --- ISO VALIDATION ---\n');
if all(diff(ISO_rates) >= 0)
    fprintf('   MONOTONIC: Rate increases with ISO dose\n');
else
    fprintf('   WARNING: Rate not monotonically increasing\n');
end
if ISO_cAMP(end) > ISO_cAMP(1)
    fprintf('   cAMP: Increases from %.4f to %.4f µM\n', ISO_cAMP(1), ISO_cAMP(end));
else
    fprintf('   WARNING: cAMP not increasing with ISO\n');
end
if ISO_PKA(end) > ISO_PKA(1)
    fprintf('   PKA: Increases from %.4f to %.4f\n', ISO_PKA(1), ISO_PKA(end));
else
    fprintf('   WARNING: PKA not increasing with ISO\n');
end
fprintf('   ISO 1µM effect: %+.1f%% rate change\n\n', ...
    100*(ISO_rates(end) - ISO_rates(1))/ISO_rates(1));

%% Summary Table
fprintf('=======================================================\n');
fprintf('SUMMARY TABLE\n');
fprintf('=======================================================\n');
fprintf('Condition           | Rate (bpm) | Change (%%)\n');
fprintf('--------------------|------------|------------\n');
fprintf('Baseline            |   %6.1f   |    ---\n', baseline_rate);
fprintf('SK block (apamin)   |   %6.1f   |  %+6.1f\n', SK_block_rate, ...
    100*(SK_block_rate-baseline_rate)/baseline_rate);
fprintf('IP3 stim (10uM)     |   %6.1f   |  %+6.1f\n', IP3_rate, ...
    100*(IP3_rate-baseline_rate)/baseline_rate);
fprintf('SR depletion (SOCE) |   %6.1f   |  %+6.1f\n', SOCE_rate, ...
    100*(SOCE_rate-baseline_rate)/baseline_rate);
fprintf('Stretch (PIEZO)     |   %6.1f   |  %+6.1f\n', stretch_rate, ...
    100*(stretch_rate-baseline_rate)/baseline_rate);
fprintf('ISO 1µM (β-AR)      |   %6.1f   |  %+6.1f\n', ISO_max_rate, ...
    100*(ISO_max_rate-baseline_rate)/baseline_rate);
fprintf('=======================================================\n\n');

%% Store results for plotting and export
condition_names = {'Baseline', 'SK Block', 'IP3 10uM', 'SOCE (SERCA 30%)', 'Stretch 15%', 'ISO 1µM'};
firing_rates = [baseline_rate, SK_block_rate, IP3_rate, SOCE_rate, stretch_rate, ISO_max_rate];
percent_changes = [0, ...
    100*(SK_block_rate-baseline_rate)/baseline_rate, ...
    100*(IP3_rate-baseline_rate)/baseline_rate, ...
    100*(SOCE_rate-baseline_rate)/baseline_rate, ...
    100*(stretch_rate-baseline_rate)/baseline_rate, ...
    100*(ISO_max_rate-baseline_rate)/baseline_rate];
MDP_values = [baseline_MDP, SK_block_MDP, IP3_MDP, SOCE_MDP, stretch_MDP, ISO_max_MDP];

%% Plot
figure('Position', [100, 100, 1200, 800]);

% Get safe index ranges
n = min([length(t), length(t_SK), length(t_IP3), length(t_SOCE), length(t_stretch)]);
idx_range = max(1,n-2000):n;

% Baseline vs SK block
subplot(2,2,1);
idx1 = max(1,length(t)-2000):length(t);
idx_SK = max(1,length(t_SK)-2000):length(t_SK);
plot(t(idx1)-t(idx1(1)), y(idx1,15), 'b-', 'LineWidth', 1);
hold on;
plot(t_SK(idx_SK)-t_SK(idx_SK(1)), y_SK(idx_SK,15), 'r-', 'LineWidth', 1);
hold off;
xlabel('Time (ms)');
ylabel('Vm (mV)');
title('SK Block Effect (Apamin)');
legend('Baseline', 'SK Block', 'Location', 'best');
ylim([-80, 30]);

% IP3 stimulation
subplot(2,2,2);
idx_IP3 = max(1,length(t_IP3)-2000):length(t_IP3);
plot(t(idx1)-t(idx1(1)), y(idx1,15), 'b-', 'LineWidth', 1);
hold on;
plot(t_IP3(idx_IP3)-t_IP3(idx_IP3(1)), y_IP3(idx_IP3,15), 'g-', 'LineWidth', 1);
hold off;
xlabel('Time (ms)');
ylabel('Vm (mV)');
title('IP3 Receptor Stimulation');
legend('Baseline', 'IP3 10uM', 'Location', 'best');
ylim([-80, 30]);

% SOCE (SR depletion)
subplot(2,2,3);
idx_SOCE = max(1,length(t_SOCE)-2000):length(t_SOCE);
plot(t(idx1)-t(idx1(1)), y(idx1,15), 'b-', 'LineWidth', 1);
hold on;
plot(t_SOCE(idx_SOCE)-t_SOCE(idx_SOCE(1)), y_SOCE(idx_SOCE,15), 'm-', 'LineWidth', 1);
hold off;
xlabel('Time (ms)');
ylabel('Vm (mV)');
title('SOCE Activation (SR Depletion)');
legend('Baseline', 'SERCA 30%', 'Location', 'best');
ylim([-80, 30]);

% Stretch (PIEZO)
subplot(2,2,4);
idx_str = max(1,length(t_stretch)-2000):length(t_stretch);
plot(t(idx1)-t(idx1(1)), y(idx1,15), 'b-', 'LineWidth', 1);
hold on;
plot(t_stretch(idx_str)-t_stretch(idx_str(1)), y_stretch(idx_str,15), 'c-', 'LineWidth', 1);
hold off;
xlabel('Time (ms)');
ylabel('Vm (mV)');
title('PIEZO Activation (Stretch)');
legend('Baseline', 'Stretch 15%', 'Location', 'best');
ylim([-80, 30]);

sgtitle('Test of New Mechanisms (Section 5.8)', 'FontSize', 14);
saveas(gcf, 'test_new_mechanisms.png');
fprintf('Figure saved as test_new_mechanisms.png\n');

%% Bar Graph Visualization
figure('Position', [100, 100, 1000, 500]);

% Subplot 1: Absolute firing rates
subplot(1,2,1);
b1 = bar(firing_rates);
b1.FaceColor = 'flat';
b1.CData(1,:) = [0 0 1];      % Baseline - blue
b1.CData(2,:) = [1 0 0];      % SK block - red
b1.CData(3,:) = [0 0.7 0];    % IP3 - green
b1.CData(4,:) = [1 0 1];      % SOCE - magenta
b1.CData(5,:) = [0 0.8 0.8];  % Stretch - cyan
set(gca, 'XTickLabel', condition_names, 'XTickLabelRotation', 30);
ylabel('Firing Rate (bpm)');
title('Absolute Firing Rates');
grid on;

% Add value labels on bars
for i = 1:length(firing_rates)
    text(i, firing_rates(i)+3, sprintf('%.1f', firing_rates(i)), ...
        'HorizontalAlignment', 'center', 'FontSize', 9);
end

% Subplot 2: Percent change from baseline
subplot(1,2,2);
b2 = bar(percent_changes);
b2.FaceColor = 'flat';
b2.CData(1,:) = [0 0 1];      % Baseline - blue
b2.CData(2,:) = [1 0 0];      % SK block - red
b2.CData(3,:) = [0 0.7 0];    % IP3 - green
b2.CData(4,:) = [1 0 1];      % SOCE - magenta
b2.CData(5,:) = [0 0.8 0.8];  % Stretch - cyan
set(gca, 'XTickLabel', condition_names, 'XTickLabelRotation', 30);
ylabel('Change from Baseline (%)');
title('Percent Change in Firing Rate');
grid on;
hold on;
yline(0, 'k--', 'LineWidth', 1);
hold off;

% Add value labels on bars
for i = 1:length(percent_changes)
    if percent_changes(i) >= 0
        text(i, percent_changes(i)+1, sprintf('%+.1f%%', percent_changes(i)), ...
            'HorizontalAlignment', 'center', 'FontSize', 9);
    else
        text(i, percent_changes(i)-2, sprintf('%+.1f%%', percent_changes(i)), ...
            'HorizontalAlignment', 'center', 'FontSize', 9);
    end
end

sgtitle('New Mechanisms - Quantitative Comparison', 'FontSize', 14);
saveas(gcf, 'bar_graph_comparison.png');
fprintf('Bar graph saved as bar_graph_comparison.png\n');

%% Export raw measurements to text file
fid = fopen('raw_measurements.txt', 'w');

fprintf(fid, '================================================================\n');
fprintf(fid, 'RAW MEASUREMENTS - NEW MECHANISMS TEST\n');
fprintf(fid, 'Date: %s\n', datestr(now));
fprintf(fid, '================================================================\n\n');

fprintf(fid, 'FIRING RATES\n');
fprintf(fid, '------------\n');
for i = 1:length(condition_names)
    fprintf(fid, '%-20s: %7.2f bpm  (%+6.2f%%)\n', ...
        condition_names{i}, firing_rates(i), percent_changes(i));
end

fprintf(fid, '\nMAXIMUM DIASTOLIC POTENTIAL (MDP)\n');
fprintf(fid, '---------------------------------\n');
for i = 1:length(condition_names)
    fprintf(fid, '%-20s: %7.2f mV\n', condition_names{i}, MDP_values(i));
end

fprintf(fid, '\nCYCLE LENGTHS\n');
fprintf(fid, '-------------\n');
cycle_lengths = 60000 ./ firing_rates;  % Convert bpm to ms
for i = 1:length(condition_names)
    fprintf(fid, '%-20s: %7.2f ms\n', condition_names{i}, cycle_lengths(i));
end

fprintf(fid, '\nPARAMETERS USED\n');
fprintf(fid, '---------------\n');
fprintf(fid, 'SK block:    gSK = 0 (baseline: %.4f)\n', params.gSK);
fprintf(fid, 'IP3 stim:    IP3 = 0.01 mM (10 uM)\n');
fprintf(fid, 'SOCE test:   Pup = %.4f (30%% of baseline %.4f)\n', params.Pup*0.3, params.Pup);
fprintf(fid, 'Stretch:     stretch = 1.15 (15%% above resting)\n');

fprintf(fid, '\n================================================================\n');
fprintf(fid, 'END OF REPORT\n');
fprintf(fid, '================================================================\n');

fclose(fid);
fprintf('Raw measurements saved to raw_measurements.txt\n');

fprintf('\nTest completed.\n');
