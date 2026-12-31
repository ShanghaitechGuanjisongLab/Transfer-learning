% Fig5G: First light-water block and audio-water recall hit rates.
%
% First block uses the same light-water learning cohorts as Fig5F.
% 回忆比较使用 THControl 与 THInhibit 的 Recall 阶段 AudioWater 试次。
%
% Output: English_Fig5G_THInhibit_RecallOldTask.svg

thisDir = fileparts(mfilename('fullpath'));
if ~exist('UniExp.DataSet', 'class')
	prjFile = fullfile(thisDir, '..', 'Transferlearning.prj');
	if exist(prjFile, 'file')
		matlab.project.loadProject(prjFile);
	end
end
addpath(fullfile(thisDir, '..'));

[learningTrials, RecallTrials] = TransferLearning.BuildTHInhibitComparisonTrials();
firstBlockTrials = learningTrials(learningTrials.Block == 1, :);
[firstBlockGroups, firstBlockMice] = findgroups(firstBlockTrials(:, {'Group', 'Mouse'}));
firstBlockMice.HitRate = splitapply(@(behavior) mean(double(behavior), 'omitnan'), ...
	firstBlockTrials.Behavior, firstBlockGroups);
[RecallGroups, RecallMice] = findgroups(RecallTrials(:, {'Group', 'Mouse'}));
RecallMice.HitRate = splitapply(@mean, RecallTrials.Behavior, RecallGroups);

learningGroups = ["THControl", "THInhibit"];
groupLabels = ["Control", "hM4D TH"];
groupColors = [TransferLearning.Color12h; TransferLearning.ColorTH] / 255;
metricLabels = ["Transfer💡", "Recall🔊"];

values = cell(2, 2);
AlignedRates = cell(1, 2);
MouseIDs = cell(1, 2);
for groupIndex = 1:2
	First = firstBlockMice(firstBlockMice.Group == learningGroups(groupIndex), :);
	Recall = RecallMice(RecallMice.Group == learningGroups(groupIndex), :);
	Mice = union(string(First.Mouse), string(Recall.Mouse));
	MouseIDs{groupIndex} = Mice;
	[~, FirstIndex] = ismember(string(First.Mouse), Mice);
	[~, RecallIndex] = ismember(string(Recall.Mouse), Mice);
	AlignedRates{groupIndex} = nan(2, numel(Mice));
	AlignedRates{groupIndex}(1, FirstIndex) = First.HitRate.';
	AlignedRates{groupIndex}(2, RecallIndex) = Recall.HitRate.';
	firstBlockRates = First.HitRate;
	values{1, groupIndex} = firstBlockRates(isfinite(firstBlockRates));
	perMouseRecall = Recall.HitRate;
	values{2, groupIndex} = perMouseRecall(isfinite(perMouseRecall));
end

HitRates = table(AlignedRates{:}, VariableNames=groupLabels, RowNames=metricLabels, DimensionNames={'平行','对照'});
[PValues, RawP, Model5G] = TransferLearning.CompareDivergenceByLayer(HitRates, MouseIDs);
for metricIndex = 1:numel(metricLabels)
	[controlRates, inhibitedRates] = values{metricIndex, :};
	fprintf(['\n=== ', TransferLearning.FigureId(mfilename), ' %s hit rate ===\n'], metricLabels(metricIndex));
	fprintf('%s n=%d mean=%.3f +/- %.3f | %s n=%d mean=%.3f +/- %.3f | max-T p = %.4g\n', ...
		groupLabels(1), numel(controlRates), mean(controlRates), iSEM(controlRates), ...
		groupLabels(2), numel(inhibitedRates), mean(inhibitedRates), iSEM(inhibitedRates), PValues(metricIndex));
end

%% 

figureHandle = figure(Color='w', Name=[TransferLearning.FigureId(mfilename), ' first block and recall hit rates'], Units='centimeters');
figureHandle.Position(3:4) = [5, 8];
[comparisons, CapsizeRetune, comparisonOptions] = TransferLearning.PlotDivergenceBarsByLayer(gca, HitRates, groupColors, groupLabels, metricLabels, PValues);
LegendHandle = comparisonOptions.Legend;
LegendHandle.String = cellstr(groupLabels);
LegendHandle.Location = 'northoutside';
LegendHandle.Orientation = 'vertical';
LegendHandle.Box = 'off';
ylabel('Hit rate');
box off;
Ax=gca;

TransferLearning.ApplyStandardExportStyle(figureHandle, 2);
MATLAB.Graphics.PLineRetune(comparisons.PLine, comparisons.PText);
CapsizeRetune();
Ax.YTick(yticks>1.1)=[];
svgPath = TransferLearning.StandardFigureSvgPath(['English_', TransferLearning.FigureId(mfilename), '_THInhibit_RecallOldTask.svg']);
print(figureHandle, svgPath, '-dsvg');
fprintf('Wrote: %s\n', svgPath);

function sem = iSEM(values)
values = double(values(:));
values = values(isfinite(values));
if isempty(values)
	sem = NaN;
else
	[~, sem] = MATLAB.DataFun.MeanSem(values);
end
end