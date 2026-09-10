% runCx43ReductionistBatch
% Four reductionist Cx43 capacitance/NCX simulations.
%
% Outputs are written to a timestamped folder with one subfolder per run.

clear; clc;
set(0, 'DefaultFigureVisible', 'off');

fprintf('Loading baseline parameters from runMaltsev_extended.m...\n');
previousSetupOnlyFlag = getenv('MALTSEV_SETUP_ONLY');
setenv('MALTSEV_SETUP_ONLY', '1');
runMaltsev_extended;
setenv('MALTSEV_SETUP_ONLY', previousSetupOnlyFlag);
close all;

baseParams = params;
baseY0 = y0;

cmScale = 50.08 / 61.43;
ncxScale = 1.46 / 1.02;

cases = struct( ...
    'id', {'R0_baseline', 'R1_Cm_only', 'R2_NCX_only', 'R3_Cm_plus_NCX'}, ...
    'label', {'Baseline', 'Cm only', 'NCX only', 'Cm + NCX'}, ...
    'cmVoltageScale', {1.0, cmScale, 1.0, cmScale}, ...
    'ncxScale', {1.0, 1.0, ncxScale, ncxScale});

useStochasticCRU = envFlag('CX43_USE_STOCHASTIC_CRU', true);
durationMs = envNumber('CX43_DURATION_MS', 20000);
analyzeAfterMs = envNumber('CX43_ANALYZE_AFTER_MS', 6000);
opts = odeset('RelTol', 1e-6, 'AbsTol', 1e-9, 'MaxStep', 2);

stochasticSettings = defaultStochasticCRUSettings();
stochasticSettings.enabled = useStochasticCRU;
stochasticSettings.seed = envNumber('CX43_STOCHASTIC_SEED', stochasticSettings.seed);
stochasticSettings.dt_ms = envNumber('CX43_STOCHASTIC_DT_MS', stochasticSettings.dt_ms);
stochasticSettings.fireRatePerCRU_Hz = envNumber('CX43_STOCHASTIC_FIRE_RATE_HZ', stochasticSettings.fireRatePerCRU_Hz);
stochasticSettings.ncxKickGain_pA_per_RyR_payload = envNumber('CX43_STOCHASTIC_NCX_KICK_GAIN', stochasticSettings.ncxKickGain_pA_per_RyR_payload);
stochasticSettings.releaseMix = envNumber('CX43_STOCHASTIC_RELEASE_MIX', stochasticSettings.releaseMix);
stochasticSettings.activeReleaseSiteScale = envNumber('CX43_ACTIVE_RELEASE_SITE_SCALE', stochasticSettings.activeReleaseSiteScale);
stochasticSettings.targetEventsPerSecond = envNumber('CX43_TARGET_EVENTS_PER_SECOND', stochasticSettings.targetEventsPerSecond);

if useStochasticCRU
    outputPrefix = 'Cx43_reductionist_stochastic_outputs_';
else
    outputPrefix = 'Cx43_reductionist_outputs_';
end
outputRoot = uniqueOutputRoot(fullfile(pwd, [outputPrefix datestr(now, 'yyyymmdd_HHMMSS')]));
mkdir(outputRoot);

allMetrics = table();

for i = 1:numel(cases)
    c = cases(i);
    outDir = fullfile(outputRoot, c.id);
    if ~exist(outDir, 'dir')
        mkdir(outDir);
    end

    p = baseParams;
    p.CmVoltageScale = c.cmVoltageScale;
    p.kNCX = baseParams.kNCX * c.ncxScale;

    fprintf('\n[%s] Running %s: CmVoltageScale=%.6f, kNCX=%.6f...\n', ...
        c.id, c.label, p.CmVoltageScale, p.kNCX);

    tDrive = [];
    yDrive = [];
    if useStochasticCRU
        fprintf('[%s] First pass: deterministic drive for stochastic CRU events...\n', c.id);
        [tDrive, yDrive] = ode15s(@(tt, yy) Maltsev2009ODE_extended(tt, yy, p), ...
            [0 durationMs], baseY0, opts);

        caseStochasticSettings = stochasticSettings;
        caseStochasticSettings.seed = stochasticSettings.seed + i - 1;
        p.StochasticCRU = generateStochasticCRUTrace(tDrive, yDrive, p, caseStochasticSettings);

        fprintf('[%s] Second pass: injecting %d stochastic CRU events...\n', ...
            c.id, p.StochasticCRU.total_events);
    end

    if useStochasticCRU
        runOpts = odeset(opts, 'MaxStep', p.StochasticCRU.dt_ms);
        tspan = p.StochasticCRU.time_ms;
    else
        runOpts = opts;
        tspan = [0 durationMs];
    end

    [t, y] = ode15s(@(tt, yy) Maltsev2009ODE_extended(tt, yy, p), ...
        tspan, baseY0, runOpts);

    traces = calculateDerivedTraces(t, y, p);
    metrics = analyzeRun(t, y, traces, p, c, analyzeAfterMs);

    save(fullfile(outDir, 'results.mat'), 't', 'y', 'p', 'traces', 'metrics', 'c', 'tDrive', 'yDrive');
    writetable(struct2table(metrics, 'AsArray', true), fullfile(outDir, 'metrics.csv'));
    writeSummary(fullfile(outDir, 'summary.txt'), metrics, p, c);
    makeCaseFigures(outDir, t, y, traces, metrics, c, analyzeAfterMs);

    allMetrics = [allMetrics; struct2table(metrics, 'AsArray', true)]; %#ok<AGROW>
end

writetable(allMetrics, fullfile(outputRoot, 'summary_all_cases.csv'));
makeComparisonFigure(outputRoot, allMetrics);

fprintf('\nDone. Output root:\n%s\n', outputRoot);

function traces = calculateDerivedTraces(t, y, p)
Vm = real(y(:, 15));
Casub = real(y(:, 2));
CajSR = real(y(:, 3));
O = real(y(:, 12));
RyR_PKAp = real(y(:, 33));
RyR_CaMKp = real(y(:, 42));

ksPKA = 1 + (p.RyR_phos_effect - 1) .* RyR_PKAp;
ksCaMK = 1 + (p.RyR_CaMK_effect - 1) .* RyR_CaMKp;
traces.jSRCarel_commonpool = p.ks .* ksPKA .* ksCaMK .* O .* max(CajSR - Casub, 0);
traces.INCX_commonpool = calculateINCX(Vm, Casub, p);
traces.extra_INCX_stochastic_pA = zeros(size(t));
traces.jSRCarel = traces.jSRCarel_commonpool;
traces.INCX = traces.INCX_commonpool;

if isfield(p, 'StochasticCRU') && isfield(p.StochasticCRU, 'enabled') && p.StochasticCRU.enabled
    idx = stochasticIndex(t, p.StochasticCRU);
    traces.jSRCarel = p.StochasticCRU.jSRCarel_mM_per_ms(idx);
    traces.extra_INCX_stochastic_pA = p.StochasticCRU.extraINCX_pA(idx);
    traces.INCX = traces.INCX_commonpool + traces.extra_INCX_stochastic_pA;
    traces.stochastic_release_multiplier = p.StochasticCRU.releaseMultiplier(idx);
    traces.stochastic_active_payload_RyR = p.StochasticCRU.activePayload_RyR(idx);
else
    traces.stochastic_release_multiplier = ones(size(t));
    traces.stochastic_active_payload_RyR = zeros(size(t));
end

traces.Casub_nM = Casub * 1e6;
traces.Cai_nM = real(y(:, 1)) * 1e6;
traces.CajSR_mM = CajSR;
traces.Vm = Vm;
traces.t = t;
end

function idx = stochasticIndex(t, stochastic)
idx = floor((t(:) - stochastic.t0_ms) ./ stochastic.dt_ms) + 1;
idx = min(max(idx, 1), numel(stochastic.jSRCarel_mM_per_ms));
end

function INCX = calculateINCX(Vm, Casub, p)
do_ = 1 + (p.Cao / p.Kco) .* (1 + exp(p.Qco .* Vm ./ p.ET)) + ...
    (p.Nao / p.K1no) .* (1 + (p.Nao / p.K2no) .* (1 + p.Nao / p.K3no));
k43 = p.Nai / (p.K3ni + p.Nai);
k41 = exp(-p.Qn .* Vm ./ (2 * p.ET));
k34 = p.Nao / (p.K3no + p.Nao);
k21 = (p.Cao / p.Kco) .* exp(p.Qco .* Vm ./ p.ET) ./ do_;
k23 = (p.Nao / p.K1no) .* (p.Nao / p.K2no) .* (1 + p.Nao / p.K3no) .* ...
    exp(-p.Qn .* Vm ./ (2 * p.ET)) ./ do_;
k32 = exp(p.Qn .* Vm ./ (2 * p.ET));
x1 = k34 .* k41 .* (k23 + k21) + k21 .* k32 .* (k43 + k41);
di = 1 + (Casub ./ p.Kci) .* (1 + exp(-p.Qci .* Vm ./ p.ET) + p.Nai / p.Kcni) + ...
    (p.Nai / p.K1ni) .* (1 + (p.Nai / p.K2ni) .* (1 + p.Nai / p.K3ni));
k12 = (Casub ./ p.Kci) .* exp(-p.Qci .* Vm ./ p.ET) ./ di;
k14 = (p.Nai / p.K1ni) .* (p.Nai / p.K2ni) .* (1 + p.Nai / p.K3ni) .* ...
    exp(p.Qn .* Vm ./ (2 * p.ET)) ./ di;
x2 = k43 .* k32 .* (k14 + k12) + k41 .* k12 .* (k34 + k32);
x3 = k43 .* k14 .* (k23 + k21) + k12 .* k23 .* (k43 + k41);
x4 = k34 .* k23 .* (k14 + k12) + k21 .* k14 .* (k34 + k32);
INCX = p.Cm .* p.kNCX .* (k21 .* x2 - k12 .* x1) ./ (x1 + x2 + x3 + x4);
end

function metrics = analyzeRun(t, y, traces, p, c, analyzeAfterMs)
Vm = y(:, 15);
crossings = upwardCrossings(t, Vm, -20);
crossings = crossings(crossings > analyzeAfterMs);
apfi = diff(crossings);

if isempty(apfi)
    meanAPFI = NaN;
    sdAPFI = NaN;
    cvAPFI = NaN;
    rateBpm = NaN;
else
    meanAPFI = mean(apfi);
    sdAPFI = std(apfi);
    cvAPFI = 100 * sdAPFI / meanAPFI;
    rateBpm = 60000 / meanAPFI;
end

mask = t >= analyzeAfterMs;
releaseFlux = traces.jSRCarel(mask);
incx = traces.INCX(mask);
extraIncx = traces.extra_INCX_stochastic_pA(mask);
stochasticEnabled = isfield(p, 'StochasticCRU') && ...
    isfield(p.StochasticCRU, 'enabled') && p.StochasticCRU.enabled;

metrics = struct();
metrics.run_id = string(c.id);
metrics.label = string(c.label);
metrics.duration_ms = durationMsFromTime(t);
metrics.analyze_after_ms = analyzeAfterMs;
metrics.Cm_pF = p.Cm;
metrics.CmVoltageScale = p.CmVoltageScale;
metrics.Cm_voltage_pF = p.Cm * p.CmVoltageScale;
metrics.kNCX = p.kNCX;
metrics.ncx_scale = c.ncxScale;
metrics.mean_APFI_ms = meanAPFI;
metrics.sd_APFI_ms = sdAPFI;
metrics.cv_APFI_percent = cvAPFI;
metrics.rate_bpm = rateBpm;
metrics.n_APFIs = numel(apfi);
metrics.mean_Casub_nM = mean(traces.Casub_nM(mask));
metrics.peak_Casub_nM = max(traces.Casub_nM(mask));
metrics.mean_jSRCarel_mM_per_ms = mean(releaseFlux);
metrics.peak_jSRCarel_mM_per_ms = max(releaseFlux);
metrics.integral_jSRCarel_mM = trapz(t(mask), max(releaseFlux, 0));
metrics.mean_INCX_pA = mean(incx);
metrics.peak_inward_INCX_pA = min(incx);
metrics.mean_commonpool_INCX_pA = mean(traces.INCX_commonpool(mask));
metrics.peak_commonpool_inward_INCX_pA = min(traces.INCX_commonpool(mask));
metrics.mean_extra_INCX_stochastic_pA = mean(extraIncx);
metrics.peak_extra_inward_INCX_stochastic_pA = min(extraIncx);
metrics.CRU_total = p.CRU.totalCRUs;
metrics.RyR_total = p.CRU.totalRyRs;
metrics.CRU_mean_RyR = p.CRU.averageRyRPerCRU;
metrics.stochastic_CRU_enabled = stochasticEnabled;

if stochasticEnabled
    st = p.StochasticCRU;
    stMask = st.time_ms >= analyzeAfterMs;
    analysisSeconds = max((st.time_ms(end) - analyzeAfterMs) / 1000, eps);
    metrics.stochastic_seed = st.settings.seed;
    metrics.stochastic_events_total = sum(st.events_per_step(stMask));
    metrics.stochastic_events_per_second = metrics.stochastic_events_total / analysisSeconds;
    metrics.stochastic_event_payload_RyR_total = sum(st.event_payload_RyR(stMask));
    metrics.mean_stochastic_active_payload_RyR = mean(st.activePayload_RyR(stMask));
    metrics.mean_stochastic_expected_payload_RyR = mean(st.expectedPayload_RyR(stMask));
    metrics.mean_stochastic_release_multiplier = mean(st.releaseMultiplier(stMask));
    metrics.sd_stochastic_release_multiplier = std(st.releaseMultiplier(stMask));
    metrics.note = "Grouped stochastic CRU layer: release and local NCX are event-driven deviations around the common-pool mean.";
else
    metrics.stochastic_seed = NaN;
    metrics.stochastic_events_total = 0;
    metrics.stochastic_events_per_second = 0;
    metrics.stochastic_event_payload_RyR_total = 0;
    metrics.mean_stochastic_active_payload_RyR = 0;
    metrics.mean_stochastic_expected_payload_RyR = 0;
    metrics.mean_stochastic_release_multiplier = 1;
    metrics.sd_stochastic_release_multiplier = 0;
    metrics.note = "Common-pool ODE: jSRCarel/INCX are proxies, not true stochastic LCR event mass/frequency.";
end
end

function durationMs = durationMsFromTime(t)
durationMs = t(end) - t(1);
end

function crossings = upwardCrossings(t, v, threshold)
idx = find(v(1:end-1) < threshold & v(2:end) >= threshold);
crossings = zeros(numel(idx), 1);
for j = 1:numel(idx)
    k = idx(j);
    crossings(j) = t(k) + (threshold - v(k)) * (t(k + 1) - t(k)) / (v(k + 1) - v(k));
end
end

function writeSummary(path, metrics, p, c)
fid = fopen(path, 'w');
cleanup = onCleanup(@() fclose(fid));
fprintf(fid, '%s (%s)\n', c.label, c.id);
fprintf(fid, 'Cm = %.8f pF\n', p.Cm);
fprintf(fid, 'CmVoltageScale = %.8f\n', p.CmVoltageScale);
fprintf(fid, 'Voltage denominator Cm = %.8f pF\n', p.Cm * p.CmVoltageScale);
fprintf(fid, 'kNCX = %.8f\n', p.kNCX);
fprintf(fid, 'Mean APFI = %.8f ms\n', metrics.mean_APFI_ms);
fprintf(fid, 'SD APFI = %.8f ms\n', metrics.sd_APFI_ms);
fprintf(fid, 'CV APFI = %.8f %%\n', metrics.cv_APFI_percent);
fprintf(fid, 'Rate = %.8f bpm\n', metrics.rate_bpm);
fprintf(fid, 'APFIs analyzed = %d\n', metrics.n_APFIs);
fprintf(fid, 'Mean Casub = %.8f nM\n', metrics.mean_Casub_nM);
fprintf(fid, 'Peak Casub = %.8f nM\n', metrics.peak_Casub_nM);
fprintf(fid, 'Mean jSRCarel proxy = %.12g mM/ms\n', metrics.mean_jSRCarel_mM_per_ms);
fprintf(fid, 'Peak jSRCarel proxy = %.12g mM/ms\n', metrics.peak_jSRCarel_mM_per_ms);
fprintf(fid, 'Mean INCX = %.12g pA\n', metrics.mean_INCX_pA);
fprintf(fid, 'Peak inward INCX = %.12g pA\n', metrics.peak_inward_INCX_pA);
fprintf(fid, 'Mean common-pool INCX = %.12g pA\n', metrics.mean_commonpool_INCX_pA);
fprintf(fid, 'Mean extra stochastic INCX = %.12g pA\n', metrics.mean_extra_INCX_stochastic_pA);
fprintf(fid, 'Peak extra inward stochastic INCX = %.12g pA\n', metrics.peak_extra_inward_INCX_stochastic_pA);
fprintf(fid, 'Stochastic CRU enabled = %d\n', metrics.stochastic_CRU_enabled);
fprintf(fid, 'Stochastic CRU events analyzed = %.0f\n', metrics.stochastic_events_total);
fprintf(fid, 'Stochastic CRU events/s = %.8f\n', metrics.stochastic_events_per_second);
fprintf(fid, 'Mean stochastic active payload = %.8f RyR-weighted units\n', metrics.mean_stochastic_active_payload_RyR);
fprintf(fid, 'Mean stochastic release multiplier = %.8f\n', metrics.mean_stochastic_release_multiplier);
fprintf(fid, 'SD stochastic release multiplier = %.8f\n', metrics.sd_stochastic_release_multiplier);
fprintf(fid, 'CRUs = %d\n', metrics.CRU_total);
fprintf(fid, 'RyRs = %d\n', metrics.RyR_total);
fprintf(fid, 'Note: %s\n', metrics.note);
end

function makeCaseFigures(outDir, t, y, traces, metrics, c, analyzeAfterMs)
Vm = y(:, 15);
crossings = upwardCrossings(t, Vm, -20);
crossings = crossings(crossings > analyzeAfterMs);
apfi = diff(crossings);

fig = figure('Position', [100, 100, 1100, 750]);
subplot(3, 1, 1);
plot(t, Vm, 'k-', 'LineWidth', 0.8);
xline(analyzeAfterMs, '--', 'Analyze after');
ylabel('Vm (mV)');
title([c.label ' membrane potential']);
subplot(3, 1, 2);
plot(t, traces.Casub_nM, 'b-', 'LineWidth', 0.8);
xline(analyzeAfterMs, '--');
ylabel('Casub (nM)');
subplot(3, 1, 3);
if isempty(apfi)
    text(0.1, 0.5, 'No APFI intervals detected', 'Units', 'normalized');
else
    plot(crossings(2:end), apfi, 'o-', 'LineWidth', 0.8);
end
xlabel('Time (ms)');
ylabel('APFI (ms)');
title(sprintf('Mean %.2f ms, SD %.4f ms, CV %.4f%%', ...
    metrics.mean_APFI_ms, metrics.sd_APFI_ms, metrics.cv_APFI_percent));
saveas(fig, fullfile(outDir, 'Vm_Casub_APFI.png'));
close(fig);

fig = figure('Position', [100, 100, 1100, 700]);
mask = t >= max(analyzeAfterMs, t(end) - 5000);
subplot(2, 1, 1);
plot(t(mask), traces.jSRCarel(mask), 'Color', [0.65, 0.15, 0.15], 'LineWidth', 0.9);
hold on;
plot(t(mask), traces.jSRCarel_commonpool(mask), '--', 'Color', [0.25, 0.25, 0.25], 'LineWidth', 0.7);
ylabel('jSRCarel (mM/ms)');
legend({'used release', 'common-pool mean'}, 'Location', 'best');
title([c.label ' Ca release']);
subplot(2, 1, 2);
plot(t(mask), traces.INCX(mask), 'Color', [0.10, 0.35, 0.65], 'LineWidth', 0.9);
hold on;
plot(t(mask), traces.INCX_commonpool(mask), '--', 'Color', [0.25, 0.25, 0.25], 'LineWidth', 0.7);
plot(t(mask), traces.extra_INCX_stochastic_pA(mask), 'Color', [0.25, 0.55, 0.25], 'LineWidth', 0.7);
ylabel('INCX (pA)');
xlabel('Time (ms)');
legend({'total INCX', 'common-pool INCX', 'extra stochastic INCX'}, 'Location', 'best');
title('NCX current');
saveas(fig, fullfile(outDir, 'Ca_release_NCX_proxy_last5s.png'));
close(fig);

fig = figure('Position', [100, 100, 1100, 760]);
tiledlayout(2, 3);
nexttile;
histogram(apfi);
xlabel('APFI (ms)');
ylabel('Count');
title('APFI histogram');
nexttile;
bar([metrics.mean_APFI_ms, metrics.sd_APFI_ms, metrics.cv_APFI_percent]);
set(gca, 'XTickLabel', {'Mean APFI', 'SD APFI', 'CV %'});
title('APFI metrics');
nexttile;
bar([metrics.mean_Casub_nM, metrics.peak_Casub_nM]);
set(gca, 'XTickLabel', {'Mean Casub', 'Peak Casub'});
ylabel('nM');
nexttile;
bar([metrics.mean_jSRCarel_mM_per_ms, metrics.peak_jSRCarel_mM_per_ms]);
set(gca, 'XTickLabel', {'Mean jSRCarel', 'Peak jSRCarel'});
title('Release proxy');
nexttile;
bar([metrics.stochastic_events_per_second, metrics.mean_stochastic_active_payload_RyR]);
set(gca, 'XTickLabel', {'Events/s', 'Active payload'});
title('Stochastic CRU layer');
nexttile;
bar([metrics.mean_extra_INCX_stochastic_pA, metrics.peak_extra_inward_INCX_stochastic_pA]);
set(gca, 'XTickLabel', {'Mean extra INCX', 'Peak inward extra'});
ylabel('pA');
title('Local NCX deviation');
saveas(fig, fullfile(outDir, 'metrics_panels.png'));
close(fig);
end

function makeComparisonFigure(outputRoot, allMetrics)
fig = figure('Position', [100, 100, 1450, 760]);
tiledlayout(2, 4);
labels = cellstr(allMetrics.label);

nexttile;
bar(allMetrics.mean_APFI_ms);
set(gca, 'XTickLabel', labels, 'XTickLabelRotation', 30);
ylabel('ms');
title('Mean APFI');

nexttile;
bar(allMetrics.sd_APFI_ms);
set(gca, 'XTickLabel', labels, 'XTickLabelRotation', 30);
ylabel('ms');
title('SD APFI');

nexttile;
bar(allMetrics.cv_APFI_percent);
set(gca, 'XTickLabel', labels, 'XTickLabelRotation', 30);
ylabel('%');
title('CV APFI');

nexttile;
bar(allMetrics.peak_jSRCarel_mM_per_ms);
set(gca, 'XTickLabel', labels, 'XTickLabelRotation', 30);
title('Peak release proxy');

nexttile;
bar(abs(allMetrics.peak_inward_INCX_pA));
set(gca, 'XTickLabel', labels, 'XTickLabelRotation', 30);
ylabel('pA');
title('Peak inward INCX magnitude');

nexttile;
bar(allMetrics.Cm_voltage_pF);
set(gca, 'XTickLabel', labels, 'XTickLabelRotation', 30);
ylabel('pF');
title('Voltage denominator Cm');

nexttile;
bar(allMetrics.stochastic_events_per_second);
set(gca, 'XTickLabel', labels, 'XTickLabelRotation', 30);
ylabel('events/s');
title('Stochastic CRU events');

nexttile;
bar(allMetrics.mean_extra_INCX_stochastic_pA);
set(gca, 'XTickLabel', labels, 'XTickLabelRotation', 30);
ylabel('pA');
title('Mean extra stochastic INCX');

saveas(fig, fullfile(outputRoot, 'comparison_bars.png'));
close(fig);
end

function value = envNumber(name, defaultValue)
raw = getenv(name);
if isempty(raw)
    value = defaultValue;
    return;
end
value = str2double(raw);
if isnan(value)
    value = defaultValue;
end
end

function outputRoot = uniqueOutputRoot(baseRoot)
outputRoot = baseRoot;
suffix = 2;
while exist(outputRoot, 'dir')
    outputRoot = sprintf('%s_%02d', baseRoot, suffix);
    suffix = suffix + 1;
end
end

function value = envFlag(name, defaultValue)
raw = lower(strtrim(getenv(name)));
if isempty(raw)
    value = defaultValue;
elseif any(strcmp(raw, {'1', 'true', 'yes', 'on'}))
    value = true;
elseif any(strcmp(raw, {'0', 'false', 'no', 'off'}))
    value = false;
else
    value = defaultValue;
end
end
