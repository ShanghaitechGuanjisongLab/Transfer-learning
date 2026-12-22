% English Fig4D: response heterogeneity across Naive / Transfer / Gap 7d cohorts, split by cortical layer.
% 样式参考 Fig5H，使用上下两个二维分组表比较 Naive 与 Transfer、Naive 与 Gap 7d。
% 使用达标前的光水成像会话计算逐鼠逐层 RH，仅剩一个会话的鼠也纳入。
%
% 每个二维表的行是层，列是两个队列；每个 tile 显示逐鼠散点、均值柱和误差棒。
% Each panel uses a full two-way ANOVA (layer x cohort) and Tukey-Kramer comparisons.
% Colors are semantic constants ColorNaiveLight/Color12h/Color7d (RGB 0-255, scaled to [0,1]).
%
% Output: English_Fig4D_HeterogeneityByLayer_Naive12h7d.svg
%
% Keep this as a script. Run/F5 in MATLAB Editor.

thisDir = fileparts(mfilename('fullpath'));
if ~exist('TransferLearning', 'class') || ~exist('UniExp.DataSet', 'class')
	prjFile = fullfile(thisDir, '..', 'Transferlearning.prj');
	if exist(prjFile, 'file')
		matlab.project.loadProject(prjFile);
	end
end

cohorts = ["Naive", "Transfer", "Gap7d"];
layers = ["MOp2/3", "MOp5"];
NaiveSessions = TransferLearning.DelayComparison.CohortBlocks("UndelayedRecordingNaive");
TransferSessions = TransferLearning.DelayComparison.CohortBlocks("UndelayedRecordingTransfer");
GapDS = TransferLearning.Vacation7();
GapSessions = TransferLearning.DelayComparison.LightSessionTable(GapDS, "LightWater", "Transfer", "Final");
NaiveSessions = TransferLearning.DelayComparison.ExcludeCeilingSessions(NaiveSessions, MinSessions=1);
TransferSessions = TransferLearning.DelayComparison.ExcludeCeilingSessions(TransferSessions, MinSessions=1);
GapSessions = TransferLearning.DelayComparison.ExcludeCeilingSessions(GapSessions, MinSessions=1);
H = [iCohortRH(TransferLearning.LightAudioBaseline(), NaiveSessions(NaiveSessions.Source == "LightAudioBaseline", :), cohorts(1)); ...
	iCohortRH(TransferLearning.LAInterspersed(), NaiveSessions(NaiveSessions.Source == "LAInterspersed", :), cohorts(1)); ...
	iCohortRH(TransferLearning.AudioLightBaseline(), TransferSessions, cohorts(2)); ...
	iCohortRH(GapDS, GapSessions, cohorts(3))];
H = H(ismember(H.Group, cohorts) & ismember(H.Layer, layers) & isfinite(H.SD), :);

% Validate one per-mouse value per cohort × layer and require at least two mice per cell.
for iL = 1:numel(layers)
	for iG = 1:numel(cohorts)
		use = H.Group == cohorts(iG) & H.Layer == layers(iL);
		n = sum(use);
		if n < 2
			error('Fig4D:InsufficientData', '%s / %s has only %d valid mice.', layers(iL), cohorts(iG), n);
		end
		if numel(unique(H.Mouse(use))) ~= n
			error('Fig4D:DuplicateMouseRow', '%s / %s contains duplicate mouse rows.', layers(iL), cohorts(iG));
		end
	end
end

% 二维表每行对应一个层，每列对应一个队列，每格存储逐鼠 RH 向量。
dataCell = cell(numel(layers), numel(cohorts));
for iL = 1:numel(layers)
	for iG = 1:numel(cohorts)
		dataCell{iL, iG} = H.SD(H.Layer == layers(iL) & H.Group == cohorts(iG));
	end
end
dataTable = cell2table(dataCell, 'VariableNames', cellstr(cohorts), 'RowNames', cellstr(layers));
dataTable.Properties.DimensionNames = {'Layer', 'Cohort'};

colors = [TransferLearning.ColorNaiveLight; TransferLearning.Color12h; TransferLearning.Color7d] / 255;

fprintf('=== Response heterogeneity by layer: Naive / 12 h / 7 d ===\n');
for iL = 1:numel(layers)
	for iG = 1:numel(cohorts)
		x = H.SD(H.Layer == layers(iL) & H.Group == cohorts(iG));
		fprintf('%-7s %-6s n=%2d mean=%.3f median=%.3f\n', layers(iL), cohorts(iG), numel(x), mean(x), median(x));
	end
end
%% Plot

f = figure('Color', 'w', 'Name', 'English Fig4D heterogeneity by layer Naive Transfer Gap7d');
f.Units = 'centimeters';
f.Position(3:4) = [9, 8];
layout = tiledlayout(f, 2, 1, 'TileSpacing', 'tight', 'Padding', 'tight');
plotPairs = [1, 2; 1, 3];
displayLabels = ["Naive", "Transfer", "Gap 7d"];
axAll = gobjects(size(plotPairs, 1), 1);
barsByTile = cell(size(axAll));
errorsByTile = cell(size(axAll));
comparisonsByTile = cell(size(axAll));
dataByTile = cell(size(axAll));

for iTile = 1:size(plotPairs, 1)
	pair = plotPairs(iTile, :);
	pairKeys = cohorts(pair);
	pairColors = colors(pair, :);
	pairData = dataCell(:, pair);
	pairTable = dataTable(:, cellstr(pairKeys));
	groupPair = table([layers(:), layers(:)], repmat(pairKeys, numel(layers), 1), ...
		'VariableNames', pairTable.Properties.DimensionNames);
	compareGroup = table(groupPair, 'VariableNames', {'GroupPair'});
	colorTable = array2table(pairColors, 'VariableNames', {'R', 'G', 'B'}, 'RowNames', cellstr(pairKeys));
	ax = nexttile(layout);
	hold(ax, 'on');
	[~, optional, barHandles, errorBars] = UniExp.BarScatterCompare(pairTable, compareGroup, ...
		colorTable, ax, UniExp.Flags.IndividualErrorbars, AsteriskThreshold=0.05);
	TransferLearning.Style.SetBarPValues(optional);
	legendHandle = optional.Legend;
	legendHandle.AutoUpdate = 'off';
	legendHandle.String = cellstr(displayLabels(pair));
	legendHandle.Location = 'eastoutside';
	legendHandle.Box = 'off';
	for iBar = 1:numel(barHandles)
		barHandles(iBar).LineStyle = 'none';
		barHandles(iBar).FaceColor = pairColors(iBar, :);
		barHandles(iBar).BaseLine.Visible = 'off';
		centers = barHandles(iBar).XEndPoints;
		barWidth = barHandles(iBar).BarWidth * barHandles(iBar).GroupWidth / numel(barHandles);
		for iLayer = 1:numel(layers)
			values = pairData{iLayer, iBar};
			jitter = barWidth * 0.22 * linspace(-1, 1, numel(values));
			scatter(ax, centers(iLayer) + jitter(:), values, 12, 'o', ...
				'MarkerFaceColor', 'w', 'MarkerEdgeColor', 0.65 * pairColors(iBar, :), ...
				'LineWidth', 0.5, 'HandleVisibility', 'off');
			errorBar = errorBars.Object(iLayer + (iBar - 1) * numel(layers));
			errorBar.Color = pairColors(iBar, :);
		end
	end
	if iTile == 1
		xticklabels(ax, {});
	else
		xticklabels(ax, layers);
	end
	box(ax, 'off');
	grid(ax, 'off');
	axAll(iTile) = ax;
	barsByTile{iTile} = barHandles;
	errorsByTile{iTile} = errorBars.Object;
	comparisonsByTile{iTile} = optional.MultiCompare;
	dataByTile{iTile} = pairData;
	disp(optional.MultiCompare(:, {'Layer', 'Cohort', 'PValue'}));
end

ylabel(layout, 'Response heterogeneity');
title(layout, '💡💧');
TransferLearning.ApplyStandardExportStyle(f, 2);
MATLAB.Graphics.UnifyAxesLims(axAll, @xlim, @ylim);
drawnow;
for iTile = 1:numel(axAll)
	ax = axAll(iTile);
	axisUnits = ax.Units;
	ax.Units = 'points';
	axisWidth = ax.Position(3);
	ax.Units = axisUnits;
	barHandles = barsByTile{iTile};
	capSize = axisWidth * barHandles(1).BarWidth * barHandles(1).GroupWidth / ...
		(2 * diff(xlim(ax)) * numel(barHandles));
	set(errorsByTile{iTile}, 'CapSize', capSize);
	comparisons = comparisonsByTile{iTile};
	MATLAB.Graphics.PLineRetune(comparisons.PLine, comparisons.PText);
	set(comparisons.PLine, 'LineWidth', 1, 'Tag', 'PLine');
	set(comparisons.PText, 'Tag', 'PText');
	iMovePValueAnnotationsUp(ax, comparisons, dataByTile{iTile}, layers);
	ax.YLimMode = 'auto';
end
MATLAB.Graphics.UnifyAxesLims(axAll, @ylim);
svgPath = TransferLearning.StandardFigureSvgPath('English_Fig4D_HeterogeneityByLayer_Naive12h7d.svg');
print(f, svgPath, '-dsvg');
fprintf('Wrote: %s\n', svgPath);

%% ========== local functions ==========
function T = iCohortRH(DataSet, Sessions, Cohort)
T = TransferLearning.Metrics.ResponseHeterogeneity(DataSet, Sessions, "LightWater", MinCells=1);
T.Group = repmat(Cohort, height(T), 1);
end

function iMovePValueAnnotationsUp(ax, comparisons, pairData, layerLabels)
if ~istable(comparisons) || ~all(ismember({'Layer', 'PLine', 'PText'}, comparisons.Properties.VariableNames))
	return;
end
yRange = diff(ax.YLim);
for iComparison = 1:height(comparisons)
	pLine = comparisons.PLine(iComparison);
	pText = comparisons.PText(iComparison);
	if ~isgraphics(pLine) || ~isgraphics(pText), continue; end
	layerName = string(comparisons.Layer(iComparison, 1));
	iLayer = find(layerLabels == layerName, 1);
	if isempty(iLayer), continue; end
	values = [pairData{iLayer, 1}(:); pairData{iLayer, 2}(:)];
	maxValue = max(values, [], 'omitnan');
	currentY = mean(double(pLine.YData(:)), 'omitnan');
	targetY = maxValue + 0.08 * yRange;
	delta = max(0.06 * yRange, targetY - currentY);
	pLine.YData = pLine.YData + delta;
	textPosition = pText.Position;
	textPosition(2) = textPosition(2) + delta;
	pText.Position = textPosition;
end
end
