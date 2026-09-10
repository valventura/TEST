% runCx43MicrodomainNCXSweep
% Focused gain/cap sweep for the Cx43- microdomain-NCX hypothesis.
%
% The measured-ratio factorial tests whether the paper-scale local NCX
% enrichment is sufficient. This sweep asks the follow-up question: can a
% stronger or less clipped local RyR-to-NCX kick produce the phenotype while
% whole-cell kNCX remains unchanged?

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
releaseSiteScale = envNumber('CX43_RELEASE_SITE_SCALE', 0.82);
microdomainScales = envVector('CX43_MICRODOMAIN_SWEEP_SCALES', [1.4314, 2, 3, 4, 6]);
kickClips = envVector('CX43_MICRODOMAIN_SWEEP_CLIPS', [12, 24, 48]);
eventPayloadScales = envVector('CX43_MICRODOMAIN_EVENT_PAYLOAD_SCALES', 1.0);
releaseFluxScales = envVector('CX43_MICRODOMAIN_RELEASE_FLUX_SCALES', 1.0);

durationMs = envNumber('CX43_DURATION_MS', 20000);
analyzeAfterMs = envNumber('CX43_ANALYZE_AFTER_MS', 6000);
nSeeds = envNumber('CX43_N_SEEDS', 10);
baseSeed = envNumber('CX43_STOCHASTIC_SEED', 53043);

targetEventsPerSecond = envNumber('CX43_TARGET_EVENTS_PER_SECOND', 17.35);
targetSignalMassRatio = 12671 / 8469;
targetLcrPeriodMs = mean([270, 283]);

stochasticSettings = defaultStochasticCRUSettings();
stochasticSettings.dt_ms = envNumber('CX43_STOCHASTIC_DT_MS', 5);
stochasticSettings.targetEventsPerSecond = targetEventsPerSecond;
stochasticSettings.fireRatePerCRU_Hz = envNumber('CX43_STOCHASTIC_FIRE_RATE_HZ', stochasticSettings.fireRatePerCRU_Hz);
stochasticSettings.ncxKickGain_pA_per_RyR_payload = envNumber('CX43_STOCHASTIC_NCX_KICK_GAIN', stochasticSettings.ncxKickGain_pA_per_RyR_payload);
stochasticSettings.releaseMix = envNumber('CX43_STOCHASTIC_RELEASE_MIX', stochasticSettings.releaseMix);
stochasticSettings.microdomainNCXRectify = envFlag('CX43_MICRODOMAIN_NCX_RECTIFY', true);

opts = odeset('RelTol', 1e-6, 'AbsTol', 1e-9, 'MaxStep', 2);
outputRoot = fullfile(pwd, ['Cx43_microdomain_NCX_sweep_outputs_' datestr(now, 'yyyymmdd_HHMMSS')]);
mkdir(outputRoot);

fprintf('Computing deterministic baseline drive...\n');
pBase = baseParams;
pBase.CmVoltageScale = 1.0;
[tDriveBase, yDriveBase] = ode15s(@(tt, yy) Maltsev2009ODE_extended(tt, yy, pBase), ...
    [0 durationMs], baseY0, opts);

fprintf('Computing deterministic Cx43- microdomain drive with Cm scaled and global kNCX unchanged...\n');
pFull = baseParams;
pFull.CmVoltageScale = cmScale;
pFull.kNCX = baseParams.kNCX;
[tDriveFull, yDriveFull] = ode15s(@(tt, yy) Maltsev2009ODE_extended(tt, yy, pFull), ...
    [0 durationMs], baseY0, opts);

seedMetrics = table();

baselineSettings = stochasticSettings;
baselineSettings.activeReleaseSiteScale = 1.0;
baselineSettings.microdomainNCXScale = 1.0;
baselineSettings.ncxKickClip_pA = min(kickClips);
baselineSettings.microdomainEventPayloadScale = 1.0;
baselineSettings.microdomainReleaseFluxScale = 1.0;
baselineCase = makeCase('R0_baseline', 'Baseline', false, false, false, false, ...
    1.0, 1.0, baselineSettings.ncxKickClip_pA, 1.0, 1.0);
seedMetrics = [seedMetrics; runCondition(pBase, baseY0, tDriveBase, yDriveBase, opts, ...
    baselineSettings, baselineCase, analyzeAfterMs, durationMs, nSeeds, baseSeed)]; %#ok<AGROW>

caseIndex = 0;
for clipIndex = 1:numel(kickClips)
    for scaleIndex = 1:numel(microdomainScales)
        for payloadIndex = 1:numel(eventPayloadScales)
            for releaseIndex = 1:numel(releaseFluxScales)
                caseIndex = caseIndex + 1;
                scale = microdomainScales(scaleIndex);
                clip = kickClips(clipIndex);
                payloadScale = eventPayloadScales(payloadIndex);
                releaseScale = releaseFluxScales(releaseIndex);

                caseSettings = stochasticSettings;
                caseSettings.activeReleaseSiteScale = releaseSiteScale;
                caseSettings.microdomainNCXScale = scale;
                caseSettings.ncxKickClip_pA = clip;
                caseSettings.microdomainEventPayloadScale = payloadScale;
                caseSettings.microdomainReleaseFluxScale = releaseScale;

                condition = makeCase( ...
                    ['S' num2str(caseIndex, '%02d') '_micro_' numberToken(scale) ...
                    '_clip_' numberToken(clip) '_payload_' numberToken(payloadScale) ...
                    '_release_' numberToken(releaseScale)], ...
                    ['Full microNCX ' num2str(scale, '%.4g') ', clip ' num2str(clip, '%.4g') ...
                    ' pA, payload ' num2str(payloadScale, '%.4g') ', release ' num2str(releaseScale, '%.4g')], ...
                    true, true, true, false, releaseSiteScale, scale, clip, payloadScale, releaseScale);

                seedMetrics = [seedMetrics; runCondition(pFull, baseY0, tDriveFull, yDriveFull, opts, ...
                    caseSettings, condition, analyzeAfterMs, durationMs, nSeeds, baseSeed)]; %#ok<AGROW>
            end
        end
    end
end

writetable(seedMetrics, fullfile(outputRoot, 'seed_metrics.csv'));
aggregateMetrics = aggregateSeedMetrics(seedMetrics);
writetable(aggregateMetrics, fullfile(outputRoot, 'aggregate_metrics.csv'));
makeSweepFigure(outputRoot, aggregateMetrics);
writeSweepConsensus(outputRoot, aggregateMetrics, releaseSiteScale, microdomainScales, kickClips, ...
    eventPayloadScales, releaseFluxScales, targetEventsPerSecond, targetSignalMassRatio, targetLcrPeriodMs, nSeeds);

fprintf('\nDone. Output root:\n%s\n', outputRoot);

function condition = makeCase(id, label, cmOn, siteOn, microOn, globalNcxOn, releaseSiteScale, microdomainScale, kickClip, eventPayloadScale, releaseFluxScale)
condition = struct();
condition.id = id;
condition.label = label;
condition.cmOn = cmOn;
condition.siteOn = siteOn;
condition.microOn = microOn;
condition.globalNcxOn = globalNcxOn;
condition.releaseSiteScale = releaseSiteScale;
condition.microdomainScale = microdomainScale;
condition.kickClip = kickClip;
condition.eventPayloadScale = eventPayloadScale;
condition.releaseFluxScale = releaseFluxScale;
end

function metricsTable = runCondition(p, baseY0, tDrive, yDrive, opts, settings, condition, analyzeAfterMs, durationMs, nSeeds, baseSeed)
fprintf('\n[%s] CmScale=%.4f globalNCX=%.4f activeSiteScale=%.4f microNCX=%.4f clip=%.2f pA payloadScale=%.3f releaseScale=%.3f\n', ...
    condition.id, p.CmVoltageScale, p.kNCX / 187.5, settings.activeReleaseSiteScale, ...
    settings.microdomainNCXScale, settings.ncxKickClip_pA, ...
    settings.microdomainEventPayloadScale, settings.microdomainReleaseFluxScale);

metricsTable = table();
for seedIndex = 1:nSeeds
    settings.seed = baseSeed + seedIndex - 1;
    pRun = p;
    pRun.StochasticCRU = generateStochasticCRUTrace(tDrive, yDrive, pRun, settings);

    runOpts = odeset(opts, 'MaxStep', pRun.StochasticCRU.dt_ms);
    [t, y] = ode15s(@(tt, yy) Maltsev2009ODE_extended(tt, yy, pRun), ...
        pRun.StochasticCRU.time_ms, baseY0, runOpts);

    traces = calculateDerivedTraces(t, y, pRun);
    metrics = analyzeRun(t, y, traces, pRun, condition, analyzeAfterMs, durationMs);
    metrics.seed_index = seedIndex;
    metrics.seed = settings.seed;
    metrics.cm_on = condition.cmOn;
    metrics.release_site_on = condition.siteOn;
    metrics.microdomain_ncx_on = condition.microOn;
    metrics.global_ncx_on = condition.globalNcxOn;
    metrics.release_site_scale = settings.activeReleaseSiteScale;
    metrics.microdomain_ncx_scale = settings.microdomainNCXScale;
    metrics.ncx_kick_clip_pA = settings.ncxKickClip_pA;
    metrics.microdomain_event_payload_scale = settings.microdomainEventPayloadScale;
    metrics.microdomain_release_flux_scale = settings.microdomainReleaseFluxScale;

    metricsTable = [metricsTable; struct2table(metrics, 'AsArray', true)]; %#ok<AGROW>
    fprintf('[%s] seed %d/%d: APFI SD %.3f ms, events/s %.2f, peak release %.4f, peak extra NCX %.2f pA\n', ...
        condition.id, seedIndex, nSeeds, metrics.sd_APFI_ms, ...
        metrics.stochastic_events_per_second, metrics.peak_jSRCarel_mM_per_ms, ...
        metrics.peak_extra_inward_INCX_stochastic_pA);
end
end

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
    row.ncx_kick_clip_pA = sub.ncx_kick_clip_pA(1);
    row.microdomain_event_payload_scale = sub.microdomain_event_payload_scale(1);
    row.microdomain_release_flux_scale = sub.microdomain_release_flux_scale(1);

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

function metrics = analyzeRun(t, y, traces, p, condition, analyzeAfterMs, durationMs)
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
metrics.run_id = string(condition.id);
metrics.label = string(condition.label);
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
metrics.microdomain_event_payload_scale_actual = st.microdomain_event_payload_scale;
metrics.microdomain_release_flux_scale_actual = st.microdomain_release_flux_scale;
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

function makeSweepFigure(outputRoot, agg)
fig = figure('Position', [100, 100, 1300, 800]);
tiledlayout(2, 2);
sweep = agg(agg.run_id ~= "R0_baseline", :);
plotSweepPanel(sweep, 'sd_APFI_ratio_vs_baseline', 'SD APFI ratio', 'ratio');
plotSweepPanel(sweep, 'peak_release_ratio_vs_baseline', 'Peak release ratio', 'ratio');
plotSweepPanel(sweep, 'event_frequency_ratio_vs_baseline', 'Event frequency ratio', 'ratio');
plotSweepPanel(sweep, 'mean_APFI_ratio_vs_baseline', 'Mean APFI ratio', 'ratio');
saveas(fig, fullfile(outputRoot, 'microdomain_sweep_summary.png'));
close(fig);
end

function plotSweepPanel(sweep, fieldName, titleText, yText)
nexttile;
clips = unique(sweep.ncx_kick_clip_pA, 'stable');
hold on;
for i = 1:numel(clips)
    sub = sweep(sweep.ncx_kick_clip_pA == clips(i), :);
    plot(sub.microdomain_ncx_scale, sub.(fieldName), '-o', 'LineWidth', 1.1, ...
        'DisplayName', ['clip ' num2str(clips(i), '%.4g') ' pA']);
end
yline(1.0, ':');
if strcmp(fieldName, 'sd_APFI_ratio_vs_baseline')
    yline(1.10, '--');
elseif strcmp(fieldName, 'peak_release_ratio_vs_baseline')
    yline(1.30, '--');
    yline(1.70, '--');
elseif strcmp(fieldName, 'event_frequency_ratio_vs_baseline') || strcmp(fieldName, 'mean_APFI_ratio_vs_baseline')
    yline(0.80, '--');
    yline(1.20, '--');
end
xlabel('microdomain NCX scale');
ylabel(yText);
title(titleText);
legend('Location', 'best');
end

function writeSweepConsensus(outputRoot, agg, releaseSiteScale, microdomainScales, kickClips, eventPayloadScales, releaseFluxScales, targetEventsPerSecond, targetSignalMassRatio, targetLcrPeriodMs, nSeeds)
base = agg(1, :);
sweep = agg(agg.run_id ~= "R0_baseline", :);

variabilityRaised = sweep.sd_APFI_ratio_vs_baseline > 1.10;
signalMassNear = sweep.peak_release_ratio_vs_baseline >= 1.30 & sweep.peak_release_ratio_vs_baseline <= 1.70;
frequencyPreserved = sweep.event_frequency_ratio_vs_baseline >= 0.80 & sweep.event_frequency_ratio_vs_baseline <= 1.20;
meanAPFIPreserved = sweep.mean_APFI_ratio_vs_baseline >= 0.90 & sweep.mean_APFI_ratio_vs_baseline <= 1.10;
passes = variabilityRaised & signalMassNear & frequencyPreserved & meanAPFIPreserved;
score = double(variabilityRaised) + double(signalMassNear) + double(frequencyPreserved) + double(meanAPFIPreserved);

[~, bestVarIdx] = max(sweep.sd_APFI_ratio_vs_baseline);
[~, bestScoreIdx] = max(score + 0.001 * sweep.sd_APFI_ratio_vs_baseline);

fid = fopen(fullfile(outputRoot, 'microdomain_sweep_consensus.txt'), 'w');
cleanup = onCleanup(@() fclose(fid));

fprintf(fid, 'Cx43 stochastic microdomain-NCX gain/cap sweep consensus\n');
fprintf(fid, 'Generated %s\n\n', datestr(now));
fprintf(fid, 'Full phenotype arm only: Cm scale %.4f, active release-site scale %.3f, whole-cell kNCX unchanged.\n', 50.08 / 61.43, releaseSiteScale);
fprintf(fid, 'Microdomain scales tested: %s\n', numberList(microdomainScales));
fprintf(fid, 'Local NCX kick clips tested: %s pA\n', numberList(kickClips));
fprintf(fid, 'Event-payload scales tested: %s\n', numberList(eventPayloadScales));
fprintf(fid, 'Release-flux scales tested: %s\n', numberList(releaseFluxScales));
fprintf(fid, 'Seeds per condition: %d\n', nSeeds);
fprintf(fid, 'Target event frequency: %.2f events/s proxy.\n', targetEventsPerSecond);
fprintf(fid, 'Target LCR signal mass ratio: %.3f (12671 / 8469).\n', targetSignalMassRatio);
fprintf(fid, 'Target LCR period: %.1f ms; this proxy tracks mean APFI as the cycle constraint.\n\n', targetLcrPeriodMs);

fprintf(fid, 'Baseline: mean APFI %.2f +/- %.2f ms, SD(APFI) %.2f +/- %.2f ms, events/s %.2f +/- %.2f, peak release %.4f +/- %.4f.\n\n', ...
    base.mean_APFI_ms_mean, base.mean_APFI_ms_sd, base.sd_APFI_ms_mean, base.sd_APFI_ms_sd, ...
    base.stochastic_events_per_second_mean, base.stochastic_events_per_second_sd, ...
    base.peak_jSRCarel_mM_per_ms_mean, base.peak_jSRCarel_mM_per_ms_sd);

bestVar = sweep(bestVarIdx, :);
fprintf(fid, 'Highest APFI variability condition: %s, SD ratio %.3f, release ratio %.3f, event-frequency ratio %.3f, mean-APFI ratio %.3f, local-NCX-kick ratio %.3f.\n', ...
    char(bestVar.label), bestVar.sd_APFI_ratio_vs_baseline, bestVar.peak_release_ratio_vs_baseline, ...
    bestVar.event_frequency_ratio_vs_baseline, bestVar.mean_APFI_ratio_vs_baseline, ...
    bestVar.peak_extra_INCX_ratio_vs_baseline);

bestScore = sweep(bestScoreIdx, :);
fprintf(fid, 'Best constraint score condition: %s, passed %d/4 constraints, SD ratio %.3f, release ratio %.3f, event-frequency ratio %.3f, mean-APFI ratio %.3f.\n\n', ...
    char(bestScore.label), score(bestScoreIdx), bestScore.sd_APFI_ratio_vs_baseline, ...
    bestScore.peak_release_ratio_vs_baseline, bestScore.event_frequency_ratio_vs_baseline, ...
    bestScore.mean_APFI_ratio_vs_baseline);

fprintf(fid, 'Condition-by-condition phenotype calls:\n');
for i = 1:height(sweep)
    row = sweep(i, :);
    fprintf(fid, '- %s: SD ratio %.3f (%s), release ratio %.3f (%s), event frequency ratio %.3f (%s), mean APFI ratio %.3f (%s), peak local-NCX-kick %.2f pA.\n', ...
        char(row.label), row.sd_APFI_ratio_vs_baseline, yesno(variabilityRaised(i)), ...
        row.peak_release_ratio_vs_baseline, yesno(signalMassNear(i)), ...
        row.event_frequency_ratio_vs_baseline, yesno(frequencyPreserved(i)), ...
        row.mean_APFI_ratio_vs_baseline, yesno(meanAPFIPreserved(i)), ...
        row.peak_extra_inward_INCX_stochastic_pA_mean);
end

fprintf(fid, '\nConsensus on stronger microdomain coupling:\n');
if any(passes)
    passRows = sweep(passes, :);
    [~, chosenIdx] = min(passRows.microdomain_ncx_scale + ...
        0.001 * passRows.ncx_kick_clip_pA + ...
        0.0001 * passRows.microdomain_event_payload_scale + ...
        0.00001 * passRows.microdomain_release_flux_scale);
    chosen = passRows(chosenIdx, :);
    fprintf(fid, 'At least one stronger local-coupling condition satisfies the full proxy phenotype. The lowest-scale passing condition was %s: SD ratio %.3f, release ratio %.3f, event-frequency ratio %.3f, mean-APFI ratio %.3f.\n', ...
        char(chosen.label), chosen.sd_APFI_ratio_vs_baseline, chosen.peak_release_ratio_vs_baseline, ...
        chosen.event_frequency_ratio_vs_baseline, chosen.mean_APFI_ratio_vs_baseline);
    fprintf(fid, 'Interpretation: the model supports the microdomain theory only if local RyR-to-NCX coupling is stronger or less clipped than the measured-density scaling alone.\n');
else
    fprintf(fid, 'No tested stronger local-coupling condition satisfied all four constraints simultaneously. Model consensus: within this grouped-CRU proxy, local microdomain NCX coupling alone is still insufficient up to microdomain scale %.3f and kick clip %.1f pA.\n', ...
        max(microdomainScales), max(kickClips));
    fprintf(fid, 'Interpretation: the missing phenotype likely requires an additional mechanism beyond a scaled local inward NCX kick, such as altered Ca diffusion geometry, RyR open-probability kinetics, SR load regulation, or spatial clustering of release sites near NCX.\n');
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

function values = envVector(name, defaultValues)
raw = strtrim(getenv(name));
if isempty(raw)
    values = defaultValues;
    return;
end
tokens = regexp(raw, '[,;\s]+', 'split');
values = [];
for i = 1:numel(tokens)
    if isempty(tokens{i})
        continue;
    end
    value = str2double(tokens{i});
    if ~isnan(value)
        values(end + 1) = value; %#ok<AGROW>
    end
end
if isempty(values)
    values = defaultValues;
end
end

function token = numberToken(value)
token = strrep(num2str(value, '%.4g'), '.', 'p');
token = strrep(token, '-', 'm');
end

function text = numberList(values)
parts = cell(1, numel(values));
for i = 1:numel(values)
    parts{i} = num2str(values(i), '%.4g');
end
text = strjoin(parts, ', ');
end
