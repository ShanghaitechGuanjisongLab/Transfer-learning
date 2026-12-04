% English Fig3D：12 h vs 7 d的分层散度柱状图（MOp2/3上、MOp5下）
%
% 口径与 英文图/Fig_Undelayed_DivergenceBarsByLayer.m、Fig1E 完全一致：
%   会话 = 各队列【首个 Transfer 期的 LightWater 会话】
%   散度 div = sqrt( sum(var(X,[],2)) / sum(mean(X,2).^2) )，X = cue+1 s 的 细胞×回合 矩阵
%   每层（MOp2/3、MOp5）独立计算，要求该层细胞数 >= 3；每鼠一个值
%   统计：同层内 12 h vs 7 d 非配对 ranksum
%
% 配色（最新 Catppuccin）：12 h = Color12h(#FAB387)，7 d = Color7d(#F5C2E7)
% 版式：上下两个 tile，每层内比较 12 h 与 7 d；使用 BarScatterCompare 和 tiledlayout，
%       队列用图例表示，层名用横轴刻度表示，共用 Divergence 纵轴标题。
%
% 输出（SVG）：English_Fig3D_DivergenceByLayer_12hVs7d.svg

%% ---------- 数据 ----------
cohName = ["12 h", "7 d"];
DSList = {TransferLearning.AudioLightBaseline(), TransferLearning.Vacation7()};
idxT = iFindTimeIndex(1.0);

D = cell(1, 2);
for k = 1:2
	sess = iFirstTransferLWSessions(DSList{k});
	rows = iSessionDivergenceByLayer(sess, "LightWater", idxT);
	D{k} = iCollapseByMouse(rows);
	fprintf('%s：%d 只鼠有散度\n', cohName(k), height(D{k}));
end

V = cell(2, 2);   % {layer, cohort}
layerName = ["L2/3", "L5"];
layerField = ["DivL23", "DivL5"];
P = nan(2, 1);
for iL = 1:2
	for k = 1:2
		v = D{k}.(layerField(iL));
		V{iL, k} = v(isfinite(v));
	end
	[P(iL), ~] = TransferLearning.BehaviorSessions.iRanksumSafe(V{iL, 1}, V{iL, 2});
	fprintf('%-5s 12 h %.3f ± %.3f (n=%d) | 7 d %.3f ± %.3f (n=%d) | ranksum p = %.4g\n', ...
		layerName(iL), mean(V{iL, 1}), iSEM(V{iL, 1}), numel(V{iL, 1}), ...
		mean(V{iL, 2}), iSEM(V{iL, 2}), numel(V{iL, 2}), P(iL));
end

%% ---------- 画图 ----------
pairCols = [TransferLearning.Color12h; TransferLearning.Color7d] / 255;
dataTable = cell2table(V, 'VariableNames', cellstr(cohName), 'RowNames', cellstr(layerName));
dataTable.Properties.DimensionNames = {'Layer', 'Cohort'};
compareGroup = iWithinLayerCompareGroup(layerName, cohName, dataTable.Properties.DimensionNames);
colorTable = array2table(pairCols, 'VariableNames', {'R', 'G', 'B'}, 'RowNames', cellstr(cohName));

f = figure('Color', 'w', 'Name', 'English Fig3D divergence by layer 12h vs 7d');
f.Units = 'centimeters';
f.Position(3:4) = [9, 8];
layout = tiledlayout(f, 2, 1, 'TileSpacing', 'tight', 'Padding', 'tight');
axAll = gobjects(2, 1);
barAll = cell(2, 1);
errAll = cell(2, 1);
comparisonsByTile = cell(2, 1);
for iTile = 1:2
	ax = nexttile(layout, iTile);
	[~, optional, barHandles, errorBars] = UniExp.BarScatterCompare(dataTable, compareGroup, ...
		colorTable, ax, UniExp.Flags.IndividualErrorbars, 'AsteriskThreshold', 0.05);
	optional = iKeepLayerComparison(optional, iTile);
	iStyleBars(ax, barHandles, errorBars, pairCols);
	iOverridePText(optional, P(iTile));
	legendHandle = optional.Legend;
	legendHandle.String = cellstr(cohName);
	legendHandle.Title.String = 'Cohort';
	legendHandle.Title.FontWeight = 'normal';
	legendHandle.Location = 'eastoutside';
	legendHandle.Box = 'off';
	xticklabels(ax, layerName);
	if iTile == 1
		xticklabels(ax, {});
	end
	box(ax, 'off');
	grid(ax, 'off');
	axAll(iTile) = ax;
	barAll{iTile} = barHandles;
	errAll{iTile} = errorBars;
	comparisonsByTile{iTile} = optional;
end
xlabel(layout, 'Layer');
ylabel(layout, 'Divergence');

TransferLearning.ApplyStandardExportStyle(f, 2);
MATLAB.Graphics.UnifyAxesLims(axAll, @xlim, @ylim);
iUnifyErrorBarCapSizes(axAll, barAll, errAll, 0.5);
drawnow;
for iTile = 1:2
	iRetunePValueLines(comparisonsByTile{iTile});
end
svgPath = TransferLearning.StandardFigureSvgPath('English_Fig3D_DivergenceByLayer_12hVs7d.svg');
print(f, svgPath, '-dsvg');
fprintf('Wrote: %s\n', svgPath);

assignin('base', 'Fig3D_DivergenceByLayer', struct('V', {V}, 'P', P, 'Layer', layerName, 'Cohort', cohName));

%% ================= 局部函数 =================
function compareGroup = iWithinLayerCompareGroup(layerLabels, groupLabels, dimensionNames)
layerPair = [layerLabels(:), layerLabels(:)];
groupPair = repmat(groupLabels(1:2), numel(layerLabels), 1);
GroupPair = table(layerPair, groupPair, 'VariableNames', cellstr(dimensionNames));
compareGroup = table(GroupPair);
end

function optional = iKeepLayerComparison(optional, iLayer)
% 二维表的单比较索引受限，因此生成两条层内比较后只保留本层；图内检验另由秩和检验提供。
mc = optional.MultiCompare;
for iComparison = 1:height(mc)
	if iComparison == iLayer
		continue;
	end
	if isgraphics(mc.PLine(iComparison))
		delete(mc.PLine(iComparison));
	end
	if isgraphics(mc.PText(iComparison))
		delete(mc.PText(iComparison));
	end
end
optional.MultiCompare = mc(iLayer, :);
end

function iOverridePText(optional, pLayers)
% BarScatterCompare 仅负责布局和比较线；星号仍对应本脚本逐层独立样本秩和检验。
if ~isfield(optional, 'MultiCompare') || ~istable(optional.MultiCompare) || ...
		~ismember('PText', optional.MultiCompare.Properties.VariableNames)
	return;
end
for iP = 1:min(height(optional.MultiCompare), numel(pLayers))
	pText = optional.MultiCompare.PText(iP);
	if isgraphics(pText)
		pText.String = TransferLearning.Style.iFormatPStars(pLayers(iP));
	end
end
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
	for iBar = 1:numel(barHandles)
		xPoints = double(barHandles(iBar).XEndPoints(:));
		d = min(abs(xPoints - x));
		if d < bestDist
			bestDist = d;
			bestColor = barHandles(iBar).FaceColor;
		end
	end
	eBar.Color = bestColor;
end
if isprop(ax, 'Toolbar') && ~isempty(ax.Toolbar)
	ax.Toolbar.Visible = 'off';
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
		if isgraphics(eBar) && isprop(eBar, 'CapSize')
			eBar.CapSize = capSize;
		end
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
	if isgraphics(pText)
		pText.Tag = 'PText';
	end
end
end

% ---------- 分层散度（Fig_Undelayed / Fig1E 口径）----------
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
	[CTT, cellUIDs] = iBuildCtt(nts, trialUIDs);
	if isempty(CTT) || size(CTT, 1) < 3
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
	if sum(mask23) >= 3
		d23 = iDivFromX(X(mask23, :));
	end
	if sum(mask5) >= 3
		d5 = iDivFromX(X(mask5, :));
	end
	rows = [rows; table(string(m), d23, d5, 'VariableNames', {'Mouse', 'DivL23', 'DivL5'})]; %#ok<AGROW>
end
end

function [CTT, cellUIDs] = iBuildCtt(nts, trialUIDs)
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
	if any(~isfinite(so), 'all')
		continue;
	end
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

function sess = iFirstTransferLWSessions(DS)
sess = iEmptySessTable(DS);
T = DS.TableQuery(["Mouse", "DateTime", "TrialUID", "TrialIndex", "Behavior", "Stimulus"], Phase = "Transfer");
if isempty(T)
	return;
end
T = iTidyTrialTable(T);
T = T(T.Stimulus == "LightWater", :);
mice = unique(T.Mouse);
for i = 1:numel(mice)
	Tm = T(T.Mouse == mice(i), :);
	sess = [sess; table(DS, mice(i), min(Tm.DateTime), 'VariableNames', {'DS', 'Mouse', 'DateTime'})]; %#ok<AGROW>
end
end

function sess = iEmptySessTable(DS)
sess = table(repmat(DS, 0, 1), strings(0, 1), NaT(0, 1), 'VariableNames', {'DS', 'Mouse', 'DateTime'});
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

function s = iSEM(x)
x = double(x(:));
x = x(isfinite(x));
if isempty(x)
	s = NaN;
else
	s = std(x) / sqrt(numel(x));
end
end
