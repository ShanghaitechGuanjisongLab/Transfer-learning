%% 延迟光水学习：初学与声水迁移
Naive = TransferLearning.DelayComparison.CohortBlocks("DelayedBehaviorNaive");
Transfer = TransferLearning.DelayComparison.CohortBlocks("DelayedBehaviorTransfer");
Naive.Group = repmat("Naive", height(Naive), 1);
Transfer.Group = repmat("Transfer", height(Transfer), 1);
Blocks = (1:6)';
Groups = ["Naive", "Transfer"];
Sessions = TransferLearning.DelayComparison.AddBlockIndex([Naive; Transfer]);
Sessions = Sessions(Sessions.Block <= Blocks(end) & isfinite(Sessions.Performance), :);
Means = nan(numel(Blocks), numel(Groups));
Sems = Means;
Counts = zeros(size(Means));
for GroupIndex = 1:numel(Groups)
	GroupSessions = Sessions(Sessions.Group == Groups(GroupIndex), :);
	[Means(:, GroupIndex), Sems(:, GroupIndex), Counts(:, GroupIndex)] = TransferLearning.DelayComparison.CurveSummary(GroupSessions, Blocks);
end
GroupP = TransferLearning.Style.TwoWayAnovaGroupPValue(Sessions, 'Performance', 'Block', 'Group', 'Mouse');
FirstSessions = Sessions(Sessions.Block == 1, :);
FirstValues = {FirstSessions.Performance(FirstSessions.Group == Groups(1)), FirstSessions.Performance(FirstSessions.Group == Groups(2))};
FirstValues = cellfun(@(Values) Values(isfinite(Values)), FirstValues, UniformOutput=false);
FigS1E_Data = struct('Sessions', Sessions, 'Blocks', Blocks, 'Groups', Groups, 'Mean', Means, 'SEM', Sems, 'N', Counts, 'PGroup', GroupP, 'FirstValues', {FirstValues});
fprintf('延迟光水学习：初学与迁移各块有效鼠数为 %s，组效应 p=%.9g。\n', mat2str(Counts.'), GroupP);

%% 绘制学习曲线
FigS1E_Figure = PlotDelayedLearning(FigS1E_Data);
%% 
if ~exist('SkipFigurePrint', 'var') || ~isequal(SkipFigurePrint, true)
	FigS1E_SvgPath = TransferLearning.ExportStandardFigure(FigS1E_Figure, 2, ['English_', TransferLearning.FigureId(mfilename), '_Delayed_LightWaterLearningCurve.svg']);
	fprintf('已导出：%s\n', FigS1E_SvgPath);
end

%% 绘制首块命中率插图
[FigS1E_InsetFigure, FirstComparison] = PlotFirstBlockInset(FirstValues);
FigS1E_Data.PFirst = FirstComparison.PValue;
fprintf('延迟光水首块命中率：Naive %.3f±%.3f (n=%d) | Transfer %.3f±%.3f (n=%d) | t检验 p=%.9g。\n', mean(FirstValues{1}), std(FirstValues{1}, 1) / sqrt(numel(FirstValues{1})), numel(FirstValues{1}), mean(FirstValues{2}), std(FirstValues{2}, 1) / sqrt(numel(FirstValues{2})), numel(FirstValues{2}), FigS1E_Data.PFirst);
if ~exist('SkipFigurePrint', 'var') || ~isequal(SkipFigurePrint, true)
	FigS1E_InsetSvgPath = TransferLearning.StandardFigureSvgPath(['English_', TransferLearning.FigureId(mfilename), '_Delayed_FirstBlock_Inset.svg']);
	exportgraphics(FigS1E_InsetFigure, FigS1E_InsetSvgPath, ContentType='vector', BackgroundColor='none');
	fprintf('已导出：%s\n', FigS1E_InsetSvgPath);
end

function Figure = PlotDelayedLearning(Data)
Figure = figure(Color='w', Name=[TransferLearning.FigureId(mfilename), ' 延迟光水学习'], Units='centimeters');
Figure.Position(3:4) = [10 8];
Colors = [TransferLearning.ColorNaiveLight; TransferLearning.Color12h] / 255;
hold on;
Curves = gobjects(numel(Data.Groups), 1);
for GroupIndex = 1:numel(Data.Groups)
	Color = Colors(GroupIndex, :);
	Curves(GroupIndex) = errorbar(Data.Blocks, Data.Mean(:, GroupIndex), Data.SEM(:, GroupIndex), '-o', Color=Color, MarkerFaceColor=Color, MarkerSize=6, LineWidth=1, CapSize=6, DisplayName=Data.Groups(GroupIndex));
end
Descriptors = table(Curves(2), 1, numel(Data.Blocks), TransferLearning.Style.FormatPValueText(Data.PGroup), VariableNames=["ObjectA", "IndexA", "IndexB", "Text"]);
[PLine, PText] = MATLAB.Graphics.PLine(Descriptors);
Ax=gca;
Ax.YTick(yticks>1.1)=[];
set(PLine, HandleVisibility='off', Tag='PLine');
PText.Tag = 'PText';
xlabel('Block');
ylabel('Hit rate');
title('Delayed💡💧');
legend(Location='southeastoutside', Box='off');
box off;
end

function [Figure, Comparison] = PlotFirstBlockInset(FirstValues)
InsetScale = 2;
Figure = figure(Color='none', Name=[TransferLearning.FigureId(mfilename), ' 首块命中率插图'], Units='centimeters');
Figure.Position(3:4) = [2 2] * InsetScale;
Colors = [TransferLearning.ColorNaiveLight; TransferLearning.Color12h] / 255;
Ax = gca;
[Comparison, RetuneCaps] = TransferLearning.Style.PlotBehaviorBarPair(Ax, FirstValues, Colors, {}, 'First block hit rate');
Ax.Color = 'none';
TransferLearning.ApplyStandardExportStyle(Figure, InsetScale);
MATLAB.Graphics.PLineRetune(Comparison.PLine, Comparison.PText);
RetuneCaps();
end