function [t, y, results] = run_simulation_Severi(params, varargin)
% RUN_SIMULATION_SEVERI - Run the model with Severi 2012 If formulation
%
% Uses tighter solver tolerances to accurately capture dV/dt_max
%
% Inputs:
%   params   - Parameter struct from params_Severi_If()
%   varargin - Optional name-value pairs:
%              'duration' - Simulation duration in ms (default: 5000)
%              'y0'       - Initial conditions (default: standard)
%
% Outputs:
%   t       - Time vector
%   y       - State variable matrix
%   results - Struct with firing rate and AP characteristics
%
% Written: January 2026

% Parse optional arguments
p = inputParser;
addParameter(p, 'duration', 5000, @isnumeric);
addParameter(p, 'y0', [], @isnumeric);
parse(p, varargin{:});

duration = p.Results.duration;
y0_input = p.Results.y0;

% Default initial conditions (31 state variables)
if isempty(y0_input)
    y0=[0.0001;...       % 1: Cai
        0.000223;...     % 2: Casub
        0.029;...        % 3: CajSR
        1.35;...         % 4: CanSR
        0.02;...         % 5: fTC
        0.22;...         % 6: fTMC
        0.69;...         % 7: fTMM
        0.042;...        % 8: fCMi
        0.089;...        % 9: fCMs
        0.032;...        % 10: fCQ
        0.7499955;...    % 11: R
        3.4e-6;...       % 12: O
        1.1e-6;...       % 13: I
        0.25;...         % 14: RI
        -65;...          % 15: Vm
        0;...            % 16: dL
        1;...            % 17: fL
        1;...            % 18: fCa
        0;...            % 19: paF
        0;...            % 20: paS
        1;...            % 21: pi
        0;...            % 22: n
        1;...            % 23: y
        0;...            % 24: dT
        1;...            % 25: fT
        1;...            % 26: q
        0;...            % 27: r
        0;...            % 28: qa
        1;...            % 29: qi
        0;...            % 30: cAMP_IP3
        0];              % 31: PKA_act_IP3
else
    y0 = y0_input;
end

% Run simulation with TIGHT tolerances for accurate dV/dt measurement
% MaxStep=0.2 ensures we capture the fast upstroke phase
options = odeset('RelTol', 1e-8, 'AbsTol', 1e-10, 'MaxStep', 0.2);
[t, y] = ode15s(@(t,y) Maltsev2009ODE_Severi_If(t, y, params), [0 duration], y0, options);

% Extract Vm
Vm = y(:, 15);

% Calculate firing rate
[rate_bpm, cycle_length_ms, AP_data] = calculate_firing_rate(t, Vm);

% Compile results
results = struct();
results.rate_bpm = rate_bpm;
results.cycle_length_ms = cycle_length_ms;
results.MDP = AP_data.MDP;
results.APA = AP_data.APA;
results.dVdt_max = AP_data.dVdt_max;
results.num_APs = AP_data.num_APs;
results.AP_data = AP_data;

% Final state (can be used as IC for subsequent runs)
results.final_state = y(end, :)';

end
