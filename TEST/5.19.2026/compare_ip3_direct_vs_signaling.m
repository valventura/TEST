% compare_ip3_direct_vs_signaling.m
% Quantifies whether IP3R alone is visible, and whether adding the
% IP3R -> AC1/AC8 -> cAMP -> PKA pathway improves the model response.

clear; clc;

fprintf('=======================================================\n');
fprintf('IP3R DIRECT RELEASE VS AC/cAMP/PKA AMPLIFICATION\n');
fprintf('=======================================================\n\n');

runMaltsev;
baseline_rate = calculate_firing_rate(t, y(:,15));
baseline_MDP = min(y(end-1000:end,15));
baseline_cAMP = mean(y(end-1000:end,30));
baseline_PKA = mean(y(end-1000:end,31));

% IP3R direct release only: IP3 ligand present, but no AC/PKA amplification.
params_direct = params;
params_direct.IP3 = 0.01;     % 10 uM IP3
params_direct.kAC = 0;        % disable IP3 -> AC/cAMP production
params_direct.kPKA_on = 0;    % disable PKA activation dynamics
[t_direct, y_direct] = ode15s(@(t,y) Maltsev2009ODE(t,y,params_direct), [0 5000], y0);
direct_rate = calculate_firing_rate(t_direct, y_direct(:,15));
direct_MDP = min(y_direct(end-1000:end,15));
direct_cAMP = mean(y_direct(end-1000:end,30));
direct_PKA = mean(y_direct(end-1000:end,31));

% IP3R with AC/cAMP/PKA amplification enabled.
params_signaling = params;
params_signaling.IP3 = 0.01;  % 10 uM IP3
[t_signaling, y_signaling] = ode15s(@(t,y) Maltsev2009ODE(t,y,params_signaling), [0 5000], y0);
signaling_rate = calculate_firing_rate(t_signaling, y_signaling(:,15));
signaling_MDP = min(y_signaling(end-1000:end,15));
signaling_cAMP = mean(y_signaling(end-1000:end,30));
signaling_PKA = mean(y_signaling(end-1000:end,31));

direct_pct = 100 * (direct_rate - baseline_rate) / baseline_rate;
signaling_pct = 100 * (signaling_rate - baseline_rate) / baseline_rate;
amplification_bpm = signaling_rate - direct_rate;
amplification_pct_points = signaling_pct - direct_pct;

fprintf('Condition                         Rate (bpm)   Change (%%)   MDP (mV)   cAMP      PKA\n');
fprintf('--------------------------------------------------------------------------------------\n');
fprintf('Baseline                          %8.2f   %8.2f   %8.2f   %7.4f   %7.4f\n', ...
    baseline_rate, 0, baseline_MDP, baseline_cAMP, baseline_PKA);
fprintf('IP3R direct only, no AC/PKA        %8.2f   %+8.2f   %8.2f   %7.4f   %7.4f\n', ...
    direct_rate, direct_pct, direct_MDP, direct_cAMP, direct_PKA);
fprintf('IP3R + AC/cAMP/PKA                 %8.2f   %+8.2f   %8.2f   %7.4f   %7.4f\n', ...
    signaling_rate, signaling_pct, signaling_MDP, signaling_cAMP, signaling_PKA);
fprintf('--------------------------------------------------------------------------------------\n');
fprintf('Amplification by AC/cAMP/PKA: %.2f bpm, %.2f percentage points\n\n', ...
    amplification_bpm, amplification_pct_points);

fid = fopen('ip3_direct_vs_signaling_results.txt', 'w');
fprintf(fid, 'IP3R DIRECT RELEASE VS AC/cAMP/PKA AMPLIFICATION\n');
fprintf(fid, 'Date: %s\n\n', datestr(now));
fprintf(fid, 'Condition,Rate_bpm,Change_pct,MDP_mV,cAMP,PKA\n');
fprintf(fid, 'Baseline,%.6f,%.6f,%.6f,%.8f,%.8f\n', baseline_rate, 0, baseline_MDP, baseline_cAMP, baseline_PKA);
fprintf(fid, 'IP3R_direct_only_no_AC_PKA,%.6f,%.6f,%.6f,%.8f,%.8f\n', direct_rate, direct_pct, direct_MDP, direct_cAMP, direct_PKA);
fprintf(fid, 'IP3R_plus_AC_cAMP_PKA,%.6f,%.6f,%.6f,%.8f,%.8f\n', signaling_rate, signaling_pct, signaling_MDP, signaling_cAMP, signaling_PKA);
fprintf(fid, '\nAmplification_bpm,%.6f\n', amplification_bpm);
fprintf(fid, 'Amplification_percentage_points,%.6f\n', amplification_pct_points);
fclose(fid);

figure('Position', [100, 100, 900, 450]);
rates = [baseline_rate, direct_rate, signaling_rate];
bar(rates);
set(gca, 'XTickLabel', {'Baseline', 'IP3R direct', 'IP3R + AC/PKA'}, 'XTickLabelRotation', 20);
ylabel('Firing Rate (bpm)');
title('IP3R Direct Release vs AC/cAMP/PKA Amplification');
grid on;
for i = 1:numel(rates)
    text(i, rates(i) + 2, sprintf('%.1f', rates(i)), ...
        'HorizontalAlignment', 'center', 'FontSize', 10);
end
saveas(gcf, 'ip3_direct_vs_signaling_comparison.png');

fprintf('Saved ip3_direct_vs_signaling_results.txt\n');
fprintf('Saved ip3_direct_vs_signaling_comparison.png\n');
