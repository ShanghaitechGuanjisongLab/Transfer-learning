% 英文图3E1：LightWater逐block散度与命中率的相关性。
% 缺少数据、模型或统计量时，运行对应的数据生产脚本。
% 浅灰线连接同一小鼠的多个block，深灰线与阴影为混合效应模型预测及95%置信区间。

ThisDir = fileparts(mfilename('fullpath'));
LightWaterVariables = {'LightWaterBlockDivergence', 'LightWaterBlockDivergenceStats', 'LightWaterBlockDivergenceModels'};
if ~all(cellfun(@(Name) evalin('base', sprintf('exist(''%s'', ''var'')', Name)), LightWaterVariables))
	run(fullfile(ThisDir, 'BlockDivergenceData_LightWater.m'));
end

NewX = linspace(0, 1, 101)';
[Trend, CI] = iPopulationTrend(LightWaterBlockDivergence, ...
	LightWaterBlockDivergenceModels.DivergenceAll, "LAB", NewX);
assert(all(isfinite(Trend)) && all(isfinite(CI), 'all'), ...
	'LightWater trend prediction contains NaN or Inf.');
Stat = LightWaterBlockDivergenceStats(LightWaterBlockDivergenceStats.Measure == "All cells", :);
%% 

Figure = figure(Color='w', Name='English Fig3E1 LightWater learning divergence', Units='centimeters');
Figure.Position(3:4) = [5, 9];
hold on;
box off;
grid off;
xlabel('Hit rate');
ylabel('Divergence');
title('💡');
iPlotTile(LightWaterBlockDivergence, NewX, Trend, CI, Stat.MedianWithinRho, Stat.WilcoxonP);
SvgPath = TransferLearning.ExportStandardFigure(Figure, 2, 'English_Fig3E1_LightWaterPerformanceVsDivergence.svg');
fprintf('Wrote: %s\n', SvgPath);

function [YFit, YCI] = iPopulationTrend(T, Model, ReferenceSource, NewX)
Use = isfinite(T.Performance) & isfinite(T.DivergenceAll) & T.DivergenceAll > 0;
T = T(Use, :);
T.Mouse = categorical(T.Mouse);
T.Source = categorical(T.Source);
MouseLevels = categories(T.Mouse);
NewTbl = table(NewX, repmat(MouseLevels(1), numel(NewX), 1), ...
	'VariableNames', {'Performance','Mouse'});
NewTbl.Mouse = categorical(NewTbl.Mouse, MouseLevels);
if strlength(ReferenceSource) > 0
	NewTbl.Source = repmat(ReferenceSource, numel(NewX), 1);
	NewTbl.Source = categorical(NewTbl.Source);
end
[YLog, YLogCI] = predict(Model, NewTbl, Conditional=false);
YFit = exp(YLog);
YCI = exp(YLogCI);
end

function iPlotTile(T, NewX, YFit, YCI, Rho, P)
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
text(0.97, 0.97, sprintf('ρ = %.2f\np = %.4f', Rho, P), Units='normalized', ...
	HorizontalAlignment='right', VerticalAlignment='top');
end
