% FigS1C：延迟与无延迟声→光迁移的学习曲线及首block插图。
% Undelayed使用ALPureBehavior纯行为队列；Delayed使用A2L_L_0928。
% 曲线为前6个block的跨鼠均值±SEM；组效应采用含小鼠随机截距的LMM。
% 首block插图为逐鼠均值的非配对ranksum比较。
%
% 输出（SVG）：
%   English_FigS1C_DelayedVsUndelayed_LightWaterLearningCurve.svg
%   English_FigS1C_DelayedVsUndelayed_FirstBlock_Inset.svg

thisDir = fileparts(mfilename('fullpath'));
if ~exist('UniExp.DataSet', 'class')
	prjFile = fullfile(thisDir, '..', 'Transferlearning.prj');
	if exist(prjFile, 'file'), matlab.project.loadProject(prjFile); end
end
warning('off', 'UniExp:Exception:Block_must_warn');

% undelayed = 纯行为队列（ALPureBehavior）+ 成像队列（AudioLightBaseline），共 22 只鼠
TuA = TransferLearning.DelayComparison.LightSessionTable(TransferLearning.ALPureBehavior(), ...
	"LightWater", "Transfer", "Final");
TuA = TuA(isfinite(TuA.Performance) & TuA.NTrial > 0, :);
TuA.Source = repmat("ALPureBehavior", height(TuA), 1);
TuB = TransferLearning.DelayComparison.LightSessionTable(TransferLearning.AudioLightBaseline(), ...
	"LightWater", "Transfer", "Final");
TuB = TuB(isfinite(TuB.Performance) & TuB.NTrial > 0, :);
TuB.Source = repmat("AudioLightBaseline", height(TuB), 1);
Tu = [TuA(:, {'Mouse', 'DateTime', 'Performance', 'Source'}); ...
	TuB(:, {'Mouse', 'DateTime', 'Performance', 'Source'})];
Td = TransferLearning.DelayComparison.CohortBlocks("DelayedBehaviorTransfer");
% 排除完全未学会的鼠（Task A 末场命中率：yqn2351 0.44、yqn2302 0.72，均远低于平台/100%）
Td = Td(~ismember(string(Td.Mouse), ["yqn2302", "yqn2351"]), :);
Tu.Group = repmat("Undelayed", height(Tu), 1);
Td.Group = repmat("Delayed", height(Td), 1);
Tu = TransferLearning.DelayComparison.AddBlockIndex(Tu);
Td = TransferLearning.DelayComparison.AddBlockIndex(Td);
allSessions = [Tu; Td];
cohorts = ["Undelayed", "Delayed"];
maxBlock = 6;

for k = 1:2
	use = allSessions.Group == cohorts(k);
	fprintf('%s：%d 只鼠，%d 个会话\n', cohorts(k), numel(unique(allSessions.Mouse(use))), nnz(use));
end

baseRGB = TransferLearning.Color12h;
lineColor = baseRGB / 255;
barFill = [baseRGB / 255; round(baseRGB * 0.35 + 255 * 0.65) / 255];
lineStyles = {'-', '--'};

MU = cell(1, 2);
SEM = cell(1, 2);
X = cell(1, 2);
for k = 1:2
	use = allSessions.Group == cohorts(k) & allSessions.Block <= maxBlock;
	Sg = allSessions(use, :);
	mu = nan(1, maxBlock);
	se = nan(1, maxBlock);
	for b = 1:maxBlock
		y = double(Sg.Performance(Sg.Block == b));
		if isempty(y), continue; end
		mu(b) = mean(y, 'omitnan');
		se(b) = std(y, 'omitnan') / sqrt(numel(y));
	end
	X{k} = 1:maxBlock;
	MU{k} = mu;
	SEM{k} = se;
	SEM{k}(~isfinite(SEM{k})) = 0;
	fprintf('  %-10s 前 %d block 均值 %s\n', cohorts(k), maxBlock, mat2str(round(mu, 3)));
end

sessions7 = allSessions(allSessions.Block <= maxBlock, :);
pGroup = TransferLearning.Style.TwoWayAnovaGroupPValue(sessions7, 'Performance', 'Block', 'Group', 'Mouse');
pAll = TransferLearning.Style.TwoWayAnovaGroupPValue(allSessions, 'Performance', 'Block', 'Group', 'Mouse');
fprintf('LMM Group p：block 1-%d = %.4g；全部 block = %.4g\n', maxBlock, pGroup, pAll);

firstSessions = allSessions(allSessions.Block == 1, :);
firstValues = {
	firstSessions.Performance(firstSessions.Group == cohorts(1)), ...
	firstSessions.Performance(firstSessions.Group == cohorts(2))};
firstValues{1} = firstValues{1}(isfinite(firstValues{1}));
firstValues{2} = firstValues{2}(isfinite(firstValues{2}));
pFirst = TransferLearning.BehaviorSessions.iRanksumSafe(firstValues{1}, firstValues{2});
%% 

figScale = 2;
figWmm = 50;
figHmm = 40;
f = figure('Color', 'w', 'Name', 'FigS1C delayed vs undelayed light-water learning curve');
f.Units = 'centimeters';
f.Position(3:4) = [figWmm, figHmm] / 10 * figScale;
hold on;
ax=gca;

markerSize = 8;
hl = gobjects(2, 1);
for k = 1:2
	hl(k) = plot(ax, X{k}, MU{k}, lineStyles{k}, 'Color', lineColor, 'LineWidth', 1, 'Tag', 'connLine');
	iErrorBarCurve(ax, X{k}, MU{k}, SEM{k}, lineColor, figWmm);
	plot(ax, X{k}, MU{k}, 'o', 'LineStyle', 'none', 'Tag', 'dataPt', ...
		'MarkerSize', markerSize, 'MarkerFaceColor', lineColor, 'MarkerEdgeColor', 'none');
	hl(k).Marker = 'o';
	hl(k).MarkerSize = markerSize;
	hl(k).MarkerFaceColor = lineColor;
	hl(k).MarkerEdgeColor = 'none';
end

xlabel(ax, 'Block');
ylabel(ax, 'Hit rate');
box(ax, 'off');

upBoth = 0;
for k = 1:2
	upBoth = max(upBoth, max(MU{k} + SEM{k}));
end
yPLine = upBoth + 0.05;
plot(ax, [1, maxBlock], [yPLine, yPLine], 'k-', 'LineWidth', 1);
text(ax, (1 + maxBlock) / 2, yPLine + 0.01, ...
	string(TransferLearning.Style.iFormatPStars(pGroup)), ...
	'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom',AffectAutoLimits=true);

lg = legend(ax, hl, cellstr(cohorts), 'Location', 'southeastoutside', 'NumColumns', 1);
lg.Box = 'off';
title('💡');
TransferLearning.ApplyStandardExportStyle(f, figScale);
set(findall(f, 'Type', 'line', '-regexp', 'Tag', '^errBar'), 'LineWidth', 0.5 * figScale);
svgPath = TransferLearning.StandardFigureSvgPath('English_FigS1C_DelayedVsUndelayed_LightWaterLearningCurve.svg');
ax.YLim(1)=0;
ax.YLim(2)=yPLine + 0.16;   % 顶部留白，避免与灯泡标题重叠
ax.YTick(ax.YTick>1)=[];
ax.XTick(ax.XTick<1)=[];
print(f, svgPath, '-dsvg');
fprintf('\nWrote: %s\n', svgPath);
insetScale = 2;
insetWcm = 2;
insetHcm = 2;
%% 
fIn = figure('Color', 'none', 'Name', 'FigS1C first block inset');
fIn.Units = 'centimeters';
fIn.Position(3:4) = [insetWcm insetHcm] * insetScale;
axIn = axes(fIn, 'Position', [0.44 0.20 0.52 0.72]);
iBarPair(axIn, firstValues{1}, firstValues{2}, barFill, lineColor, ["", ""], pFirst, 'First block hit rate');
axIn.XTickLabel = {};
TransferLearning.ApplyStandardExportStyle(fIn, insetScale);
iContainAnnotations(fIn);
% fIn.Color = 'none';
% for a = findall(fIn, 'Type', 'axes').'
% 	a.Color = 'none';
% end
svgPath = TransferLearning.StandardFigureSvgPath('English_FigS1C_DelayedVsUndelayed_FirstBlock_Inset.svg');
exportgraphics(fIn, svgPath, 'ContentType', 'vector', 'BackgroundColor', 'none');
fprintf('\nWrote: %s\n', svgPath);

assignin('base', 'FigS1C_DelayData', struct('Sessions', allSessions, 'FirstValues', {firstValues}, 'PFirst', pFirst, 'PGroup', pGroup, 'PAll', pAll));

%% ================= 局部函数 =================
function iBarPair(ax, va, vb, fills, edgeCol, grpLabels, pVal, ylab)
hold(ax, 'on');
y = [mean(va), mean(vb)];
e = [iSEM(va), iSEM(vb)];
bar(ax, 1, y(1), 0.5, 'FaceColor', fills(1, :), 'EdgeColor', 'none', 'LineWidth', 0.5);
h2 = bar(ax, 2, y(2), 0.5, 'FaceColor', fills(2, :), 'EdgeColor', edgeCol, 'LineWidth', 1);
try
	h2.LineStyle = '--';
catch
end
setappdata(ax, 'BarPairData', struct('y', y, 'e', e, 'cols', [edgeCol; edgeCol]));
ax.XTick = 1:2;
ax.XTickLabel = cellstr(grpLabels);
ax.XTickLabelRotation = 0;
ax.FontSize = 6;
ax.LineWidth = 0.5;
xlim(ax, [0.5 2.5]);
ylabel(ax, ylab);
yTop = max([y + e, eps]) * 1.16;
ax.YLim = [0, yTop];
iDrawErrorBars(ax, y, e, [edgeCol; edgeCol], 0.16);
EB = errorbar(ax, 1:2, y, [0 0], e, 'LineStyle', 'none', 'Color', 'none', 'CapSize', 0.01);
D = table(repmat(EB, 1, 1), repmat(EB, 1, 1), 1, 2, ...
	string(TransferLearning.Style.iFormatPStars(pVal)), ...
	'VariableNames', ["ObjectA", "ObjectB", "IndexA", "IndexB", "Text"]);
[PLine,PText]=MATLAB.Graphics.PLine(D);
PLine.Tag="PLine";
PText.Tag="PText";
box(ax, 'off');
end

function iContainAnnotations(f)
for ax = findall(f, 'Type', 'axes').'
	tx = findall(ax, 'Type', 'text');
	top = -inf;
	for k = 1:numel(tx)
		e = tx(k).Extent;
		if numel(e) < 4 || any(isnan(e)), continue; end
		top = max(top, e(2) + e(4));
	end
end
end

function iDrawErrorBars(ax, y, e, cols, capHalf, lw)
if nargin < 6
	lw = 1;
end
for k = 1:2
	yTopBar = y(k) + e(k);
	plot(ax, [k k k], [y(k) yTopBar yTopBar], '-', 'Color', cols(k, :), ...
		'LineWidth', lw, 'Tag', 'barWhisker');
	plot(ax, [k - capHalf, k, k + capHalf], [yTopBar yTopBar yTopBar], '-', ...
		'Color', cols(k, :), 'LineWidth', lw, 'Tag', 'barCap');
end
end

function iErrorBarCurve(ax, x, y, e, col, figWmm)
apx = getpixelposition(ax);
fpx = getpixelposition(ancestor(ax, 'figure'));
xSpan = diff(ax.XLim);
axesWmm = apx(3) / fpx(3) * figWmm;
capHalf = 0.60 * xSpan / axesWmm;
for k = 1:numel(x)
	if ~(e(k) > 0), continue; end
	yLo = y(k) - e(k);
	yHi = y(k) + e(k);
	xs = [x(k) - capHalf, x(k) + capHalf, x(k), x(k), x(k) - capHalf, x(k) + capHalf];
	ys = [yHi, yHi, yHi, yLo, yLo, yLo];
	plot(ax, xs, ys, '-', 'Color', col, 'LineWidth', 1, 'Tag', 'errBar');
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
