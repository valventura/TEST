% run_SK_only_sensitivity
%
% Isolated SK-current sensitivity test for the extended Maltsev common-pool
% rabbit SANC model. All other newly added players are disabled:
% SOCE, IP3R, IP3->AC/cAMP/PKA, and PIEZO.

clear; clc;

fprintf('SK-ONLY SENSITIVITY TEST\n');
fprintf('All new mechanisms except SK are disabled.\n\n');

% Load baseline parameters and initial conditions from the existing setup.
runMaltsev;
close all;

base_params = params;
base_y0 = y0SS;

% Disable every new mechanism except SK.
base_params.gSOCE = 0;
base_params.gPIEZO = 0;
base_params.stretch = 1.0;
base_params.IP3 = 0;
base_params.kIP3 = 0;
base_params.kAC = 0;
base_params.kPDE = 0;
base_params.kPKA_on = 0;

% Keep the IP3-dependent signaling states clamped at zero by disabling their
% production/degradation terms above. Initial states are also zero.
base_y0(30) = 0;
base_y0(31) = 0;

gSK_values = [0, 0.004, 0.008, 0.012, 0.016, 0.020, 0.024];
tspan = [0 10000]; % ms
analysis_window_ms = 4000; % analyze final 4 seconds

results = struct([]);

for i = 1:numel(gSK_values)
    p = base_params;
    p.gSK = gSK_values(i);

    fprintf('Running gSK = %.4f nS/pF ...\n', p.gSK);
    [t, y] = ode15s(@(t,y) Maltsev2009ODE(t,y,p), tspan, base_y0);

    Vm = y(:,15);
    Casub = y(:,1);
    idx = t >= (t(end) - analysis_window_ms);

    [rate_bpm, mean_cl_ms, n_beats] = local_rate_from_final_window(t(idx), Vm(idx));
    mdp = min(Vm(idx));
    peak_vm = max(Vm(idx));
    mean_casub = mean(Casub(idx));
    peak_casub = max(Casub(idx));

    results(i).gSK = p.gSK;
    results(i).rate_bpm = rate_bpm;
    results(i).mean_cl_ms = mean_cl_ms;
    results(i).n_beats = n_beats;
    results(i).mdp_mV = mdp;
    results(i).peak_vm_mV = peak_vm;
    results(i).mean_casub_mM = mean_casub;
    results(i).peak_casub_mM = peak_casub;
    results(i).t = t;
    results(i).Vm = Vm;
    results(i).Casub = Casub;
end

baseline_rate = results(1).rate_bpm;
baseline_cl = results(1).mean_cl_ms;

fprintf('\nRESULTS\n');
fprintf('gSK_nS_per_pF,rate_bpm,percent_change,mean_CL_ms,CL_change_ms,MDP_mV,peak_Vm_mV,mean_Casub_mM,peak_Casub_mM,n_beats\n');
for i = 1:numel(results)
    pct = 100 * (results(i).rate_bpm - baseline_rate) / baseline_rate;
    dcl = results(i).mean_cl_ms - baseline_cl;
    fprintf('%.6f,%.6f,%+.6f,%.6f,%+.6f,%.6f,%.6f,%.9f,%.9f,%d\n', ...
        results(i).gSK, results(i).rate_bpm, pct, results(i).mean_cl_ms, dcl, ...
        results(i).mdp_mV, results(i).peak_vm_mV, results(i).mean_casub_mM, ...
        results(i).peak_casub_mM, results(i).n_beats);
end

csv_path = fullfile(pwd, 'sk_only_sensitivity_results.csv');
fid = fopen(csv_path, 'w');
fprintf(fid, 'gSK_nS_per_pF,rate_bpm,percent_change,mean_CL_ms,CL_change_ms,MDP_mV,peak_Vm_mV,mean_Casub_mM,peak_Casub_mM,n_beats\n');
for i = 1:numel(results)
    pct = 100 * (results(i).rate_bpm - baseline_rate) / baseline_rate;
    dcl = results(i).mean_cl_ms - baseline_cl;
    fprintf(fid, '%.6f,%.6f,%.6f,%.6f,%.6f,%.6f,%.6f,%.9f,%.9f,%d\n', ...
        results(i).gSK, results(i).rate_bpm, pct, results(i).mean_cl_ms, dcl, ...
        results(i).mdp_mV, results(i).peak_vm_mV, results(i).mean_casub_mM, ...
        results(i).peak_casub_mM, results(i).n_beats);
end
fclose(fid);

md_path = fullfile(pwd, 'sk_only_sensitivity_report.md');
fid = fopen(md_path, 'w');
fprintf(fid, '# SK-only sensitivity test\n\n');
fprintf(fid, 'All new mechanisms except SK were disabled: `gSOCE=0`, `gPIEZO=0`, `IP3=0`, `kIP3=0`, `kAC=0`.\n\n');
fprintf(fid, 'SK is Ca-activated, not voltage-gated. The current is still voltage dependent through the K driving force `(Vm - EK)`.\n\n');
fprintf(fid, '| gSK (nS/pF) | Rate (bpm) | Change vs gSK=0 | Mean CL (ms) | CL change (ms) | MDP (mV) | Peak Vm (mV) | Mean Casub (mM) | Peak Casub (mM) |\n');
fprintf(fid, '|---:|---:|---:|---:|---:|---:|---:|---:|---:|\n');
for i = 1:numel(results)
    pct = 100 * (results(i).rate_bpm - baseline_rate) / baseline_rate;
    dcl = results(i).mean_cl_ms - baseline_cl;
    fprintf(fid, '| %.4f | %.3f | %+.3f%% | %.3f | %+.3f | %.3f | %.3f | %.9f | %.9f |\n', ...
        results(i).gSK, results(i).rate_bpm, pct, results(i).mean_cl_ms, dcl, ...
        results(i).mdp_mV, results(i).peak_vm_mV, results(i).mean_casub_mM, ...
        results(i).peak_casub_mM);
end
fprintf(fid, '\n## Interpretation\n\n');
fprintf(fid, 'An outward Ca-activated K current is expected to oppose depolarization and usually slow pacemaking or stabilize repolarization. ');
fprintf(fid, 'If the rate speeds up at low conductance, that would indicate an indirect pacemaker interaction, such as improved recovery from inactivation of depolarizing currents. ');
fprintf(fid, 'The monotonicity and magnitude should be judged from the sweep rather than assumed.\n');
fclose(fid);

% Figures
fig = figure('Color','w','Position',[100 100 1000 700]);
subplot(2,2,1);
plot([results.gSK], [results.rate_bpm], 'o-', 'LineWidth', 1.5);
xlabel('gSK (nS/pF)'); ylabel('Rate (bpm)');
title('SK-only firing rate sensitivity'); grid on;

subplot(2,2,2);
plot([results.gSK], [results.mean_cl_ms], 'o-', 'LineWidth', 1.5);
xlabel('gSK (nS/pF)'); ylabel('Mean cycle length (ms)');
title('Cycle length'); grid on;

subplot(2,2,3);
hold on;
for i = 1:numel(results)
    t = results(i).t;
    Vm = results(i).Vm;
    idx = t >= (t(end)-2000);
    plot(t(idx)-t(find(idx,1,'first')), Vm(idx), 'DisplayName', sprintf('gSK %.3f', results(i).gSK));
end
xlabel('Time in final window (ms)'); ylabel('Vm (mV)');
title('Final 2 s voltage traces'); grid on; legend('Location','best');

subplot(2,2,4);
plot([results.gSK], [results.mdp_mV], 'o-', 'LineWidth', 1.5);
xlabel('gSK (nS/pF)'); ylabel('MDP (mV)');
title('Maximum diastolic potential proxy'); grid on;

png_path = fullfile(pwd, 'sk_only_sensitivity_summary.png');
saveas(fig, png_path);
save(fullfile(pwd, 'sk_only_sensitivity_workspace.mat'), 'results', 'base_params');

fprintf('\nSaved:\n');
fprintf('  %s\n', csv_path);
fprintf('  %s\n', md_path);
fprintf('  %s\n', png_path);

function [rate_bpm, mean_cl_ms, n_beats] = local_rate_from_final_window(t, Vm)
    if numel(t) < 3
        rate_bpm = NaN; mean_cl_ms = NaN; n_beats = 0; return;
    end

    candidates = find(Vm(2:end-1) > Vm(1:end-2) & Vm(2:end-1) >= Vm(3:end) & Vm(2:end-1) > -20) + 1;
    if isempty(candidates)
        rate_bpm = NaN; mean_cl_ms = NaN; n_beats = 0; return;
    end

    min_dist_ms = 100;
    keep = candidates(1);
    last_t = t(candidates(1));
    for j = 2:numel(candidates)
        if t(candidates(j)) - last_t >= min_dist_ms
            keep(end+1) = candidates(j); %#ok<AGROW>
            last_t = t(candidates(j));
        elseif Vm(candidates(j)) > Vm(keep(end))
            keep(end) = candidates(j);
            last_t = t(candidates(j));
        end
    end

    n_beats = numel(keep);
    if n_beats < 2
        rate_bpm = NaN; mean_cl_ms = NaN; return;
    end

    cls = diff(t(keep));
    mean_cl_ms = mean(cls);
    rate_bpm = 60000 / mean_cl_ms;
end
