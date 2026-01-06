function [MDP, APA, APD50, APD90, DDslope, CL] = analyze_AP(t, Vm)
% ANALYZE_AP Analyze action potential parameters
%
% [MDP, APA, APD50, APD90, DDslope, CL] = analyze_AP(t, Vm)
%
% Inputs:
%   t  - time vector (ms)
%   Vm - membrane potential vector (mV)
%
% Outputs:
%   MDP     - Maximum Diastolic Potential (mV)
%   APA     - Action Potential Amplitude (mV)
%   APD50   - Action Potential Duration at 50% repolarization (ms)
%   APD90   - Action Potential Duration at 90% repolarization (ms)
%   DDslope - Diastolic Depolarization slope (mV/s)
%   CL      - Cycle Length (ms)

    % Find action potential peaks
    [pks, locs] = findpeaks(Vm, 'MinPeakHeight', -20, 'MinPeakDistance', 100);

    if length(locs) < 3
        error('Not enough action potentials for analysis (need at least 3)');
    end

    % Analyze second-to-last AP (steady state)
    idx_start = locs(end-2);
    idx_peak = locs(end-1);
    idx_end = locs(end);

    t_ap = t(idx_start:idx_end);
    Vm_ap = Vm(idx_start:idx_end);

    % Maximum Diastolic Potential
    MDP = min(Vm_ap);

    % Peak potential
    Vpeak = max(Vm_ap);

    % Action Potential Amplitude
    APA = Vpeak - MDP;

    % Cycle Length
    CL = t(idx_end) - t(idx_start);

    % Calculate APD50 and APD90
    V50 = MDP + 0.5 * APA;  % 50% repolarization level
    V90 = MDP + 0.1 * APA;  % 90% repolarization level

    % Find upstroke crossing of V50
    idx_peak_local = find(Vm_ap == Vpeak, 1);
    t_peak = t_ap(idx_peak_local);

    % Find indices for repolarization phase (after peak)
    idx_after_peak = idx_peak_local:length(Vm_ap);

    % Find V50 crossing
    idx_V50 = find(Vm_ap(idx_after_peak) < V50, 1);
    if ~isempty(idx_V50)
        t_V50 = t_ap(idx_after_peak(idx_V50));
        APD50 = t_V50 - t_peak;
    else
        APD50 = NaN;
    end

    % Find V90 crossing
    idx_V90 = find(Vm_ap(idx_after_peak) < V90, 1);
    if ~isempty(idx_V90)
        t_V90 = t_ap(idx_after_peak(idx_V90));
        APD90 = t_V90 - t_peak;
    else
        APD90 = NaN;
    end

    % Diastolic Depolarization slope
    % Find MDP location
    idx_MDP = find(Vm_ap == MDP, 1);

    % Find where DD ends (approximately -40 mV, start of upstroke)
    idx_upstroke = find(Vm_ap(idx_MDP:end) > -40, 1);

    if ~isempty(idx_upstroke) && idx_upstroke > 1
        idx_DD_end = idx_MDP + idx_upstroke - 1;

        % Calculate slope
        dt_DD = t_ap(idx_DD_end) - t_ap(idx_MDP);
        dV_DD = Vm_ap(idx_DD_end) - Vm_ap(idx_MDP);

        DDslope = (dV_DD / dt_DD) * 1000;  % Convert to mV/s
    else
        DDslope = NaN;
    end
end
