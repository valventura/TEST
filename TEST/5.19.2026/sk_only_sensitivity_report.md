# SK-only sensitivity test

All new mechanisms except SK were disabled: `gSOCE=0`, `gPIEZO=0`, `IP3=0`, `kIP3=0`, `kAC=0`.

SK is Ca-activated, not voltage-gated. The current is still voltage dependent through the K driving force `(Vm - EK)`.

| gSK (nS/pF) | Rate (bpm) | Change vs gSK=0 | Mean CL (ms) | CL change (ms) | MDP (mV) | Peak Vm (mV) | Mean Casub (mM) | Peak Casub (mM) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 0.0000 | 180.402 | +0.000% | 332.590 | +0.000 | -62.818 | 13.062 | 0.000293657 | 0.000454935 |
| 0.0040 | 184.164 | +2.085% | 325.796 | -6.794 | -62.294 | 11.395 | 0.000284970 | 0.000443295 |
| 0.0080 | 187.323 | +3.837% | 320.302 | -12.289 | -61.662 | 9.679 | 0.000274215 | 0.000432401 |
| 0.0120 | 189.625 | +5.112% | 316.414 | -16.177 | -60.904 | 7.854 | 0.000266235 | 0.000421339 |
| 0.0160 | 190.960 | +5.853% | 314.201 | -18.389 | -59.998 | 5.842 | 0.000261760 | 0.000409697 |
| 0.0200 | 190.910 | +5.825% | 314.283 | -18.307 | -58.918 | 3.532 | 0.000258438 | 0.000396632 |
| 0.0240 | 188.874 | +4.696% | 317.672 | -14.918 | -57.535 | 0.515 | 0.000254013 | 0.000380724 |

## Interpretation

An outward Ca-activated K current is expected to oppose depolarization and usually slow pacemaking or stabilize repolarization. If the rate speeds up at low conductance, that would indicate an indirect pacemaker interaction, such as improved recovery from inactivation of depolarizing currents. The monotonicity and magnitude should be judged from the sweep rather than assumed.
