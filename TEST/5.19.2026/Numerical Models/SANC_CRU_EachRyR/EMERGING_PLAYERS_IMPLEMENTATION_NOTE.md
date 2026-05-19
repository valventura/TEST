# Emerging Players Implementation Note

This note documents the first-pass implementation of Victor's requested additional players in the spatial `SANC_CRU_EachRyR` Delphi model.

## UI Controls

The parameter form now includes an `Emerging players` group with controls for:

- SOCE: enable checkbox, `gSOCE`, `KdSOCE`
- PIEZO: enable checkbox, `gPIEZO`, `stretch`
- IP3R: enable checkbox, `IP3`, `kIP3`
- IP3 AC/cAMP/PKA amplification: enable checkbox

The earlier SK controls remain above this group:

- Enable SK Ca-K current
- `gSK`
- `KmSK`
- `nSK`

## Spatial Implementation

The implementation preserves the existing voxel/CRU model.

- SK uses mean subspace Ca to compute a whole-cell SK current.
- SOCE senses mean SR Ca and adds a nonselective inward current, with 40% treated as Ca entry distributed over subspace voxels.
- PIEZO uses the stretch activation parameter and adds a nonselective inward current, with 40% treated as Ca entry distributed over subspace voxels.
- IP3R computes local release for each CRU using that CRU's `CajSR1` and local subspace Ca at the CRU Ca sensor voxel. Released Ca is injected through `Do_dCa_dyadic_space`.
- Optional IP3 AC/cAMP/PKA signaling updates `cAMP_IP3` and `PKA_act_IP3`.

## PKA Targets

When IP3 AC/cAMP/PKA amplification is enabled, PKA activity modulates:

- SERCA via `Pup`
- RyR/spark release amplitude
- ICaL amplitude
- If activation/conductance

## Validation Status

The source has been edited, but this machine's command-line Delphi build still reports:

```text
This version of the product does not support command line compiling.
```

Final syntax validation must therefore be done from the RAD Studio IDE using:

```text
Project > Build SABCmodel
```

Target:

```text
Debug, Win64
```

Recommended simulation checks after a successful IDE build:

1. Baseline: all emerging-player checkboxes off except optional SK baseline.
2. SK block: uncheck `Enable SK Ca-K current`.
3. SOCE: enable SOCE under low-SR/SERCA-stress conditions.
4. PIEZO: enable PIEZO and raise `stretch` above 1.1.
5. IP3 direct: enable IP3R, leave AC/cAMP/PKA unchecked.
6. IP3 amplified: enable IP3R and AC/cAMP/PKA; compare against direct IP3R.

## SK Pharmacology and Parameterization

The SK current currently represents an apamin-sensitive SK1-3-like Ca-activated K
current:

```text
ISK = Cm * gSK * SK_act * (Vm - EK)
SK_act = Casub^nSK / (Casub^nSK + KmSK^nSK)
```

Default implementation values:

```text
gSK  = 0.008 nS/pF
KmSK = 0.0005 mM
nSK  = 4
```

These are conservative modeling values for the rabbit SANC single-cell spatial
CRU model. They should be treated as a starting density, not a measured density
for this specific implementation.

Literature anchors:

- Apamin is the clearest SK1-3 blocker for rabbit SAN-style validation. Chen
  et al. reported that apamin at 1-10 nM reduced rabbit SAN spontaneous
  activity from about 2.8 Hz to 2.4 Hz and reduced isolated rabbit SAN myocyte
  activity by about 25 +/- 8%.
- Review-level pharmacology supports apamin as the prototypical SK blocker.
  Other SK1-3 inhibitors/modulators include UCL1684, UCL1848, dequalinium, and
  NS8593. NS8593 is a useful conceptual match for changing apparent Ca
  sensitivity because it shifts SK Ca activation rightward rather than simply
  reducing maximal conductance.
- SK activators/positive modulators include CyPPA, NS309, SKA-31, 1-EBIO, and
  DCEBIO. These are useful for simulated gain-of-function sensitivity tests,
  but they are not SAN-specific calibrators.
- SK4/KCa3.1 is related but distinct. TRAM-34, clotrimazole, and senicapoc are
  SK4/KCa3.1 blockers, not direct SK1-3 blockers. Haron-Khun et al. identified
  SK4/KCa3.1 in SAN and CPVT-related pacemaker contexts and showed that
  TRAM-34/clotrimazole reduced arrhythmic features. Those data support the
  biological importance of Ca-activated K currents but should not be used as a
  direct `gSK` fit unless a separate SK4 current is implemented.

Recommended SK sensitivity analysis:

```text
gSK  sweep: 0, 0.004, 0.008, 0.012, 0.016, 0.020, 0.024 nS/pF
KmSK sweep: 0.00025, 0.0005, 0.0010 mM
nSK  sweep: 2, 4, 6
```

Functional target:

```text
Apamin/SK block should produce a measurable rate change and AP-shape change.
A reasonable calibration target is approximately 10-25% reduction in firing
rate when SK is blocked or, conversely, stabilization/slowing when SK density is
increased. The exact target depends on species, preparation, beta-adrenergic
state, and whether the modeled current is SK1-3 or SK4.
```

Parameters still requiring direct experimental derivation for this exact rabbit
SANC single-cell model:

- Single-cell SK current density in isolated rabbit SANCs, ideally measured by
  whole-cell patch clamp as apamin-sensitive current in pA/pF under
  physiological rabbit SANC voltage trajectories.
- Spatial localization of SK channels relative to CRUs and Cav/NCX membrane
  domains.
- Local Ca sensor source: subspace Ca, bulk cytosolic Ca, or microdomain Ca.
- Isoform mix: SK1/2/3 versus SK4/KCa3.1 versus BK/KCa1.1.
- Drug-specific block curves in SAN cells: apamin IC50 for SK1-3, TRAM-34 or
  senicapoc IC50 only if SK4 is separately modeled.
- Whether SK current primarily stabilizes normal automaticity, suppresses Ca
  driven arrhythmia, or both under beta-adrenergic stimulation.
