function [fig, PlotData] = PlotModelFirstFormalUnitDecisionHeatmap(HeatmapData, options)
arguments
	HeatmapData (1, 1) struct
	options.YLabel {mustBeTextScalar} = ""
	options.ColorbarLabel {mustBeTextScalar} = "ΔF"
	options.FigureName {mustBeTextScalar} = "Model first formal unit decision heatmap"
end

if isfield(HeatmapData, 'ConditionData')
	numConditions = numel(HeatmapData.ConditionData);
	laneCells = cell(1, numConditions);
	for conditionIndex = 1:numConditions
		laneCells{conditionIndex} = HeatmapData.ConditionData{conditionIndex}.MedianDelta;
	end
	laneData = cat(3, laneCells{:});
else
	laneData = cat(3, HeatmapData.Naive.MedianDelta, HeatmapData.Transfer.MedianDelta);
end
displayNames = iDisplayNames(HeatmapData, size(laneData, 3));
sortedLaneData = nan(size(laneData));
sortIndex = nan(size(laneData, 1), size(laneData, 3));
sortKey = nan(size(laneData, 1), size(laneData, 3));
for conditionIndex = 1:size(laneData, 3)
	conditionLaneData = laneData(:, :, conditionIndex);
	conditionLaneDataForSort = conditionLaneData;
	conditionLaneDataForSort(~isfinite(conditionLaneDataForSort)) = 0;
	conditionSortKey = trapz(HeatmapData.Iterations, conditionLaneDataForSort, 2);
	conditionSortKey(~isfinite(conditionSortKey)) = -inf;
	[~, conditionSortIndex] = sort(conditionSortKey, 'descend');
	sortedLaneData(:, :, conditionIndex) = conditionLaneData(conditionSortIndex, :);
	sortIndex(:, conditionIndex) = conditionSortIndex;
	sortKey(:, conditionIndex) = conditionSortKey;
end
laneData = sortedLaneData;

negativeValue = min(laneData, [], 'all', 'omitnan');
positiveValue = max(laneData, [], 'all', 'omitnan');
if ~isfinite(negativeValue)
	negativeValue = -1;
end
if ~isfinite(positiveValue)
	positiveValue = 1;
end
colorLimitLowAbs = sqrt(abs(min(negativeValue, 0)));
colorLimitHighAbs = sqrt(abs(max(positiveValue, 0)));
colorLimits = [-colorLimitLowAbs, colorLimitHighAbs];

fig = figure('Color', 'w', 'Name', char(options.FigureName));
fig.Units = 'centimeters';
fig.Position(3:4) = [11, 8];

layout = tiledlayout(fig, 1, size(laneData, 3), 'TileSpacing', 'tight', 'Padding', 'tight');
[~, axesList] = UniExp.LanearHeatmap( ...
	laneData, ...
	SubTitles=displayNames, ...
	Flags=[UniExp.Flags.HideYAxis, UniExp.Flags.SymmetricColormap], ...
	CLim=colorLimits, ...
	Layout=layout, ...
	ImagescStyle={'XData', [HeatmapData.Iterations(1), HeatmapData.Iterations(end)]}, ...
	LMHColor=[0,0,255; 1,1,1; 255,0,0]);

if strlength(string(options.YLabel)) == 0
	yLabelText = sprintf('%d cells', size(laneData, 1));
else
	yLabelText = char(options.YLabel);
end
ylabel(layout, yLabelText, 'FontSize', 12);

colorbarHandle = colorbar;
colorbarHandle.Layout.Tile = 'east';
colorbarHandle.Label.String = char(options.ColorbarLabel);
colorbarHandle.Box = 'off';

PlotData = struct();
PlotData.LaneData = laneData;
PlotData.SortIndex = sortIndex;
PlotData.SortKey = sortKey;
PlotData.CLim = colorLimits;
PlotData.YLabel = string(yLabelText);
PlotData.ColorbarLabel = string(options.ColorbarLabel);
PlotData.Axes = axesList;
end

function displayNames = iDisplayNames(HeatmapData, numConditions)
if isfield(HeatmapData, 'DisplayNames')
	displayNames = string(HeatmapData.DisplayNames);
else
	displayNames = "Condition " + string(1:numConditions);
end
displayNames = reshape(displayNames, 1, []);
if numel(displayNames) ~= numConditions
	error('PlotModelFirstFormalUnitDecisionHeatmap:DisplayNameCountMismatch', 'Expected %d display names, got %d.', numConditions, numel(displayNames));
end
end

function iSetCueTickLabel(ax)
tickValues = ax.XTick;
tickLabels = string(ax.XTickLabel);
if numel(tickLabels) ~= numel(tickValues)
	tickLabels = string(tickValues);
end
zeroTickIndex = find(abs(tickValues) <= 10 * eps(max(1, max(abs(tickValues)))), 1);
if isempty(zeroTickIndex)
	return;
end
tickLabels(zeroTickIndex) = "Cue";
ax.XTickLabel = cellstr(tickLabels);
end
