# SANC_CRU_EachRyR Integration Audit

Date: 2026-05-19

## Summary

This folder is a Delphi/VCL application, not MATLAB.

The current model is not the original 29-ODE common-pool Maltsev configuration. It is a spatial voxel/CRU model that keeps several Maltsev-style membrane currents but replaces the common-pool SR release with local subspace/ring/core Ca arrays and per-CRU RyR release dynamics.

The IP3R -> AC/cAMP/PKA extension is not already implemented in this folder.

## Build/UI Files Present

Present:

- `SABCmodel.dpr`: Delphi program entry point.
- `SABCmodel.dproj`: Delphi project file.
- `SABCmodel.res`: resource file.
- `*.pas`: source units.
- `*.dfm`: VCL form/UI resource files.
- `Win64/Debug/SABCmodel.exe`: existing built executable.
- `Win64/Debug/*.dcu`: previous compiled units.

Main source/UI units listed in `SABCmodel.dproj`:

- `uSANCmodel.pas` / `uSANCmodel.dfm`: main model and main form.
- `parameters.pas`: global parameters, state variables, CRU/voxel structures.
- `uParams.pas` / `uParams.dfm`: parameter UI form.
- `uImage.pas` / `uImage.dfm`: spatial image/output UI.
- `UPlot2.pas` / `UPlot2.dfm`: plotting UI.
- `uTest.pas` / `uTest.dfm`: testing/voltage-clamp/CRU test UI.
- `uLoop.pas` / `uLoop.dfm`: parameter-loop UI.

## Toolchain Status

The project targets Delphi/VCL, Win64 Debug by default. A previous executable exists, but no Delphi compiler was found on PATH during this audit:

- `msbuild`: not found on PATH.
- `dcc64`: not found on PATH.

To rebuild and visually edit the UI, install Embarcadero Delphi/RAD Studio with VCL support. A text editor can modify `.pas` and `.dfm`, but the changes cannot be compiled/validated here unless Delphi build tools are installed.

## Is This the 29-ODE Model?

No.

The original common-pool MATLAB model has a 29-element state vector. This Delphi project uses a spatial hybrid formulation:

- Local subspace Ca array: `ArSubCyt`
- Local ring cytosol Ca array: `ArRingCyt`
- Local ring FSR Ca array: `ArRingFSR`
- Core Ca state: `CoreCyt`, `CoreFSR`
- Per-CRU objects: `ArCRU[]`
- Per-CRU jSR Ca: `ArCRU[CRUi].CajSR1`
- Per-CRU open/closed spark state: `Open`, `TimeOpen`, `TimeClosed`
- Per-CRU release current: `Ispark`

Membrane voltage is still updated as a scalar:

```pascal
Im:=ICaL+ICaT+IKr+IKs+Ito+Isus+I_f+INaK+INCX+IbCa+Iext;
dVdt:= -Im/Cm;
Vm := Vm + dVdt * TimeTick;
```

So the model is extended/restructured relative to the 29-ODE version. It is not simply reduced or extended to 31 ODEs. It is a spatial voxel model with many local dynamic variables plus scalar membrane gating variables.

## Existing Voxel/Each-RyR Implementation

The voxel/CRU implementation is active and should be preserved.

Important structures:

- `voxel_in_CRU_type`: stores voxel coordinates and number of RyRs in that voxel.
- `CRU_type`: stores per-CRU geometry, RyR number, voxel list, jSR Ca, open state, and spark current.
- `ArCRU`: array of all CRUs.

Important routines:

- `Set_CRUs`: creates CRUs from the dSTORM/RyR size distribution.
- `Calculate_CRU_parameters`: computes per-CRU volumes, RyR counts, and release constants.
- `Do_CRUs`: handles stochastic CRU opening, spark current, jSR depletion, and Ca injection.
- `Do_dCa_dyadic_space`: injects Ca into each voxel belonging to a CRU.
- `Do_Diffusion_fSR_jSR`: connects ring FSR voxels to per-CRU jSR.
- `Do_Update_Ca`: applies accumulated local Ca changes to the arrays.

Any IP3R implementation must inject/release Ca through this spatial machinery, not replace it with a common-pool `Casub` equation.

## Current Biochemical Signaling Status

Searches found no existing IP3/cAMP/PKA implementation in active source files.

The only `CaM` references in active source are Ca buffering comments/routines, not a cAMP/PKA signaling model.

There is a simple existing beta-adrenergic switch in `uSANCmodel.pas` that directly scales:

- `gCaL`
- `V_Ih12`
- `gKr`
- `Pup`

This is not a dynamic AC/cAMP/PKA model.

## Recommended Integration Approach

Do not port the MATLAB 31-state code literally. Instead, add a spatial-compatible signaling module:

1. Add global signaling parameters and states in `parameters.pas`:
   - `IP3_apply`
   - `IP3_mM`
   - `kIP3`
   - `KdIP3`
   - `KmIP3Ca`
   - `kiIP3Ca`
   - `nIP3`
   - `cAMP_IP3`
   - `PKA_act_IP3`
   - `kAC`, `KmAC_CaM`, `nAC`, `kPDE`, `KmPDE`, `kPKA_on`, `KmPKA_cAMP`, `nPKA`
   - target factors: `PLB_phos_max`, `RyR_phos_max`, `ICaL_phos_max`, `If_phos_max`

2. Add UI controls in `uParams.dfm/uParams.pas`:
   - enable IP3R/AC/PKA checkbox,
   - IP3 concentration,
   - optional AC/PKA parameter edits,
   - option to disable AC/PKA for direct-IP3R-only validation.

3. Read those controls in `Read_Interface`.

4. Initialize `cAMP_IP3` and `PKA_act_IP3` in `Set_initial_values`.

5. Add a `Do_IP3R_and_AC_PKA` routine after CRU Ca release but before `Do_Update_Ca`, so it can:
   - compute local IP3R release from each CRU using `CajSR1` and local `ArSubCyt[y_CM,x_CM]`,
   - deplete each CRU's `CajSR1`,
   - inject released Ca via `Do_dCa_dyadic_space`,
   - compute a global or averaged CaM/AC signal,
   - update `cAMP_IP3` and `PKA_act_IP3`.

6. Apply PKA factors in the existing spatial model:
   - SERCA: scale `Pup` or the SERCA flux by `PLB_phos_factor`.
   - RyR/CRU release: scale CRU firing probability and/or `Ispark_at_1mM_CaJSR1` cautiously.
   - ICaL: scale `gCaL`/per-CRU `CRUgCav12/CRUgCav13`.
   - If: shift `V_Ih12` and/or scale `gh`.

7. Preserve all voxel arrays and per-CRU fields.

## Validation Needed After Implementation

Minimum validation:

- Baseline unchanged when IP3 is disabled.
- IP3 direct release only has small effect.
- IP3 + AC/cAMP/PKA has visible rate acceleration.
- CRU/RyR statistics still export.
- Spatial images still render.
- Existing beta-adrenergic UI behavior is not broken.

