% FigS1B：逐 trial 二值结果与惩罚 sigmoid 拟合示例。
% 与正式斜率分析相同，使用 TransferLearning.FitPenalizedSigmoid：
% 下限固定为0、上限为1，含Jeffreys/Fisher信息惩罚和log(k)弱惩罚。
thisDir = fileparts(mfilename('fullpath'));
if ~exist('UniExp.DataSet', 'class')
	prjFile = fullfile(thisDir, '..', 'Transferlearning.prj');
	if exist(prjFile, 'file'), matlab.project.loadProject(prjFile); end
end
warning('off', 'UniExp:Exception:Block_must_warn');

mouse = "yqn2005";
DS = TransferLearning.LAInterspersed();
Tq = DS.TableQuery(["Mouse", "DateTime", "Stimulus", "Behavior"], ...
	Mouse = mouse, Stimulus = "LightWater");
[~, ~, dtIdx] = unique(Tq.DateTime);
y = double(Tq.Behavior);
ok = isfinite(y);
x = double(dtIdx(ok));
y = y(ok);
nBlock = max(x);

fitTL = TransferLearning.FitPenalizedSigmoid(x, y, FixLowerZero = true);
kTL = fitTL.Slope;
midTL = fitTL.Midpoint;
lowTL = fitTL.Lower;
fprintf('%s：%d block / %d trial；逐 trial 惩罚 sigmoid k=%.2f，midpoint=%.2f。\n', ...
	mouse, nBlock, numel(x), kTL, midTL);

cMain = TransferLearning.ColorNaive / 255;
cDot = iBlend(cMain, [1 1 1], 0.55);
cFit = iBlend(cMain, [0 0 0], 0.20);
cGray = [0.45 0.45 0.45];
%% 

fig = figure('Color', 'w', 'Name', 'FigS1B trial-level sigmoid example');
fig.Units = 'centimeters';
fig.Position(3:4) = [4 4];
ax1 = axes(fig);
hold(ax1, 'on');

%块内等间隔铺开，避免同一trial的命中/未命中点重叠。
xJit = zeros(size(x));
for bi = 1:nBlock
	idx = find(x == bi);
	xJit(idx) = bi - 0.5 + (1:numel(idx))' / (numel(idx) + 1);
end
scatter(ax1, xJit(y == 0), zeros(sum(y == 0), 1), 6, cDot, 'o', 'filled');
scatter(ax1, xJit(y == 1), ones(sum(y == 1), 1), 6, cDot, 'o', 'filled');
xFit = linspace(0.5, nBlock + 0.5, 200)';
plot(ax1, xFit, lowTL + (1 - lowTL) ./ (1 + exp(-kTL * (xFit - midTL))), '-', ...
	'Color', cFit, 'Tag', 'TransferLearningSupplementalLine');
xlabel(ax1, 'Block');
ylabel(ax1, 'Outcome');
title(ax1, 'Trial level', 'FontWeight', 'normal');
text(ax1, 0.57, 0.30, sprintf('k = %.2f', kTL), 'Units', 'normalized', ...
	'HorizontalAlignment', 'left', 'VerticalAlignment', 'middle', 'FontSize', 6, 'Color', cFit);
text(ax1, 0.57, 0.18, sprintf('%d trials', numel(x)), 'Units', 'normalized', ...
	'HorizontalAlignment', 'left', 'VerticalAlignment', 'middle', 'FontSize', 5.5, 'Color', cGray);
box(ax1, 'off');

TransferLearning.ApplyStandardExportStyle(fig,1);
ax1.YTick(ax1.YTick<0|ax1.YTick>1)=[];
ax1.XTick(ax1.XTick<1)=[];
svgPath = TransferLearning.StandardFigureSvgPath('English_FigS1B_TrialLevelSigmoidExample.svg');
print(fig, svgPath, '-dsvg');
fprintf('Wrote: %s\n', p);

%% ---------------------------------------------------------------
function c = iBlend(c, target, w)
c = c * (1 - w) + target .* w;
end
