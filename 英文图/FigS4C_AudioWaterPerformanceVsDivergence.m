% 英文图S4C：AudioWater逐block散度与命中率的相关性，对应主图3E的光水分析。
% 缺少数据、模型或统计量时，运行对应的数据生产脚本。
% 浅灰线连接同一小鼠的多个block，深灰线与阴影为普通线性回归及95%置信区间。

ThisDir = fileparts(mfilename('fullpath'));

CachePath = TransferLearning.CachePath('Fig3E_AudioWater_BlockDivergenceData_Results.mat');
if ~isfile(CachePath)
	run(fullfile(ThisDir, 'BlockDivergenceData_AudioWater.m'));
end
PlotData = load(CachePath, 'ResultAll', 'Stats', 'Model');
AudioWaterBlockDivergence = PlotData.ResultAll;
AudioWaterBlockDivergenceStats = PlotData.Stats;
AudioWaterBlockDivergenceModel = PlotData.Model;

ObservedHitRates = AudioWaterBlockDivergenceModel.Variables.Performance;
NewX = linspace(min(ObservedHitRates), max(ObservedHitRates), 101)';
[Trend, CI] = predict(AudioWaterBlockDivergenceModel, table(NewX, VariableNames={'Performance'}));
assert(all(isfinite(Trend)) && all(isfinite(CI), 'all'), ...
	'AudioWater trend prediction contains NaN or Inf.');
Stat = AudioWaterBlockDivergenceStats;
%% 

Figure = figure(Color='w', Name=['English ', TransferLearning.FigureId(mfilename), ' AudioWater learning divergence'], Units='centimeters');
Figure.Position(3:4) = [3,4];
hold on;
box off;
xlabel('Hit rate');
ylabel('Divergence');
iPlotTile(AudioWaterBlockDivergence, NewX, Trend, CI);
title('🔊');
subtitle(sprintf('R = %.2f, %s', Stat.SpearmanRho, TransferLearning.Style.FormatPValueText(Stat.SpearmanP)));
SvgPath = TransferLearning.ExportStandardFigure(Figure, 1, ['English_', TransferLearning.FigureId(mfilename), '_AudioWaterPerformanceVsDivergence.svg']);
fprintf('Wrote: %s\n', SvgPath);

function iPlotTile(T, NewX, YFit, YCI)
Use = isfinite(T.Performance) & isfinite(T.DivergenceAll) & T.DivergenceAll > 0;
T = T(Use, :);
fill([NewX; flipud(NewX)], [YCI(:, 1); flipud(YCI(:, 2))], [0.35, 0.35, 0.35], ...
	FaceAlpha=0.12, EdgeColor='none', HandleVisibility='off');
for Mouse = unique(T.Mouse)'
	R = T(T.Mouse == Mouse, :);
	R = sortrows(R, 'Performance');
	HLine = plot(R.Performance, R.DivergenceAll, '-o', Color=[0.65, 0.65, 0.65], ...
		MarkerFaceColor='w', MarkerSize=2.6, LineWidth=0.65, HandleVisibility='off');
	setappdata(HLine, 'TransferLearningPreserveLineWidth', true);
end
HFit = plot(NewX, YFit, '-', Color=[0.2, 0.2, 0.2], LineWidth=2);
setappdata(HFit, 'TransferLearningPreserveLineWidth', true);
end
