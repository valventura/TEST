% analyze_SK_phase_metrics
%
% Derive phase-specific AP/Ca metrics from run_SK_only_sensitivity output.

clear; clc;

load('sk_only_sensitivity_workspace.mat', 'results');

phase_rows = struct([]);

for i = 1:numel(results)
    t = results(i).t;
    Vm = results(i).Vm;
    Casub = results(i).Casub;

    idx = t >= (t(end) - 4000);
    tw = t(idx);
    vw = Vm(idx);
    cw = Casub(idx);

    peaks = find(vw(2:end-1) > vw(1:end-2) & vw(2:end-1) >= vw(3:end) & vw(2:end-1) > -20) + 1;
    peaks = local_separate_peaks(tw, vw, peaks, 100);

    if numel(peaks) < 3
        warning('Not enough peaks for gSK %.4f', results(i).gSK);
        continue;
    end

    % Use the last complete cycle from peak-to-peak.
    i0 = peaks(end-2);
    i1 = peaks(end-1);
    i2 = peaks(end);
    tc = tw(i1:i2);
    vc = vw(i1:i2);
    cc = cw(i1:i2);

    cl = tw(i2) - tw(i1);
    peak_vm = max(vc);
    mdp = min(vc);
    amp = peak_vm - mdp;

    mdp_rel_idx = find(vc == mdp, 1, 'first');
    peak_rel_idx = find(vc == peak_vm, 1, 'first');

    if mdp_rel_idx < numel(vc)
        diastolic_t = tc(mdp_rel_idx:end);
        diastolic_v = vc(mdp_rel_idx:end);
        target_idx = find(diastolic_v >= -40, 1, 'first');
        if isempty(target_idx)
            target_idx = numel(diastolic_v);
        end
        dd_duration = diastolic_t(target_idx) - diastolic_t(1);
        dd_delta = diastolic_v(target_idx) - diastolic_v(1);
        dd_slope = dd_delta / max(dd_duration, eps);
    else
        dd_duration = NaN;
        dd_slope = NaN;
    end

    % APD from the selected peak to repolarization thresholds.
    repol_t = tc(peak_rel_idx:end);
    repol_v = vc(peak_rel_idx:end);
    v50 = mdp + 0.5 * amp;
    v90 = mdp + 0.1 * amp;
    apd50_idx = find(repol_v <= v50, 1, 'first');
    apd90_idx = find(repol_v <= v90, 1, 'first');
    if isempty(apd50_idx), apd50 = NaN; else, apd50 = repol_t(apd50_idx) - tc(peak_rel_idx); end
    if isempty(apd90_idx), apd90 = NaN; else, apd90 = repol_t(apd90_idx) - tc(peak_rel_idx); end

    phase_rows(i).gSK = results(i).gSK;
    phase_rows(i).rate_bpm = results(i).rate_bpm;
    phase_rows(i).cycle_length_ms = cl;
    phase_rows(i).mdp_mV = mdp;
    phase_rows(i).peak_vm_mV = peak_vm;
    phase_rows(i).ap_amplitude_mV = amp;
    phase_rows(i).diastolic_slope_mV_per_ms = dd_slope;
    phase_rows(i).diastolic_duration_to_m40_ms = dd_duration;
    phase_rows(i).apd50_ms = apd50;
    phase_rows(i).apd90_ms = apd90;
    phase_rows(i).mean_casub_mM = mean(cc);
    phase_rows(i).peak_casub_mM = max(cc);
    phase_rows(i).ca_amplitude_mM = max(cc) - min(cc);
end

csv_path = fullfile(pwd, 'sk_only_phase_metrics.csv');
fid = fopen(csv_path, 'w');
fprintf(fid, 'gSK_nS_per_pF,rate_bpm,cycle_length_ms,MDP_mV,peak_Vm_mV,AP_amplitude_mV,diastolic_slope_mV_per_ms,diastolic_duration_to_m40_ms,APD50_ms,APD90_ms,mean_Casub_mM,peak_Casub_mM,Ca_amplitude_mM\n');
for i = 1:numel(phase_rows)
    fprintf(fid, '%.6f,%.6f,%.6f,%.6f,%.6f,%.6f,%.9f,%.6f,%.6f,%.6f,%.9f,%.9f,%.9f\n', ...
        phase_rows(i).gSK, phase_rows(i).rate_bpm, phase_rows(i).cycle_length_ms, ...
        phase_rows(i).mdp_mV, phase_rows(i).peak_vm_mV, phase_rows(i).ap_amplitude_mV, ...
        phase_rows(i).diastolic_slope_mV_per_ms, phase_rows(i).diastolic_duration_to_m40_ms, ...
        phase_rows(i).apd50_ms, phase_rows(i).apd90_ms, phase_rows(i).mean_casub_mM, ...
        phase_rows(i).peak_casub_mM, phase_rows(i).ca_amplitude_mM);
end
fclose(fid);

fig = figure('Color','w','Position',[100 100 1100 700]);
g = [phase_rows.gSK];

subplot(2,3,1);
plot(g, [phase_rows.rate_bpm], 'o-', 'LineWidth', 1.5); grid on;
xlabel('gSK (nS/pF)'); ylabel('Rate (bpm)'); title('Cycle rate');

subplot(2,3,2);
plot(g, [phase_rows.cycle_length_ms], 'o-', 'LineWidth', 1.5); grid on;
xlabel('gSK (nS/pF)'); ylabel('Cycle length (ms)'); title('Diastolic timing');

subplot(2,3,3);
plot(g, [phase_rows.diastolic_slope_mV_per_ms], 'o-', 'LineWidth', 1.5); grid on;
xlabel('gSK (nS/pF)'); ylabel('mV/ms'); title('Late diastolic slope');

subplot(2,3,4);
plot(g, [phase_rows.peak_vm_mV], 'o-', g, [phase_rows.mdp_mV], 's-', 'LineWidth', 1.5); grid on;
xlabel('gSK (nS/pF)'); ylabel('Vm (mV)'); title('Voltage extrema');
legend('Peak Vm','MDP','Location','best');

subplot(2,3,5);
plot(g, [phase_rows.ap_amplitude_mV], 'o-', 'LineWidth', 1.5); grid on;
xlabel('gSK (nS/pF)'); ylabel('mV'); title('AP amplitude');

subplot(2,3,6);
plot(g, 1000*[phase_rows.peak_casub_mM], 'o-', g, 1000*[phase_rows.ca_amplitude_mM], 's-', 'LineWidth', 1.5); grid on;
xlabel('gSK (nS/pF)'); ylabel('uM'); title('Subspace Ca');
legend('Peak Casub','Ca amplitude','Location','best');

png_path = fullfile(pwd, 'sk_only_phase_metrics.png');
saveas(fig, png_path);

save(fullfile(pwd, 'sk_only_phase_metrics_workspace.mat'), 'phase_rows');

fprintf('Saved %s\n', csv_path);
fprintf('Saved %s\n', png_path);

function keep = local_separate_peaks(t, v, peaks, min_dist_ms)
    if isempty(peaks)
        keep = peaks;
        return;
    end
    keep = peaks(1);
    last_t = t(peaks(1));
    for j = 2:numel(peaks)
        if t(peaks(j)) - last_t >= min_dist_ms
            keep(end+1) = peaks(j); %#ok<AGROW>
            last_t = t(peaks(j));
        elseif v(peaks(j)) > v(keep(end))
            keep(end) = peaks(j);
            last_t = t(peaks(j));
        end
    end
end
