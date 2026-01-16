function [rate_bpm, cycle_length_ms, AP_data] = calculate_firing_rate(t, Vm, varargin)
% CALCULATE_FIRING_RATE - Calculate action potential firing rate from Vm trace
%
% Inputs:
%   t  - Time vector (ms)
%   Vm - Membrane potential vector (mV)
%   varargin - Optional: 'last_n_beats' to analyze only last N beats
%
% Outputs:
%   rate_bpm       - Firing rate in beats per minute
%   cycle_length_ms - Average cycle length in milliseconds
%   AP_data        - Struct with detailed AP characteristics
%
% Written: January 2026

% Parse optional arguments
p = inputParser;
addParameter(p, 'last_n_beats', 5, @isnumeric);
addParameter(p, 'threshold', -20, @isnumeric);  % mV threshold for AP detection
parse(p, varargin{:});

last_n = p.Results.last_n_beats;
threshold = p.Results.threshold;

% Find upstroke crossings (threshold crossings with positive slope)
above_threshold = Vm > threshold;
crossings = find(diff(above_threshold) == 1);

if length(crossings) < 2
    rate_bpm = NaN;
    cycle_length_ms = NaN;
    AP_data = struct('num_APs', 0);
    warning('Not enough action potentials detected');
    return;
end

% Get crossing times
crossing_times = t(crossings);

% Calculate cycle lengths (inter-beat intervals)
cycle_lengths = diff(crossing_times);

% Use only the last N beats if specified
if length(cycle_lengths) > last_n
    cycle_lengths = cycle_lengths(end-last_n+1:end);
    crossing_times_analysis = crossing_times(end-last_n:end);
else
    crossing_times_analysis = crossing_times;
end

% Calculate average cycle length and rate
cycle_length_ms = mean(cycle_lengths);
rate_bpm = 60000 / cycle_length_ms;  % Convert ms to bpm

% Calculate additional AP characteristics
AP_data = struct();
AP_data.num_APs = length(crossings);
AP_data.cycle_lengths = cycle_lengths;
AP_data.cycle_length_std = std(cycle_lengths);
AP_data.crossing_times = crossing_times_analysis;

% Find MDP (maximum diastolic potential) and APA (action potential amplitude)
% for each beat
MDP_values = [];
APA_values = [];
dVdt_max_values = [];

for i = 1:length(crossing_times_analysis)-1
    % Time window for this beat
    t_start = crossing_times_analysis(i);
    t_end = crossing_times_analysis(i+1);
    idx = find(t >= t_start & t < t_end);

    if ~isempty(idx)
        Vm_beat = Vm(idx);
        t_beat = t(idx);

        % MDP: minimum Vm during diastole
        MDP_values(end+1) = min(Vm_beat);

        % APA: max Vm - MDP
        APA_values(end+1) = max(Vm_beat) - min(Vm_beat);

        % dV/dt max
        if length(Vm_beat) > 1
            dt = mean(diff(t_beat));
            dVdt = diff(Vm_beat) / dt;
            dVdt_max_values(end+1) = max(dVdt);
        end
    end
end

AP_data.MDP = mean(MDP_values);
AP_data.APA = mean(APA_values);
AP_data.dVdt_max = mean(dVdt_max_values);
AP_data.MDP_std = std(MDP_values);
AP_data.APA_std = std(APA_values);

end
