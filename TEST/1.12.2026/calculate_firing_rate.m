function [rate_bpm, CL_ms] = calculate_firing_rate(t, Vm)
% CALCULATE_FIRING_RATE Calculate the firing rate from membrane potential trace
%
% [rate_bpm, CL_ms] = calculate_firing_rate(t, Vm)
%
% Inputs:
%   t  - time vector (ms)
%   Vm - membrane potential vector (mV)
%
% Outputs:
%   rate_bpm - firing rate in beats per minute
%   CL_ms    - mean cycle length in milliseconds

    % Check for minimum data
    if length(t) < 10 || length(Vm) < 10
        rate_bpm = 0;
        CL_ms = Inf;
        warning('Insufficient data points');
        return;
    end

    % Estimate sampling interval
    dt = mean(diff(t));

    % MinPeakDistance in samples (100 ms minimum between peaks)
    min_dist_samples = max(1, round(100 / dt));

    % Ensure MinPeakDistance is valid (must be less than signal length)
    if min_dist_samples >= length(Vm) - 1
        min_dist_samples = max(1, floor((length(Vm) - 1) / 2));
    end

    % Find action potential peaks
    [~, locs] = findpeaks(Vm, 'MinPeakHeight', -20, 'MinPeakDistance', min_dist_samples);

    if length(locs) < 2
        rate_bpm = 0;
        CL_ms = Inf;
        warning('Not enough action potentials detected');
        return;
    end

    % Calculate mean cycle length (ms)
    cycle_lengths = diff(t(locs));
    CL_ms = mean(cycle_lengths);

    % Convert to bpm (60000 ms/min)
    rate_bpm = 60000 / CL_ms;
end
