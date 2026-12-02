% English Fig5F: TH 抑制 vs 12 h 对照，行为指标柱图（本图输出Blocks to 50%与Sigmoid slope）
%
% 版式照 英文图/Fig_MetricBars_Pairwise.m：每指标一张 18×40 mm 小图、6 pt、
%   柱宽 3 mm、单向手绘误差棒、PLine 星号置于柱顶。
%
% 数据队列：
%   12 h = BuildIntervalBehaviorCurves() 里 Group=="12h"（全部 12-h 行为队列）
%   TH   = BuildTHInhibitTrialTable()（成像鼠）+ BuildPOBehaviorTrialTable()（纯行为鼠）
%   slope = 真正逐trial顺序的无惩罚sigmoid，排除LightWater/AudioWater混合鼠和完全阶跃鼠
%   FirstPerf / BlocksToHalf 由逐鼠逐 block 命中率算（与 Metrics.PerMouseSessionSummary 同定义）
%   检验：非配对 ranksum（同 Fig1 柱图口径）
%
% 配色（最新 Catppuccin）：12 h = Color12h #FAB387，TH = ColorTH #CBA6F7（该配对 ΔHue 116°）
%
% 输出（SVG）：English_Fig5F_THInhibit_MetricBars_SlopeAndBlocksTo50.svg

%% ---------- 数据 ----------
[IntervalCurves, IntervalTrials] = TransferLearning.BuildIntervalBehaviorCurves();
controlTrials = IntervalTrials(IntervalTrials.Group == "12h", :);
controlCurves = IntervalCurves(IntervalCurves.Group == "12h", :);
controlTrials = innerjoin(controlTrials, ...
	controlCurves(:, {'Group', 'Mouse', 'DateTime', 'Block'}), ...
	'Keys', {'Group', 'Mouse', 'DateTime'});
thImagingTrials = TransferLearning.BuildTHInhibitTrialTable();
thBehaviorTrials = TransferLearning.BuildPOBehaviorTrialTable();
commonVariables = {'Group', 'Mouse', 'DateTime', 'Block', 'Behavior', 'Source', 'TrialIndex', 'BlockUID'};
trialTable = [controlTrials(:, commonVariables); ...
	thImagingTrials(:, commonVariables); thBehaviorTrials(:, commonVariables)];
trialTable.Stimulus = repmat("LightWater",height(trialTable),1);

% slope（真正逐trial顺序的无惩罚sigmoid，排除混合鼠和完全阶跃鼠）
[PM,~,excludedMice] = TransferLearning.Metrics.ContinuousTrialSlopePerMouse(trialTable);
PM.FitEligible = ~PM.AtSlopeBoundary;
assignin('base','Fig5F_ContinuousTrialSlopes',PM);
assignin('base','Fig5F_ExcludedMice',excludedMice);
gName = ["12h", "THInhibit"];      % 数据里的原始组名，不改筛选键
gLabel = ["Control", "TH"];       % 图上的组名

% first block / blocks to 50%
perMouse = table(strings(0, 1), strings(0, 1), nan(0, 1), nan(0, 1), ...
	'VariableNames', {'Group', 'Mouse', 'FirstPerf', 'BlocksToHalf'});
mice = unique(string(trialTable.Mouse), 'stable');
for iG = 1:2
	for iM = 1:numel(mice)
		R1 = trialTable(string(trialTable.Group) == gName(iG) & string(trialTable.Mouse) == mice(iM), :);
		if isempty(R1)
			continue;
		end
		blk = double(R1.Block);
		beh = double(R1.Behavior);
		bi = unique(blk);
		rate = arrayfun(@(b) mean(beh(blk == b), 'omitnan'), bi);
		perMouse = [perMouse; table(gName(iG), mice(iM), rate(1), iBlocksToHalf(bi, rate), ...
			'VariableNames', {'Group', 'Mouse', 'FirstPerf', 'BlocksToHalf'})]; %#ok<AGROW>
	end
end

%% ---------- 三指标 ----------
V = cell(1, 3);
V{1} = {perMouse.FirstPerf(perMouse.Group == gName(1)), perMouse.FirstPerf(perMouse.Group == gName(2))};
V{2} = {perMouse.BlocksToHalf(perMouse.Group == gName(1)), perMouse.BlocksToHalf(perMouse.Group == gName(2))};
okElig = logical(PM.FitEligible);
V{3} = {PM.Slope(PM.Group == gName(1) & okElig), PM.Slope(PM.Group == gName(2) & okElig)};

metricTag = ["FirstBlock", "BlocksTo50", "SigmoidSlope"];
metricYlab = ["Hit rate", "Blocks to 50%", "Sigmoid slope"];
P = nan(1, 3);
fprintf('\n=== Fig5F TH 抑制 vs Control 三指标 ===\n');
for m = 1:3
	[P(m), ~] = TransferLearning.BehaviorSessions.iRanksumSafe(V{m}{1}, V{m}{2});
	fprintf('%-14s Control %.3f ± %.3f (n=%d) | TH %.3f ± %.3f (n=%d) | ranksum p = %.4g\n', ...
		metricTag(m), mean(V{m}{1}(isfinite(V{m}{1}))), iSEM(V{m}{1}), nnz(isfinite(V{m}{1})), ...
		mean(V{m}{2}(isfinite(V{m}{2}))), iSEM(V{m}{2}), nnz(isfinite(V{m}{2})), P(m));
end

%% ---------- 画图（照 Fig1 柱图口径，两个指标上下排一张）----------
%上 = Sigmoid slope，下 = Blocks to 50%；First block 不显著，不出图
pairCols = [TransferLearning.Color12h; TransferLearning.ColorTH] / 255;   %#FAB387 / #CBA6F7
figScale = 2;
figW = 2;   %cm，排版宽度（最终 22 mm）
figH = 4.0;   %cm，排版高度（最终 40 mm）
iAxesRectTop = [0.44 0.605 0.52 0.335];
iAxesRectBot = [0.44 0.145 0.52 0.335];

f = figure('Color', 'w', 'Name', 'Fig5F TH metric bars slope over blocks-to-50');
f.Units = 'centimeters';
f.Position(3:4) = [figW figH] * figScale;
axTop = axes(f, 'Position', iAxesRectTop);
axBot = axes(f, 'Position', iAxesRectBot);

iBarPair(axTop, V{3}{1}, V{3}{2}, pairCols, gLabel, P(3), 'Learning speed');
iBarPair(axBot, V{2}{1}, V{2}{2}, pairCols, gLabel, P(2), 'Blocks to 50%');
%两组名只在下面那张图出现，上面那张去掉 x 轴刻度标签
axTop.XTickLabel = [];
%按柱宽统一误差帽：CapSize换算为数据宽度，并受轴区宽度归一。
iUnifyErrorBarCapSizes([axTop, axBot], 0.75);
%先应用标准样式（字号/线宽），再校正柱宽，最后 print
svgPath = TransferLearning.ExportStandardFigure(f,figScale,'English_Fig5F_THInhibit_MetricBars_SlopeAndBlocksTo50.svg');

%% ================= 局部函数 =================
function iBarPair(ax, va, vb, cols, grpLabels, pVal, ylab)
DataCell = {double(va(:)), double(vb(:))};
CompareGroup = table([1 2], 'VariableNames', {'GroupPair'});
[~, Optional, Bars, ErrorBars] = UniExp.BarScatterCompare(DataCell, CompareGroup, ax, UniExp.Flags.IndividualErrorbars);
StyleBars(Bars, ErrorBars, cols);
ax.XTick = 1:2;
ax.XTickLabel = cellstr(grpLabels);
ylabel(ax, ylab);
box(ax, 'off');
legend(ax, 'off');
Comparisons = Optional.MultiCompare;
if istable(Comparisons) && ismember('PText', Comparisons.Properties.VariableNames)
	assert(height(Comparisons) == 1, 'Fig5F:UnexpectedComparisons', '每组应只有一个组间比较。');
	PText = Comparisons.PText(1);
	PText.String = TransferLearning.Style.iFormatPText(pVal);
	PText.Tag = 'PText';
	if ismember('PLine', Comparisons.Properties.VariableNames)
		PLine = Comparisons.PLine(1);
		PLine.Tag = 'PLine';
	end
end
end

function StyleBars(Bars, ErrorBars, Colors)
if isscalar(Bars)
	Bars.FaceColor = 'flat';
	Bars.CData = Colors(1:numel(Bars.YData), :);
else
	for BarIndex = 1:numel(Bars)
		Bars(BarIndex).FaceColor = Colors(BarIndex, :);
	end
end
for Bar = Bars(:)'
	Bar.EdgeColor = 'none';
	Bar.FaceAlpha = 1;
	Bar.BarWidth = 0.5;
	if isprop(Bar, 'BaseLine') && isgraphics(Bar.BaseLine)
		Bar.BaseLine.Visible = 'off';
	end
end
if istable(ErrorBars) && ismember('Object', ErrorBars.Properties.VariableNames)
	for ErrorIndex = 1:height(ErrorBars)
		ErrorBar = ErrorBars.Object(ErrorIndex);
		if isgraphics(ErrorBar) && ErrorIndex <= size(Colors, 1)
			ErrorBar.Color = Colors(ErrorIndex, :);
		end
	end
end
end

function iUnifyErrorBarCapSizes(Axes, Ratio)
arguments
	Axes (1, 2)
	Ratio (1, 1) double = 0.75
end
for Ax = Axes(:)'
	Bars = findall(Ax, 'Type', 'bar');
	ErrorBars = findall(Ax, 'Type', 'errorbar');
	if isempty(Bars) || isempty(ErrorBars)
		continue;
	end
	BarWidth = Bars(1).BarWidth;
	% CapSize以磅计；按轴区宽度与数据范围换算目标帽宽。
	OldUnits = Ax.Units;
	Ax.Units = 'points';
	AxisWidth = Ax.Position(3);
	Ax.Units = OldUnits;
	XRange = diff(xlim(Ax));
	if ~isfinite(XRange) || XRange <= 0 || ~isfinite(AxisWidth) || AxisWidth <= 0
		continue;
	end
	CapSize = BarWidth * Ratio * AxisWidth / XRange;
	for E = ErrorBars(:)'
		if isprop(E, 'CapSize')
			E.CapSize = CapSize;
		end
	end
end
end

function half = iBlocksToHalf(x, y)
%首个 >=0.5 的 block，相邻两点线性插值；始终未达到记 max(block)+1
x = double(x(:));
y = double(y(:));
use = isfinite(y);
x = x(use);
y = y(use);
if isempty(y)
	half = NaN;
	return;
end
ic = find(y >= 0.5, 1, 'first');
if isempty(ic)
	half = max(x) + 1;
elseif ic == 1
	half = x(1);
else
	half = x(ic - 1) + (0.5 - y(ic - 1)) / (y(ic) - y(ic - 1));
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
