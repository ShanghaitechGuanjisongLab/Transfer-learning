% 英文图5F：TH 抑制组与 THControl 行为对照组的学习速度和达标块数
%
% 上排为学习速度，下排为达标块数，散点表示单鼠。
%
% 数据队列：
%   Control = THControl 中全部 8 只行为对照鼠
%   TH   = BuildTHInhibitTrialTable()（成像鼠）+ BuildPOBehaviorTrialTable()（纯行为鼠）
%   slope = 真正逐trial顺序的无惩罚sigmoid，排除LightWater/AudioWater混合鼠和完全阶跃鼠
%   FirstPerf / BlocksToHalf 由逐鼠逐 block 命中率算（与 Metrics.PerMouseSessionSummary 同定义）
%   检验：学习速度用双侧秩和检验，达标块数用双侧等方差独立样本 t 检验。
%
% 配色：Control = Color12h #FAB387，TH = ColorTH #CBA6F7
%
% 输出（SVG）：English_Fig5F_THInhibit_MetricBars_SlopeAndBlocksTo50.svg

%% ---------- 数据 ----------
trialTable = TransferLearning.BuildTHInhibitComparisonTrials();

% slope（真正逐trial顺序的无惩罚sigmoid，排除混合鼠和完全阶跃鼠）
[PM,~,excludedMice] = TransferLearning.Metrics.ContinuousTrialSlopePerMouse(trialTable);
gName = ["THControl", "THInhibit"];
gLabel = ["Control", "hM4D TH"]; % 图上的组名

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
V{3} = {PM.Slope(PM.Group == gName(1)), PM.Slope(PM.Group == gName(2))};

SlopeP = TransferLearning.BehaviorSessions.iRanksumSafe(V{3}{1}, V{3}{2});

%% ---------- 画图：学习速度与达标块数 ----------
%上 = Sigmoid slope，下 = Blocks to 50%；First block 见图 5G 左侧
pairCols = [TransferLearning.Color12h; TransferLearning.ColorTH] / 255;   %#FAB387 / #CBA6F7
figScale = 2;
figW = 2;   %cm，排版宽度（最终约 45 mm）
figH = 4.0;   %cm，排版高度（最终 40 mm）

f = figure('Color', 'w', 'Name', [TransferLearning.FigureId(mfilename), ' TH metric bars slope over blocks-to-50']);
f.Units = 'centimeters';
f.Position(3:4) = [figW figH] * figScale;
layout = tiledlayout(f, 2, 1, 'TileSpacing', 'tight', 'Padding', 'tight');
axTop = nexttile(layout, 1);
[TopComparison, TopCaps] = iBarPair(axTop, V{3}, pairCols, gLabel, 'Learning speed', SlopeP);
axBot = nexttile(layout, 2);
[BottomComparison, BottomCaps] = iBarPair(axBot, V{2}, pairCols, gLabel, 'Blocks to 50%');
fprintf('学习速度：秩和 p=%.9g；达到 50%% 的块数：独立样本 t 检验 p=%.9g。\n', SlopeP, BottomComparison.PValue);
%两组名只在下面那张图出现，上面那张去掉 x 轴刻度标签
axTop.XTickLabel = [];
TransferLearning.ApplyStandardExportStyle(f, figScale);
MATLAB.Graphics.PLineRetune(TopComparison.PLine, TopComparison.PText);
MATLAB.Graphics.PLineRetune(BottomComparison.PLine, BottomComparison.PText);
TopCaps();
BottomCaps();
svgPath = TransferLearning.StandardFigureSvgPath(['English_', TransferLearning.FigureId(mfilename), '_THInhibit_MetricBars_SlopeAndBlocksTo50.svg']);
print(f, svgPath, '-dsvg');

%% ================= 局部函数 =================
function [Comparisons, CapsizeRetune] = iBarPair(ax, Values, cols, grpLabels, ylab, ManualP)
DataCell = cellfun(@(Data) reshape(double(Data(isfinite(Data))), 1, []), Values(:), UniformOutput=false);
CompareGroups = table([1 2], VariableNames={'GroupPair'});
ObjectIndependence = table(true, RowNames={'ErrorBars'}, VariableNames={'Compare'});
PAnnotationRanges = table([0.001;0.05;1], ["p<0.001";missing;"n.s."], VariableNames={'UpperBound','Annotation'});
ShowScatter = true;
[Bars, ErrorBars, CapsizeRetune, Optional] = UniExp.BarScatterCompare2(DataCell, ax, ShowScatter, CompareGroups=CompareGroups, ObjectIndependence=ObjectIndependence, PAnnotationRanges=PAnnotationRanges);
set(Optional.ScatterLines, Marker='.');
for GroupIndex = 1:size(cols, 1)
	set(Optional.ScatterLines(GroupIndex), MarkerEdgeColor=cols(GroupIndex, :) / TransferLearning.BarColorDivide);
end
StyleBars(Bars, ErrorBars, cols);
ax.XTick = 1:2;
ax.XTickLabel = cellstr(grpLabels);
ylabel(ax, ylab);
box(ax, 'off');
legend(ax, 'off');
Comparisons = Optional.CompareGroups;
if nargin == 6
	Comparisons.PText.String = TransferLearning.Style.FormatPValueText(ManualP);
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
	if isprop(Bar, 'BaseLine') && isgraphics(Bar.BaseLine)
		Bar.BaseLine.Visible = 'off';
	end
end
for ErrorIndex = 1:numel(ErrorBars)
	ErrorBars(ErrorIndex).Color = Colors(ErrorIndex, :);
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

