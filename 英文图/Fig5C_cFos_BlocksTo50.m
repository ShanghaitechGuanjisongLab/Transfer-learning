% English Fig5C（cFos 抑制 vs Control）：Blocks to 50% 柱图
%   逐鼠一个值 + 单向 SEM 误差棒 + 秩和检验（两柱对比，口径同 Fig1 柱图）。
%
% 配色（最新 Catppuccin）：
%   Control = #8C8C8C 中性灰；cFos = ColorcFos #B4BEFE（柱用浅色）
%
% 输出（SVG）：
%   English_Fig5C_cFos_BlocksTo50.svg
%
% 相关面板（各自独立脚本，一脚本一图）：
%   Fig5B_cFos_LearningCurve.m    -> English_Fig5B_cFos_LearningCurve.svg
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

% --- 4) 配色（柱用浅色）
barColor = [[140, 140, 140] / 255; TransferLearning.ColorcFos / 255];

% --- 5) 逐鼠指标：Blocks to half
PerMouse = TransferLearning.Metrics.PerMouseSessionSummary(Sess);   % FirstPerf | BlocksToHalf
vHalf = cell(1, numel(grpOrder));
for g = 1:numel(grpOrder)
	vHalf{g} = double(PerMouse.BlocksToHalf(PerMouse.Group == grpOrder(g)));
	vHalf{g} = vHalf{g}(isfinite(vHalf{g}));
end
pHalf = iRanksum(vHalf{1}, vHalf{2});
fprintf('Blocks to 50%%：Control %.2f±%.2f (n=%d) | cFos %.2f±%.2f (n=%d) | p=%.4g\n', ...
	mean(vHalf{1}), iSEM(vHalf{1}), numel(vHalf{1}), mean(vHalf{2}), iSEM(vHalf{2}), numel(vHalf{2}), pHalf);

%% ================= 出图：Blocks to 50% =================
iMetricBar(vHalf, barColor, 'Blocks to 50%', pHalf, 'English_Fig5C_cFos_BlocksTo50.svg');

assignin('base', 'Fig5C_cFos_Sessions', Sess);
assignin('base', 'Fig5C_cFos_PerMouse', PerMouse);
assignin('base', 'Fig5C_cFos_P', struct('BlocksTo50', pHalf));

%% ================= 局部函数 =================
function iMetricBar(vals, barColor, ylab, pVal, outName)
%两柱对比图：22×40 mm、6 pt、柱宽 3 mm、单向误差棒 + 星号（同 Fig1 柱图口径）
barScale = 2;
barWcm = 2.2;
barHcm = 4.0;
fb = figure('Color', 'w', 'Name', outName);
fb.Units = 'centimeters';
fb.Position(3:4) = [barWcm barHcm] * barScale;
axb = axes(fb, 'Position', [0.44 0.13 0.52 0.82]);
iBarPair(axb, vals{1}, vals{2}, barColor, ["Ctrl", "cFos"], pVal, ylab);
iExactPaper(fb, barWcm * barScale, barHcm * barScale);
TransferLearning.ApplyStandardExportStyle(fb, barScale);
iFixBarWidths(fb, barWcm * 10, 1 * barScale);
svgBar = TransferLearning.StandardFigureSvgPath(outName);
print(fb, svgBar, '-dsvg');
fprintf('Wrote: %s\n', svgBar);
end

function iBarPair(ax, va, vb, cols, grpLabels, pVal, ylab)
hold(ax, 'on');
y = [mean(va), mean(vb)];
e = [iSEM(va), iSEM(vb)];
h = bar(ax, 1:2, y, 0.5, 'FaceColor', 'flat');   %宽度先给占位值，最后由 iFixBarWidths 统一校正
h.CData = cols;
h.EdgeColor = 'none';
h.LineWidth = 0.5;
setappdata(ax, 'BarPairData', struct('y', y, 'e', e, 'cols', cols));
ax.XTick = 1:2;
ax.XTickLabel = cellstr(grpLabels);
ax.XTickLabelRotation = 0;
ax.FontSize = 6;
ax.LineWidth = 0.5;
xlim(ax, [0.5 2.5]);
ylabel(ax, ylab);
yTop = max([y + e, eps]) * 1.20;   %只给 PLine 留 20% 余量，避免上半幅全空
if yTop <= 0
	yTop = 1;
end
ax.YLim = [0, yTop];
%DONE 误差棒先按占位宽度画，打印前由 iFixBarWidths 重绘
iDrawErrorBars(ax, y, e, cols, 0.16);
%用一个不可见的两点 errorbar 作为定位对象，PLine 按误差条顶端放线
EB = errorbar(ax, 1:2, y, [0 0], e, 'LineStyle', 'none', 'Color', 'none', 'CapSize', 0.01);
D = table(repmat(EB, 1, 1), repmat(EB, 1, 1), 1, 2, ...
	string(TransferLearning.Style.iFormatPStars(pVal)), ...
	'VariableNames', ["ObjectA", "ObjectB", "IndexA", "IndexB", "Text"]);
MATLAB.Graphics.PLine(D);
tx = findall(ax, 'Type', 'text');
if ~isempty(tx)
	set(tx, 'VerticalAlignment', 'bottom');
end
box(ax, 'off');
end

function iFixBarWidths(f, figWmm, lw)
%柱宽/横帽按【物理 mm】固定，而不是数据单位（同 Fig1 柱图口径）
iAxesLeft = 0.44;
iAxesWidth = 0.52;
drawnow;
fpx = getpixelposition(f);
xSpan = 2;
barWmm = 3.0;
capHalfMm = 0.95;
for ax = findall(f, 'Type', 'axes').'
	p = ax.Position;
	ax.Position = [iAxesLeft, p(2), iAxesWidth, p(4)];
end
drawnow;
for ax = findall(f, 'Type', 'axes').'
	apx = getpixelposition(ax);
	axesWmm = apx(3) / fpx(3) * figWmm;
	set(findall(ax, 'Type', 'bar'), 'BarWidth', barWmm * xSpan / axesWmm);
	delete(findall(ax, 'Type', 'line', '-regexp', 'Tag', '^barWhisker|^barCap'));
	D = getappdata(ax, 'BarPairData');
	iDrawErrorBars(ax, D.y, D.e, D.cols, capHalfMm * xSpan / axesWmm, lw);
end
drawnow;
end

function iDrawErrorBars(ax, y, e, cols, capHalf, lw)
%单向误差棒（只向上）。不用 errorbar：下误差给 0 时会在柱顶多画一条横帽，
%且 CapSize 以点为单位、不随字号/画布缩放。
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

function iExactPaper(f, wCm, hCm)
%固定画布尺寸：PaperPositionMode='auto' 会在小图上额外加边距
f.PaperUnits = 'centimeters';
f.PaperSize = [wCm hCm];
f.PaperPosition = [0 0 wCm hCm];
f.PaperPositionMode = 'manual';
end

function p = iRanksum(a, b)
[p, ~] = TransferLearning.BehaviorSessions.iRanksumSafe(a, b);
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
