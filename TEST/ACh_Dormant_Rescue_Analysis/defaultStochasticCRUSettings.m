function settings = defaultStochasticCRUSettings()
% defaultStochasticCRUSettings  Tunable first-pass stochastic CRU layer.
%
% This is intentionally a grouped-CRU approximation, not a full local Ca
% diffusion model. It preserves the common-pool mean release trajectory and
% overlays beat-to-beat CRU event fluctuations plus local NCX kick deviations.

settings = struct();
settings.enabled = true;
settings.seed = 43043;
settings.dt_ms = 2;

% Event process. The rate is per CRU before Ca/SR gating.
settings.fireRatePerCRU_Hz = 0.32;
settings.targetEventsPerSecond = 17.35;
settings.activeReleaseSiteScale = 1.0;
settings.preserveEventFrequencyWithSiteScale = true;
settings.releaseDuration_ms = 35;
settings.refractory_ms = 220;

% Ca/SR dependence of CRU firing probability.
settings.casubK_mM = 0.0007;
settings.casubHill = 3;
settings.srGradientK_mM = 0.02;
settings.vmHalf_mV = -45;
settings.vmSlope_mV = 8;

% Larger CRUs carry proportionally larger event payloads. Keep firing rate
% per CRU size-neutral unless explicitly changed.
settings.sizeAmplitudeExponent = 1.0;
settings.sizeFireExponent = 0.0;

% Release override is deterministic jSRCarel multiplied by a stochastic
% active-event load around its expected mean.
settings.releaseMix = 0.4;
settings.releaseMultiplierMin = 0.2;
settings.releaseMultiplierMax = 3.0;

% Local NCX kick is a zero-mean deviation around the common-pool INCX mean.
% Negative current is inward/depolarizing.
settings.ncxKickGain_pA_per_RyR_payload = 0.05;
settings.ncxKickClip_pA = 12;
settings.referenceKNCX = 187.5;
settings.zeroMeanLocalNCX = true;

% Microdomain coupling keeps whole-cell kNCX unchanged but lets LCRs near
% membrane NCX create a stronger local inward kick. This is a proxy for local
% RyR-to-NCX coupling, not a true Ca diffusion nanodomain.
settings.microdomainNCXScale = 1.0;
settings.microdomainNCXRectify = true;

% Optional clustered-event proxy. This represents fewer but larger local LCR
% units near NCX while the event-rate target remains independently calibrated.
settings.microdomainEventPayloadScale = 1.0;
settings.microdomainReleaseFluxScale = 1.0;
end
