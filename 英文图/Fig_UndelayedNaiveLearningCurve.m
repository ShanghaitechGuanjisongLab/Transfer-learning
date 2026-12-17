% 补充分析（无正式图号）：无延迟光水Naive单组学习曲线。
% 队列为LightAudioBaseline、LAPureBehavior和LAInterspersed；
% LAInterspersed中Naive期混入AudioWater的鼠整只剔除。
% 每鼠每session一个block；点为跨鼠均值±SEM，线为组水平sigmoid拟合。
% sigmoid下限固定0、上限固定1；拟合使用全部block，显示前10个block。
thisFile = mfilename('fullpath');
thisDir = fileparts(thisFile);
if ~exist('TransferLearning', 'class') || ~exist('UniExp.DataSet', 'class')
	prjFile = fullfile(thisDir, '..', 'Transferlearning.prj');
	if exist(prjFile, 'file'), matlab.project.loadProject(prjFile); end
end

Undelayed = TransferLearning.DelayComparison.CohortBlocks("UndelayedImagingNaive");
Undelayed = TransferLearning.DelayComparison.AddBlockIndex(Undelayed);
nMice = numel(unique(Undelayed.Mouse));
fprintf('Naive：%d只鼠，%d个会话。\n', nMice, height(Undelayed));

nBlocksShow = 10;
xMax = max(Undelayed.Block);
X = (1:xMax).';
[MeanU, SemU] = TransferLearning.DelayComparison.CurveSummary(Undelayed, X);
FitU = TransferLearning.DelayComparison.FitSigmoidGroup(Undelayed, "Undelayed", true);
fprintf('组水平sigmoid slope=%.4f。\n', FitU.Slope);

nPlot = min(nBlocksShow, xMax);
X = X(1:nPlot);
MeanU = MeanU(1:nPlot);
SemU = SemU(1:nPlot);

f = figure('Color', 'w', 'Name', 'Undelayed naive learning curve');
f.Units = 'centimeters';
f.Position(3:4) = [12, 8];
f.PaperUnits = 'centimeters';
f.PaperSize = [12, 8];
f.PaperPositionMode = 'auto';

ax = axes(f);
hold(ax, 'on');
ax.FontSize = 12;
ax.LineWidth = 2;
ax.Color = 'none';
box(ax, 'off');

colorNaive = TransferLearning.ColorNaiveLight / 255;
errorbar(ax, X, MeanU, SemU, 'o', 'Color', colorNaive, ...
	'MarkerFaceColor', colorNaive, 'MarkerEdgeColor', colorNaive, 'MarkerSize', 5, ...
	'LineWidth', 1.5, 'CapSize', 4, 'LineStyle', 'none');
xFit = linspace(1, nPlot, 200).';
plot(ax, xFit, TransferLearning.DelayComparison.SigmoidCurve(FitU, xFit), '-', ...
	'Color', colorNaive, 'LineWidth', 2.2, 'HandleVisibility', 'off');
xlabel(ax, 'Block', 'FontSize', 12);
ylabel(ax, 'Hit rate', 'FontSize', 12);
ylim(ax, [0, 1.08]);
yticks(ax, [0 0.5 1]);
xticks(ax, 1:nPlot);
text(ax, 0.97, 0.06, sprintf('Naive (n=%d)', nMice), 'Units', 'normalized', ...
	'HorizontalAlignment', 'right', 'VerticalAlignment', 'bottom', ...
	'Color', colorNaive, 'FontSize', 12);

allAxes = findall(f, 'Type', 'axes');
for axItem = reshape(allAxes, 1, [])
	if isprop(axItem, 'Toolbar') && ~isempty(axItem.Toolbar)
		axItem.Toolbar.Visible = 'off';
	end
end

svgPath = TransferLearning.ExportStandardFigure(f, 2, 'English_Fig_UndelayedNaiveLearningCurve.svg');
fprintf('Wrote: %s\n', svgPath);

assignin('base', 'Fig_UndelayedNaiveBlocks', Undelayed);
assignin('base', 'Fig_UndelayedNaiveSigmoidFit', FitU);
