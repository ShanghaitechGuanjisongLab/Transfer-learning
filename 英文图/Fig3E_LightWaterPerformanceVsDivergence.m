% 英文图3E：Naive与Transfer光水学习的逐block散度与命中率。
% 缺少数据、模型或统计量时，运行对应的数据生产脚本。
% 浅灰线连接同一小鼠的多个block，深灰线与阴影为普通线性回归及95%置信区间。

ThisDir = fileparts(mfilename('fullpath'));
CachePath = TransferLearning.CachePath('Fig3G_LightWater_NaiveTransfer_BlockDivergenceData_TrialQC2_Results.mat');
if ~isfile(CachePath)
	run(fullfile(ThisDir, 'BlockDivergenceData_LightWater.m'));
end
PlotData = load(CachePath, 'ResultAll', 'Stats', 'ModelStats');
%% 

Figure = figure(Color='w', Name=['English ', TransferLearning.FigureId(mfilename), ' LightWater learning divergence'], Units='centimeters');
Figure.Position(3:4) = [5, 3.5];
Layout = tiledlayout(Figure, 1, 2, TileSpacing='tight', Padding='tight');
Axes = gobjects(1, 2);
Cohorts = ["Naive", "Transfer"];
for TileIndex = 1:numel(Cohorts)
	Cohort = Cohorts(TileIndex);
	Ax = nexttile(Layout);
	Axes(TileIndex) = Ax;
	FitModel = PlotData.ModelStats.(Cohort).DivergenceAll;
	ObservedHitRates = FitModel.Variables.Performance;
	NewX = linspace(min(ObservedHitRates), max(ObservedHitRates), 101)';
	[Trend, CI] = predict(FitModel, table(NewX, VariableNames={'Performance'}));
	assert(all(isfinite(Trend)) && all(isfinite(CI), 'all'), '光水趋势预测含非有限值。');
	Stat = PlotData.Stats(PlotData.Stats.Cohort == Cohort & PlotData.Stats.Measure == "All cells", :);
	hold(Ax, 'on');
	box(Ax, 'off');
	iPlotTile(Ax, FitModel.Variables, NewX, Trend, CI);
	title(Ax, "💡 " + Cohort);
	text(Ax, 0.98, 0.98, {sprintf('R = %.2f', Stat.SpearmanRho), char(TransferLearning.Style.FormatPValueText(Stat.SpearmanP))}, Units='normalized', HorizontalAlignment='right', VerticalAlignment='top');
end
xlabel(Layout, 'Hit rate');
ylabel(Layout, 'Divergence');
MATLAB.Graphics.UnifyAxesLims(Axes, @xlim, @ylim);
Axes(2).YAxis.Visible = 'off';
SvgPath = TransferLearning.ExportStandardFigure(Figure, 1, ['English_', TransferLearning.FigureId(mfilename), '_LightWaterPerformanceVsDivergence.svg']);
fprintf('Wrote: %s\n', SvgPath);

function iPlotTile(Ax, T, NewX, YFit, YCI)
fill(Ax, [NewX; flipud(NewX)], [YCI(:, 1); flipud(YCI(:, 2))], [0.35, 0.35, 0.35], ...
	FaceAlpha=0.12, EdgeColor='none', HandleVisibility='off');
MouseGroups = findgroups(T.Source, T.Mouse);
[~, Order] = sortrows([MouseGroups, T.Performance]);
Order = Order(~ismissing(MouseGroups(Order)));
Rows = (1:numel(Order))' + MouseGroups(Order) - 1;
Coordinates = repmat(double(missing), max([0; Rows]), 2);
Coordinates(Rows, :) = [T.Performance(Order), T.DivergenceAll(Order)];
HLine = plot(Ax, Coordinates(:, 1), Coordinates(:, 2), Color=[0.65, 0.65, 0.65], ...
	LineWidth=0.5, HandleVisibility='off',MarkerSize=TransferLearning.OtherScatterSize,Marker='.');
setappdata(HLine, 'TransferLearningPreserveLineWidth', true);
HFit = plot(Ax, NewX, YFit, '-', Color=[0.2, 0.2, 0.2], LineWidth=1);
setappdata(HFit, 'TransferLearningPreserveLineWidth', true);
end
