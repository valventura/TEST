function report = validateDelphiCRUNetwork(cru)
% validateDelphiCRUNetwork  Sanity checks for Delphi-style CRU placement.

report = struct();
report.totalRyRsFromCRUs = sum(cru.NRyR);
report.totalRyRsFromVoxels = sum(cru.flat.voxelRyR);
report.totalCRUsFromArray = numel(cru.CRUs);
report.totalVoxelsFromCRUs = sum(cru.NVoxels);
report.allVoxelRyRWithinLimit = all(cru.flat.voxelRyR >= 1 & cru.flat.voxelRyR <= 16);
report.totalRyRsMatch = report.totalRyRsFromCRUs == report.totalRyRsFromVoxels && ...
    report.totalRyRsFromCRUs == cru.totalRyRs;
report.totalCRUsMatch = report.totalCRUsFromArray == cru.totalCRUs;
report.totalVoxelsMatch = report.totalVoxelsFromCRUs == cru.NvoxelsInAllCRUs;

histCounts = accumarray(cru.NRyR + 1, 1, size(cru.histogram.modelCruCount));
report.histogramMatch = isequal(histCounts(:), cru.histogram.modelCruCount(:));

[report.uniqueVoxels, report.noInterCRUNeighborOverlap] = validateOccupancy(cru);
report.ok = report.totalRyRsMatch && report.totalCRUsMatch && ...
    report.totalVoxelsMatch && report.histogramMatch && ...
    report.uniqueVoxels && report.noInterCRUNeighborOverlap && ...
    report.allVoxelRyRWithinLimit;
end

function [uniqueVoxels, noInterCRUNeighborOverlap] = validateOccupancy(cru)
xGridLen = cru.geometry.xGridLen;
yGridLen = cru.geometry.yGridLen;
flatIndex = sub2ind([yGridLen, xGridLen], cru.flat.voxelY + 1, cru.flat.voxelX + 1);
uniqueVoxels = numel(unique(flatIndex)) == numel(flatIndex);

occupancy = zeros(yGridLen, xGridLen);
for i = 1:height(cru.flat)
    occupancy(cru.flat.voxelY(i) + 1, cru.flat.voxelX(i) + 1) = cru.flat.cruIndex(i);
end

noInterCRUNeighborOverlap = true;
for i = 1:height(cru.flat)
    thisCRU = cru.flat.cruIndex(i);
    x0 = cru.flat.voxelX(i);
    y0 = cru.flat.voxelY(i);
    for dx = -1:1
        for dy = -1:1
            if dx == 0 && dy == 0
                continue;
            end
            x = mod(x0 + dx, xGridLen);
            y = mod(y0 + dy, yGridLen);
            neighborCRU = occupancy(y + 1, x + 1);
            if neighborCRU ~= 0 && neighborCRU ~= thisCRU
                noInterCRUNeighborOverlap = false;
                return;
            end
        end
    end
end
end
