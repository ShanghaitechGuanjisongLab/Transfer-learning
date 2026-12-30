% Fig3K：12 h 与 7-day gap 队列中 Transfer -> Final 的分层光水散度。
%
% 上排 = 12 h 队列，下排 = 7-day gap 队列。
% 横轴 = MOp2/3、MOp5，颜色 = Transfer、Final。
% 每个阶段取每鼠对应 Phase 的首个 LightWater session，比较同一只鼠的两阶段。
% 散度定义、cue+1 s 取值和 Fig3E 一致：
%   div = sqrt(sum(var(X,[],2)) / sum(mean(X,2).^2))。
%
% 输出：English_Fig3K_DivergenceByLayer_TransferFinal_12hVs7d.svg。
% 保持为脚本，在 MATLAB Editor 中直接 Run/F5。

thisDir = fileparts(mfilename('fullpath'));
addpath(fullfile(thisDir, '..'));
if ~exist('UniExp.DataSet', 'class')
	prjFile = fullfile(thisDir, '..', 'Transferlearning.prj');
	if exist(prjFile, 'file')
		matlab.project.loadProject(prjFile);
	end
end

cohortLabels = ["12 h", "Gap7day"];
datasets = {TransferLearning.ImagingData(TransferLearning.AudioLightBaseline()), TransferLearning.Vacation7()};
stageLabels = ["Transfer", "Final"];
stageColorsByCohort = { ...
	[TransferLearning.Color12h; TransferLearning.ColorFinal] / 255, ...
	[TransferLearning.Color7d; TransferLearning.ColorFinal] / 255};
layerLabels = ["MOp2/3", "MOp5"];
layerFields = ["DivL23", "DivL5"];
idxT = iFindTimeIndex(1.0);

plotData = cell(1, numel(datasets));
pairedP = nan(numel(layerLabels), numel(datasets));
for iCohort = 1:numel(datasets)
	phaseSessions = iPhaseSessions(datasets{iCohort}, "LightWater", stageLabels);
	transferDiv = iSessionDivergenceByLayer(phaseSessions{1}, "LightWater", idxT);
	finalDiv = iSessionDivergenceByLayer(phaseSessions{2}, "LightWater", idxT);
	[~, transferRows, finalRows] = intersect(transferDiv.Mouse, finalDiv.Mouse);
	dataCell = cell(numel(layerLabels), numel(stageLabels));

	fprintf('%s：Transfer/Final 分层散度\n', cohortLabels(iCohort));
	for iLayer = 1:numel(layerLabels)
		field = layerFields(iLayer);
		values = [transferDiv{transferRows, field}, finalDiv{finalRows, field}];
		values = values(all(isfinite(values), 2), :);
		if size(values, 1) < 2
			error([TransferLearning.FigureId(mfilename), ':InsufficientPairedMice'], '%s / %s 有效配对鼠少于 2 只。', ...
				cohortLabels(iCohort), layerLabels(iLayer));
		end
		vTransfer = values(:, 1);
		vFinal = values(:, 2);
		dataCell(iLayer, :) = {vTransfer, vFinal};
		pairedP(iLayer, iCohort) = signrank(vTransfer, vFinal);
		fprintf('  %-6s Transfer %.3f ± %.3f -> Final %.3f ± %.3f, n=%d, paired p=%.4g\n', ...
			layerLabels(iLayer), mean(vTransfer), iSEM(vTransfer), mean(vFinal), iSEM(vFinal), ...
			numel(vTransfer), pairedP(iLayer, iCohort));
	end
	plotData{iCohort} = dataCell;
end

%% ---------- figure ----------
f = figure('Color', 'w', 'Name', ['English ', TransferLearning.FigureId(mfilename), ' transfer-final divergence by layer']);
f.Units = 'centimeters';
f.Position(3:4) = [8, 9];
layout = tiledlayout(f, 2, 1, 'TileSpacing', 'tight', 'Padding', 'tight');
axAll = gobjects(2, 1);
barAll = cell(2, 1);
errorBarsAll = cell(2, 1);
comparisonsAll = cell(2, 1);

for iCohort = 1:numel(datasets)
	dataTable = cell2table(plotData{iCohort}, 'VariableNames', cellstr(stageLabels), ...
		'RowNames', cellstr(layerLabels));
	dataTable.Properties.DimensionNames = {'Layer', 'Stage'};
	compareGroup = iWithinItemCompareGroup(layerLabels, stageLabels, dataTable.Properties.DimensionNames);
	stageColors = stageColorsByCohort{iCohort};
	colorTable = array2table(stageColors, 'VariableNames', {'R', 'G', 'B'}, ...
		'RowNames', cellstr(stageLabels));

	ax = nexttile(layout, iCohort);
	[~, optional, barHandles, errorBars] = UniExp.BarScatterCompare(dataTable, compareGroup, ...
		colorTable, ax, UniExp.Flags.IndividualErrorbars, 'AsteriskThreshold', 0.05);
	iStyleBars(barHandles, errorBars, stageColors);
	comparisons = optional.MultiCompare;
	iSetPairedPValues(comparisons, layerLabels, pairedP(:, iCohort));

	legendHandle = optional.Legend;
	legendHandle.String = cellstr(stageLabels);
	legendHandle.Title.String = cohortLabels(iCohort);
	legendHandle.Title.FontWeight = 'normal';
	legendHandle.Location = 'eastoutside';
	legendHandle.Box = 'off';

	xticklabels(ax, layerLabels);
	if iCohort == 1
		xticklabels(ax, {});
	end
	box(ax, 'off');
	grid(ax, 'off');

	axAll(iCohort) = ax;
	barAll{iCohort} = barHandles;
	errorBarsAll{iCohort} = errorBars;
	comparisonsAll{iCohort} = comparisons;
end

ylabel(layout, 'Divergence');
TransferLearning.ApplyStandardExportStyle(f, 2);
MATLAB.Graphics.UnifyAxesLims(axAll, @xlim, @ylim);
iUnifyErrorBarCapSizes(axAll, barAll, errorBarsAll, 0.5);
drawnow;
for iCohort = 1:numel(comparisonsAll)
	comparisons = comparisonsAll{iCohort};
	MATLAB.Graphics.PLineRetune(comparisons.PLine, comparisons.PText);
end

svgPath = TransferLearning.StandardFigureSvgPath(['English_', TransferLearning.FigureId(mfilename), '_DivergenceByLayer_TransferFinal_12hVs7d.svg']);
print(f, svgPath, '-dsvg');
fprintf('Wrote: %s\n', svgPath);

%% ================= local functions =================
function phaseSessions = iPhaseSessions(DS, stimName, phases)
% 每鼠每阶段取首个包含指定刺激的 session。
T = TransferLearning.DelayComparison.LightSessionTable(DS, stimName, "Transfer", "Final");
T.Phase = string(T.Phase);
T.Mouse = string(T.Mouse);
phaseSessions = cell(1, numel(phases));
for iPhase = 1:numel(phases)
	phase = phases(iPhase);
	rows = T(T.Phase == phase, :);
	sess = iEmptySessTable(DS);
	for m = unique(rows.Mouse).'
		rowM = rows(rows.Mouse == m, :);
		if isempty(rowM), continue; end
		sess(end + 1, :) = table(DS, m, min(rowM.DateTime), ...
			'VariableNames', {'DS', 'Mouse', 'DateTime'}); %#ok<AGROW>
	end
	phaseSessions{iPhase} = sess;
end
end

function rows = iSessionDivergenceByLayer(sessTable, stimName, idxT)
rows = table(strings(0, 1), nan(0, 1), nan(0, 1), ...
	'VariableNames', {'Mouse', 'DivL23', 'DivL5'});
for iSession = 1:height(sessTable)
	DS = sessTable.DS(iSession);
	m = sessTable.Mouse(iSession);
	dt = sessTable.DateTime(iSession);
	ntsCell = DS.QueryNTS(struct('Stimulus', stimName, 'Mouse', m, 'DateTime', dt), ...
		UniExp.Flags.ZScore, 1:24);
	if iscell(ntsCell)
		nts = ntsCell{1};
	else
		nts = ntsCell;
	end
	if isempty(nts), continue; end
	trialUIDs = unique(uint64(nts.TrialUID), 'stable');
	if numel(trialUIDs) < 2, continue; end
	[CTT, cellUIDs] = iBuildCtt(nts, trialUIDs);
	if isempty(CTT), continue; end
	X = CTT(:, :, idxT);

	CellTbl = DS.Cells;
	CellTbl.CellUID = uint64(CellTbl.CellUID);
	CellTbl.Mouse = string(CellTbl.Mouse);
	CellTbl.ZLayer = string(CellTbl.ZLayer);
	cellMeta = CellTbl(CellTbl.Mouse == m, {'CellUID', 'ZLayer'});
	[tf, loc] = ismember(cellUIDs, cellMeta.CellUID);
	layers = strings(numel(cellUIDs), 1);
	layers(tf) = cellMeta.ZLayer(loc(tf));
	mask23 = layers == "MOp2/3";
	mask5 = layers == "MOp5";
	d23 = NaN;
	d5 = NaN;
	if sum(mask23) >= 3, d23 = iDivFromX(X(mask23, :)); end
	if sum(mask5) >= 3, d5 = iDivFromX(X(mask5, :)); end
	rows(end + 1, :) = table(string(m), d23, d5, ...
		'VariableNames', {'Mouse', 'DivL23', 'DivL5'}); %#ok<AGROW>
end
end

function [CTT, cellUIDs] = iBuildCtt(nts, trialUIDs)
allCells = unique(uint64(nts.CellUID));
traces = cell(numel(allCells), 1);
keepUID = zeros(numel(allCells), 1, 'uint64');
nKeep = 0;
for iCell = 1:numel(allCells)
	cid = allCells(iCell);
	rowsCell = uint64(nts.CellUID) == cid;
	uid = uint64(nts.TrialUID(rowsCell));
	sig = double(nts.TrialSignal(rowsCell, :));
	[tf, loc] = ismember(trialUIDs, uid);
	if ~all(tf), continue; end
	so = sig(loc, :);
	if any(~isfinite(so), 'all'), continue; end
	nKeep = nKeep + 1;
	traces{nKeep} = so;
	keepUID(nKeep) = cid;
end
if nKeep < 3
	CTT = [];
	cellUIDs = uint64([]);
	return;
end
traces = traces(1:nKeep);
cellUIDs = keepUID(1:nKeep);
nTrial = numel(trialUIDs);
nTime = size(traces{1}, 2);
CTT = nan(nKeep, nTrial, nTime);
for iCell = 1:nKeep
	CTT(iCell, :, :) = reshape(traces{iCell}, 1, nTrial, nTime);
end
end

function div = iDivFromX(X)
totalSignal = sum(mean(X, 2).^2);
totalNoise = sum(var(X, [], 2));
if totalSignal > 0
	div = sqrt(totalNoise / totalSignal);
else
	div = NaN;
end
end

function sess = iEmptySessTable(DS)
sess = table(repmat(DS, 0, 1), strings(0, 1), NaT(0, 1), ...
	'VariableNames', {'DS', 'Mouse', 'DateTime'});
end

function compareGroup = iWithinItemCompareGroup(itemLabels, groupLabels, dimensionNames)
itemLabels = string(itemLabels(:));
groupLabels = string(groupLabels(:)).';
itemPair = [itemLabels, itemLabels];
groupPair = repmat(groupLabels(1:2), numel(itemLabels), 1);
GroupPair = table(itemPair, groupPair, 'VariableNames', cellstr(dimensionNames));
compareGroup = table(GroupPair);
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
	distances = arrayfun(@(bars) min(abs(bars.XEndPoints - eBar.XData(1))), barHandles);
	[~, colorIndex] = min(distances);
	eBar.Color = groupColors(colorIndex, :);
end
end

function iUnifyErrorBarCapSizes(axList, barHandlesList, errorBarsList, capSizeRatio)
capSizes = nan(numel(axList), 1);
for iTile = 1:numel(axList)
	ax = axList(iTile);
	axUnits = ax.Units;
	ax.Units = 'points';
	axWidth = ax.Position(3);
	ax.Units = axUnits;
	barHandles = barHandlesList{iTile};
	barWidth = barHandles(1).BarWidth;
	groupWidth = barHandles(1).GroupWidth;
	xRange = diff(xlim(ax));
	nBars = numel(barHandles);
	capSizes(iTile) = axWidth * barWidth * groupWidth * capSizeRatio / (xRange * nBars);
end
capSize = mean(capSizes, 'omitnan');
for iTile = 1:numel(errorBarsList)
	errorBars = errorBarsList{iTile};
	for iRow = 1:height(errorBars)
		eBar = errorBars.Object(iRow);
		if isgraphics(eBar) && isprop(eBar, 'CapSize'), eBar.CapSize = capSize; end
	end
end
end

function iSetPairedPValues(comparisons, layerLabels, pValues)
groups = comparisons;
if ismember('GroupPair', comparisons.Properties.VariableNames) && istable(comparisons.GroupPair)
	groups = comparisons.GroupPair;
end
layers = string(groups.Layer);
[~, layerIndex] = ismember(layers(:, 1), layerLabels);
assert(isequal(sort(layerIndex), (1:numel(layerLabels)).') && all(layers(:, 1) == layers(:, 2)), ...
	'Fig3K:UnexpectedComparisons', 'Each comparison must match one layer.');
for iRow = 1:height(comparisons)
	pText = comparisons.PText(iRow);
	pLine = comparisons.PLine(iRow);
	pText.String = TransferLearning.Style.FormatPValueText(pValues(layerIndex(iRow)));
	pText.Tag = 'PText';
	pLine.Tag = 'PLine';
	pLine.LineWidth = 1;
	setappdata(pLine, 'TransferLearningPreserveLineWidth', true);
end
end

function idx = iFindTimeIndex(targetSec)
xsSec = seconds(TransferLearning.Xs);
[~, idx] = min(abs(xsSec(:) - targetSec));
end

function s = iSEM(x)
x = double(x(:));
x = x(isfinite(x));
if isempty(x)
	s = NaN;
else
	s = std(x) / sqrt(numel(x));
end
end
