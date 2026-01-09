# Modification Checklist for `test_new_mechanisms.m`

## Goal
Add bar graph visualization and raw data text file output for all 4 new mechanisms.

---

## File to Modify
`test_new_mechanisms.m`

---

## Checklist of Changes

### 1. Store Results in Arrays (after each simulation)

Add after the Summary Table section (~line 85):

```matlab
%% Store results for plotting and export
condition_names = {'Baseline', 'SK Block', 'IP3 10uM', 'SOCE (SERCA 30%)', 'Stretch 15%'};
firing_rates = [baseline_rate, SK_block_rate, IP3_rate, SOCE_rate, stretch_rate];
percent_changes = [0, ...
    100*(SK_block_rate-baseline_rate)/baseline_rate, ...
    100*(IP3_rate-baseline_rate)/baseline_rate, ...
    100*(SOCE_rate-baseline_rate)/baseline_rate, ...
    100*(stretch_rate-baseline_rate)/baseline_rate];
```

---

### 2. Add Bar Graph Figure (before or after existing figure)

Add new figure section:

```matlab
%% Bar Graph Visualization
figure('Position', [100, 100, 1000, 500]);

% Subplot 1: Absolute firing rates
subplot(1,2,1);
b1 = bar(firing_rates);
b1.FaceColor = 'flat';
b1.CData(1,:) = [0 0 1];      % Baseline - blue
b1.CData(2,:) = [1 0 0];      % SK block - red
b1.CData(3,:) = [0 0.7 0];    % IP3 - green
b1.CData(4,:) = [1 0 1];      % SOCE - magenta
b1.CData(5,:) = [0 0.8 0.8];  % Stretch - cyan
set(gca, 'XTickLabel', condition_names, 'XTickLabelRotation', 30);
ylabel('Firing Rate (bpm)');
title('Absolute Firing Rates');
grid on;

% Add value labels on bars
for i = 1:length(firing_rates)
    text(i, firing_rates(i)+3, sprintf('%.1f', firing_rates(i)), ...
        'HorizontalAlignment', 'center', 'FontSize', 9);
end

% Subplot 2: Percent change from baseline
subplot(1,2,2);
b2 = bar(percent_changes);
b2.FaceColor = 'flat';
b2.CData(1,:) = [0 0 1];      % Baseline - blue
b2.CData(2,:) = [1 0 0];      % SK block - red
b2.CData(3,:) = [0 0.7 0];    % IP3 - green
b2.CData(4,:) = [1 0 1];      % SOCE - magenta
b2.CData(5,:) = [0 0.8 0.8];  % Stretch - cyan
set(gca, 'XTickLabel', condition_names, 'XTickLabelRotation', 30);
ylabel('Change from Baseline (%)');
title('Percent Change in Firing Rate');
grid on;
hold on;
yline(0, 'k--', 'LineWidth', 1);
hold off;

% Add value labels on bars
for i = 1:length(percent_changes)
    if percent_changes(i) >= 0
        text(i, percent_changes(i)+1, sprintf('%+.1f%%', percent_changes(i)), ...
            'HorizontalAlignment', 'center', 'FontSize', 9);
    else
        text(i, percent_changes(i)-2, sprintf('%+.1f%%', percent_changes(i)), ...
            'HorizontalAlignment', 'center', 'FontSize', 9);
    end
end

sgtitle('New Mechanisms - Quantitative Comparison', 'FontSize', 14);
saveas(gcf, 'bar_graph_comparison.png');
fprintf('Bar graph saved as bar_graph_comparison.png\n');
```

---

### 3. Add MDP Measurements (optional but useful)

After each simulation, also record MDP. Add these lines after each test:

```matlab
% Store MDP values (add after defining baseline_MDP, SK_block_MDP, etc.)
MDP_values = [baseline_MDP, SK_block_MDP, IP3_MDP, SOCE_MDP, stretch_MDP];
```

You'll need to calculate MDP for IP3 and stretch conditions (already done for baseline and SK):

```matlab
% Add after IP3 simulation
IP3_MDP = min(y_IP3(end-1000:end,15));

% Add after stretch simulation  
stretch_MDP = min(y_stretch(end-1000:end,15));

% Add after SOCE simulation
SOCE_MDP = min(y_SOCE(end-1000:end,15));
```

---

### 4. Export Raw Data to Text File

Add at end of script:

```matlab
%% Export raw measurements to text file
fid = fopen('raw_measurements.txt', 'w');

fprintf(fid, '================================================================\n');
fprintf(fid, 'RAW MEASUREMENTS - NEW MECHANISMS TEST\n');
fprintf(fid, 'Date: %s\n', datestr(now));
fprintf(fid, '================================================================\n\n');

fprintf(fid, 'FIRING RATES\n');
fprintf(fid, '------------\n');
for i = 1:length(condition_names)
    fprintf(fid, '%-20s: %7.2f bpm  (%+6.2f%%)\n', ...
        condition_names{i}, firing_rates(i), percent_changes(i));
end

fprintf(fid, '\nMAXIMUM DIASTOLIC POTENTIAL (MDP)\n');
fprintf(fid, '---------------------------------\n');
for i = 1:length(condition_names)
    fprintf(fid, '%-20s: %7.2f mV\n', condition_names{i}, MDP_values(i));
end

fprintf(fid, '\nCYCLE LENGTHS\n');
fprintf(fid, '-------------\n');
cycle_lengths = 60000 ./ firing_rates;  % Convert bpm to ms
for i = 1:length(condition_names)
    fprintf(fid, '%-20s: %7.2f ms\n', condition_names{i}, cycle_lengths(i));
end

fprintf(fid, '\nPARAMETERS USED\n');
fprintf(fid, '---------------\n');
fprintf(fid, 'SK block:    gSK = 0 (baseline: %.4f)\n', params.gSK);
fprintf(fid, 'IP3 stim:    IP3 = 0.01 mM (10 uM)\n');
fprintf(fid, 'SOCE test:   Pup = %.4f (30%% of baseline %.4f)\n', params.Pup*0.3, params.Pup);
fprintf(fid, 'Stretch:     stretch = 1.15 (15%% above resting)\n');

fprintf(fid, '\n================================================================\n');
fprintf(fid, 'END OF REPORT\n');
fprintf(fid, '================================================================\n');

fclose(fid);
fprintf('Raw measurements saved to raw_measurements.txt\n');
```

---

## Summary of Changes

| Step | What to Add | Where |
|------|-------------|-------|
| 1 | Results arrays | After Summary Table |
| 2 | Bar graph figure | After existing figure |
| 3 | MDP calculations | After each simulation |
| 4 | Text file export | End of script |

---

## Expected New Outputs

After running modified script:

1. `test_new_mechanisms.png` — Original AP traces (4 panels)
2. `bar_graph_comparison.png` — **NEW** Bar charts (2 panels)
3. `raw_measurements.txt` — **NEW** Text file with all values

---

## Quick Verification

After making changes, run:

```matlab
test_new_mechanisms
```

Check that:
- [ ] Bar graph shows clear differences between conditions
- [ ] IP3 bar is slightly higher than baseline
- [ ] Stretch bar is clearly higher than baseline
- [ ] SK block bar is slightly lower than baseline
- [ ] raw_measurements.txt contains all values
