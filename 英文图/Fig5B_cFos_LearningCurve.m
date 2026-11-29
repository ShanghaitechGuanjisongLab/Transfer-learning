% English Fig5B（cFos 抑制 vs Control）：前 7 个 block 的误差棒折线学习曲线
%   实心点 + 对称误差棒 + 连线（不画拟合、不加阴影带），口径同 Fig1B。
%
% 说明：Fig_cFos_LearningCurve_Full.m 画的是【全部 block】+ 阴影带；
%   这里只展示 1–7 个 block，便于和 Fig1 的 block 窗口对齐。
%
% 配色（最新 Catppuccin）：
%   Control = #8C8C8C 中性灰；cFos = ColorcFos #B4BEFE（×0.65 压暗版，白底可读）
%
% 输出（SVG）：
%   English_Fig5B_cFos_LearningCurve.svg
%
% 相关面板（各自独立脚本，一脚本一图）：
%   Fig5C_cFos_BlocksTo50.m       -> English_Fig5C_cFos_BlocksTo50.svg
%   Fig_cFos_SigmoidSlope.m       -> English_Fig5_cFos_SigmoidSlope.svg（暂无字母）
%
% Execution (hard requirement): 保持为脚本（不要转成 function），在编辑器里 Run/F5。

% --- 0) Ensure project loaded (for UniExp)
try
	if ~exist('UniExp.DataSet', 'class')
		thisFile = mfilename('fullpath');
		thisDir = fileparts(thisFile);
		prjFile = fullfile(thisDir, '..', 'Transferlearning.prj');
		if exist(prjFile, 'file')
			try
				matlab.project.loadProject(prjFile);
			catch
			end
		end
	end
catch
end
if ~any(strcmpi(strsplit(path, pathsep), 'd:\git\Transfer-Learning'))
	addpath('d:\git\Transfer-Learning');
end

% --- 1) Load cFos database
matPath = "\\Data-Server-2\个人数据\张天夫\202611\cFos合集.v3.mat";
DS = UniExp.DataSet(matPath);

% --- 2) Build group table (Mouse -> Group)
S = DS.Mice;
if isempty(S)
	error('Fig2HcFos:EmptyMiceTable', 'DS.Mice is empty.');
end
if ~ismember('Mouse', S.Properties.VariableNames)
	if ~isempty(S.Properties.RowNames)
		S.Mouse = string(S.Properties.RowNames);
	else
		error('Fig2HcFos:MissingMouse', 'DS.Mice has no Mouse column or RowNames.');
	end
end
S.Mouse = string(S.Mouse);
needVars = ["ExpressedBrain", "MarkTimes"];
for k = 1:numel(needVars)
	if ~ismember(needVars(k), string(S.Properties.VariableNames))
		error('Fig2HcFos:MissingMiceVar', 'DS.Mice lacks required var: %s', needVars(k));
	end
end
S.Group = string(S.ExpressedBrain);
S.Group(~logical(S.MarkTimes)) = "Control";
try
	bad = arrayfun(@(g) nnz(char(g) == ' ') > 1, S.Group);
	S = S(~bad, :);
catch
end
S = S(ismember(S.Group, ["Control", "MOp"]), :);
[~, ia] = unique(S.Mouse, 'stable');
S = S(ia, :);
if isempty(S)
	error('Fig2HcFos:EmptyGroups', 'No mice left after filtering to Control/MOp.');
end

% --- 3) Query LightWater behavior blocks -> session level
B = TransferLearning.BehaviorSessions.iQueryLightWaterBlocks(DS, false);
if isempty(B)
	error('Fig2HcFos:EmptyBehavior', 'No LightWater behavior rows found.');
end
B.Mouse = string(B.Mouse);
B.DateTime = TransferLearning.BehaviorSessions.iNormalizeDateTime(B.DateTime);
J = innerjoin(B, S(:, {'Mouse', 'Group'}), 'Keys', 'Mouse');
J.Group = string(J.Group);
vars = intersect(J.Properties.VariableNames, {'Mouse', 'DateTime', 'Performance', 'Group', 'Phase'}, 'stable');
Sess = TransferLearning.BehaviorSessions.iSessionizeByDateTime(J(:, vars));
Sess = sortrows(Sess, {'Group', 'Mouse', 'DateTime'});
Sess = TransferLearning.BehaviorSessions.iAddSessionIndex(Sess);

grpOrder = ["Control", "MOp"];      % 数据里的组名
grpLabel = ["Control", "cFos"];     % 图上的组名
nG = numel(grpOrder);
maxBlock = 7;                       % 只展示前 7 个 block

% --- 4) 配色（曲线：压暗版）
lineColor = [[140, 140, 140] / 255; round(TransferLearning.ColorcFos * 0.65) / 255];

% --- 5) 逐鼠逐 session 命中率 -> 组均值 ± SEM（只用前 7 个 block）
X = cell(1, nG); MU = cell(1, nG); SEM = cell(1, nG);
for g = 1:nG
	Sg = Sess(Sess.Group == grpOrder(g), :);
	mice = unique(string(Sg.Mouse), 'stable');
	M = nan(numel(mice), maxBlock);
	for i = 1:numel(mice)
		r = Sg(string(Sg.Mouse) == mice(i), :);
		[~, ord] = sort(double(r.Session));
		y = double(r.Performance(ord));
		n = min(numel(y), maxBlock);
		M(i, 1:n) = y(1:n).';
	end
	X{g} = 1:maxBlock;
	MU{g} = mean(M, 1, 'omitnan');
	SEM{g} = std(M, 0, 1, 'omitnan') ./ sqrt(sum(isfinite(M), 1));
	SEM{g}(~isfinite(SEM{g})) = 0;
	fprintf('%s（%s）：n=%d 只鼠；前 %d block 均值 %s\n', ...
		grpLabel(g), grpOrder(g), numel(mice), maxBlock, mat2str(round(MU{g}, 3)));
end

% --- 6) 组效应（前 7 个 block 的 two-way ANOVA）
Sess7 = Sess(Sess.Session <= maxBlock, :);
pGroup = TransferLearning.Style.TwoWayAnovaGroupPValue(Sess7, 'Performance', 'Session', 'Group', 'Mouse');
fprintf('组效应 two-way ANOVA（block 1-%d）p = %.4g\n', maxBlock, pGroup);

%% ================= 出图：误差棒折线学习曲线（前 7 个 block）=================
figScale = 2;          %导出倍率：90×80 mm、12 pt → 排版缩 1/2 得 45×40 mm、6 pt
figWmm = 45;
figHmm = 40;
f = figure('Color', 'w', 'Name', 'Fig5B cFos learning curve (blocks 1-7)');
f.Units = 'centimeters';
f.Position(3:4) = [figWmm, figHmm] / 10 * figScale;
ax = axes(f, 'Position', [0.18 0.19 0.79 0.75]);
hold(ax, 'on');

%点大小：样式会把所有 LineWidth 设为 1 pt（导出体系下 2 pt），marker 描边也走 LineWidth，
%所以点要开得比线宽大一截才不会被描边吃掉
markerSize = 8;   %pt（导出尺寸）→ 排版后约 4 pt、直径 ≈1.4 mm
hPt = gobjects(nG, 1);
for g = 1:nG
	%绘制顺序：连接线在最下、误差棒居中、实心点在最上
	plot(ax, X{g}, MU{g}, '-', 'Color', lineColor(g, :), 'LineWidth', 1, 'Tag', 'connLine');
	iErrorBar(ax, X{g}, MU{g}, SEM{g}, lineColor(g, :), figWmm);
	hPt(g) = plot(ax, X{g}, MU{g}, 'o', 'LineStyle', 'none', 'Tag', 'dataPt', ...
		'MarkerSize', markerSize, 'MarkerFaceColor', lineColor(g, :), 'MarkerEdgeColor', 'none');
end

ax.XLim = [0.4, maxBlock + 0.6];
ax.XTick = 1:maxBlock;
ax.YLim = [0, 1.05];
xlabel(ax, 'Block');
ylabel(ax, 'Hit rate');
ax.FontSize = 6;
ax.LineWidth = 0.5;
box(ax, 'off');
grid(ax, 'off');

%显著性：一条横线跨越要对比的 block 区间，星号居中放在横线上方（原 Fig2H 标法）
if pGroup < 0.05
	upBoth = 0;
	for g = 1:nG
		upBoth = max(upBoth, max(MU{g} + SEM{g}));
	end
	yPLine = upBoth + 0.05;
	plot(ax, [1, maxBlock], [yPLine, yPLine], 'k-', 'LineWidth', 1);
	text(ax, (1 + maxBlock) / 2, yPLine + 0.005, ...
		string(TransferLearning.Style.iFormatPStars(pGroup)), ...
		'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', 'FontSize', 6);
	ax.YLim = [0, max(1.05, yPLine + 0.12)];
end

lg = legend(ax, hPt, cellstr(grpLabel), 'Location', 'southeast', 'NumColumns', 1);
lg.Box = 'off';

iExactPaper(f, figWmm / 10 * figScale, figHmm / 10 * figScale);
%先上标准样式（所有线宽统一成 1 pt），再单独把误差棒调细到 0.5 pt
TransferLearning.ApplyStandardExportStyle(f, figScale);
set(findall(f, 'Type', 'line', '-regexp', 'Tag', '^errBar'), 'LineWidth', 0.5 * figScale);
svgPath = TransferLearning.StandardFigureSvgPath('English_Fig5B_cFos_LearningCurve.svg');
print(f, svgPath, '-dsvg');
fprintf('Wrote: %s\n', svgPath);

assignin('base', 'Fig5B_cFos_Sessions', Sess);
assignin('base', 'Fig5B_cFos_Curves', struct('Block', {X}, 'Mean', {MU}, 'SEM', {SEM}, 'GroupOrder', grpOrder, 'GroupLabel', grpLabel, 'PGroup', pGroup));

%% ================= 局部函数 =================
function iErrorBar(ax, x, y, e, col, figWmm)
%mean±SEM 对称误差棒（竖线 + 上下两个横帽）。
%不用 errorbar 的原因：CapSize 以点为单位、不随字号/画布缩放，导出 12 pt 时会过短
drawnow;
apx = getpixelposition(ax);
fpx = getpixelposition(ancestor(ax, 'figure'));
xSpan = diff(ax.XLim);
axesWmm = apx(3) / fpx(3) * figWmm;
capHalf = 0.60 * xSpan / axesWmm;   %横帽半宽（mm）→ 总宽 ≈ 1.2 mm
for k = 1:numel(x)
	if ~(e(k) > 0)
		continue;   %SEM=0 时横帽会正好压在点上，像一条粗线，干脆不画
	end
	yLo = y(k) - e(k);
	yHi = y(k) + e(k);
	%一条折线画完「上横—竖线—下横」：保证三段线宽完全一致
	xs = [x(k) - capHalf, x(k) + capHalf, x(k), x(k), x(k) - capHalf, x(k) + capHalf];
	ys = [yHi, yHi, yHi, yLo, yLo, yLo];
	plot(ax, xs, ys, '-', 'Color', col, 'LineWidth', 1, 'Tag', 'errBar');
end
end

function iExactPaper(f, wCm, hCm)
%固定画布尺寸：PaperPositionMode='auto' 会在小图上额外加边距
f.PaperUnits = 'centimeters';
f.PaperSize = [wCm hCm];
f.PaperPosition = [0 0 wCm hCm];
f.PaperPositionMode = 'manual';
end
