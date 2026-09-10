% runCx43MicrodomainGainThresholdSweep
%
% Dongmei-focused microdomain NCX gain threshold sweep.
%
% This script keeps whole-cell kNCX unchanged and sweeps only the local
% RyR-to-NCX microdomain coupling gain. It writes all outputs under this
% analysis folder by default.

clear; clc;
set(0, 'DefaultFigureVisible', 'off');

scriptRoot = fileparts(mfilename('fullpath'));
analysisRoot = getenv('CX43_ANALYSIS_ROOT');
if isempty(analysisRoot)
    analysisRoot = scriptRoot;
end
if ~exist(analysisRoot, 'dir')
    error('Analysis root not found: %s', analysisRoot);
end
addpath(analysisRoot);

outputBase = getenv('CX43_DONGMEI_OUTPUT_BASE');
if isempty(outputBase)
    outputBase = scriptRoot;
end
specialName = getenv('CX43_SWEEP_SPECIAL_NAME');
if isempty(specialName)
    specialName = ['DONGMEI_Cx43_microdomain_gain_threshold_sweep_' ...
        datestr(now, 'yyyymmdd_HHMMSS')];
end
outputRoot = fullfile(outputBase, specialName);
mkdir(outputRoot);

fprintf('Loading baseline parameters from runMaltsev_extended.m...\n');
previousSetupOnlyFlag = getenv('MALTSEV_SETUP_ONLY');
setenv('MALTSEV_SETUP_ONLY', '1');
runMaltsev_extended;
setenv('MALTSEV_SETUP_ONLY', previousSetupOnlyFlag);
close all;

baseParams = params;
baseY0 = y0;

cmScale = 50.08 / 61.43;
microdomainScales = envVector('CX43_MICRODOMAIN_GAIN_SWEEP', ...
    [1.0, 1.15, 1.30, 1.4314, 1.60, 1.80, 2.00, 2.50, 3.00]);
kickClip = envNumber('CX43_MICRODOMAIN_KICK_CLIP_PA', 12);

durationMs = envNumber('CX43_DURATION_MS', 20000);
analyzeAfterMs = envNumber('CX43_ANALYZE_AFTER_MS', 6000);
nSeeds = envNumber('CX43_N_SEEDS', 10);
baseSeed = envNumber('CX43_STOCHASTIC_SEED', 83043);

targetEventsPerSecond = envNumber('CX43_TARGET_EVENTS_PER_SECOND', 17.35);
targets = experimentalTargetBands();

stochasticSettings = defaultStochasticCRUSettings();
stochasticSettings.dt_ms = envNumber('CX43_STOCHASTIC_DT_MS', 5);
stochasticSettings.targetEventsPerSecond = targetEventsPerSecond;
stochasticSettings.fireRatePerCRU_Hz = envNumber( ...
    'CX43_STOCHASTIC_FIRE_RATE_HZ', stochasticSettings.fireRatePerCRU_Hz);
stochasticSettings.ncxKickGain_pA_per_RyR_payload = envNumber( ...
    'CX43_STOCHASTIC_NCX_KICK_GAIN', ...
    stochasticSettings.ncxKickGain_pA_per_RyR_payload);
stochasticSettings.releaseMix = envNumber( ...
    'CX43_STOCHASTIC_RELEASE_MIX', stochasticSettings.releaseMix);
stochasticSettings.microdomainNCXRectify = envFlag( ...
    'CX43_MICRODOMAIN_NCX_RECTIFY', true);

profiles = makeProfiles();
opts = odeset('RelTol', 1e-6, 'AbsTol', 1e-9, 'MaxStep', 2);

writeRunConfig(outputRoot, analysisRoot, microdomainScales, profiles, ...
    kickClip, durationMs, analyzeAfterMs, nSeeds, baseSeed, ...
    targetEventsPerSecond, targets);
writeTargetBands(outputRoot, targets);

fprintf('Computing deterministic baseline drive...\n');
pBase = baseParams;
pBase.CmVoltageScale = 1.0;
[tDriveBase, yDriveBase] = ode15s(@(tt, yy) Maltsev2009ODE_extended(tt, yy, pBase), ...
    [0 durationMs], baseY0, opts);

fprintf('Computing deterministic Cx43-minus drive with Cm scaled and whole-cell kNCX unchanged...\n');
pCx43Minus = baseParams;
pCx43Minus.CmVoltageScale = cmScale;
pCx43Minus.kNCX = baseParams.kNCX;
[tDriveMinus, yDriveMinus] = ode15s(@(tt, yy) Maltsev2009ODE_extended(tt, yy, pCx43Minus), ...
    [0 durationMs], baseY0, opts);

seedMetrics = table();

baselineSettings = stochasticSettings;
baselineSettings.activeReleaseSiteScale = 1.0;
baselineSettings.microdomainNCXScale = 1.0;
baselineSettings.ncxKickClip_pA = kickClip;
baselineSettings.microdomainEventPayloadScale = 1.0;
baselineSettings.microdomainReleaseFluxScale = 1.0;
baselineCondition = makeCase('R0_baseline', 'Baseline reference', ...
    'baseline', 'Baseline reference', false, 1.0, 1.0, 1.0, 1.0, kickClip);
seedMetrics = [seedMetrics; runCondition(pBase, baseY0, tDriveBase, yDriveBase, opts, ...
    baselineSettings, baselineCondition, analyzeAfterMs, durationMs, nSeeds, baseSeed)]; %#ok<AGROW>

caseIndex = 0;
for profileIndex = 1:numel(profiles)
    profile = profiles(profileIndex);
    for scaleIndex = 1:numel(microdomainScales)
        caseIndex = caseIndex + 1;
        scale = microdomainScales(scaleIndex);

        caseSettings = stochasticSettings;
        caseSettings.activeReleaseSiteScale = profile.releaseSiteScale;
        caseSettings.microdomainNCXScale = scale;
        caseSettings.ncxKickClip_pA = kickClip;
        caseSettings.microdomainEventPayloadScale = profile.eventPayloadScale;
        caseSettings.microdomainReleaseFluxScale = profile.releaseFluxScale;

        condition = makeCase( ...
            ['S' num2str(caseIndex, '%02d') '_' profile.id '_gain_' numberToken(scale)], ...
            [profile.label ', gain ' num2str(scale, '%.4g') 'x'], ...
            profile.id, profile.label, true, profile.releaseSiteScale, ...
            scale, profile.eventPayloadScale, profile.releaseFluxScale, kickClip);

        seedMetrics = [seedMetrics; runCondition(pCx43Minus, baseY0, tDriveMinus, yDriveMinus, opts, ...
            caseSettings, condition, analyzeAfterMs, durationMs, nSeeds, baseSeed)]; %#ok<AGROW>
    end
end

writetable(seedMetrics, fullfile(outputRoot, 'seed_metrics.csv'));

aggregateMetrics = aggregateSeedMetrics(seedMetrics);
aggregateMetrics = addTargetCalls(aggregateMetrics, targets);
writetable(aggregateMetrics, fullfile(outputRoot, 'aggregate_metrics.csv'));

profileCrossings = computeProfileCrossings(aggregateMetrics, targets);
writetable(profileCrossings, fullfile(outputRoot, 'profile_crossings.csv'));

makeThresholdFigure(outputRoot, aggregateMetrics, profileCrossings, targets);
writeSummary(outputRoot, aggregateMetrics, profileCrossings, targets, ...
    microdomainScales, profiles, kickClip, nSeeds, durationMs, analyzeAfterMs);
writeImplementationVerificationReport(outputRoot, aggregateMetrics, profileCrossings, targets);

fprintf('\nDone. Output root:\n%s\n', outputRoot);

function profiles = makeProfiles()
profiles = struct( ...
    'id', {'P1_mild_cluster', 'P2_mass_matched', 'P3_strong_cluster'}, ...
    'label', {'mild site/payload clustering', ...
              'mass-matched clustering', ...
              'stronger clustering'}, ...
    'releaseSiteScale', {0.85, 0.82, 0.80}, ...
    'eventPayloadScale', {1.25, 1.50, 1.75}, ...
    'releaseFluxScale', {1.15, 1.30, 1.30});
end

function targets = experimentalTargetBands()
targets = struct();

targets.meanAPFI = ratioBand(1.0, ratioSE(337.6, 12.0, 323.3, 8.0), ...
    'Mean APFI preserved; band centered at 1.0 using Fig. 5B propagated SE.');
targets.meanAPFI.observedRatio = 337.6 / 323.3;
targets.meanAPFI.source = 'Fig. 5B / context: 337.6 +/- 12.0 ms vs 323.3 +/- 8.0 ms.';

targets.sdAPFI = ratioBand(19.478 / 11.102, ...
    ratioSE(19.478, 10.260 / sqrt(6), 11.102, 1.920 / sqrt(11)), ...
    'Basal SD(APFI) ratio from Supplementary Table S4, mean +/- propagated SE.');
targets.sdAPFI.source = ['Table S4: SD(APFI) 19.478 +/- 10.260 SD, n=6 vs ' ...
    '11.102 +/- 1.920 SD, n=11.'];

targets.releaseSignal = ratioBand(12671.2 / 8468.7, ...
    ratioSE(12671.2, 1011.8, 8468.7, 548.3), ...
    'Individual LCR signal-mass ratio from Supplementary Table S1, mean +/- propagated SE.');
targets.releaseSignal.source = 'Table S1: individual LCR signal mass 12671.2 +/- 1011.8 SE vs 8468.7 +/- 548.3 SE.';

freqObserved = 17.366 / 17.317;
targets.eventFrequency = ratioBand(1.0, ratioSE(17.366, 1.223, 17.317, 1.239), ...
    'LCR occurrence preserved; band centered at 1.0 using Table S1 propagated SE.');
targets.eventFrequency.observedRatio = freqObserved;
targets.eventFrequency.source = 'Table S1: LCR frequency 17.366 +/- 1.223 vs 17.317 +/- 1.239 Hz/100um.';
end

function band = ratioBand(center, halfWidth, note)
band = struct();
band.center = center;
band.halfWidth = halfWidth;
band.low = center - halfWidth;
band.high = center + halfWidth;
band.note = note;
end

function se = ratioSE(numMean, numSE, denMean, denSE)
ratio = numMean / denMean;
se = ratio * sqrt((numSE / numMean)^2 + (denSE / denMean)^2);
end

function condition = makeCase(id, label, profileId, profileLabel, cmOn, releaseSiteScale, ...
    microdomainScale, eventPayloadScale, releaseFluxScale, kickClip)
condition = struct();
condition.id = id;
condition.label = label;
condition.profileId = profileId;
condition.profileLabel = profileLabel;
condition.cmOn = cmOn;
condition.releaseSiteScale = releaseSiteScale;
condition.microdomainScale = microdomainScale;
condition.eventPayloadScale = eventPayloadScale;
condition.releaseFluxScale = releaseFluxScale;
condition.kickClip = kickClip;
end

function metricsTable = runCondition(p, baseY0, tDrive, yDrive, opts, settings, ...
    condition, analyzeAfterMs, durationMs, nSeeds, baseSeed)
fprintf('\n[%s] CmScale=%.4f activeSiteScale=%.3f microNCX=%.4f clip=%.1f pA payload=%.3f release=%.3f\n', ...
    condition.id, p.CmVoltageScale, settings.activeReleaseSiteScale, ...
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
    metrics.release_site_scale = settings.activeReleaseSiteScale;
    metrics.microdomain_ncx_scale = settings.microdomainNCXScale;
    metrics.ncx_kick_clip_pA = settings.ncxKickClip_pA;
    metrics.microdomain_event_payload_scale = settings.microdomainEventPayloadScale;
    metrics.microdomain_release_flux_scale = settings.microdomainReleaseFluxScale;

    metricsTable = [metricsTable; struct2table(metrics, 'AsArray', true)]; %#ok<AGROW>
    fprintf('[%s] seed %d/%d: mean APFI %.2f ms, SD %.2f ms, events/s %.2f, peak release %.4f, peak extra NCX %.2f pA\n', ...
        condition.id, seedIndex, nSeeds, metrics.mean_APFI_ms, ...
        metrics.sd_APFI_ms, metrics.stochastic_events_per_second, ...
        metrics.peak_jSRCarel_mM_per_ms, metrics.peak_extra_inward_INCX_stochastic_pA);
end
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
metrics.profile_id = string(condition.profileId);
metrics.profile_label = string(condition.profileLabel);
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

function out = aggregateSeedMetrics(seedMetrics)
groups = unique(seedMetrics.run_id, 'stable');
rows = struct([]);
for i = 1:numel(groups)
    runId = groups(i);
    sub = seedMetrics(seedMetrics.run_id == runId, :);
    row = struct();
    row.run_id = runId;
    row.label = sub.label(1);
    row.profile_id = sub.profile_id(1);
    row.profile_label = sub.profile_label(1);
    row.n_seeds = height(sub);
    row.cm_on = sub.cm_on(1);
    row.release_site_scale = sub.release_site_scale(1);
    row.microdomain_ncx_scale = sub.microdomain_ncx_scale(1);
    row.ncx_kick_clip_pA = sub.ncx_kick_clip_pA(1);
    row.microdomain_event_payload_scale = sub.microdomain_event_payload_scale(1);
    row.microdomain_release_flux_scale = sub.microdomain_release_flux_scale(1);

    metrics = {'mean_APFI_ms', 'sd_APFI_ms', 'cv_APFI_percent', 'rate_bpm', ...
        'stochastic_events_per_second', 'mean_event_payload_RyR', ...
        'mean_jSRCarel_mM_per_ms', 'peak_jSRCarel_mM_per_ms', ...
        'integral_jSRCarel_mM', 'mean_INCX_pA', 'peak_inward_INCX_pA', ...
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
out.release_signal_mass_ratio_vs_baseline = out.peak_jSRCarel_mM_per_ms_mean ./ ...
    base.peak_jSRCarel_mM_per_ms_mean;
out.release_integral_ratio_vs_baseline = out.integral_jSRCarel_mM_mean ./ ...
    base.integral_jSRCarel_mM_mean;
out.mean_event_payload_ratio_vs_baseline = out.mean_event_payload_RyR_mean ./ ...
    base.mean_event_payload_RyR_mean;
out.peak_inward_INCX_ratio_vs_baseline = abs(out.peak_inward_INCX_pA_mean) ./ ...
    abs(base.peak_inward_INCX_pA_mean);
out.peak_extra_INCX_ratio_vs_baseline = abs(out.peak_extra_inward_INCX_stochastic_pA_mean) ./ ...
    max(abs(base.peak_extra_inward_INCX_stochastic_pA_mean), eps);
out.event_frequency_ratio_vs_baseline = out.stochastic_events_per_second_mean ./ ...
    base.stochastic_events_per_second_mean;
end

function out = addTargetCalls(out, targets)
out.mean_APFI_in_target_band = inBand(out.mean_APFI_ratio_vs_baseline, targets.meanAPFI);
out.sd_APFI_above_baseline = out.sd_APFI_ratio_vs_baseline > 1.0;
out.sd_APFI_in_target_band = inBand(out.sd_APFI_ratio_vs_baseline, targets.sdAPFI);
out.release_signal_in_target_band = inBand(out.release_signal_mass_ratio_vs_baseline, targets.releaseSignal);
out.event_frequency_in_target_band = inBand(out.event_frequency_ratio_vs_baseline, targets.eventFrequency);
out.strict_all_targets_pass = out.mean_APFI_in_target_band & ...
    out.sd_APFI_in_target_band & out.release_signal_in_target_band & ...
    out.event_frequency_in_target_band;
end

function tf = inBand(values, band)
tf = values >= band.low & values <= band.high;
end

function crossings = computeProfileCrossings(agg, targets)
sweep = agg(agg.run_id ~= "R0_baseline", :);
profileIds = unique(sweep.profile_id, 'stable');
rows = struct([]);
for i = 1:numel(profileIds)
    profileId = profileIds(i);
    sub = sortrows(sweep(sweep.profile_id == profileId, :), 'microdomain_ncx_scale');
    row = struct();
    row.profile_id = profileId;
    row.profile_label = sub.profile_label(1);
    row.release_site_scale = sub.release_site_scale(1);
    row.microdomain_event_payload_scale = sub.microdomain_event_payload_scale(1);
    row.microdomain_release_flux_scale = sub.microdomain_release_flux_scale(1);
    row.sd_crosses_baseline_at_gain = crossingThreshold( ...
        sub.microdomain_ncx_scale, sub.sd_APFI_ratio_vs_baseline, 1.0);
    row.sd_enters_target_band_at_gain = crossingThreshold( ...
        sub.microdomain_ncx_scale, sub.sd_APFI_ratio_vs_baseline, targets.sdAPFI.low);
    row.release_enters_target_band_at_gain = firstInBand( ...
        sub.microdomain_ncx_scale, sub.release_signal_mass_ratio_vs_baseline, targets.releaseSignal);
    row.event_frequency_enters_target_band_at_gain = firstInBand( ...
        sub.microdomain_ncx_scale, sub.event_frequency_ratio_vs_baseline, targets.eventFrequency);
    row.mean_APFI_enters_target_band_at_gain = firstInBand( ...
        sub.microdomain_ncx_scale, sub.mean_APFI_ratio_vs_baseline, targets.meanAPFI);
    row.strict_all_targets_first_gain = firstStrictPass(sub);
    row.measured_gain_sd_ratio = interpAtX( ...
        sub.microdomain_ncx_scale, sub.sd_APFI_ratio_vs_baseline, 1.4314);
    row.measured_gain_release_ratio = interpAtX( ...
        sub.microdomain_ncx_scale, sub.release_signal_mass_ratio_vs_baseline, 1.4314);
    row.measured_gain_event_frequency_ratio = interpAtX( ...
        sub.microdomain_ncx_scale, sub.event_frequency_ratio_vs_baseline, 1.4314);
    row.measured_gain_mean_APFI_ratio = interpAtX( ...
        sub.microdomain_ncx_scale, sub.mean_APFI_ratio_vs_baseline, 1.4314);
    rows = [rows; row]; %#ok<AGROW>
end
crossings = struct2table(rows);
end

function xCross = crossingThreshold(x, y, threshold)
x = x(:);
y = y(:);
valid = ~isnan(x) & ~isnan(y);
x = x(valid);
y = y(valid);
if isempty(x)
    xCross = NaN;
    return;
end
if y(1) >= threshold
    xCross = x(1);
    return;
end
idx = find(y(1:end-1) < threshold & y(2:end) >= threshold, 1, 'first');
if isempty(idx)
    xCross = NaN;
else
    xCross = x(idx) + (threshold - y(idx)) * (x(idx + 1) - x(idx)) / ...
        (y(idx + 1) - y(idx));
end
end

function xFirst = firstInBand(x, y, band)
inside = y >= band.low & y <= band.high;
idx = find(inside, 1, 'first');
if isempty(idx)
    xFirst = NaN;
else
    xFirst = x(idx);
end
end

function xFirst = firstStrictPass(sub)
idx = find(sub.strict_all_targets_pass, 1, 'first');
if isempty(idx)
    xFirst = NaN;
else
    xFirst = sub.microdomain_ncx_scale(idx);
end
end

function value = interpAtX(x, y, xQuery)
[x, idx] = sort(x(:));
y = y(idx);
value = interp1(x, y(:), xQuery, 'linear', 'extrap');
end

function makeThresholdFigure(outputRoot, agg, crossings, targets)
sweep = agg(agg.run_id ~= "R0_baseline", :);
profileIds = unique(sweep.profile_id, 'stable');
colors = lines(numel(profileIds));
measuredGain = 1.4314;

panels = struct( ...
    'field', {'mean_APFI_ratio_vs_baseline', 'sd_APFI_ratio_vs_baseline', ...
              'release_signal_mass_ratio_vs_baseline', 'event_frequency_ratio_vs_baseline'}, ...
    'title', {'Mean APFI ratio', 'SD(APFI) ratio', ...
              'Release / signal-mass proxy ratio', 'Event-frequency ratio'}, ...
    'ylabel', {'ratio', 'ratio', 'ratio', 'ratio'}, ...
    'targetName', {'meanAPFI', 'sdAPFI', 'releaseSignal', 'eventFrequency'});

fig = figure('Position', [80, 50, 1200, 1400]);
tl = tiledlayout(4, 1, 'TileSpacing', 'compact', 'Padding', 'compact');

for panelIndex = 1:numel(panels)
    ax = nexttile;
    hold(ax, 'on');
    band = targets.(panels(panelIndex).targetName);
    allY = sweep.(panels(panelIndex).field);
    yMin = min([allY; band.low; 1.0], [], 'omitnan');
    yMax = max([allY; band.high; 1.0], [], 'omitnan');
    pad = max(0.05, 0.10 * (yMax - yMin));
    yLow = yMin - pad;
    yHigh = yMax + pad;
    xLow = min(sweep.microdomain_ncx_scale);
    xHigh = max(sweep.microdomain_ncx_scale);

    patch(ax, [xLow xHigh xHigh xLow], [band.low band.low band.high band.high], ...
        [0.82 0.88 1.0], 'FaceAlpha', 0.45, 'EdgeColor', 'none', ...
        'HandleVisibility', 'off');
    plot(ax, [xLow xHigh], [band.center band.center], ':', ...
        'Color', [0.2 0.25 0.35], 'LineWidth', 0.9, 'HandleVisibility', 'off');
    plot(ax, [xLow xHigh], [1.0 1.0], '-', ...
        'Color', [0.78 0.78 0.78], 'LineWidth', 0.8, 'HandleVisibility', 'off');

    for profileIndex = 1:numel(profileIds)
        profileId = profileIds(profileIndex);
        sub = sortrows(sweep(sweep.profile_id == profileId, :), 'microdomain_ncx_scale');
        plot(ax, sub.microdomain_ncx_scale, sub.(panels(panelIndex).field), '-o', ...
            'LineWidth', 1.5, 'MarkerSize', 4.5, 'Color', colors(profileIndex, :), ...
            'MarkerFaceColor', colors(profileIndex, :), ...
            'DisplayName', char(sub.profile_label(1)));
    end

    plot(ax, [measuredGain measuredGain], [yLow yHigh], '--', ...
        'Color', [0 0 0], 'LineWidth', 1.0, 'HandleVisibility', 'off');
    if panelIndex == 1
        text(ax, measuredGain + 0.03, yHigh - 0.03 * (yHigh - yLow), ...
            'measured NCX/RyR2 ratio', 'FontSize', 9, ...
            'VerticalAlignment', 'top');
    end

    if strcmp(panels(panelIndex).field, 'sd_APFI_ratio_vs_baseline')
        for profileIndex = 1:numel(profileIds)
            row = crossings(crossings.profile_id == profileIds(profileIndex), :);
            c = colors(profileIndex, :);
            if ~isnan(row.sd_crosses_baseline_at_gain)
                plot(ax, row.sd_crosses_baseline_at_gain, 1.0, 'o', ...
                    'MarkerSize', 8, 'LineWidth', 1.2, ...
                    'Color', c, 'MarkerFaceColor', 'w', 'HandleVisibility', 'off');
                text(ax, row.sd_crosses_baseline_at_gain + 0.03, 1.0, ...
                    ['>1 at ' num2str(row.sd_crosses_baseline_at_gain, '%.2f') 'x'], ...
                    'Color', c, 'FontSize', 8, 'VerticalAlignment', 'bottom');
            end
            if ~isnan(row.sd_enters_target_band_at_gain)
                plot(ax, row.sd_enters_target_band_at_gain, targets.sdAPFI.low, 's', ...
                    'MarkerSize', 8, 'LineWidth', 1.2, ...
                    'Color', c, 'MarkerFaceColor', c, 'HandleVisibility', 'off');
                text(ax, row.sd_enters_target_band_at_gain + 0.03, targets.sdAPFI.low, ...
                    ['target at ' num2str(row.sd_enters_target_band_at_gain, '%.2f') 'x'], ...
                    'Color', c, 'FontSize', 8, 'VerticalAlignment', 'top');
            end
        end
    end

    ylim(ax, [yLow yHigh]);
    xlim(ax, [xLow xHigh]);
    ylabel(ax, panels(panelIndex).ylabel);
    title(ax, panels(panelIndex).title);
    grid(ax, 'on');
    box(ax, 'off');
    if panelIndex == numel(panels)
        xlabel(ax, 'microdomain NCX coupling gain');
    else
        set(ax, 'XTickLabel', []);
    end
    if panelIndex == 1
        legend(ax, 'Location', 'eastoutside');
    end
end

title(tl, 'Cx43 microdomain NCX gain threshold sweep');
saveas(fig, fullfile(outputRoot, 'microdomain_gain_threshold_figure.png'));
try
    savefig(fig, fullfile(outputRoot, 'microdomain_gain_threshold_figure.fig'));
catch
end
close(fig);
end

function writeRunConfig(outputRoot, analysisRoot, microdomainScales, profiles, kickClip, ...
    durationMs, analyzeAfterMs, nSeeds, baseSeed, targetEventsPerSecond, targets)
fid = fopen(fullfile(outputRoot, 'run_config.txt'), 'w');
cleanup = onCleanup(@() fclose(fid));
fprintf(fid, 'Cx43 microdomain NCX gain threshold sweep\n');
fprintf(fid, 'Generated: %s\n', datestr(now));
fprintf(fid, 'Analysis root: %s\n', analysisRoot);
fprintf(fid, 'Whole-cell kNCX: unchanged in all sweep conditions.\n');
fprintf(fid, 'Cm scale in Cx43-minus profiles: %.6f\n', 50.08 / 61.43);
fprintf(fid, 'Microdomain gains: %s\n', numberList(microdomainScales));
fprintf(fid, 'Local NCX kick clip: %.3f pA\n', kickClip);
fprintf(fid, 'Duration: %.0f ms\n', durationMs);
fprintf(fid, 'Analyze after: %.0f ms\n', analyzeAfterMs);
fprintf(fid, 'Seeds per condition: %d\n', nSeeds);
fprintf(fid, 'Base stochastic seed: %d\n', baseSeed);
fprintf(fid, 'Target events per second in stochastic generator: %.3f\n\n', targetEventsPerSecond);
fprintf(fid, 'Profiles:\n');
for i = 1:numel(profiles)
    fprintf(fid, '- %s: release_site_scale %.3f, event_payload_scale %.3f, release_flux_scale %.3f\n', ...
        profiles(i).label, profiles(i).releaseSiteScale, ...
        profiles(i).eventPayloadScale, profiles(i).releaseFluxScale);
end
fprintf(fid, '\nTarget bands:\n');
fprintf(fid, '- Mean APFI ratio: %.3f to %.3f. %s\n', ...
    targets.meanAPFI.low, targets.meanAPFI.high, targets.meanAPFI.note);
fprintf(fid, '- SD(APFI) ratio: %.3f to %.3f. %s\n', ...
    targets.sdAPFI.low, targets.sdAPFI.high, targets.sdAPFI.note);
fprintf(fid, '- Release/signal-mass ratio: %.3f to %.3f. %s\n', ...
    targets.releaseSignal.low, targets.releaseSignal.high, targets.releaseSignal.note);
fprintf(fid, '- Event-frequency ratio: %.3f to %.3f. %s\n', ...
    targets.eventFrequency.low, targets.eventFrequency.high, targets.eventFrequency.note);
end

function writeTargetBands(outputRoot, targets)
name = ["mean_APFI"; "sd_APFI"; "release_signal_mass"; "event_frequency"];
center = [targets.meanAPFI.center; targets.sdAPFI.center; ...
    targets.releaseSignal.center; targets.eventFrequency.center];
half_width = [targets.meanAPFI.halfWidth; targets.sdAPFI.halfWidth; ...
    targets.releaseSignal.halfWidth; targets.eventFrequency.halfWidth];
low = [targets.meanAPFI.low; targets.sdAPFI.low; ...
    targets.releaseSignal.low; targets.eventFrequency.low];
high = [targets.meanAPFI.high; targets.sdAPFI.high; ...
    targets.releaseSignal.high; targets.eventFrequency.high];
note = [string(targets.meanAPFI.note); string(targets.sdAPFI.note); ...
    string(targets.releaseSignal.note); string(targets.eventFrequency.note)];
writetable(table(name, center, half_width, low, high, note), ...
    fullfile(outputRoot, 'target_bands.csv'));
end

function writeSummary(outputRoot, agg, crossings, targets, microdomainScales, ...
    profiles, kickClip, nSeeds, durationMs, analyzeAfterMs)
base = agg(1, :);
sweep = agg(agg.run_id ~= "R0_baseline", :);
[~, maxSdIdx] = max(sweep.sd_APFI_ratio_vs_baseline);
bestSd = sweep(maxSdIdx, :);
strictPasses = sweep(sweep.strict_all_targets_pass, :);

fid = fopen(fullfile(outputRoot, 'microdomain_gain_threshold_summary.txt'), 'w');
cleanup = onCleanup(@() fclose(fid));

fprintf(fid, 'Cx43 microdomain NCX gain threshold sweep summary\n');
fprintf(fid, 'Generated: %s\n\n', datestr(now));
fprintf(fid, 'Design: %d seeds per condition, %.0f ms runs, analysis after %.0f ms.\n', ...
    nSeeds, durationMs, analyzeAfterMs);
fprintf(fid, 'Microdomain gain axis: %s\n', numberList(microdomainScales));
fprintf(fid, 'Vertical reference: measured NCX/RyR2 ratio = 1.4314.\n');
fprintf(fid, 'Whole-cell kNCX was not scaled in the sweep. Only local microdomain coupling gain was swept.\n');
fprintf(fid, 'Local NCX kick clip: %.2f pA.\n\n', kickClip);

fprintf(fid, 'Profiles tested:\n');
for i = 1:numel(profiles)
    fprintf(fid, '- %s: release-site scale %.3f, event-payload scale %.3f, release-flux scale %.3f.\n', ...
        profiles(i).label, profiles(i).releaseSiteScale, ...
        profiles(i).eventPayloadScale, profiles(i).releaseFluxScale);
end

fprintf(fid, '\nExperimental target bands used in the figure:\n');
fprintf(fid, '- Mean APFI ratio: %.3f to %.3f. Source: %s\n', ...
    targets.meanAPFI.low, targets.meanAPFI.high, targets.meanAPFI.source);
fprintf(fid, '- SD(APFI) ratio: %.3f to %.3f. Source: %s\n', ...
    targets.sdAPFI.low, targets.sdAPFI.high, targets.sdAPFI.source);
fprintf(fid, '- Release/signal-mass ratio: %.3f to %.3f. Source: %s\n', ...
    targets.releaseSignal.low, targets.releaseSignal.high, targets.releaseSignal.source);
fprintf(fid, '- Event-frequency ratio: %.3f to %.3f. Source: %s\n', ...
    targets.eventFrequency.low, targets.eventFrequency.high, targets.eventFrequency.source);

fprintf(fid, '\nBaseline model reference: mean APFI %.2f +/- %.2f ms, SD(APFI) %.2f +/- %.2f ms, events/s %.2f +/- %.2f, peak release %.4f +/- %.4f.\n', ...
    base.mean_APFI_ms_mean, base.mean_APFI_ms_sd, ...
    base.sd_APFI_ms_mean, base.sd_APFI_ms_sd, ...
    base.stochastic_events_per_second_mean, base.stochastic_events_per_second_sd, ...
    base.peak_jSRCarel_mM_per_ms_mean, base.peak_jSRCarel_mM_per_ms_sd);

fprintf(fid, '\nHighest SD(APFI) ratio: %s -> SD ratio %.3f, mean APFI ratio %.3f, release ratio %.3f, event-frequency ratio %.3f.\n', ...
    char(bestSd.label), bestSd.sd_APFI_ratio_vs_baseline, ...
    bestSd.mean_APFI_ratio_vs_baseline, ...
    bestSd.release_signal_mass_ratio_vs_baseline, ...
    bestSd.event_frequency_ratio_vs_baseline);

fprintf(fid, '\nCrossing points:\n');
for i = 1:height(crossings)
    row = crossings(i, :);
    fprintf(fid, '- %s: SD > baseline at %s; SD enters target band at %s; strict all-target pass at %s. At measured 1.4314x: mean APFI %.3f, SD %.3f, release %.3f, frequency %.3f.\n', ...
        char(row.profile_label), formatGain(row.sd_crosses_baseline_at_gain), ...
        formatGain(row.sd_enters_target_band_at_gain), ...
        formatGain(row.strict_all_targets_first_gain), ...
        row.measured_gain_mean_APFI_ratio, row.measured_gain_sd_ratio, ...
        row.measured_gain_release_ratio, row.measured_gain_event_frequency_ratio);
end

fprintf(fid, '\nConsensus:\n');
if isempty(strictPasses)
    fprintf(fid, 'No tested condition satisfied all four strict experimental target bands simultaneously.\n');
else
    [~, chosenIdx] = min(strictPasses.microdomain_ncx_scale);
    chosen = strictPasses(chosenIdx, :);
    fprintf(fid, 'At least one condition satisfied all four strict target bands. Lowest-gain strict pass: %s at %.3fx.\n', ...
        char(chosen.label), chosen.microdomain_ncx_scale);
end
fprintf(fid, 'The key quantitative readout is profile_crossings.csv: it states whether the measured 1.4314x point sits before or after the SD(APFI) threshold crossings.\n');
end

function writeImplementationVerificationReport(outputRoot, agg, crossings, targets)
sweep = agg(agg.run_id ~= "R0_baseline", :);
[~, bestIdx] = max(sweep.sd_APFI_ratio_vs_baseline);
best = sweep(bestIdx, :);

fid = fopen(fullfile(outputRoot, 'microdomain_implementation_verification_report.txt'), 'w');
cleanup = onCleanup(@() fclose(fid));

fprintf(fid, 'Microdomain NCX implementation verification report\n');
fprintf(fid, 'Generated: %s\n\n', datestr(now));

fprintf(fid, 'Question 1: Is the microdomain kick additive, or does it replace bulk NCX?\n');
fprintf(fid, 'Answer: additive. The ODE first computes the usual common-pool INCX from p.kNCX. The stochastic layer then supplies extraINCX_stochastic from StochasticCRU.extraINCX_pA. dCasubdt and dVmdt both use INCX + extraINCX_stochastic. Therefore the microdomain kick is an extra local current on top of bulk NCX, not a replacement formulation.\n');
fprintf(fid, 'Interpretation consequence: the sweep tests whether unchanged whole-cell NCX plus extra event-local coupling can transmit LCR stochasticity into APFI variability. It does not test a fully redistributed exchanger model where all NCX is event-weighted.\n\n');

fprintf(fid, 'Question 2: Is event payload drawn independently from event timing?\n');
fprintf(fid, 'Answer: no. The payload per event is deterministic for each CRU size bin: payloadPerEvent = ryrBin^sizeAmplitudeExponent * microdomainEventPayloadScale. Randomness enters through the binomial event-count draw in each CRU-size bin. Therefore event timing and event payload are partly coupled by construction: when more or larger-bin events fire at a time step, both active payload and local NCX kick increase.\n');
fprintf(fid, 'Interpretation consequence: this is a deliberate grouped-CRU proxy for "larger local events make larger NCX kicks." It can increase SD(APFI), so the result should not be read as proof that an independently sampled payload distribution would behave identically. A stronger follow-up would decorrelate timing and amplitude, then rerun the same gain threshold figure.\n\n');

fprintf(fid, 'Question 3: What decay kinetics does the local kick use?\n');
fprintf(fid, 'Answer: rectangular event persistence, not an exponential or diffusion-based decay. releaseDuration_ms is converted to pulseSteps, and active event payload is held in a circular activeQueue for that many time steps. With the sweep defaults, dt_ms = 5 and releaseDuration_ms = 35, so the local kick persists for about 35 ms after an event. There is no separate NCX nanodomain Ca decay constant and no long biochemical tail beyond the activeQueue duration.\n');
fprintf(fid, 'Interpretation consequence: the kick is fast and event-locked compared with the AP cycle, but it is still a simplified pulse train. It is not a full local Ca diffusion microdomain and should not be described as resolving nanodomain kinetics.\n\n');

fprintf(fid, 'Additional implementation notes:\n');
fprintf(fid, '- Whole-cell kNCX is unchanged in the threshold sweep conditions; only microdomainNCXScale is swept.\n');
fprintf(fid, '- The stochastic release flux uses the same activePayload/expectedPayload process through releaseMultiplier, so release signal mass and local NCX kick are mechanistically linked in this proxy.\n');
fprintf(fid, '- The local kick is rectified in the default settings, so positive payload deviations add inward NCX current, while below-expected payload deviations do not create equal outward kicks.\n');
fprintf(fid, '- The local kick is clipped at the configured ncxKickClip_pA value, which is 12 pA in the default threshold sweep.\n');
fprintf(fid, '- Event frequency is calibrated to the targetEventsPerSecond setting, so preservation of frequency is a calibration constraint rather than an emergent consequence of fewer sites.\n\n');

fprintf(fid, 'Sweep readout at completion:\n');
fprintf(fid, '- Highest SD(APFI) condition: %s, SD ratio %.3f, mean APFI ratio %.3f, release ratio %.3f, event-frequency ratio %.3f.\n', ...
    char(best.label), best.sd_APFI_ratio_vs_baseline, ...
    best.mean_APFI_ratio_vs_baseline, ...
    best.release_signal_mass_ratio_vs_baseline, ...
    best.event_frequency_ratio_vs_baseline);
fprintf(fid, '- Experimental SD(APFI) target band used for the plot: %.3f to %.3f, centered at %.3f.\n', ...
    targets.sdAPFI.low, targets.sdAPFI.high, targets.sdAPFI.center);
fprintf(fid, '- Experimental release/signal-mass target band used for the plot: %.3f to %.3f, centered at %.3f.\n\n', ...
    targets.releaseSignal.low, targets.releaseSignal.high, targets.releaseSignal.center);

fprintf(fid, 'Profile crossing table:\n');
for i = 1:height(crossings)
    row = crossings(i, :);
    fprintf(fid, '- %s: SD > baseline at %s; SD enters experimental target band at %s; all strict target bands first pass at %s. At measured 1.4314x gain: SD %.3f, mean APFI %.3f, release %.3f, frequency %.3f.\n', ...
        char(row.profile_label), formatGain(row.sd_crosses_baseline_at_gain), ...
        formatGain(row.sd_enters_target_band_at_gain), ...
        formatGain(row.strict_all_targets_first_gain), ...
        row.measured_gain_sd_ratio, row.measured_gain_mean_APFI_ratio, ...
        row.measured_gain_release_ratio, row.measured_gain_event_frequency_ratio);
end
end

function text = formatGain(value)
if isnan(value)
    text = '> max tested';
else
    text = [num2str(value, '%.3f') 'x'];
end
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
    crossings(j) = t(k) + (threshold - v(k)) * (t(k + 1) - t(k)) / ...
        (v(k + 1) - v(k));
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
