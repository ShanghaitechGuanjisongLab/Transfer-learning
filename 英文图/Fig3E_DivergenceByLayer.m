% Fig3E：首个 AudioOnly 与最后一个非 Recall 的 AudioWater 会话分层散度。
% 两阶段取同鼠交集；每层独立计算 cue+1 s 的逐鼠散度，柱高为均值 ± SEM。
%
% 输出：English_Fig3E_DivergenceByLayer.svg。
% 保持为脚本，在 MATLAB Editor 中直接 Run/F5。

thisDir = fileparts(mfilename('fullpath'));
if ~exist('UniExp.DataSet', 'class')
	prjFile = fullfile(thisDir, '..', 'Transferlearning.prj');
	if exist(prjFile, 'file')
		matlab.project.loadProject(prjFile);
	end
end

ALB = TransferLearning.AudioLightBaseline();
sessAU = iFirstStimSession(ALB, "AudioOnly");
sessAWU = iLastStimSession(ALB, "AudioWater", "Recall");
miceU = intersect(sessAU.Mouse, sessAWU.Mouse);
sessAU = sessAU(ismember(sessAU.Mouse, miceU), :);
sessAWU = sessAWU(ismember(sessAWU.Mouse, miceU), :);

stageLabels = ["Naïve Audio", "Learned Audio"];
stageColors = [TransferLearning.ColorNaiveAudioOnly; TransferLearning.ColorLearned] / 255;
layerLabels = ["MOp2/3", "MOp5"];
layerFields = ["DivL23", "DivL5"];
idxT = iFindTimeIndex(1.0);
DivByLayer = {iCollapseByMouse(iSessionDivergenceByLayer(sessAU, "AudioOnly", idxT)), ...
	iCollapseByMouse(iSessionDivergenceByLayer(sessAWU, "AudioWater", idxT))};

dataCell = cell(numel(layerLabels), numel(stageLabels));
for iLayer = 1:numel(layerLabels)
	for iStage = 1:numel(stageLabels)
		dataCell{iLayer, iStage} = DivByLayer{iStage}.(layerFields(iLayer));
	end
end
dataTable = cell2table(dataCell, 'VariableNames', cellstr(stageLabels), 'RowNames', cellstr(layerLabels));
dataTable.Properties.DimensionNames = {'Layer', 'Stage'};
compareGroup = iWithinItemCompareGroup(layerLabels, stageLabels, dataTable.Properties.DimensionNames);
colorTable = array2table(stageColors, 'VariableNames', {'R','G','B'}, 'RowNames', cellstr(stageLabels));

f = figure('Color', 'w', 'Name', 'English Fig3E audio divergence by layer');
f.Units = 'centimeters';
f.Position(3:4) = [9, 4];
[~, optional, barHandles, errorBars] = UniExp.BarScatterCompare(dataTable, compareGroup, ...
	colorTable, gca, UniExp.Flags.IndividualErrorbars, 'AsteriskThreshold', 0.05);
ax = ancestor(barHandles(1), 'axes');
TransferLearning.Style.SetBarPValues(optional);
iStyleBars(ax, barHandles, errorBars, stageColors);
legendHandle = optional.Legend;
legendHandle.String = cellstr(stageLabels);
legendHandle.Title.String = '';
legendHandle.Location = 'eastoutside';
legendHandle.Box = 'off';
xticklabels(ax, layerLabels);
ylabel(ax, 'Divergence');
box(ax, 'off');
grid(ax, 'off');

TransferLearning.ApplyStandardExportStyle(f, 2);
drawnow;
iUnifyErrorBarCapSizes(ax, {barHandles}, {errorBars}, 0.5);
iRetunePValueLines(optional, layerLabels(1));
svgPath = TransferLearning.StandardFigureSvgPath('English_Fig3E_DivergenceByLayer.svg');
print(f, svgPath, '-dsvg');

%% ========== local functions ==========
% ---------- 分层散度（Fig1E 口径，同 3E） ----------
function rows = iSessionDivergenceByLayer(sessTable, stimNames, idxT)
rows = table(strings(0, 1), nan(0, 1), nan(0, 1), 'VariableNames', {'Mouse', 'DivL23', 'DivL5'});
for iS = 1:height(sessTable)
	DS = sessTable.DS(iS);
	m = sessTable.Mouse(iS);
	dt = sessTable.DateTime(iS);
	ntsCell = DS.QueryNTS(struct('Stimulus', stimNames, 'Mouse', m, 'DateTime', dt), UniExp.Flags.ZScore, 1:24);
	if iscell(ntsCell)
		nts = ntsCell{1};
	else
		nts = ntsCell;
	end
	if isempty(nts)
		continue;
	end
	trialUIDs = unique(uint64(nts.TrialUID), 'stable');
	if numel(trialUIDs) < 2
		continue;
	end
	[CTT, cellUIDs] = iBuildCtt(nts, trialUIDs, idxT);
	if isempty(CTT)
		continue;
	end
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
	if any(mask23)
		d23 = iDivFromX(X(mask23, :));
	end
	if any(mask5)
		d5 = iDivFromX(X(mask5, :));
	end
	rows = [rows; table(string(m), d23, d5, 'VariableNames', {'Mouse', 'DivL23', 'DivL5'})]; %#ok<AGROW>
end
end

function [CTT, cellUIDs] = iBuildCtt(nts, trialUIDs, idxT)
allCells = unique(uint64(nts.CellUID));
traces = cell(numel(allCells), 1);
keepUID = zeros(numel(allCells), 1, 'uint64');
nKeep = 0;
for iC = 1:numel(allCells)
	cid = allCells(iC);
	rowsC = uint64(nts.CellUID) == cid;
	uid = uint64(nts.TrialUID(rowsC));
	sig = double(nts.TrialSignal(rowsC, :));
	[tf, loc] = ismember(trialUIDs, uid);
	if ~all(tf)
		continue;
	end
	so = sig(loc, :);
	if any(~isfinite(so(:, idxT)))
		continue;
	end
	nKeep = nKeep + 1;
	traces{nKeep} = so;
	keepUID(nKeep) = cid;
end
if nKeep == 0
	CTT = [];
	cellUIDs = uint64([]);
	return;
end
traces = traces(1:nKeep);
cellUIDs = keepUID(1:nKeep);
nTrial = numel(trialUIDs);
nTime = size(traces{1}, 2);
CTT = nan(nKeep, nTrial, nTime);
for iC = 1:nKeep
	CTT(iC, :, :) = reshape(traces{iC}, 1, nTrial, nTime);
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

function rows = iCollapseByMouse(rows)
if isempty(rows)
	return;
end
[G, mouseU] = findgroups(rows.Mouse);
d23 = splitapply(@(v) mean(v, 'omitnan'), rows.DivL23, G);
d5 = splitapply(@(v) mean(v, 'omitnan'), rows.DivL5, G);
rows = table(mouseU, d23, d5, 'VariableNames', {'Mouse', 'DivL23', 'DivL5'});
end

function idx = iFindTimeIndex(targetSec)
xsSec = seconds(TransferLearning.Xs);
[~, idx] = min(abs(xsSec(:) - targetSec));
end

function sess = iFirstStimSession(DS, stim)
sess = iEmptySessTable(DS);
T = iTrialTable(DS);
if isempty(T)
	return;
end
T = T(ismember(T.Stimulus, stim), :);
mice = unique(T.Mouse);
for i = 1:numel(mice)
	Tm = T(T.Mouse == mice(i), :);
	sess = [sess; table(DS, mice(i), min(Tm.DateTime), 'VariableNames', {'DS','Mouse','DateTime'})]; %#ok<AGROW>
end
end

function sess = iLastStimSession(DS, stim, excludePhases)
sess = iEmptySessTable(DS);
T = iTrialTable(DS);
if isempty(T)
	return;
end
T = T(ismember(T.Stimulus, stim), :);
if ~isempty(excludePhases) && ismember('Phase', T.Properties.VariableNames)
	T = T(~ismember(T.Phase, excludePhases), :);
end
mice = unique(T.Mouse);
for i = 1:numel(mice)
	Tm = T(T.Mouse == mice(i), :);
	sess = [sess; table(DS, mice(i), max(Tm.DateTime), 'VariableNames', {'DS','Mouse','DateTime'})]; %#ok<AGROW>
end
end

function sess = iEmptySessTable(DS)
sess = table(repmat(DS, 0, 1), strings(0, 1), NaT(0, 1), 'VariableNames', {'DS','Mouse','DateTime'});
end

function T = iTrialTable(DS)
vars = ["Mouse","DateTime","TrialUID","TrialIndex","Behavior","Stimulus"];
if any(strcmp('Phase', DS.DateTimes.Properties.VariableNames))
	vars(end+1) = "Phase";
end
T = DS.TableQuery(vars);
if isempty(T)
	return;
end
T = iTidyTrialTable(T);
end

function T = iTidyTrialTable(T)
T.Mouse = string(T.Mouse);
T.Stimulus = string(T.Stimulus);
if ismember('Phase', T.Properties.VariableNames)
	T.Phase = string(T.Phase);
end
T.DateTime = datetime(T.DateTime);
if ~isempty(T.DateTime.TimeZone)
	T.DateTime.TimeZone = '';
end
end

% ---------- 条形样式（同 3E） ----------
function compareGroup = iWithinItemCompareGroup(itemLabels, groupLabels, dimensionNames)
itemLabels = string(itemLabels(:));
groupLabels = string(groupLabels(:)).';
itemPair = [itemLabels, itemLabels];
groupPair = repmat(groupLabels(1:2), numel(itemLabels), 1);
GroupPair = table(itemPair, groupPair, 'VariableNames', cellstr(dimensionNames));
compareGroup = table(GroupPair);
end

function iStyleBars(ax, barHandles, errorBars, groupColors)
for iBar = 1:numel(barHandles)
	barHandles(iBar).LineStyle = 'none';
	barHandles(iBar).FaceColor = groupColors(iBar, :);
	if isprop(barHandles(iBar), 'BaseLine') && isgraphics(barHandles(iBar).BaseLine)
		barHandles(iBar).BaseLine.Visible = 'off';
	end
end
for iRow = 1:height(errorBars)
	eBar = errorBars.Object(iRow);
	if ~isgraphics(eBar)
		continue;
	end
	x = double(eBar.XData(1));
	bestDist = inf;
	bestColor = groupColors(1, :);
	for iBar2 = 1:numel(barHandles)
		xp = double(barHandles(iBar2).XEndPoints(:));
		d = min(abs(xp - x));
		if d < bestDist
			bestDist = d;
			bestColor = barHandles(iBar2).FaceColor;
		end
	end
	eBar.Color = bestColor;
end
if isprop(ax, 'Toolbar') && ~isempty(ax.Toolbar)
	ax.Toolbar.Visible = 'off';
end
end

function iUnifyErrorBarCapSizes(axList, barHandlesList, errorBarsList, capSizeRatio)
capSize = nan(numel(axList), 1);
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
	capSize(iTile) = axWidth * barWidth * groupWidth * capSizeRatio / (xRange * nBars);
end
capSize = mean(capSize, 'omitnan');
for iTile = 1:numel(errorBarsList)
	errorBars = errorBarsList{iTile};
	for iRow = 1:height(errorBars)
		eBar = errorBars.Object(iRow);
		if isgraphics(eBar) && isprop(eBar, 'CapSize')
			eBar.CapSize = capSize;
		end
	end
end
end

function iRetunePValueLines(optional, leftLayer)
if ~isfield(optional, 'MultiCompare') || ~istable(optional.MultiCompare)
	return;
end
if ~all(ismember({'PLine','PText'}, optional.MultiCompare.Properties.VariableNames))
	return;
end
comparisons = optional.MultiCompare;
leftLabel = comparisons.PText(comparisons.Layer(:, 1) == leftLayer);
if isscalar(leftLabel) && isgraphics(leftLabel)
	leftLabel.String = [repmat(char(160), 1, 2), char(leftLabel.String)];
end
MATLAB.Graphics.PLineRetune(comparisons.PLine, comparisons.PText);
for pLine = comparisons.PLine(:)'
	if isgraphics(pLine)
		pLine.LineWidth = 1;
		pLine.Tag = 'PLine';
		% 豁免标准样式的线宽调整：保持 P 值线 LineWidth=1 不被导出时改写
		setappdata(pLine, 'TransferLearningPreserveLineWidth', true);
	end
end
for pText = comparisons.PText(:)'
	if isgraphics(pText)
		pText.Tag = 'PText';
	end
end
end
