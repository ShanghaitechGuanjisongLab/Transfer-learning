% 英文图1C：Naive、Transfer、Gap 7d三个队列的首块命中率和学习速度。
% Naive和Transfer纳入成像与纯行为队列；Gap 7d为Vacation7。
% 学习斜率采用真正逐trial顺序的无惩罚sigmoid，排除含多Stimulus block的整鼠和完全阶跃鼠。
% 首块命中率使用工具箱自动检验；学习速度使用双侧秩和检验。

if ~exist('TransferLearning', 'class')
	ThisDir = fileparts(mfilename('fullpath'));
	matlab.project.loadProject(fullfile(ThisDir, '..', 'Transferlearning.prj'));
end

[Sess, TrialTable, Slope, Excluded] = TransferLearning.Metrics.Fig1BehaviorTrialData();
Summ = TransferLearning.Metrics.PerMouseSessionSummary(Sess);
GroupNames = ["Naive", "Transfer", "7dayTransfer"];
GroupLabels = ["Naive", "Transfer", "Gap 7d"];
Colors = [TransferLearning.ColorNaiveLight; TransferLearning.Color12h; TransferLearning.Color7d] / 255;
MetricNames = ["First block hit rate", "Learning speed"];
MetricTags = ["FirstBlockHitRate", "LearningSpeed"];
MetricValues = {double(Summ.FirstPerf), double(Slope.Slope)};
MetricGroups = {string(Summ.Group), string(Slope.Group)};
PairIndices = [1, 2; 2, 3; 1, 3];
Stats = table();
%%

Figure = figure(Color='w', Name='English Fig1C', Units='centimeters');
Figure.Position(3:4) = [10, 7.8];
Layout = tiledlayout(Figure, 1, 2, TileSpacing='compact', Padding='compact');
ComparisonsByTile = cell(1, numel(MetricNames));
RetuneByTile = cell(1, numel(MetricNames));
ShowScatter = true;
ObjectIndependence = table([true; true; true], RowNames={'Bars','ErrorBars','ScatterLines'}, VariableNames={'Compare'});
CompareGroups = table(PairIndices, VariableNames={'GroupPair'});
PAnnotationRanges = table([0.001; 0.05; 1], ["p<0.001"; missing; "n.s."], VariableNames={'UpperBound','Annotation'});
for MetricIndex = 1:numel(MetricNames)
	DataCell = cell(numel(GroupNames), 1);
	for GroupIndex = 1:numel(GroupNames)
		Values = MetricValues{MetricIndex}(MetricGroups{MetricIndex} == GroupNames(GroupIndex));
		DataCell{GroupIndex} = reshape(Values(isfinite(Values)), 1, []);
	end

	Ax = nexttile(Layout, MetricIndex);
	[Bars, ErrorBars, RetuneCaps, Optional] = UniExp.BarScatterCompare2(DataCell, Ax, ShowScatter, CompareGroups=CompareGroups, ObjectIndependence=ObjectIndependence, PAnnotationRanges=PAnnotationRanges);
	ScatterHandles = Optional.ScatterLines(:);
	Comparisons = Optional.CompareGroups;
	PValues = Comparisons.PValue;
	for PairIndex = 1:height(Comparisons)
		Pair = Comparisons.GroupPair(PairIndex, :);
		if MetricTags(MetricIndex) == "LearningSpeed"
			PValues(PairIndex) = TransferLearning.BehaviorSessions.iRanksumSafe(DataCell{Pair(1)}, DataCell{Pair(2)});
			Comparisons.PText(PairIndex).String = TransferLearning.Style.FormatPValueText(PValues(PairIndex));
		end
		Stats = [Stats; table(MetricNames(MetricIndex), GroupLabels(Pair(1)), GroupLabels(Pair(2)), numel(DataCell{Pair(1)}), numel(DataCell{Pair(2)}), PValues(PairIndex), VariableNames={'Metric', 'GroupA', 'GroupB', 'NA', 'NB', 'PValue'})]; %#ok<AGROW>
	end
	for GroupIndex = 1:numel(GroupNames)
		set(Bars(GroupIndex), FaceColor=Colors(GroupIndex,:), EdgeColor='none');
		Bars(GroupIndex).BaseLine.Visible = 'off';
		ErrorBars(GroupIndex).Color = Colors(GroupIndex,:);
		set(ScatterHandles(GroupIndex), Marker='.', MarkerEdgeColor=Colors(GroupIndex,:) / TransferLearning.BarColorDivide);
	end
	Ax.XTick = 1:numel(GroupLabels);
	Ax.XTickLabel = cellstr(GroupLabels);
	ylabel(Ax, MetricNames(MetricIndex));
	box(Ax, 'off');
	legend(Ax, 'off');
	ComparisonsByTile{MetricIndex} = Comparisons;
	RetuneByTile{MetricIndex} = RetuneCaps;
	if MetricTags(MetricIndex) == "FirstBlockHitRate"
		HitRateAx = Ax;
	end
end
TransferLearning.ApplyStandardExportStyle(Figure, 2);
for MetricIndex = 1:numel(MetricNames)
	Comparisons = ComparisonsByTile{MetricIndex};
	MATLAB.Graphics.PLineRetune(Comparisons.PLine, Comparisons.PText);
	RetuneByTile{MetricIndex}();
end
HitRateAx.YTick(HitRateAx.YTick > 1.1) = [];
SvgPath = TransferLearning.StandardFigureSvgPath('English_Fig1C_FirstBlockHitRateAndLearningSpeed.svg');
print(Figure, SvgPath, '-dsvg');
