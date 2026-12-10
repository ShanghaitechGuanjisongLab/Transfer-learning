% 英文图S4C：AudioWater逐block散度与命中率的相关性，版式与主图3E1一致。
% 缺少数据、模型或统计量时，运行对应的数据生产脚本。
% 浅灰线连接同一小鼠的多个block，深灰线与阴影为普通线性回归及95%置信区间。

ThisDir = fileparts(mfilename('fullpath'));
AudioWaterVariables = {'AudioWaterBlockDivergence', 'AudioWaterBlockDivergenceStats', 'AudioWaterBlockDivergenceModel'};
if ~all(cellfun(@(Name) evalin('base', sprintf('exist(''%s'', ''var'')', Name)), AudioWaterVariables)) || ~isequal(AudioWaterBlockDivergenceStats.Properties.UserData, "AudioWaterLearningOLSBlockSpearman")
	run(fullfile(ThisDir, 'BlockDivergenceData_AudioWater.m'));
end

ObservedHitRates = AudioWaterBlockDivergenceModel.Variables.Performance;
NewX = linspace(min(ObservedHitRates), max(ObservedHitRates), 101)';
[Trend, CI] = predict(AudioWaterBlockDivergenceModel, table(NewX, VariableNames={'Performance'}));
assert(all(isfinite(Trend)) && all(isfinite(CI), 'all'), ...
	'AudioWater trend prediction contains NaN or Inf.');
Stat = AudioWaterBlockDivergenceStats;
%% 

Figure = figure(Color='w', Name='English FigS4C AudioWater learning divergence', Units='centimeters');
Figure.Position(3:4) = [3,4];
hold on;
box off;
xlabel('Hit rate');
ylabel('Divergence');
iPlotTile(AudioWaterBlockDivergence, NewX, Trend, CI);
title('🔊');
subtitle(sprintf('ρ = %.2f, %s', Stat.SpearmanRho, TransferLearning.Style.FormatPValueText(Stat.SpearmanP)));
SvgPath = TransferLearning.ExportStandardFigure(Figure, 1, 'English_FigS4C_AudioWaterPerformanceVsDivergence.svg');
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
