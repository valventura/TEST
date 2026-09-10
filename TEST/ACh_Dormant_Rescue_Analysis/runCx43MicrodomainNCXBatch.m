% runCx43MicrodomainNCXBatch
% Tests local RyR-to-NCX microdomain coupling as an independent stochastic
% factor, separate from whole-cell kNCX scaling.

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
globalNcxScale = 1.46 / 1.02;
releaseSiteScale = envNumber('CX43_RELEASE_SITE_SCALE', 0.82);
microdomainScale = envNumber('CX43_MICRODOMAIN_NCX_SCALE', 1.4314);

durationMs = envNumber('CX43_DURATION_MS', 20000);
analyzeAfterMs = envNumber('CX43_ANALYZE_AFTER_MS', 6000);
nSeeds = envNumber('CX43_N_SEEDS', 10);
baseSeed = envNumber('CX43_STOCHASTIC_SEED', 43043);

targetEventsPerSecond = envNumber('CX43_TARGET_EVENTS_PER_SECOND', 17.35);
targetSignalMassRatio = 12671 / 8469;
targetLcrPeriodMs = mean([270, 283]);

stochasticSettings = defaultStochasticCRUSettings();
stochasticSettings.dt_ms = envNumber('CX43_STOCHASTIC_DT_MS', 5);
stochasticSettings.targetEventsPerSecond = targetEventsPerSecond;
stochasticSettings.fireRatePerCRU_Hz = envNumber('CX43_STOCHASTIC_FIRE_RATE_HZ', stochasticSettings.fireRatePerCRU_Hz);
stochasticSettings.ncxKickGain_pA_per_RyR_payload = envNumber('CX43_STOCHASTIC_NCX_KICK_GAIN', stochasticSettings.ncxKickGain_pA_per_RyR_payload);
stochasticSettings.ncxKickClip_pA = envNumber('CX43_STOCHASTIC_NCX_KICK_CLIP', stochasticSettings.ncxKickClip_pA);
stochasticSettings.releaseMix = envNumber('CX43_STOCHASTIC_RELEASE_MIX', stochasticSettings.releaseMix);
stochasticSettings.microdomainNCXRectify = envFlag('CX43_MICRODOMAIN_NCX_RECTIFY', true);

cases = struct( ...
    'id', {'R0_baseline', 'R1_Cm_only', 'R2_RyRsite_only', 'R3_microNCX_only', ...
           'R4_Cm_RyRsite', 'R5_Cm_microNCX', 'R6_RyRsite_microNCX', ...
           'R7_Cm_RyRsite_microNCX', 'R8_Cm_globalNCX_RyRsite'}, ...
    'label', {'Baseline', 'Cm only', 'RyR-site only', 'MicroNCX only', ...
              'Cm + RyR-site', 'Cm + MicroNCX', 'RyR-site + MicroNCX', ...
              'Cm + RyR-site + MicroNCX', 'Cm + global NCX + RyR-site'}, ...
    'cmOn', {false, true, false, false, true, true, false, true, true}, ...
    'siteOn', {false, false, true, false, true, false, true, true, true}, ...
    'microOn', {false, false, false, true, false, true, true, true, false}, ...
    'globalNcxOn', {false, false, false, false, false, false, false, false, true});

opts = odeset('RelTol', 1e-6, 'AbsTol', 1e-9, 'MaxStep', 2);
outputRoot = fullfile(pwd, ['Cx43_microdomain_NCX_outputs_' datestr(now, 'yyyymmdd_HHMMSS')]);
mkdir(outputRoot);

seedMetrics = table();

for caseIndex = 1:numel(cases)
    c = cases(caseIndex);
    p = baseParams;
    p.CmVoltageScale = ifelse(c.cmOn, cmScale, 1.0);
    p.kNCX = baseParams.kNCX * ifelse(c.globalNcxOn, globalNcxScale, 1.0);

    caseSettings = stochasticSettings;
    caseSettings.activeReleaseSiteScale = ifelse(c.siteOn, releaseSiteScale, 1.0);
    caseSettings.microdomainNCXScale = ifelse(c.microOn, microdomainScale, 1.0);

    fprintf('\n[%s] Drive: CmScale=%.4f globalNCX=%.4f activeSiteScale=%.4f microNCX=%.4f\n', ...
        c.id, p.CmVoltageScale, p.kNCX / baseParams.kNCX, ...
        caseSettings.activeReleaseSiteScale, caseSettings.microdomainNCXScale);

    [tDrive, yDrive] = ode15s(@(tt, yy) Maltsev2009ODE_extended(tt, yy, p), ...
        [0 durationMs], baseY0, opts);

    for seedIndex = 1:nSeeds
        caseSettings.seed = baseSeed + seedIndex - 1;
        pRun = p;
        pRun.StochasticCRU = generateStochasticCRUTrace(tDrive, yDrive, pRun, caseSettings);

        runOpts = odeset(opts, 'MaxStep', pRun.StochasticCRU.dt_ms);
        [t, y] = ode15s(@(tt, yy) Maltsev2009ODE_extended(tt, yy, pRun), ...
            pRun.StochasticCRU.time_ms, baseY0, runOpts);

        traces = calculateDerivedTraces(t, y, pRun);
        metrics = analyzeRun(t, y, traces, pRun, c, analyzeAfterMs, durationMs);
        metrics.seed_index = seedIndex;
        metrics.seed = caseSettings.seed;
        metrics.cm_on = c.cmOn;
        metrics.release_site_on = c.siteOn;
        metrics.microdomain_ncx_on = c.microOn;
        metrics.global_ncx_on = c.globalNcxOn;
        metrics.release_site_scale = caseSettings.activeReleaseSiteScale;
        metrics.microdomain_ncx_scale = caseSettings.microdomainNCXScale;
        metrics.global_ncx_scale = p.kNCX / baseParams.kNCX;
        metrics.target_events_per_second = targetEventsPerSecond;
        metrics.target_signal_mass_ratio = targetSignalMassRatio;
        metrics.target_lcr_period_ms = targetLcrPeriodMs;

        seedMetrics = [seedMetrics; struct2table(metrics, 'AsArray', true)]; %#ok<AGROW>
        fprintf('[%s] seed %d/%d: APFI SD %.3f ms, events/s %.2f, peak extra NCX %.2f pA\n', ...
            c.id, seedIndex, nSeeds, metrics.sd_APFI_ms, ...
            metrics.stochastic_events_per_second, metrics.peak_extra_inward_INCX_stochastic_pA);
    end
end

writetable(seedMetrics, fullfile(outputRoot, 'seed_metrics.csv'));
aggregateMetrics = aggregateSeedMetrics(seedMetrics);
writetable(aggregateMetrics, fullfile(outputRoot, 'aggregate_metrics.csv'));
makeComparisonFigure(outputRoot, aggregateMetrics);
writeConsensus(outputRoot, aggregateMetrics, releaseSiteScale, microdomainScale, ...
    targetEventsPerSecond, targetSignalMassRatio, targetLcrPeriodMs, nSeeds);

fprintf('\nDone. Output root:\n%s\n', outputRoot);

function out = aggregateSeedMetrics(seedMetrics)
groups = unique(seedMetrics.run_id, 'stable');
rows = struct([]);
for i = 1:numel(groups)
    runId = groups(i);
    sub = seedMetrics(seedMetrics.run_id == runId, :);
    row = struct();
    row.run_id = runId;
    row.label = sub.label(1);
    row.n_seeds = height(sub);
    row.cm_on = sub.cm_on(1);
    row.release_site_on = sub.release_site_on(1);
    row.microdomain_ncx_on = sub.microdomain_ncx_on(1);
    row.global_ncx_on = sub.global_ncx_on(1);
    row.release_site_scale = sub.release_site_scale(1);
    row.microdomain_ncx_scale = sub.microdomain_ncx_scale(1);
    row.global_ncx_scale = sub.global_ncx_scale(1);

    metrics = {'mean_APFI_ms', 'sd_APFI_ms', 'cv_APFI_percent', 'rate_bpm', ...
        'stochastic_events_per_second', 'mean_event_payload_RyR', ...
        'mean_jSRCarel_mM_per_ms', 'peak_jSRCarel_mM_per_ms', ...
        'mean_INCX_pA', 'peak_inward_INCX_pA', ...
        'mean_extra_INCX_stochastic_pA', 'peak_extra_inward_INCX_stochastic_pA', ...
        'mean_commonpool_INCX_pA'};
    for m = 1:numel(metrics)
        name = metrics{m};
        values = sub.(name);
        row.([name '_mean']) = mean(values, 'omitnan');
        row.([name '_sd']) = std(values, 'omitnan');
    end
    rows = [rows; row]; %#ok<AGROW>
end
out = struct2table(rows);

base = out(1, :);
out.sd_APFI_ratio_vs_baseline = out.sd_APFI_ms_mean ./ base.sd_APFI_ms_mean;
out.cv_APFI_ratio_vs_baseline = out.cv_APFI_percent_mean ./ base.cv_APFI_percent_mean;
out.mean_APFI_ratio_vs_baseline = out.mean_APFI_ms_mean ./ base.mean_APFI_ms_mean;
out.peak_release_ratio_vs_baseline = out.peak_jSRCarel_mM_per_ms_mean ./ base.peak_jSRCarel_mM_per_ms_mean;
out.peak_inward_INCX_ratio_vs_baseline = abs(out.peak_inward_INCX_pA_mean) ./ abs(base.peak_inward_INCX_pA_mean);
out.peak_extra_INCX_ratio_vs_baseline = abs(out.peak_extra_inward_INCX_stochastic_pA_mean) ./ ...
    max(abs(base.peak_extra_inward_INCX_stochastic_pA_mean), eps);
out.event_frequency_ratio_vs_baseline = out.stochastic_events_per_second_mean ./ base.stochastic_events_per_second_mean;
end

function metrics = analyzeRun(t, y, traces, p, c, analyzeAfterMs, durationMs)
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
st = p.StochasticCRU;
stMask = st.time_ms >= analyzeAfterMs;
analysisSeconds = max((durationMs - analyzeAfterMs) / 1000, eps);
eventCount = sum(st.events_per_step(stMask));
eventPayloadTotal = sum(st.event_payload_RyR(stMask));

metrics = struct();
metrics.run_id = string(c.id);
metrics.label = string(c.label);
metrics.duration_ms = durationMs;
metrics.analyze_after_ms = analyzeAfterMs;
metrics.Cm_pF = p.Cm;
metrics.CmVoltageScale = p.CmVoltageScale;
metrics.Cm_voltage_pF = p.Cm * p.CmVoltageScale;
metrics.kNCX = p.kNCX;
metrics.ncx_scale = p.kNCX / 187.5;
metrics.mean_APFI_ms = meanAPFI;
metrics.sd_APFI_ms = sdAPFI;
metrics.cv_APFI_percent = cvAPFI;
metrics.rate_bpm = rateBpm;
metrics.n_APFIs = numel(apfi);
metrics.mean_Casub_nM = mean(traces.Casub_nM(mask), 'omitnan');
metrics.peak_Casub_nM = max(traces.Casub_nM(mask));
metrics.mean_jSRCarel_mM_per_ms = mean(releaseFlux, 'omitnan');
metrics.peak_jSRCarel_mM_per_ms = max(releaseFlux);
metrics.integral_jSRCarel_mM = trapz(t(mask), max(releaseFlux, 0));
metrics.mean_INCX_pA = mean(incx, 'omitnan');
metrics.peak_inward_INCX_pA = min(incx);
metrics.mean_commonpool_INCX_pA = mean(traces.INCX_commonpool(mask), 'omitnan');
metrics.mean_extra_INCX_stochastic_pA = mean(extraIncx, 'omitnan');
metrics.peak_extra_inward_INCX_stochastic_pA = min(extraIncx);
metrics.CRU_total = p.CRU.totalCRUs;
metrics.active_CRU_units = st.active_CRU_units;
metrics.active_release_site_scale_actual = st.active_release_site_scale;
metrics.RyR_total = p.CRU.totalRyRs;
metrics.CRU_mean_RyR = p.CRU.averageRyRPerCRU;
metrics.stochastic_events_total = eventCount;
metrics.stochastic_events_per_second = eventCount / analysisSeconds;
metrics.stochastic_event_payload_RyR_total = eventPayloadTotal;
metrics.mean_event_payload_RyR = eventPayloadTotal / max(eventCount, 1);
metrics.mean_stochastic_active_payload_RyR = mean(st.activePayload_RyR(stMask), 'omitnan');
metrics.mean_stochastic_expected_payload_RyR = mean(st.expectedPayload_RyR(stMask), 'omitnan');
metrics.mean_stochastic_release_multiplier = mean(st.releaseMultiplier(stMask), 'omitnan');
metrics.sd_stochastic_release_multiplier = std(st.releaseMultiplier(stMask), 'omitnan');
metrics.effective_fireRatePerCRU_Hz = st.effective_fireRatePerCRU_Hz;
metrics.microdomain_NCX_scale_actual = st.microdomain_NCX_scale;
end

function traces = calculateDerivedTraces(t, y, p)
Vm = y(:, 15);
Casub = y(:, 2);
CajSR = y(:, 3);
O = y(:, 12);
RyR_PKAp = y(:, 33);
RyR_CaMKp = y(:, 42);

ksPKA = 1 + (p.RyR_phos_effect - 1) .* RyR_PKAp;
ksCaMK = 1 + (p.RyR_CaMK_effect - 1) .* RyR_CaMKp;
traces.jSRCarel_commonpool = p.ks .* ksPKA .* ksCaMK .* O .* max(CajSR - Casub, 0);
traces.INCX_commonpool = calculateINCX(Vm, Casub, p);
idx = stochasticIndex(t, p.StochasticCRU);
traces.jSRCarel = p.StochasticCRU.jSRCarel_mM_per_ms(idx);
traces.extra_INCX_stochastic_pA = p.StochasticCRU.extraINCX_pA(idx);
traces.INCX = traces.INCX_commonpool + traces.extra_INCX_stochastic_pA;
traces.Casub_nM = Casub * 1e6;
traces.Cai_nM = y(:, 1) * 1e6;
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

function crossings = upwardCrossings(t, v, threshold)
idx = find(v(1:end-1) < threshold & v(2:end) >= threshold);
crossings = zeros(numel(idx), 1);
for j = 1:numel(idx)
    k = idx(j);
    crossings(j) = t(k) + (threshold - v(k)) * (t(k + 1) - t(k)) / (v(k + 1) - v(k));
end
end

function makeComparisonFigure(outputRoot, agg)
fig = figure('Position', [100, 100, 1500, 820]);
tiledlayout(2, 4);
labels = cellstr(agg.label);

plotBarWithError(agg.mean_APFI_ms_mean, agg.mean_APFI_ms_sd, labels, 'Mean APFI', 'ms');
plotBarWithError(agg.sd_APFI_ms_mean, agg.sd_APFI_ms_sd, labels, 'SD APFI', 'ms');
plotBarWithError(agg.stochastic_events_per_second_mean, agg.stochastic_events_per_second_sd, labels, 'Events/s', 'events/s');
plotBarWithError(agg.peak_jSRCarel_mM_per_ms_mean, agg.peak_jSRCarel_mM_per_ms_sd, labels, 'Peak release proxy', 'mM/ms');
plotBarWithError(abs(agg.peak_inward_INCX_pA_mean), agg.peak_inward_INCX_pA_sd, labels, 'Peak inward total INCX', 'pA');
plotBarWithError(abs(agg.peak_extra_inward_INCX_stochastic_pA_mean), agg.peak_extra_inward_INCX_stochastic_pA_sd, labels, 'Peak inward local NCX kick', 'pA');
plotBarWithError(agg.mean_event_payload_RyR_mean, agg.mean_event_payload_RyR_sd, labels, 'Mean event payload', 'RyR-weighted');
plotBarWithError(agg.sd_APFI_ratio_vs_baseline, zeros(height(agg), 1), labels, 'SD APFI ratio vs baseline', 'ratio');

saveas(fig, fullfile(outputRoot, 'comparison_microdomain.png'));
close(fig);
end

function plotBarWithError(values, errors, labels, titleText, yText)
nexttile;
bar(values);
hold on;
errorbar(1:numel(values), values, errors, 'k.', 'LineWidth', 0.8);
set(gca, 'XTickLabel', labels, 'XTickLabelRotation', 35);
ylabel(yText);
title(titleText);
end

function writeConsensus(outputRoot, agg, releaseSiteScale, microdomainScale, targetEventsPerSecond, targetSignalMassRatio, targetLcrPeriodMs, nSeeds)
base = agg(1, :);
fid = fopen(fullfile(outputRoot, 'microdomain_phenotype_consensus.txt'), 'w');
cleanup = onCleanup(@() fclose(fid));

fprintf(fid, 'Cx43 stochastic microdomain-NCX consensus\n');
fprintf(fid, 'Generated %s\n\n', datestr(now));
fprintf(fid, 'Active release-site scale for RyR-site factor: %.3f\n', releaseSiteScale);
fprintf(fid, 'Microdomain NCX local-kick scale: %.3f\n', microdomainScale);
fprintf(fid, 'Whole-cell kNCX is unchanged except in the explicit global-NCX comparison arm.\n');
fprintf(fid, 'Seeds per condition: %d\n', nSeeds);
fprintf(fid, 'Target event frequency: %.2f events/s proxy.\n', targetEventsPerSecond);
fprintf(fid, 'Target LCR signal mass ratio: %.3f (12671 / 8469).\n', targetSignalMassRatio);
fprintf(fid, 'Target LCR period: %.1f ms, but this proxy model does not directly simulate LCR period; mean APFI is tracked as the cycle constraint.\n\n', targetLcrPeriodMs);

fprintf(fid, 'Baseline: mean APFI %.2f +/- %.2f ms, SD(APFI) %.2f +/- %.2f ms, events/s %.2f +/- %.2f, peak release %.4f +/- %.4f.\n\n', ...
    base.mean_APFI_ms_mean, base.mean_APFI_ms_sd, base.sd_APFI_ms_mean, base.sd_APFI_ms_sd, ...
    base.stochastic_events_per_second_mean, base.stochastic_events_per_second_sd, ...
    base.peak_jSRCarel_mM_per_ms_mean, base.peak_jSRCarel_mM_per_ms_sd);

bestIdx = find(agg.sd_APFI_ratio_vs_baseline == max(agg.sd_APFI_ratio_vs_baseline), 1, 'first');
best = agg(bestIdx, :);
fprintf(fid, 'Highest APFI variability condition: %s, SD ratio %.3f, peak-release ratio %.3f, event-frequency ratio %.3f, mean-APFI ratio %.3f, local-NCX-kick ratio %.3f.\n\n', ...
    best.label, best.sd_APFI_ratio_vs_baseline, best.peak_release_ratio_vs_baseline, ...
    best.event_frequency_ratio_vs_baseline, best.mean_APFI_ratio_vs_baseline, ...
    best.peak_extra_INCX_ratio_vs_baseline);

fprintf(fid, 'Condition-by-condition phenotype calls:\n');
for i = 1:height(agg)
    row = agg(i, :);
    variabilityRaised = row.sd_APFI_ratio_vs_baseline > 1.10;
    signalMassNear = row.peak_release_ratio_vs_baseline >= 1.30 && row.peak_release_ratio_vs_baseline <= 1.70;
    frequencyPreserved = row.event_frequency_ratio_vs_baseline >= 0.80 && row.event_frequency_ratio_vs_baseline <= 1.20;
    meanAPFIPreserved = row.mean_APFI_ratio_vs_baseline >= 0.90 && row.mean_APFI_ratio_vs_baseline <= 1.10;
    fprintf(fid, '- %s: SD ratio %.3f (%s), release ratio %.3f (%s), event frequency ratio %.3f (%s), mean APFI ratio %.3f (%s), local-NCX-kick ratio %.3f.\n', ...
        row.label, row.sd_APFI_ratio_vs_baseline, yesno(variabilityRaised), ...
        row.peak_release_ratio_vs_baseline, yesno(signalMassNear), ...
        row.event_frequency_ratio_vs_baseline, yesno(frequencyPreserved), ...
        row.mean_APFI_ratio_vs_baseline, yesno(meanAPFIPreserved), ...
        row.peak_extra_INCX_ratio_vs_baseline);
end

fullIdx = find(agg.run_id == "R7_Cm_RyRsite_microNCX", 1);
full = agg(fullIdx, :);
fprintf(fid, '\nConsensus on microdomain phenotype:\n');
fullMeanAPFIPreserved = full.mean_APFI_ratio_vs_baseline >= 0.90 && full.mean_APFI_ratio_vs_baseline <= 1.10;
if full.sd_APFI_ratio_vs_baseline > 1.10 && full.peak_release_ratio_vs_baseline >= 1.30 && full.event_frequency_ratio_vs_baseline >= 0.80 && full.event_frequency_ratio_vs_baseline <= 1.20 && fullMeanAPFIPreserved
    fprintf(fid, 'The Cm + RyR-site + microdomain-NCX condition satisfies the main proxy phenotype: variability increases, release/coupling is amplified, event frequency is approximately preserved, and mean APFI remains near baseline.\n');
else
    fprintf(fid, 'The Cm + RyR-site + microdomain-NCX condition still does not satisfy all constraints simultaneously. Current model consensus: this microdomain proxy is not sufficient at the tested coupling gain.\n');
end
end

function s = yesno(tf)
if tf
    s = 'passes';
else
    s = 'fails';
end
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

function value = ifelse(condition, trueValue, falseValue)
if condition
    value = trueValue;
else
    value = falseValue;
end
end
