function rate_bpm = calculate_firing_rate(t, Vm)
% CALCULATE_FIRING_RATE Calculate the firing rate from membrane potential trace
%
% rate_bpm = calculate_firing_rate(t, Vm)
%
% Inputs:
%   t  - time vector (ms)
%   Vm - membrane potential vector (mV)
%
% Output:
%   rate_bpm - firing rate in beats per minute

    % Find action potential peaks
    [~, locs] = findpeaks(Vm, 'MinPeakHeight', -20, 'MinPeakDistance', 100);

    if length(locs) < 2
        rate_bpm = 0;
        warning('Not enough action potentials detected');
        return;
    end

    % Calculate mean cycle length (ms)
    cycle_lengths = diff(t(locs));
    mean_CL = mean(cycle_lengths);

    % Convert to bpm (60000 ms/min)
    rate_bpm = 60000 / mean_CL;
end
