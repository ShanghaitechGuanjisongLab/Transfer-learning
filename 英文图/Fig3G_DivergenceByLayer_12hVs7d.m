% English Fig3G：12 h vs 7 d的分层散度柱状图。
%
% 口径与 英文图/Fig_Undelayed_DivergenceBarsByLayer.m、Fig1E 完全一致：
%   会话 = 各队列【首个 Transfer 期的 LightWater 会话】
%   散度 div = sqrt( sum(var(X,[],2)) / sum(mean(X,2).^2) )，X = cue+1 s 的 细胞×回合 矩阵
%   每层（MOp2/3、MOp5）独立计算，每鼠一个值
%   统计：同层内 12 h vs 7 d 非配对 ranksum
%
% 配色：12 h = Color12h，7 d = Color7d。
% 版式同 Fig3F 的单排：横轴为 MOp2/3 和 MOp5，右侧图例区分迁移队列。
%
% 输出（SVG）：English_Fig3G_DivergenceByLayer_12hVs7d.svg

%% ---------- 数据 ----------
cohName = ["Transfer", "gap 7d"];
DSList = {TransferLearning.AudioLightBaseline(), TransferLearning.Vacation7()};
idxT = iFindTimeIndex(1.0);

D = cell(1, 2);
for k = 1:2
	sess = iFirstTransferLWSessions(DSList{k});
	ExcludedTrialUIDs = TransferLearning.ReversedBrightnessTrialUIDs(DSList{k});
	rows = iSessionDivergenceByLayer(sess, "LightWater", idxT, ExcludedTrialUIDs);
	D{k} = iCollapseByMouse(rows);
	fprintf('%s：%d 只鼠有散度\n', cohName(k), height(D{k}));
end

V = cell(2, 2);   % {layer, cohort}
layerName = ["MOp2/3", "MOp5"];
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
GroupPair = table([layerName(:), layerName(:)], repmat(cohName, numel(layerName), 1), ...
	'VariableNames', dataTable.Properties.DimensionNames);
compareGroup = table(GroupPair);
colorTable = array2table(pairCols, 'VariableNames', {'R', 'G', 'B'}, 'RowNames', cellstr(cohName));

f = figure('Color', 'w', 'Name', 'English Fig3G divergence by layer 12h vs 7d');
f.Units = 'centimeters';
f.Position(3:4) = [9, 4];
[~, optional, barHandles, errorBars] = UniExp.BarScatterCompare(dataTable, compareGroup, ...
	colorTable, gca, UniExp.Flags.IndividualErrorbars, 'AsteriskThreshold', 0.05);
ax = ancestor(barHandles(1), 'axes');
iOverridePText(optional, layerName, P);
for iBar = 1:numel(barHandles)
	barHandles(iBar).LineStyle = 'none';
	barHandles(iBar).FaceColor = pairCols(iBar, :);
	barHandles(iBar).BaseLine.Visible = 'off';
end
legendHandle = optional.Legend;
legendHandle.String = cellstr(cohName);
legendHandle.Title.String = '';
legendHandle.Location = 'eastoutside';
legendHandle.Box = 'off';
xticklabels(ax, layerName);
ylabel(ax, 'Divergence');
box(ax, 'off');
grid(ax, 'off');

TransferLearning.ApplyStandardExportStyle(f, 2);
drawnow;
axisUnits = ax.Units;
ax.Units = 'points';
axisWidth = ax.Position(3);
ax.Units = axisUnits;
capSize = axisWidth * barHandles(1).BarWidth * barHandles(1).GroupWidth / (2 * diff(xlim(ax)) * numel(barHandles));
barCenters = [barHandles(1).XEndPoints(:), barHandles(2).XEndPoints(:)];
for iError = 1:height(errorBars)
	errorBar = errorBars.Object(iError);
	if isgraphics(errorBar)
		[~, iCohort] = min(min(abs(barCenters - errorBar.XData(1)), [], 1));
		errorBar.Color = pairCols(iCohort, :);
		errorBar.CapSize = capSize;
	end
end
iRetunePValueLines(optional);
svgPath = TransferLearning.StandardFigureSvgPath('English_Fig3G_DivergenceByLayer_12hVs7d.svg');
print(f, svgPath, '-dsvg');

%% ================= 局部函数 =================
function iOverridePText(optional, layerNames, pLayers)
% BarScatterCompare 仅负责布局和比较线；星号仍对应本脚本逐层独立样本秩和检验。
comparisons = optional.MultiCompare;
[~, layerIndices] = ismember(comparisons.Layer(:, 1), layerNames);
for iComparison = 1:height(comparisons)
	pText = comparisons.PText(iComparison);
	if isgraphics(pText)
		pText.String = TransferLearning.Style.FormatPValueText(pLayers(layerIndices(iComparison)));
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
function rows = iSessionDivergenceByLayer(sessTable, stimNames, idxT, ExcludedTrialUIDs)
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
	nts = nts(~ismember(uint64(nts.TrialUID), uint64(ExcludedTrialUIDs)), :);
	trialUIDs = unique(uint64(nts.TrialUID), 'stable');
	if numel(trialUIDs) < 2
		continue;
	end
	[CTT, cellUIDs] = iBuildCtt(nts, trialUIDs);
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
