% 英文图3E：ALB光水迁移学习的逐block散度与命中率。
% 缺少数据、模型或统计量时，运行对应的数据生产脚本。
% 浅灰线连接同一小鼠的多个block，深灰线与阴影为普通线性回归及95%置信区间。

ThisDir = fileparts(mfilename('fullpath'));
LightWaterVariables = {'LightWaterBlockDivergence', 'LightWaterBlockDivergenceStats', 'LightWaterBlockDivergenceModels'};
if ~all(cellfun(@(Name) evalin('base', sprintf('exist(''%s'', ''var'')', Name)), LightWaterVariables)) || ~isequal(LightWaterBlockDivergenceStats.Properties.UserData, "ALBLightWaterTransferOLSBlockSpearman")
	run(fullfile(ThisDir, 'BlockDivergenceData_LightWater.m'));
end

FitModel = LightWaterBlockDivergenceModels.DivergenceAll;
ObservedHitRates = FitModel.Variables.Performance;
NewX = linspace(min(ObservedHitRates), max(ObservedHitRates), 101)';
[Trend, CI] = predict(FitModel, table(NewX, VariableNames={'Performance'}));
assert(all(isfinite(Trend)) && all(isfinite(CI), 'all'), ...
	'LightWater trend prediction contains NaN or Inf.');
Stat = LightWaterBlockDivergenceStats(LightWaterBlockDivergenceStats.Measure == "All cells", :);
%% 

Figure = figure(Color='w', Name='English Fig3E LightWater learning divergence', Units='centimeters');
Figure.Position(3:4) = [5, 9];
hold on;
box off;
grid off;
xlabel('Hit rate');
ylabel('Divergence');
iPlotTile(LightWaterBlockDivergence, NewX, Trend, CI);
title('💡');
subtitle({sprintf('ρ = %.2f', Stat.SpearmanRho), ...
	char(TransferLearning.Style.FormatPValueText(Stat.SpearmanP))});
SvgPath = TransferLearning.ExportStandardFigure(Figure, 2, 'English_Fig3E_LightWaterPerformanceVsDivergence.svg');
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
