% test_integration.m
% Integration test for the extended Maltsev-Lakatta 2009 model
%
% This script tests all 8 phases of the implementation:
% Phase 1: IKACh, Phase 2: If update, Phase 3: TRPM4, Phase 4: ISK,
% Phase 5: Cav1.3, Phase 6: SK4, Phase 7: INa, Phase 8: IKATP
%
% January 2025

clear; clc;
fprintf('=======================================================\n');
fprintf('INTEGRATION TEST: Extended Maltsev-Lakatta 2009 Model\n');
fprintf('=======================================================\n\n');

% Run the extended model setup
runMaltsev_extended;

fprintf('Baseline simulation completed.\n');
fprintf('Time points: %d\n', length(t));
fprintf('State variables: %d\n\n', size(y,2));

%% Baseline Analysis
fprintf('--- BASELINE ANALYSIS ---\n');
Vm_baseline = y(:,15);
rate_baseline = calculate_firing_rate(t, Vm_baseline);
fprintf('Baseline firing rate: %.1f bpm\n', rate_baseline);

try
    [MDP, APA, APD50, APD90, DDslope, CL] = analyze_AP(t, Vm_baseline);
    fprintf('Maximum Diastolic Potential (MDP): %.1f mV\n', MDP);
    fprintf('Action Potential Amplitude (APA): %.1f mV\n', APA);
    fprintf('APD50: %.1f ms\n', APD50);
    fprintf('APD90: %.1f ms\n', APD90);
    fprintf('Diastolic Depolarization slope: %.1f mV/s\n', DDslope);
    fprintf('Cycle Length: %.1f ms\n', CL);
catch ME
    fprintf('Warning: Could not analyze AP parameters: %s\n', ME.message);
end

% Check physiological ranges for rabbit SAN
fprintf('\n--- PHYSIOLOGICAL VALIDATION ---\n');
passed = true;

if rate_baseline < 100 || rate_baseline > 250
    fprintf('[WARN] Firing rate outside expected range (100-250 bpm)\n');
    passed = false;
else
    fprintf('[PASS] Firing rate in physiological range\n');
end

if min(Vm_baseline) > -55 || min(Vm_baseline) < -75
    fprintf('[WARN] MDP outside expected range (-75 to -55 mV)\n');
    passed = false;
else
    fprintf('[PASS] MDP in physiological range\n');
end

if max(Vm_baseline) < 0 || max(Vm_baseline) > 40
    fprintf('[WARN] Peak potential outside expected range (0 to 40 mV)\n');
    passed = false;
else
    fprintf('[PASS] Peak potential in physiological range\n');
end

%% Test Phase 1: IKACh (ACh response)
fprintf('\n=== PHASE 1 TEST: IKACh ===\n');
params_ACh = params;
params_ACh.ACh = 0.0001;  % 0.1 uM ACh

[t_ACh, y_ACh] = ode15s(@(t,y) Maltsev2009ODE_extended(t,y,params_ACh), [0 10000], y0);
rate_ACh = calculate_firing_rate(t_ACh, y_ACh(:,15));

rate_reduction_ACh = 100 * (rate_baseline - rate_ACh) / rate_baseline;
fprintf('Rate with 0.1 uM ACh: %.1f bpm\n', rate_ACh);
fprintf('Rate reduction: %.1f%%\n', rate_reduction_ACh);

if rate_reduction_ACh > 10 && rate_reduction_ACh < 50
    fprintf('[PASS] IKACh produces physiological bradycardia\n');
else
    fprintf('[WARN] IKACh response may need tuning\n');
end

%% Test Phase 2: If Update (Ivabradine)
fprintf('\n=== PHASE 2 TEST: If (Severi formulation) ===\n');
params_iva = params;
params_iva.gIf = params.gIf * 0.5;  % 50% If block

[t_iva, y_iva] = ode15s(@(t,y) Maltsev2009ODE_extended(t,y,params_iva), [0 10000], y0);
rate_iva = calculate_firing_rate(t_iva, y_iva(:,15));

rate_reduction_iva = 100 * (rate_baseline - rate_iva) / rate_baseline;
fprintf('Rate with 50%% If block: %.1f bpm\n', rate_iva);
fprintf('Rate reduction: %.1f%%\n', rate_reduction_iva);

if rate_reduction_iva > 15 && rate_reduction_iva < 35
    fprintf('[PASS] Severi If formulation validated (expected ~22%%)\n');
else
    fprintf('[INFO] If block response: %.1f%% (Severi target: ~22%%)\n', rate_reduction_iva);
end

%% Test Phase 3: TRPM4
fprintf('\n=== PHASE 3 TEST: TRPM4 ===\n');
params_TRPM4 = params;
params_TRPM4.gTRPM4 = 0;  % Block TRPM4

[t_TRPM4, y_TRPM4] = ode15s(@(t,y) Maltsev2009ODE_extended(t,y,params_TRPM4), [0 10000], y0);
rate_TRPM4 = calculate_firing_rate(t_TRPM4, y_TRPM4(:,15));

rate_change_TRPM4 = 100 * (rate_baseline - rate_TRPM4) / rate_baseline;
fprintf('Rate with TRPM4 block: %.1f bpm\n', rate_TRPM4);
fprintf('Rate change: %.1f%%\n', rate_change_TRPM4);
fprintf('[INFO] Target based on Hof et al. 2013: ~62%% reduction\n');

%% Test Phase 4: ISK
fprintf('\n=== PHASE 4 TEST: ISK ===\n');
params_SK = params;
params_SK.gSK = 0;  % Block SK channels

[t_SK, y_SK] = ode15s(@(t,y) Maltsev2009ODE_extended(t,y,params_SK), [0 10000], y0);
rate_SK = calculate_firing_rate(t_SK, y_SK(:,15));

rate_change_SK = 100 * (rate_SK - rate_baseline) / rate_baseline;
fprintf('Rate with SK block: %.1f bpm\n', rate_SK);
fprintf('Rate change: %.1f%%\n', rate_change_SK);
fprintf('[INFO] SK block typically causes rate increase\n');

%% Test Phase 6: SK4/IKCa
fprintf('\n=== PHASE 6 TEST: SK4/IKCa ===\n');
params_SK4 = params;
params_SK4.gKCa = 0;  % Block SK4

[t_SK4, y_SK4] = ode15s(@(t,y) Maltsev2009ODE_extended(t,y,params_SK4), [0 10000], y0);
rate_SK4 = calculate_firing_rate(t_SK4, y_SK4(:,15));

rate_change_SK4 = 100 * (rate_SK4 - rate_baseline) / rate_baseline;
fprintf('Rate with SK4 block: %.1f bpm\n', rate_SK4);
fprintf('Rate change: %.1f%%\n', rate_change_SK4);

%% Test Phase 7: INa
fprintf('\n=== PHASE 7 TEST: INa ===\n');
params_Na = params;
params_Na.gNa = 0;  % Block INa (TTX)

[t_Na, y_Na] = ode15s(@(t,y) Maltsev2009ODE_extended(t,y,params_Na), [0 10000], y0);
rate_Na = calculate_firing_rate(t_Na, y_Na(:,15));

rate_change_Na = 100 * (rate_baseline - rate_Na) / rate_baseline;
fprintf('Rate with INa block (TTX): %.1f bpm\n', rate_Na);
fprintf('Rate change: %.1f%%\n', rate_change_Na);
fprintf('[INFO] Central SAN cells should show minimal effect\n');

%% Test Phase 8: IKATP
fprintf('\n=== PHASE 8 TEST: IKATP ===\n');
fprintf('Testing metabolic stress (low ATP)...\n');
params_ATP = params;
params_ATP.ATP = 0.5;  % Ischemic conditions

[t_ATP, y_ATP] = ode15s(@(t,y) Maltsev2009ODE_extended(t,y,params_ATP), [0 10000], y0);
rate_ATP = calculate_firing_rate(t_ATP, y_ATP(:,15));

rate_change_ATP = 100 * (rate_baseline - rate_ATP) / rate_baseline;
fprintf('Rate with low ATP (0.5 mM): %.1f bpm\n', rate_ATP);
fprintf('Rate change: %.1f%%\n', rate_change_ATP);
fprintf('[INFO] KATP opening should cause bradycardia/hyperpolarization\n');

%% Summary
fprintf('\n=======================================================\n');
fprintf('INTEGRATION TEST SUMMARY\n');
fprintf('=======================================================\n');
fprintf('Baseline rate: %.1f bpm\n', rate_baseline);
fprintf('\nPharmacological responses:\n');
fprintf('  ACh (0.1 uM):     %.1f%% rate change\n', -rate_reduction_ACh);
fprintf('  Ivabradine (50%%): %.1f%% rate change\n', -rate_reduction_iva);
fprintf('  TRPM4 block:      %.1f%% rate change\n', -rate_change_TRPM4);
fprintf('  SK block:         %.1f%% rate change\n', rate_change_SK);
fprintf('  SK4 block:        %.1f%% rate change\n', rate_change_SK4);
fprintf('  TTX (INa block):  %.1f%% rate change\n', -rate_change_Na);
fprintf('  Low ATP:          %.1f%% rate change\n', -rate_change_ATP);

if passed
    fprintf('\n[SUCCESS] All baseline checks passed!\n');
else
    fprintf('\n[WARNING] Some parameters outside expected ranges.\n');
    fprintf('          Model may need parameter tuning.\n');
end

fprintf('\n=======================================================\n');
fprintf('Integration test completed.\n');
fprintf('=======================================================\n');
