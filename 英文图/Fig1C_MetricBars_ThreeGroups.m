% 英文图1C：Naive、12 h、7 d三个队列的三项逐鼠行为指标。
% Naive和12 h纳入成像与纯行为队列；7 d为Vacation7。
% 学习斜率采用真正逐trial顺序的无惩罚sigmoid，排除含多Stimulus block的整鼠和完全阶跃鼠。
% 首block与Blocks to 50%沿用同批会话的逐鼠汇总；组间比较为双侧秩和检验。

if ~exist('TransferLearning', 'class')
	ThisDir = fileparts(mfilename('fullpath'));
	matlab.project.loadProject(fullfile(ThisDir, '..', 'Transferlearning.prj'));
end

[Sess, TrialTable, Slope, Excluded] = TransferLearning.Metrics.Fig1BehaviorTrialData();
Summ = TransferLearning.Metrics.PerMouseSessionSummary(Sess);
GroupNames = ["Naive", "Transfer", "7dayTransfer"];
GroupLabels = ["Naive", "12 h", "7 d"];
Colors = [TransferLearning.ColorNaive; TransferLearning.Color12h; TransferLearning.Color7d] / 255;
MetricNames = ["First block hit rate", "Blocks to 50%", "Learning speed"];
MetricTags = ["FirstBlockHitRate", "BlocksTo50", "LearningSpeed"];
MetricValues = {double(Summ.FirstPerf), double(Summ.BlocksToHalf), double(Slope.Slope)};
MetricGroups = {string(Summ.Group), string(Summ.Group), string(Slope.Group)};
PairIndices = [1, 2; 2, 3; 1, 3];
Figures = gobjects(1, numel(MetricNames));
Stats = table();
SvgPaths = strings(1, numel(MetricNames));
assignin('base','Fig1C_ContinuousTrialSlopes',Slope);
assignin('base','Fig1C_ExcludedMice',Excluded);
assignin('base','Fig1C_TrialTable',TrialTable);
%%

for MetricIndex = 1:numel(MetricNames)
	DataCell = cell(1, numel(GroupNames));
	PValues = nan(size(PairIndices, 1), 1);
	for GroupIndex = 1:numel(GroupNames)
		Values = MetricValues{MetricIndex}(MetricGroups{MetricIndex} == GroupNames(GroupIndex));
		DataCell{GroupIndex} = Values(isfinite(Values));
	end
	for PairIndex = 1:size(PairIndices, 1)
		Pair = PairIndices(PairIndex, :);
		PValues(PairIndex) = TransferLearning.BehaviorSessions.iRanksumSafe(DataCell{Pair(1)}, DataCell{Pair(2)});
		Stats = [Stats; table(MetricNames(MetricIndex), GroupLabels(Pair(1)), GroupLabels(Pair(2)), numel(DataCell{Pair(1)}), numel(DataCell{Pair(2)}), PValues(PairIndex), VariableNames={'Metric', 'GroupA', 'GroupB', 'NA', 'NB', 'PValue'})]; %#ok<AGROW>
	end

	Figure = figure(Color='w', Name="English Fig1C " + MetricTags(MetricIndex), Units='centimeters');
	Figure.Position(3:4) = [5, 8];
	Ax = axes(Figure);
	[~, ~, Bars, ErrorBars] = UniExp.BarScatterCompare(DataCell, UniExp.Flags.empty, UniExp.Flags.empty, Ax, UniExp.Flags.IndividualErrorbars);
	iApplySemanticColors(Bars, ErrorBars, Colors);
	hold(Ax, 'on');
	ScatterHandles = gobjects(1, numel(GroupNames));
	for GroupIndex = 1:numel(GroupNames)
		ScatterHandles(GroupIndex) = TransferLearning.MouseScatter(Ax, GroupIndex, DataCell{GroupIndex}, Colors(GroupIndex, :));
	end
	Ax.XTick = 1:numel(GroupLabels);
	Ax.XTickLabel = cellstr(GroupLabels);
	ylabel(Ax, MetricNames(MetricIndex));
	box(Ax, 'off');
	legend(Ax, 'off');
	iDrawScatterPLines(ScatterHandles, PairIndices, PValues);
	TransferLearning.ExportStandardFigure(Figure,2,"English_Fig1C_" + MetricTags(MetricIndex) + ".svg");
end

function iApplySemanticColors(Bars, ErrorBars, Colors)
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
if istable(ErrorBars) && ismember('Object', ErrorBars.Properties.VariableNames)
	for ErrorIndex = 1:height(ErrorBars)
		ErrorBar = ErrorBars.Object(ErrorIndex);
		if isgraphics(ErrorBar) && ErrorIndex <= size(Colors, 1)
			ErrorBar.Color = Colors(ErrorIndex, :);
		end
	end
end
end

function iDrawScatterPLines(ScatterHandles, PairIndices, PValues)
%先画最终散点，再一次性提交所有比较，让PLine统一规划间距。
ObjectA = ScatterHandles(PairIndices(:, 1))';
ObjectB = ScatterHandles(PairIndices(:, 2))';
IndexA = zeros(size(PairIndices, 1), 1);
IndexB = zeros(size(PairIndices, 1), 1);
for PairIndex = 1:size(PairIndices, 1)
	[~, IndexA(PairIndex)] = max(ObjectA(PairIndex).YData);
	[~, IndexB(PairIndex)] = max(ObjectB(PairIndex).YData);
end
Text = arrayfun(@iFormatPValue, PValues, UniformOutput=false);
Descriptors = table(ObjectA, ObjectB, IndexA, IndexB, string(Text), zeros(size(PairIndices, 1), 1), VariableNames={'ObjectA', 'ObjectB', 'IndexA', 'IndexB', 'Text', 'ExtraOffset'});
[PLines, PTexts] = MATLAB.Graphics.PLine(Descriptors);
for LineIndex = 1:numel(PLines)
	PLines(LineIndex).Tag = 'PLine';
	PTexts(LineIndex).Tag = 'PText';
end
end

function Text = iFormatPValue(PValue)
if ~isfinite(PValue) || PValue >= 0.05
	Text = 'n.s.';
elseif PValue < 0.001
	Text = 'p < 0.001';
else
	Text = sprintf('p = %.3f', PValue);
end
end
