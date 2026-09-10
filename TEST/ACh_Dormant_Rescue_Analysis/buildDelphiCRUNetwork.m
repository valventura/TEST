function cru = buildDelphiCRUNetwork(histogramFile, sheetName, options)
% buildDelphiCRUNetwork  Port of Delphi SANC_CRU_EachRyR CRU placement.
%
% The input histogram is two columns: exact RyRs per CRU, CRU count.
% Coordinates are stored as Delphi-style zero-based grid indices.

if nargin < 1 || isempty(histogramFile)
    localHistogramFile = fullfile(fileparts(mfilename('fullpath')), 'experimental_data', 'Distributions.xlsx');
    if exist(localHistogramFile, 'file')
        histogramFile = localHistogramFile;
    else
        histogramFile = fullfile(getenv('USERPROFILE'), 'Downloads', 'Distributions.xlsx');
    end
end
if nargin < 2 || isempty(sheetName)
    sheetName = 'control c21';
end
if nargin < 3 || isempty(options)
    options = struct();
end

options = setDefaultOptions(options);
[ryrPerCRU, cruCount] = readCRUHistogram(histogramFile, sheetName);
geometry = computeDelphiGeometry(options);

histTotalCRUs = sum(cruCount);
histTotalRyRs = sum(ryrPerCRU .* cruCount);
if histTotalRyRs <= 0
    error('buildDelphiCRUNetwork:EmptyHistogram', ...
        'The CRU histogram contains no RyRs.');
end

if options.fixRyRDensity
    targetTotalRyRs = round(options.ryrDensity_per_mkm2 * geometry.S_cell_mkm2);
    density_per_mkm2 = options.ryrDensity_per_mkm2;
else
    density_per_mkm2 = histTotalRyRs / options.dstormSurfaceArea_mkm2;
    targetTotalRyRs = round(density_per_mkm2 * geometry.S_cell_mkm2);
end

yScaling = targetTotalRyRs / histTotalRyRs;
modelCruCount = round(yScaling .* cruCount);
cruRyR = expandHistogramDescending(ryrPerCRU, modelCruCount);
nCRUs = numel(cruRyR);

if ~isempty(options.randomSeed)
    oldRng = rng;
    cleanupObj = onCleanup(@() rng(oldRng));
    rng(options.randomSeed, 'twister');
end

vacant = true(geometry.yGridLen, geometry.xGridLen);
cruArray = repmat(emptyCRU(), nCRUs, 1);

for cruIndex = 1:nCRUs
    placed = false;
    for attempt = 1:options.maxPlacementAttempts
        x0 = randi(geometry.xGridLen) - 1;
        y0 = randi(geometry.yGridLen) - 1;
        candidate = createOneCRU(cruRyR(cruIndex), x0, y0, geometry, options);
        if noOverlap(candidate, vacant, geometry)
            candidate.placementAttempts = attempt;
            cruArray(cruIndex) = candidate;
            vacant = markOccupied(candidate, vacant);
            placed = true;
            break;
        end
    end

    if ~placed
        error('buildDelphiCRUNetwork:PlacementFailed', ...
            'Could not place CRU %d of %d without overlap.', cruIndex, nCRUs);
    end
end

[flat, totals] = flattenCRUs(cruArray);

cru = struct();
cru.enabled = true;
cru.source = struct('file', histogramFile, 'sheet', sheetName);
cru.options = options;
cru.geometry = geometry;
cru.histogram = struct( ...
    'ryrPerCRU', ryrPerCRU, ...
    'cruCount', cruCount, ...
    'totalCRUs', histTotalCRUs, ...
    'totalRyRs', histTotalRyRs, ...
    'averageRyRPerCRU', histTotalRyRs / histTotalCRUs, ...
    'modelCruCount', modelCruCount, ...
    'yScaling', yScaling, ...
    'targetTotalRyRs', targetTotalRyRs, ...
    'density_per_mkm2', density_per_mkm2);
cru.CRUs = cruArray;
cru.NRyR = [cruArray.NRyR]';
cru.NVoxels = [cruArray.NVoxels]';
cru.x_CM = [cruArray.x_CM]';
cru.y_CM = [cruArray.y_CM]';
cru.flat = flat;
cru.totalCRUs = nCRUs;
cru.totalRyRs = totals.totalRyRs;
cru.NvoxelsInAllCRUs = totals.totalVoxels;
cru.maxRyRInCRU = max(cru.NRyR);
cru.minRyRInCRU = min(cru.NRyR);
cru.maxVoxelsInCRU = max(cru.NVoxels);
cru.minVoxelsInCRU = min(cru.NVoxels);
cru.averageRyRPerCRU = cru.totalRyRs / cru.totalCRUs;
cru.V_JSR_total_mkm3 = cru.totalRyRs * options.gridSzRyR_mkm^2 * options.jSRDepth_mkm;
cru.V_JSR_total_liter = cru.V_JSR_total_mkm3 * 1e-15;
cru.V_JSR_total_pL = cru.V_JSR_total_mkm3 * 1e-3;

end

function options = setDefaultOptions(options)
defaults = struct();
defaults.L_cell_approx_mkm = 54;
defaults.R_cell_approx_mkm = 3.5;
defaults.gridSz_mkm = 0.12;
defaults.gridSzRyR_mkm = 0.03;
defaults.subDepth_mkm = 0.02;
defaults.jSRDepth_mkm = 0.06;
defaults.voxelRingGridSizeX = 3;
defaults.voxelRingGridSizeY = 3;
defaults.voxelRingDepth_mkm = 0.8;
defaults.vCytPart = 0.46;
defaults.vFSRPart = 0.035;
defaults.ryrDensity_per_mkm2 = 67.65;
defaults.fixRyRDensity = true;
defaults.dstormSurfaceArea_mkm2 = 314.2;
defaults.randomRotation = true;
defaults.randomSeed = 1;
defaults.maxPlacementAttempts = 100000;
defaults.Iryr_at_1mM_CaJSR = 0.35;

names = fieldnames(defaults);
for i = 1:numel(names)
    name = names{i};
    if ~isfield(options, name) || isempty(options.(name))
        options.(name) = defaults.(name);
    end
end
end

function [ryrPerCRU, cruCount] = readCRUHistogram(histogramFile, sheetName)
if ~exist(histogramFile, 'file')
    error('buildDelphiCRUNetwork:MissingHistogram', ...
        'Histogram file not found: %s', histogramFile);
end

try
    histData = readmatrix(histogramFile, 'Sheet', sheetName);
catch
    histData = xlsread(histogramFile, sheetName); %#ok<XLSRD>
end

if size(histData, 2) < 2
    error('buildDelphiCRUNetwork:BadHistogram', ...
        'Histogram sheet must have at least two numeric columns.');
end

histData = histData(:, 1:2);
histData = histData(~all(isnan(histData), 2), :);
histData = histData(~any(isnan(histData), 2), :);

ryrPerCRU = histData(:, 1);
cruCount = histData(:, 2);

if any(ryrPerCRU < 0) || any(cruCount < 0)
    error('buildDelphiCRUNetwork:BadHistogram', ...
        'RyR bins and CRU counts must be non-negative.');
end
if any(abs(ryrPerCRU - round(ryrPerCRU)) > 1e-9) || ...
        any(abs(cruCount - round(cruCount)) > 1e-9)
    error('buildDelphiCRUNetwork:BadHistogram', ...
        'RyR bins and CRU counts must be integer-valued.');
end

ryrPerCRU = round(ryrPerCRU(:));
cruCount = round(cruCount(:));
end

function geometry = computeDelphiGeometry(options)
geometry = struct();
geometry.xGridLen = floor(options.L_cell_approx_mkm / options.gridSz_mkm);
geometry.L_cross_perimeter_approx_mkm = 2 * pi * options.R_cell_approx_mkm;
geometry.yGridLen = floor(geometry.L_cross_perimeter_approx_mkm / options.gridSz_mkm);
geometry.Num_Sub_voxels = geometry.xGridLen * geometry.yGridLen;
geometry.L_cell_mkm = geometry.xGridLen * options.gridSz_mkm;
geometry.L_cross_mkm = geometry.yGridLen * options.gridSz_mkm;
geometry.R_cell_mkm = geometry.L_cross_mkm / (2 * pi);
geometry.S_cell_mkm2 = geometry.L_cell_mkm * geometry.L_cross_mkm;
geometry.V_cell_mkm3 = pi * geometry.R_cell_mkm^2 * geometry.L_cell_mkm;
geometry.V_sub_mkm3 = 2 * pi * options.subDepth_mkm * ...
    (geometry.R_cell_mkm - options.subDepth_mkm / 2) * geometry.L_cell_mkm;
geometry.V_sub_pL = geometry.V_sub_mkm3 * 1e-3;
geometry.R_core_mkm = geometry.R_cell_mkm - ...
    options.voxelRingDepth_mkm - options.subDepth_mkm;
geometry.V_ring_mkm3 = pi * (geometry.R_cell_mkm - options.subDepth_mkm)^2 * ...
    geometry.L_cell_mkm - pi * geometry.R_core_mkm^2 * geometry.L_cell_mkm;

voxelSub = struct();
voxelSub.SzX = 1;
voxelSub.SzY = 1;
voxelSub.NvoxX = geometry.xGridLen;
voxelSub.NvoxY = geometry.yGridLen;
voxelSub.V1_mkm3 = geometry.V_sub_mkm3 / geometry.Num_Sub_voxels;
voxelSub.V1_liters = geometry.V_sub_mkm3 * 1e-15 / geometry.Num_Sub_voxels;
voxelSub.dX_mkm = options.gridSz_mkm;
voxelSub.dY_mkm = 2 * (geometry.R_cell_mkm - options.subDepth_mkm / 2) * ...
    sin(2 * pi / (voxelSub.NvoxY * 2));
geometry.VoxelSub = voxelSub;

voxelRing = struct();
voxelRing.SzX = options.voxelRingGridSizeX;
voxelRing.SzY = options.voxelRingGridSizeY;
voxelRing.NvoxX = floor(geometry.xGridLen / voxelRing.SzX);
voxelRing.NvoxY = floor(geometry.yGridLen / voxelRing.SzY);
voxelRing.Num_Ring_voxels = voxelRing.NvoxX * voxelRing.NvoxY;
voxelRing.V1_mkm3 = geometry.V_ring_mkm3 / voxelRing.Num_Ring_voxels;
voxelRing.V1_liters = geometry.V_ring_mkm3 * 1e-15 / voxelRing.Num_Ring_voxels;
voxelRing.dX_mkm = voxelRing.SzX * options.gridSz_mkm;
voxelRing.dY_mkm = 2 * (geometry.R_core_mkm + options.voxelRingDepth_mkm / 2) * ...
    sin(2 * pi / (voxelRing.NvoxY * 2));
geometry.VoxelRing = voxelRing;
end

function cruRyR = expandHistogramDescending(ryrPerCRU, modelCruCount)
cruRyR = zeros(sum(modelCruCount(ryrPerCRU > 0)), 1);
next = 1;
for i = numel(ryrPerCRU):-1:1
    n = modelCruCount(i);
    if ryrPerCRU(i) <= 0 || n <= 0
        continue;
    end
    cruRyR(next:next + n - 1) = ryrPerCRU(i);
    next = next + n;
end
end

function cru = emptyCRU()
cru = struct( ...
    'NRyR', 0, ...
    'NVoxels', 0, ...
    'SizeMax', 0, ...
    'x_CM', 0, ...
    'y_CM', 0, ...
    'voxelX', [], ...
    'voxelY', [], ...
    'voxelRyR', [], ...
    'rotation', 1, ...
    'placementAttempts', 0, ...
    'JSR1_volume_mkm3', 0, ...
    'JSR1_volume_liter', 0, ...
    'Dyadic_volume_liter', 0, ...
    'Ispark_at_1mM_CaJSR1', 0);
end

function cru = createOneCRU(nRyR, x0, y0, geometry, options)
nVoxels = ceil(nRyR / 16);
sizeMax = ceil(sqrt(nVoxels));

if options.randomRotation
    rotation = randi(4);
else
    rotation = 1;
end

switch rotation
    case 1
        iVals = 0:sizeMax - 1;
        jVals = 0:sizeMax - 1;
    case 2
        iVals = sizeMax - 1:-1:0;
        jVals = 0:sizeMax - 1;
    case 3
        iVals = 0:sizeMax - 1;
        jVals = sizeMax - 1:-1:0;
    otherwise
        iVals = sizeMax - 1:-1:0;
        jVals = sizeMax - 1:-1:0;
end

voxelX = zeros(nVoxels, 1);
voxelY = zeros(nVoxels, 1);
voxelRyR = zeros(nVoxels, 1);
remainingRyR = nRyR;
voxelIndex = 0;

for i = iVals
    for j = jVals
        if remainingRyR <= 0
            continue;
        end
        voxelIndex = voxelIndex + 1;
        voxelX(voxelIndex) = x0 + i;
        voxelY(voxelIndex) = y0 + j;
        voxelRyR(voxelIndex) = min(remainingRyR, 16);
        remainingRyR = remainingRyR - 16;
    end
end

cmIndex = findCenterMassVoxel(voxelX, voxelY, voxelRyR, nRyR);
voxelX = wrap0(voxelX, geometry.xGridLen);
voxelY = wrap0(voxelY, geometry.yGridLen);

cru = emptyCRU();
cru.NRyR = nRyR;
cru.NVoxels = nVoxels;
cru.SizeMax = sizeMax;
cru.x_CM = voxelX(cmIndex);
cru.y_CM = voxelY(cmIndex);
cru.voxelX = voxelX;
cru.voxelY = voxelY;
cru.voxelRyR = voxelRyR;
cru.rotation = rotation;
cru.JSR1_volume_mkm3 = nRyR * options.gridSzRyR_mkm^2 * options.jSRDepth_mkm;
cru.JSR1_volume_liter = cru.JSR1_volume_mkm3 * 1e-15;
cru.Dyadic_volume_liter = nVoxels * geometry.VoxelSub.V1_liters * options.vCytPart;
cru.Ispark_at_1mM_CaJSR1 = nRyR * options.Iryr_at_1mM_CaJSR;
end

function cmIndex = findCenterMassVoxel(voxelX, voxelY, voxelRyR, nRyR)
xCenter = sum(voxelRyR .* voxelX) / nRyR;
yCenter = sum(voxelRyR .* voxelY) / nRyR;
distances = sqrt((xCenter - voxelX).^2 + (yCenter - voxelY).^2);
[~, cmIndex] = min(distances);
end

function tf = noOverlap(cru, vacant, geometry)
tf = true;
for voxelIndex = 1:cru.NVoxels
    x0 = cru.voxelX(voxelIndex);
    y0 = cru.voxelY(voxelIndex);
    for dx = -1:1
        for dy = -1:1
            x = wrap0(x0 + dx, geometry.xGridLen);
            y = wrap0(y0 + dy, geometry.yGridLen);
            if ~vacant(y + 1, x + 1)
                tf = false;
                return;
            end
        end
    end
end
end

function vacant = markOccupied(cru, vacant)
for voxelIndex = 1:cru.NVoxels
    vacant(cru.voxelY(voxelIndex) + 1, cru.voxelX(voxelIndex) + 1) = false;
end
end

function value = wrap0(value, gridSize)
value = mod(value, gridSize);
end

function [flat, totals] = flattenCRUs(cruArray)
totalVoxels = sum([cruArray.NVoxels]);
cruIndex = zeros(totalVoxels, 1);
voxelX = zeros(totalVoxels, 1);
voxelY = zeros(totalVoxels, 1);
voxelRyR = zeros(totalVoxels, 1);
rotation = zeros(totalVoxels, 1);

next = 1;
for i = 1:numel(cruArray)
    n = cruArray(i).NVoxels;
    rows = next:next + n - 1;
    cruIndex(rows) = i;
    voxelX(rows) = cruArray(i).voxelX;
    voxelY(rows) = cruArray(i).voxelY;
    voxelRyR(rows) = cruArray(i).voxelRyR;
    rotation(rows) = cruArray(i).rotation;
    next = next + n;
end

flat = table(cruIndex, voxelX, voxelY, voxelRyR, rotation);
totals = struct();
totals.totalVoxels = totalVoxels;
totals.totalRyRs = sum(voxelRyR);
end
