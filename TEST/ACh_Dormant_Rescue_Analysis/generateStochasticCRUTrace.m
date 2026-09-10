function stochastic = generateStochasticCRUTrace(tDrive, yDrive, p, settings)
% generateStochasticCRUTrace  Build a reproducible grouped stochastic CRU trace.
%
% The deterministic ODE trajectory supplies the phase/Ca/SR drive. CRUs are
% grouped by RyR count, then binomial event draws create a pulse train. The
% output can be injected into Maltsev2009ODE_extended through p.StochasticCRU.

if nargin < 4 || isempty(settings)
    settings = defaultStochasticCRUSettings();
end

tDrive = tDrive(:);
durationMs = tDrive(end) - tDrive(1);
tGrid = (0:settings.dt_ms:durationMs)';
if tGrid(end) < durationMs
    tGrid(end + 1, 1) = durationMs;
end

Vm = real(interp1(tDrive, yDrive(:, 15), tGrid, 'linear', 'extrap'));
Casub = real(interp1(tDrive, yDrive(:, 2), tGrid, 'linear', 'extrap'));
CajSR = real(interp1(tDrive, yDrive(:, 3), tGrid, 'linear', 'extrap'));
O = real(interp1(tDrive, yDrive(:, 12), tGrid, 'linear', 'extrap'));
RyR_PKAp = real(interp1(tDrive, yDrive(:, 33), tGrid, 'linear', 'extrap'));
RyR_CaMKp = real(interp1(tDrive, yDrive(:, 42), tGrid, 'linear', 'extrap'));

jCommon = commonPoolRelease(Casub, CajSR, O, RyR_PKAp, RyR_CaMKp, p);

[ryrBins, cruCounts] = cruSizeBins(p);
nBins = numel(ryrBins);
payloadPerEvent = ryrBins .^ settings.sizeAmplitudeExponent;
eventPayloadScale = 1.0;
if isfield(settings, 'microdomainEventPayloadScale')
    eventPayloadScale = settings.microdomainEventPayloadScale;
end
payloadPerEvent = payloadPerEvent * eventPayloadScale;
meanRyR = sum(ryrBins .* cruCounts) / sum(cruCounts);
fireSizeFactor = (ryrBins / meanRyR) .^ settings.sizeFireExponent;
activeSiteScale = min(max(settings.activeReleaseSiteScale, 0), 1);
activeCruCounts = max(0, round(cruCounts * activeSiteScale));
if activeSiteScale > 0 && sum(activeCruCounts) == 0
    [~, largestBin] = max(cruCounts);
    activeCruCounts(largestBin) = 1;
end

driveVector = zeros(numel(tGrid), 1);
for k = 1:numel(tGrid)
    driveVector(k) = eventDrive(Casub(k), CajSR(k), Vm(k), settings);
end

oldRng = rng;
cleanupObj = onCleanup(@() rng(oldRng));
rng(settings.seed, 'twister');

pulseSteps = max(1, round(settings.releaseDuration_ms / settings.dt_ms));
refractorySteps = max(1, round(settings.refractory_ms / settings.dt_ms));
activeQueue = zeros(nBins, pulseSteps);
refractoryQueue = zeros(nBins, refractorySteps);
refractoryByBin = zeros(nBins, 1);

nSteps = numel(tGrid);
activePayload = zeros(nSteps, 1);
expectedPayload = zeros(nSteps, 1);
eventsPerStep = zeros(nSteps, 1);
eventPayload = zeros(nSteps, 1);
releaseMultiplier = zeros(nSteps, 1);
extraINCX = zeros(nSteps, 1);

activeTotal = 0;
fireRatePerMs = settings.fireRatePerCRU_Hz / 1000;
if isfield(settings, 'preserveEventFrequencyWithSiteScale') && ...
        settings.preserveEventFrequencyWithSiteScale && ...
        activeSiteScale > 0 && activeSiteScale < 1 && ...
        (~isfield(settings, 'targetEventsPerSecond') || settings.targetEventsPerSecond <= 0)
    fireRatePerMs = fireRatePerMs / activeSiteScale;
end
if isfield(settings, 'targetEventsPerSecond') && settings.targetEventsPerSecond > 0
    expectedActiveDrive = mean(sum(activeCruCounts .* fireSizeFactor) .* driveVector);
    if expectedActiveDrive > 0
        fireRatePerMs = settings.targetEventsPerSecond / (1000 * expectedActiveDrive);
    end
end

for k = 1:nSteps
    activeCursor = mod(k - 1, pulseSteps) + 1;
    refractoryCursor = mod(k - 1, refractorySteps) + 1;

    activeTotal = activeTotal - sum(activeQueue(:, activeCursor));
    activeQueue(:, activeCursor) = 0;

    expired = refractoryQueue(:, refractoryCursor);
    refractoryByBin = refractoryByBin - expired;
    refractoryQueue(:, refractoryCursor) = 0;

    drive = driveVector(k);
    expectedPayload(k) = max(sum(activeCruCounts .* payloadPerEvent .* fireSizeFactor) * ...
        fireRatePerMs * settings.releaseDuration_ms * drive, eps);

    available = max(activeCruCounts - refractoryByBin, 0);
    pFire = min(max(fireRatePerMs * settings.dt_ms * drive .* fireSizeFactor, 0), 0.95);

    events = zeros(nBins, 1);
    for b = 1:nBins
        events(b) = drawBinomial(available(b), pFire(b));
    end

    payload = events .* payloadPerEvent;
    activeQueue(:, activeCursor) = payload;
    activeTotal = activeTotal + sum(payload);

    refractoryQueue(:, refractoryCursor) = events;
    refractoryByBin = refractoryByBin + events;

    activePayload(k) = activeTotal;
    eventsPerStep(k) = sum(events);
    eventPayload(k) = sum(payload);

    loadRatio = activePayload(k) / expectedPayload(k);
    releaseMultiplier(k) = 1 + settings.releaseMix * (loadRatio - 1);
    releaseMultiplier(k) = min(max(releaseMultiplier(k), ...
        settings.releaseMultiplierMin), settings.releaseMultiplierMax);

    ncxScale = p.kNCX / settings.referenceKNCX;
    if isfield(settings, 'microdomainNCXScale')
        ncxScale = ncxScale * settings.microdomainNCXScale;
    end
    if settings.zeroMeanLocalNCX
        kickPayload = activePayload(k) - expectedPayload(k);
    else
        kickPayload = activePayload(k);
    end
    if isfield(settings, 'microdomainNCXRectify') && settings.microdomainNCXRectify
        kickPayload = max(kickPayload, 0);
    end
    extraINCX(k) = -settings.ncxKickGain_pA_per_RyR_payload * ncxScale * kickPayload;
    extraINCX(k) = min(max(extraINCX(k), -settings.ncxKickClip_pA), settings.ncxKickClip_pA);
end

stochastic = struct();
stochastic.enabled = true;
stochastic.t0_ms = tGrid(1);
stochastic.dt_ms = settings.dt_ms;
stochastic.time_ms = tGrid;
stochastic.jSRCarel_commonpool_mM_per_ms = jCommon;
releaseFluxScale = 1.0;
if isfield(settings, 'microdomainReleaseFluxScale')
    releaseFluxScale = settings.microdomainReleaseFluxScale;
end
stochastic.jSRCarel_mM_per_ms = max(jCommon .* releaseFluxScale .* releaseMultiplier, 0);
stochastic.extraINCX_pA = extraINCX;
stochastic.activePayload_RyR = activePayload;
stochastic.expectedPayload_RyR = expectedPayload;
stochastic.releaseMultiplier = releaseMultiplier;
stochastic.events_per_step = eventsPerStep;
stochastic.event_payload_RyR = eventPayload;
stochastic.settings = settings;
stochastic.total_events = sum(eventsPerStep);
stochastic.total_event_payload_RyR = sum(eventPayload);
stochastic.CRU_bins_RyR = ryrBins;
stochastic.CRU_bin_counts = cruCounts;
stochastic.active_CRU_bin_counts = activeCruCounts;
stochastic.total_CRU_units = sum(cruCounts);
stochastic.active_CRU_units = sum(activeCruCounts);
stochastic.active_release_site_scale = activeSiteScale;
stochastic.microdomain_event_payload_scale = eventPayloadScale;
stochastic.microdomain_release_flux_scale = releaseFluxScale;
stochastic.effective_fireRatePerCRU_Hz = fireRatePerMs * 1000;
stochastic.targetEventsPerSecond = settings.targetEventsPerSecond;
if isfield(settings, 'microdomainNCXScale')
    stochastic.microdomain_NCX_scale = settings.microdomainNCXScale;
else
    stochastic.microdomain_NCX_scale = 1.0;
end
stochastic.note = ['Grouped stochastic CRU proxy: events are sampled by CRU size bin ' ...
    'from the deterministic Ca/SR drive, then injected as release and zero-mean local NCX deviations. ' ...
    'activeReleaseSiteScale reduces contributing stochastic units only; geometry and total jSR pool are unchanged.'];
end

function j = commonPoolRelease(Casub, CajSR, O, RyR_PKAp, RyR_CaMKp, p)
ksPKA = 1 + (p.RyR_phos_effect - 1) .* RyR_PKAp;
ksCaMK = 1 + (p.RyR_CaMK_effect - 1) .* RyR_CaMKp;
j = p.ks .* ksPKA .* ksCaMK .* O .* max(CajSR - Casub, 0);
end

function [ryrBins, cruCounts] = cruSizeBins(p)
if isfield(p, 'CRU') && isfield(p.CRU, 'NRyR') && ~isempty(p.CRU.NRyR)
    ryr = round(p.CRU.NRyR(:));
else
    ryr = repmat(16, 1000, 1);
end
ryr = ryr(ryr > 0);
[ryrBins, ~, binIdx] = unique(ryr);
cruCounts = accumarray(binIdx, 1);
ryrBins = double(ryrBins(:));
cruCounts = double(cruCounts(:));
end

function drive = eventDrive(Casub, CajSR, Vm, settings)
casubFactor = Casub^settings.casubHill / ...
    (Casub^settings.casubHill + settings.casubK_mM^settings.casubHill + eps);
srGradient = max(CajSR - Casub, 0);
srFactor = srGradient / (srGradient + settings.srGradientK_mM + eps);
vmFactor = 1 / (1 + exp((Vm - settings.vmHalf_mV) / settings.vmSlope_mV));
drive = max(casubFactor * srFactor * vmFactor, 0);
end

function k = drawBinomial(n, p)
n = floor(n);
if n <= 0 || p <= 0
    k = 0;
elseif p >= 1
    k = n;
elseif n <= 2000 || n * p < 30
    k = sum(rand(n, 1) < p);
else
    mu = n * p;
    sigma = sqrt(n * p * (1 - p));
    k = round(mu + sigma * randn());
    k = min(max(k, 0), n);
end
end
