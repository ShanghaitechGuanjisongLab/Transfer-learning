% FigS1B：逐 trial 二值结果与无惩罚 sigmoid 拟合示例。
% 示例鼠来自正式分析的保留样本；自变量为累计有效 trial 序号除以每 block trial 数。
% 与 Fig4C、Fig4D、Fig5G 相同，使用二项 logit 极大似然，下限固定为0、上限为1。
thisDir = fileparts(mfilename('fullpath'));
if ~exist('UniExp.DataSet', 'class')
	prjFile = fullfile(thisDir, '..', 'Transferlearning.prj');
	if exist(prjFile, 'file'), matlab.project.loadProject(prjFile); end
end
warning('off', 'UniExp:Exception:Block_must_warn');

mouse = "vtf0050";
[~, TrialTable, Slopes, Excluded] = TransferLearning.Metrics.Fig1BehaviorTrialData();
assert(~any(Excluded.Mouse==mouse),[TransferLearning.FigureId(mfilename), ':ExcludedExample'],'示例鼠须属于正式分析的保留样本。');
assert(any(Slopes.Mouse==mouse),[TransferLearning.FigureId(mfilename), ':MissingExample'],'示例鼠缺少正式斜率拟合。');
Tq = TrialTable(TrialTable.Mouse==mouse & TrialTable.Stimulus=="LightWater",:);
Tq = Tq(isfinite(Tq.Behavior),:);
Tq = sortrows(Tq,{'DateTime','BlockUID','TrialIndex'});
y = double(Tq.Behavior);
TrialsPerBlock = median(groupcounts(Tq.DateTime));
x = ((0:height(Tq)-1)'+double(Tq.TrialIndex))/TrialsPerBlock;
nBlock = numel(unique(Tq.DateTime));

fitTL = fitglm(x,y,'Distribution','binomial','Link','logit');
kTL = fitTL.Coefficients.Estimate(2);
midTL = -fitTL.Coefficients.Estimate(1)/kTL;
lowTL = 0;
assert(abs(kTL-Slopes.Slope(Slopes.Mouse==mouse))<1e-8,[TransferLearning.FigureId(mfilename), ':SlopeMismatch'],'示例斜率与正式分析不一致。');
fprintf('%s：%d block / %d trial；逐 trial sigmoid k=%.2f，midpoint=%.2f。\n', ...
	mouse, nBlock, numel(x), kTL, midTL);

cMain = TransferLearning.ColorNaiveLight / 255;
cDot = iBlend(cMain, [1 1 1], 0.55);
cFit = iBlend(cMain, [0 0 0], 0.20);
cGray = [0.45 0.45 0.45];
%% 

fig = figure('Color', 'w', 'Name', [TransferLearning.FigureId(mfilename), ' trial-level sigmoid example']);
fig.Units = 'centimeters';
fig.Position(3:4) = [4 4];
ax1 = axes(fig);
hold(ax1, 'on');

%块内等间隔铺开，避免同一trial的命中/未命中点重叠。
xJit = x;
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
svgPath = TransferLearning.StandardFigureSvgPath(['English_', TransferLearning.FigureId(mfilename), '_TrialLevelSigmoidExample.svg']);
print(fig, svgPath, '-dsvg');
fprintf('Wrote: %s\n', svgPath);

%% ---------------------------------------------------------------
function c = iBlend(c, target, w)
c = c * (1 - w) + target .* w;
end
