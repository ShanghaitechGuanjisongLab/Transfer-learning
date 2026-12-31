% 英文图S4C：AudioWater逐block散度与命中率的相关性，对应主图3E的光水分析。
% 缺少数据、模型或统计量时，运行对应的数据生产脚本。
% 浅灰线连接同一小鼠的多个block，深灰线与阴影为按block数加权的平均拟合线及95%置信区间。

ThisDir = fileparts(mfilename('fullpath'));

CachePath = TransferLearning.CachePath('FigS4C_AudioWater_BlockDivergenceData_RmCorr_Results.mat');
if ~isfile(CachePath)
	run(fullfile(ThisDir, 'BlockDivergenceData_AudioWater.m'));
end
PlotData = load(CachePath, 'Stats', 'Model');
Stat = PlotData.Stats;
%% 

Figure = figure(Color='w', Name=['English ', TransferLearning.FigureId(mfilename), ' AudioWater learning divergence'], Units='centimeters');
Figure.Position(3:4) = [3,4];
hold on;
box off;
xlabel('Hit rate');
ylabel('Divergence');
iPlotTile(PlotData.Model.Variables, Stat.HitRate{1}, Stat.Trend{1}, Stat.CI{1});
title('🔊💧');
subtitle(sprintf('R = %.2f, %s', Stat.R, TransferLearning.Style.FormatPValueText(Stat.P)));
SvgPath = TransferLearning.ExportStandardFigure(Figure, 1, ['English_', TransferLearning.FigureId(mfilename), '_AudioWaterPerformanceVsDivergence.svg']);
fprintf('Wrote: %s\n', SvgPath);

function iPlotTile(T, NewX, YFit, YCI)
fill([NewX; flipud(NewX)], [YCI(:, 1); flipud(YCI(:, 2))], [0.35, 0.35, 0.35], ...
	FaceAlpha=0.12, EdgeColor='none', HandleVisibility='off');
MouseGroups = findgroups(T.Source, T.Mouse);
[~, Order] = sortrows([MouseGroups, T.Performance]);
Order = Order(~ismissing(MouseGroups(Order)));
Rows = (1:numel(Order))' + MouseGroups(Order) - 1;
Coordinates = repmat(double(missing), max([0; Rows]), 2);
Coordinates(Rows, :) = [T.Performance(Order), T.DivergenceAll(Order)];
HLine = plot(Coordinates(:, 1), Coordinates(:, 2), '-', Color=[0.65, 0.65, 0.65], Marker='.');
setappdata(HLine, 'TransferLearningPreserveLineWidth', true);
HFit = plot(NewX, YFit, '-', Color=[0.2, 0.2, 0.2], LineWidth=2);
setappdata(HFit, 'TransferLearningPreserveLineWidth', true);
end
