# IP3R AC/cAMP/PKA Common Pool Implementation

This folder contains the Delphi common-pool Maltsev-Lakatta SANC model in `AJP2009H594.dpr`.

## State Count

The original Delphi model keeps the 29 Maltsev-Lakatta state variables as scalar variables rather than a MATLAB `y0` vector. The extension adds:

- `cAMP_IP3` as y30
- `PKA_act_IP3` as y31

So this source is now the common-pool 31-state testbed for the IP3R -> AC/cAMP/PKA mechanism.

## Added Mechanism

The added pathway follows the MATLAB implementation in `5.19.2026\Maltsev2009ODE.m`:

1. IP3 binding activates IP3R.
2. Local subspace Ca co-activates IP3R and high Ca inhibits it.
3. IP3R releases Ca from junctional SR into the subspace through `jIP3rel`.
4. Subspace Ca activates CaM/AC1/AC8.
5. AC raises `cAMP_IP3`; PDE degrades it.
6. cAMP activates `PKA_act_IP3`.
7. PKA scales SERCA, RyR release, ICaL, and If.

## Validation Runs

After compiling with Delphi/RAD Studio, run from a terminal:

```powershell
.\AJP2009H594.exe
```

Baseline: IP3 is zero and the extension should be inactive.

```powershell
.\AJP2009H594.exe 0.01 0 0
```

Direct IP3R-only: 10 uM IP3, AC disabled, PKA activation disabled. Expected effect should be small, matching the MATLAB finding that direct IP3R release alone was barely visible.

```powershell
.\AJP2009H594.exe 0.01
```

Full IP3R + AC/cAMP/PKA: 10 uM IP3 with default signaling enabled. Expected effect should be visibly larger than direct-only.

Output is written to:

```text
C:\Users\Public\Vm.txt
```

Columns are:

```text
time_ms, Vm_mV, cAMP_IP3_uM, PKA_act_IP3, jIP3rel_mM_per_ms
```

## Notes

The spatial `SANC_CRU_EachRyR` model has not been modified by this common-pool implementation. The common-pool model should be used first to validate the Pascal translation of the MATLAB equations, then the mechanism should be ported into the voxel/CRU model using local CRU Ca and jSR variables.
