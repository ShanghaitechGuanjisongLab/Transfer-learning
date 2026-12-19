function Stats = PlotLocalWindowGapDecoderMatrix(PlotData, SvgName)
% 只根据预计算数据作图和导出，不读取计算缓存或运行解码、shuffle统计。
arguments
	PlotData (1,1) struct
	SvgName (1,1) string = "English_Fig2B_LocalWindow_GapDecoderTransfer.svg"
end
assert(isfield(PlotData, 'PlotDataVersion') && PlotData.PlotDataVersion == 6, 'Fig2BMatrix:InvalidPlotData', '绘图数据版本不一致，请重新运行计算节。');
Stats = PlotData;
Stats.TrainingComparison = CompareTraining(PlotData.PerMouse);
[Fig, Axes, StarHandles, SvgPath, LegendHandle, LineHandles, ShuffleHandles] = PlotMatrix(PlotData.tVec, PlotData.rows, PlotData.rowSpecs, PlotData.columnLabels, SvgName, PlotData.DisplayedColumns, PlotData.StarTime, Stats.TrainingComparison.PValue);
Stats.figure = Fig;
Stats.axes = Axes;
Stats.svgPath = SvgPath;
Stats.StarHandles = StarHandles;
Stats.Legend = LegendHandle;
Stats.LineHandles = LineHandles;
Stats.ShuffleHandles = ShuffleHandles;
fprintf('2B 左图 +1 s：Naive %.4f，Learned %.4f，n=%d，混合效应模型 p=%.6g。\n', Stats.TrainingComparison.Naive, Stats.TrainingComparison.Learned, Stats.TrainingComparison.NMouse, Stats.TrainingComparison.PValue);
fprintf('\n2B 各训练条件在 +1 s 超出打乱范围的标记（行：Naive、Learned；列：Learned、Transfer、Gap7d）：\n');
disp(isgraphics(StarHandles));
fprintf('图已导出：%s\n', SvgPath);
end

function Comparison = CompareTraining(PerMouse)
Left = PerMouse(PerMouse.Test == "LearnedAudioWater", {'Dataset','Mouse','Training','PAtPlus1s'});
Naive = sortrows(Left(Left.Training == "NaiveAudioOnly", :), {'Dataset','Mouse'});
Learned = sortrows(Left(Left.Training == "LearnedAudioWater", :), {'Dataset','Mouse'});
assert(height(Naive) >= 2 && height(Naive) == numel(unique(Naive.Mouse)) && isequal(Naive(:,1:2), Learned(:,1:2)) && height(Left) == 2*height(Naive) && all(isfinite(Left.PAtPlus1s)), 'Fig2B:UnpairedMice', '两种训练条件必须在相同的小鼠上各有一个有效的 +1 s 读出。');
Left.Training = categorical(Left.Training);
Left.Mouse = categorical(Left.Mouse);
Model = fitlme(Left, 'PAtPlus1s ~ Training + (1|Mouse)');
Tests = anova(Model, DFMethod='satterthwaite');
Comparison = struct('NMouse', height(Naive), 'Naive', mean(Naive.PAtPlus1s), 'Learned', mean(Learned.PAtPlus1s), 'PValue', Tests.pValue(2));
end

function [Fig, Axes, Stars, SvgPath, LegendHandle, LineHandles, ShuffleHandles] = PlotMatrix(Time, RowStats, RowSpecs, ColumnLabels, SvgName, DisplayedColumns, StarTime, TrainingP)
NColumns = numel(DisplayedColumns);
Fig = figure('Color', 'w', 'Name', '英文图2B：cue前后1.5 s局部均值1×3训练集叠加图');
Fig.Units = 'centimeters';
Fig.Position(3:4) = [12, 10];
Layout = tiledlayout(Fig, 1, NColumns, 'TileSpacing', 'tight', 'Padding', 'tight');
Axes = gobjects(1, NColumns);
Stars = gobjects(2, NColumns);
LineHandles = gobjects(2, NColumns);
ShuffleHandles = gobjects(1, NColumns);
Colors = [TransferLearning.ColorNaiveAudio; TransferLearning.ColorLearned] / 255;
LegendLabels = RowSpecs(:, 3)';
for PlotColumn = 1:NColumns
	Column = DisplayedColumns(PlotColumn);
	Ax = nexttile(Layout, PlotColumn);
	hold(Ax, 'on');
	for Row = 1:2
		MeanCurve = RowStats{Row}.MeanCurves{Column};
		SEMCurve = RowStats{Row}.SEMCurves{Column};
		fill(Ax, [Time, fliplr(Time)], [MeanCurve + SEMCurve, fliplr(MeanCurve - SEMCurve)], Colors(Row, :), 'FaceAlpha', 0.25, 'EdgeColor', 'none', 'HandleVisibility', 'off');
		LineHandles(Row, PlotColumn) = plot(Ax, Time, MeanCurve, 'Color', Colors(Row, :), 'LineWidth', 1.2, 'DisplayName', LegendLabels(Row));
	end
	yline(Ax, 0.5, ':', 'Color', [0.65, 0.65, 0.65], 'HandleVisibility', 'off');
	xline(Ax, 0, ':');
	ShuffleLower = min(RowStats{1}.ShuffleLowerCurves{Column}, RowStats{2}.ShuffleLowerCurves{Column});
	ShuffleUpper = max(RowStats{1}.ShuffleUpperCurves{Column}, RowStats{2}.ShuffleUpperCurves{Column});
	ShuffleHandles(PlotColumn) = fill(Ax, [Time, fliplr(Time)], [ShuffleUpper, fliplr(ShuffleLower)], TransferLearning.ColorShuffle / 255, FaceAlpha=0.14, EdgeColor='none', DisplayName='Training-label shuffle 95% range');
	ShuffleLowerAtStar = interp1(Time, ShuffleLower, StarTime, 'linear');
	ShuffleUpperAtStar = interp1(Time, ShuffleUpper, StarTime, 'linear');
	for Row = 1:2
		MeanCurve = RowStats{Row}.MeanCurves{Column};
		MeanAtStar = interp1(Time, MeanCurve, StarTime, 'linear');
		if MeanAtStar < ShuffleLowerAtStar || MeanAtStar > ShuffleUpperAtStar
			Stars(Row, PlotColumn) = text(Ax, Time(end), MeanCurve(end), '*', HorizontalAlignment='left', VerticalAlignment='middle', Color='k', Interpreter='none', Tag='ShuffleSignificance');
			Stars(Row, PlotColumn).UserData = struct('OutsideShuffle95', true, 'ObservedAtStar', MeanAtStar, 'ShuffleLowerAtStar', ShuffleLowerAtStar, 'ShuffleUpperAtStar', ShuffleUpperAtStar, 'AnchorTime', StarTime, 'TrainRow', Row);
		elseif Column == 3 && Row == 1
			text(Ax, Time(end), MeanCurve(end), 'n.s.', HorizontalAlignment='left', VerticalAlignment='middle', Color='k', Interpreter='none', Tag='NaiveWithinShuffle');
		end
	end
	if Column == 2
		Sample = find(Time > StarTime, 1);
		Heights = [RowStats{1}.MeanCurves{Column}(Sample), RowStats{2}.MeanCurves{Column}(Sample)];
		Mid = mean(Heights);
		HalfHeight = 0.30 * abs(diff(Heights));
		plot(Ax, Time(Sample)*[1 1], Mid + [-HalfHeight HalfHeight], 'k-', LineWidth=0.6, HandleVisibility='off', Tag='TrainingComparison');
		Marker = repmat('*', 1, nnz(TrainingP < [0.05 0.01 0.001 0.0001]));
		if isempty(Marker)
			Marker = 'n.s.';
		end
		text(Ax, Time(Sample), Mid, [' ' Marker], HorizontalAlignment='left', VerticalAlignment='middle', Color='k', Interpreter='none', Tag='TrainingComparisonText', UserData=TrainingP);
	end
	title(Ax, ColumnLabels(Column), 'FontWeight', 'normal');
	if PlotColumn > 1
		Ax.YAxis.Visible = 'off';
	end
	legend(Ax, 'off');
	box(Ax, 'off');
	Ax.Color = 'none';
	Axes(PlotColumn) = Ax;
end
LegendHandle = legend(Axes(1), LineHandles(:, 1), LegendLabels, Orientation='horizontal', NumColumns=2, Box='off');
title(LegendHandle,'Trained from');
title(Layout,'Tested with')
xlabel(Layout, 'Time from cue onset (s)');
ylabel(Layout, 'P(cued)');
% R2026a: Legend.Layout.Tile 只接受 'north'/'south'/'east'/'west'，
% 旧的 'southoutside' 会报错，等效写法是 'south'（在 tiledlayout 下方新增一格）。
LegendHandle.Layout.Tile = 'south';
TransferLearning.ApplyStandardExportStyle(Fig, 2);
MATLAB.Graphics.UnifyAxesLims(Axes(:), @xlim, @ylim);
for Ax = Axes
	Ax.YTick = Ax.YTick(Ax.YTick <= 1.1);
end
SvgPath = TransferLearning.StandardFigureSvgPath(SvgName);
print(Fig, SvgPath, '-dsvg');
end