function Stats = PlotLocalWindowGapDecoderMatrix(PlotData, SvgName)
% 只根据预计算数据作图和导出，不读取计算缓存或运行解码、shuffle统计。
arguments
	PlotData (1,1) struct
	SvgName (1,1) string = "English_Fig3B_LocalWindow_GapDecoderTransfer.svg"
end
assert(isfield(PlotData, 'PlotDataVersion') && PlotData.PlotDataVersion == 6, 'Fig3BMatrix:InvalidPlotData', '绘图数据版本不一致，请重新运行计算节。');
Stats = PlotData;
[Fig, Axes, StarHandles, SvgPath, LegendHandle, LineHandles, ShuffleHandles] = PlotMatrix(PlotData.tVec, PlotData.rows, PlotData.rowSpecs, PlotData.columnLabels, PlotData.Summary, SvgName, PlotData.DisplayedColumns, PlotData.StarTime);
Stats.figure = Fig;
Stats.axes = Axes;
Stats.svgPath = SvgPath;
Stats.StarHandles = StarHandles;
Stats.Legend = LegendHandle;
Stats.LineHandles = LineHandles;
Stats.ShuffleHandles = ShuffleHandles;
fprintf('\n3B作图完成：复用预计算结果，未重新解码、shuffle或计算群体统计。\n');
disp(PlotData.Summary);
fprintf('图已导出：%s\n', SvgPath);
end

function [Fig, Axes, Stars, SvgPath, LegendHandle, LineHandles, ShuffleHandles] = PlotMatrix(Time, RowStats, RowSpecs, ColumnLabels, Summary, SvgName, DisplayedColumns, StarTime)
NColumns = numel(DisplayedColumns);
Fig = figure('Color', 'w', 'Name', '英文图2B：cue前后1.5 s局部均值1×3训练集叠加图');
Fig.Units = 'centimeters';
Fig.Position(3:4) = [12, 10];
Layout = tiledlayout(Fig, 1, NColumns, 'TileSpacing', 'tight', 'Padding', 'tight');
Axes = gobjects(1, NColumns);
Stars = gobjects(2, NColumns);
LineHandles = gobjects(2, NColumns);
ShuffleHandles = gobjects(1, NColumns);
Colors = [TransferLearning.ColorNaiveAudioOnly; TransferLearning.ColorLearned] / 255;
LegendLabels = RowSpecs(:, 3)';
for PlotColumn = 1:NColumns
	Column = DisplayedColumns(PlotColumn);
	Ax = nexttile(Layout, PlotColumn);
	hold(Ax, 'on');
	UpperCurves = nan(2, numel(Time));
	for Row = 1:2
		MeanCurve = RowStats{Row}.MeanCurves{Column};
		SEMCurve = RowStats{Row}.SEMCurves{Column};
		UpperCurves(Row, :) = MeanCurve + SEMCurve;
		fill(Ax, [Time, fliplr(Time)], [MeanCurve + SEMCurve, fliplr(MeanCurve - SEMCurve)], Colors(Row, :), 'FaceAlpha', 0.25, 'EdgeColor', 'none', 'HandleVisibility', 'off');
		LineHandles(Row, PlotColumn) = plot(Ax, Time, MeanCurve, 'Color', Colors(Row, :), 'LineWidth', 1.2, 'DisplayName', LegendLabels(Row));
	end
	yline(Ax, 0.5, ':', 'Color', [0.65, 0.65, 0.65], 'HandleVisibility', 'off');
	xline(Ax, 0, ':');
	ShuffleLower = min([RowStats{1}.ShuffleLowerCurves{Column}; RowStats{2}.ShuffleLowerCurves{Column}], [], 1);
	ShuffleUpper = max([RowStats{1}.ShuffleUpperCurves{Column}; RowStats{2}.ShuffleUpperCurves{Column}], [], 1);
	ShuffleHandles(PlotColumn) = fill(Ax, [Time, fliplr(Time)], [ShuffleUpper, fliplr(ShuffleLower)], TransferLearning.ColorShuffle / 255, 'FaceAlpha', 0.14, 'EdgeColor', 'none', 'DisplayName', 'Training-label shuffle 95% range');
	for Row = 1:2
		MeanAtStar = interp1(Time, RowStats{Row}.MeanCurves{Column}, StarTime, 'linear');
		ShuffleLowerAtStar = interp1(Time, ShuffleLower, StarTime, 'linear');
		ShuffleUpperAtStar = interp1(Time, ShuffleUpper, StarTime, 'linear');
		OutsideShuffle = MeanAtStar < ShuffleLowerAtStar || MeanAtStar > ShuffleUpperAtStar;
		if OutsideShuffle
			Stars(Row, PlotColumn) = text(Ax, Time(end), RowStats{Row}.MeanCurves{Column}(end), '*', 'HorizontalAlignment', 'left', 'VerticalAlignment', 'middle', 'Color', 'k', 'Interpreter', 'none', 'Tag', 'ShuffleSignificance');
			Stars(Row, PlotColumn).UserData = struct('OutsideShuffle95', true, 'ObservedAtStar', MeanAtStar, 'ShuffleLowerAtStar', ShuffleLowerAtStar, 'ShuffleUpperAtStar', ShuffleUpperAtStar, 'AnchorTime', StarTime, 'TrainRow', Row);
		end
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
LegendHandle = legend(Axes(1), LineHandles(:, 1), LegendLabels, 'Orientation', 'horizontal', 'NumColumns', 2, 'Box', 'off');
title(LegendHandle,'Trained from');
title(Layout,'Tested with')
xlabel(Layout, 'Time from cue onset (s)');
ylabel(Layout, 'P(cued)');
% R2026a: Legend.Layout.Tile 只接受 'north'/'south'/'east'/'west'，
% 旧的 'southoutside' 会报错，等效写法是 'south'（在 tiledlayout 下方新增一格）。
LegendHandle.Layout.Tile = 'south';
TransferLearning.ApplyStandardExportStyle(Fig, 2);
MATLAB.Graphics.UnifyAxesLims(Axes(:), @xlim, @ylim);
for PlotColumn = 1:NColumns
	for Row = 1:2
		if ~isgraphics(Stars(Row, PlotColumn))
			continue;
		end
		Stars(Row, PlotColumn).Position(1) = Time(end);
	end
end
MATLAB.Graphics.UnifyAxesLims(Axes(:), @xlim, @ylim);
for Ax = Axes
	Ax.YTick = Ax.YTick(Ax.YTick <= 1.1);
end
SvgPath = TransferLearning.StandardFigureSvgPath(SvgName);
print(Fig, SvgPath, '-dsvg');
end