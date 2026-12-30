% English Fig4E: response heterogeneity across Naive / Transfer / Gap 7d cohorts, split by cortical layer.
% 样式参考 Fig5I，使用上下两个二维分组表比较 Naive 与 Transfer、Naive 与 Gap 7d。
% 使用达标前的光水成像会话计算逐鼠逐层 RH，仅剩一个会话的鼠也纳入。
%
% 每个二维表的行是层，列是两个队列；每格按鼠号对齐，每个 tile 显示逐鼠散点、均值柱和误差棒。
% Each panel uses a linear mixed-effects model with a random intercept for mouse and single-step max-T comparisons.
% Colors are semantic constants ColorNaiveLight/Color12h/Color7d (RGB 0-255, scaled to [0,1]).
%
% Output: English_Fig4E_HeterogeneityByLayer_Naive12h7d.svg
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
			error([TransferLearning.FigureId(mfilename), ':InsufficientData'], '%s / %s has only %d valid mice.', layers(iL), cohorts(iG), n);
		end
		if numel(unique(H.Mouse(use))) ~= n
			error([TransferLearning.FigureId(mfilename), ':DuplicateMouseRow'], '%s / %s contains duplicate mouse rows.', layers(iL), cohorts(iG));
		end
	end
end

colors = [TransferLearning.ColorNaiveLight; TransferLearning.Color12h; TransferLearning.Color7d] / 255;

fprintf('=== Response heterogeneity by layer: Naive / 12 h / 7 d ===\n');
for iL = 1:numel(layers)
	for iG = 1:numel(cohorts)
		x = H.SD(H.Layer == layers(iL) & H.Group == cohorts(iG));
		fprintf('%-7s %-6s n=%2d mean=%.3f median=%.3f\n', layers(iL), cohorts(iG), numel(x), mean(x), median(x));
	end
end
%% Plot

f = figure('Color', 'w', 'Name', ['English ', TransferLearning.FigureId(mfilename), ' heterogeneity by layer Naive Transfer Gap7d']);
f.Units = 'centimeters';
CanvasSizeMm = [100, 70];
f.Position(3:4) = CanvasSizeMm / 10;
layout = tiledlayout(f, 2, 1, 'TileSpacing', 'tight', 'Padding', 'compact');
plotPairs = [1, 2; 1, 3];
displayLabels = ["Naive", "Transfer", "Gap 7d"];
axAll = gobjects(size(plotPairs, 1), 1);
comparisonsByTile = cell(size(axAll));
retuneByTile = cell(size(axAll));

for iTile = 1:size(plotPairs, 1)
	pair = plotPairs(iTile, :);
	pairKeys = cohorts(pair);
	pairColors = colors(pair, :);
	pairData = cell(1, 2);
	pairIDs = cell(1, 2);
	for iGroup = 1:2
		subset = H(H.Group == pairKeys(iGroup), :);
		mice = unique(string(subset.Mouse), 'stable');
		matrix = nan(numel(layers), numel(mice));
		for iLayer = 1:numel(layers)
			layerRows = find(subset.Layer == layers(iLayer));
			[found, location] = ismember(mice, string(subset.Mouse(layerRows)));
			matrix(iLayer, found) = subset.SD(layerRows(location(found)));
		end
		pairData{iGroup} = matrix;
		pairIDs{iGroup} = mice;
	end
	pairTable = table(pairData{:}, VariableNames=pairKeys, RowNames=layers, DimensionNames={'平行','对照'});
	[pairP, pairRaw] = TransferLearning.CompareDivergenceByLayer(pairTable, pairIDs);
	ax = nexttile(layout);
	[comparisonsByTile{iTile}, retuneByTile{iTile}] = TransferLearning.PlotDivergenceBarsByLayer(ax, pairTable, pairColors, displayLabels(pair), layers, pairP);
	if iTile == 1
		xticklabels(ax, {});
	end
	axAll(iTile) = ax;
	disp(table(layers(:), pairRaw(:), pairP(:), VariableNames={'Layer','RawP','AdjustedP'}));
end

ylabel(layout, 'Response heterogeneity');
title(layout, '💡💧');
TransferLearning.ApplyStandardExportStyle(f, 2);
MATLAB.Graphics.UnifyAxesLims(axAll, @xlim, @ylim);
for iTile = 1:numel(axAll)
	comparisons = comparisonsByTile{iTile};
	MATLAB.Graphics.PLineRetune(comparisons.PLine, comparisons.PText);
	retuneByTile{iTile}();
end
MATLAB.Graphics.UnifyAxesLims(axAll, @ylim);
svgPath = TransferLearning.Style.PrintSizedSvg(f, ['English_', TransferLearning.FigureId(mfilename), '_HeterogeneityByLayer_Naive12h7d.svg'], CanvasSizeMm);
fprintf('Wrote: %s\n', svgPath);

%% ========== local functions ==========
function T = iCohortRH(DataSet, Sessions, Cohort)
T = TransferLearning.Metrics.ResponseHeterogeneity(DataSet, Sessions, "LightWater", MinCells=1);
T.Group = repmat(Cohort, height(T), 1);
end
