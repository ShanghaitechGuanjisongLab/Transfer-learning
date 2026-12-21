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
FigS1I_Data = struct('Sessions', Sessions, 'Blocks', Blocks, 'Groups', Groups, 'Mean', Means, 'SEM', Sems, 'N', Counts, 'PGroup', GroupP);
fprintf('延迟光水学习：初学与迁移各块有效鼠数为 %s，组效应 p=%.9g。\n', mat2str(Counts.'), GroupP);

%% 绘制学习曲线
FigS1I_Figure = PlotDelayedLearning(FigS1I_Data);
if ~exist('SkipFigurePrint', 'var') || ~isequal(SkipFigurePrint, true)
	FigS1I_SvgPath = TransferLearning.ExportStandardFigure(FigS1I_Figure, 2, 'English_FigS1I_Delayed_LightWaterLearningCurve.svg');
	fprintf('已导出：%s\n', FigS1I_SvgPath);
end

function Figure = PlotDelayedLearning(Data)
Figure = figure(Color='w', Name='FigS1I 延迟光水学习', Units='centimeters');
Figure.Position(3:4) = [10 8];
Colors = [TransferLearning.ColorNaiveLight; TransferLearning.Color12h] / 255;
hold on;
for GroupIndex = 1:numel(Data.Groups)
	Color = Colors(GroupIndex, :);
	errorbar(Data.Blocks, Data.Mean(:, GroupIndex), Data.SEM(:, GroupIndex), '-o', Color=Color, MarkerFaceColor=Color, MarkerSize=6, LineWidth=1, CapSize=6, DisplayName=Data.Groups(GroupIndex));
end
BarHeight = max(Data.Mean + Data.SEM, [], 'all', 'omitnan') + 0.05;
Span = Data.Blocks([1 end]);
plot(Span, [BarHeight BarHeight], 'k-', HandleVisibility='off', Tag='PLine');
text(mean(Span), BarHeight + 0.01, TransferLearning.Style.FormatPValueText(Data.PGroup), HorizontalAlignment='center', VerticalAlignment='bottom', AffectAutoLimits=true, Tag='PText');
xlabel('Block');
ylabel('Hit rate');
title('Delayed light-water');
legend(Location='southeastoutside', Box='off');
box off;
end