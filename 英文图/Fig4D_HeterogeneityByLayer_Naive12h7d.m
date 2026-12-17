% English Fig4D: response heterogeneity across Naive / Transfer / Gap 7d cohorts, split by cortical layer.
% 样式参考 Fig5G，使用单个二维分组表绘制分层柱图。
% 使用达标前的光水成像会话计算逐鼠逐层 RH，仅剩一个会话的鼠也纳入。
%
% 二维表的行是层，列是 Naive、Transfer、Gap7d；每层进行三项完全两两比较。
% 使用 BarScatterCompare 默认的完整 ANOVA 与多重比较。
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
[G, gName, lName] = findgroups(H.Group, H.Layer);
nPerCell = splitapply(@numel, H.SD, G);
for iL = 1:numel(layers)
	for iG = 1:numel(cohorts)
		use = H.Group == cohorts(iG) & H.Layer == layers(iL);
		n = sum(use);
		if n < 2
			error('Fig4E:InsufficientData', '%s / %s has only %d valid mice.', layers(iL), cohorts(iG), n);
		end
		if numel(unique(H.Mouse(use))) ~= n
			error('Fig4E:DuplicateMouseRow', '%s / %s contains duplicate mouse rows.', layers(iL), cohorts(iG));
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

PairIndices = nchoosek(1:numel(cohorts), 2);
LayerPair = repelem([layers(:), layers(:)], size(PairIndices, 1), 1);
CohortPair = repmat(cohorts(PairIndices), numel(layers), 1);
GroupPair = table(LayerPair, CohortPair, VariableNames={'Layer', 'Cohort'});
compareGroup = table(GroupPair);
colors = [TransferLearning.ColorNaiveLight; TransferLearning.Color12h; TransferLearning.Color7d] / 255;
colorTable = array2table(colors, VariableNames={'R', 'G', 'B'}, RowNames=cellstr(cohorts));

fprintf('=== Response heterogeneity by layer: Naive / 12 h / 7 d ===\n');
for iL = 1:numel(layers)
	for iG = 1:numel(cohorts)
		x = H.SD(H.Layer == layers(iL) & H.Group == cohorts(iG));
		fprintf('%-7s %-6s n=%2d mean=%.3f median=%.3f\n', layers(iL), cohorts(iG), numel(x), mean(x), median(x));
	end
end
%% 

f = figure('Color', 'w', 'Name', 'English Fig4D heterogeneity by layer Naive Transfer Gap7d');
f.Units = 'centimeters';
f.Position(3:4) = [9, 8];
ax = gca;
[~, optional, barHandles, errorBars] = UniExp.BarScatterCompare(dataTable, compareGroup, colorTable, ax, UniExp.Flags.IndividualErrorbars, AsteriskThreshold=0.05);
TransferLearning.Style.SetBarPValues(optional);
iStyleBars(barHandles, errorBars, colors);
legendHandle = optional.Legend;
legendHandle.String = cellstr(cohorts);
legendHandle.Location = 'eastoutside';
% legendHandle.Orientation = 'horizontal';
legendHandle.Box = 'off';
ylabel(ax, 'Response heterogeneity');
title(ax, '💡💧');
box(ax, 'off');
grid(ax, 'off');
disp(optional.MultiCompare(:, {'Layer', 'Cohort', 'PValue'}));
TransferLearning.ApplyStandardExportStyle(f, 2);

% 标准化布局后重新调整比较线及误差棒端帽。
iRetunePValueLines(optional);
iUnifyErrorBarCapSizes(ax, {barHandles}, {errorBars}, 0.5);
svgPath = TransferLearning.StandardFigureSvgPath('English_Fig4D_HeterogeneityByLayer_Naive12h7d.svg');
print(f, svgPath, '-dsvg');

%% ========== local functions ==========
function T = iCohortRH(DataSet, Sessions, Cohort)
T = TransferLearning.Metrics.ResponseHeterogeneity(DataSet, Sessions, "LightWater", MinCells=1);
T.Group = repmat(Cohort, height(T), 1);
end

function iStyleBars(barHandles, errorBars, groupColors)
for iBar = 1:numel(barHandles)
	barHandles(iBar).LineStyle = 'none';
	barHandles(iBar).FaceColor = groupColors(iBar, :);
	if isprop(barHandles(iBar), 'BaseLine') && isgraphics(barHandles(iBar).BaseLine)
		barHandles(iBar).BaseLine.Visible = 'off';
	end
end
for iRow = 1:height(errorBars)
	eBar = errorBars.Object(iRow);
	if ~isgraphics(eBar), continue; end
	x = double(eBar.XData(1));
	bestDist = inf; bestColor = groupColors(1, :);
	for iBar = 1:numel(barHandles)
		xp = double(barHandles(iBar).XEndPoints(:));
		d = min(abs(xp - x));
		if d < bestDist
			bestDist = d; bestColor = barHandles(iBar).FaceColor;
		end
	end
	eBar.Color = bestColor;
end
end

function iUnifyErrorBarCapSizes(axList, barHandlesList, errorBarsList, capSizeRatio)
capSizes = nan(numel(axList), 1);
for tileIndex = 1:numel(axList)
	ax = axList(tileIndex);
	axUnits = ax.Units;
	ax.Units = 'points';
	axWidth = ax.Position(3);
	ax.Units = axUnits;
	barHandles = barHandlesList{tileIndex};
	barWidth = barHandles(1).BarWidth;
	groupWidth = barHandles(1).GroupWidth;
	xRange = diff(xlim(ax));
	nBars = numel(barHandles);
	capSizes(tileIndex) = axWidth * barWidth * groupWidth * capSizeRatio / (xRange * nBars);
end
capSize = mean(capSizes, 'omitnan');
for tileIndex = 1:numel(errorBarsList)
	errorBars = errorBarsList{tileIndex};
	for iRow = 1:height(errorBars)
		eBar = errorBars.Object(iRow);
		if isgraphics(eBar) && isprop(eBar, 'CapSize'), eBar.CapSize = capSize; end
	end
end
end

function iRetunePValueLines(optional)
if ~isfield(optional, 'MultiCompare') || ~istable(optional.MultiCompare) || ...
		~all(ismember({'PLine', 'PText'}, optional.MultiCompare.Properties.VariableNames))
	return;
end
MATLAB.Graphics.PLineRetune(optional.MultiCompare.PLine, optional.MultiCompare.PText);
for pLine = optional.MultiCompare.PLine(:)'
	if isgraphics(pLine)
		pLine.LineWidth = 1;
		pLine.Tag = 'PLine';
		setappdata(pLine, 'TransferLearningPreserveLineWidth', true);
	end
end
for pText = optional.MultiCompare.PText(:)'
	if isgraphics(pText), pText.Tag = 'PText'; end
end
end
