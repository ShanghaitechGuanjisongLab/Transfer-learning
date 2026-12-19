% Fig5G: First light-water block and audio-water recall hit rates.
%
% First block uses the same light-water learning cohorts as Fig5F.
% Recall uses AudioWater trials in the Recall phase of AudioLightBaseline and THInhibit.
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

learningTrials = TransferLearning.BuildTHInhibitComparisonTrials();
firstBlockTrials = learningTrials(learningTrials.Block == 1, :);
[firstBlockGroups, firstBlockMice] = findgroups(firstBlockTrials(:, {'Group', 'Mouse'}));
firstBlockMice.HitRate = splitapply(@(behavior) mean(double(behavior), 'omitnan'), ...
	firstBlockTrials.Behavior, firstBlockGroups);

dataSets = {TransferLearning.AudioLightBaseline(), TransferLearning.THInhibit()};
learningGroups = ["12h", "THInhibit"];
GroupKeys = ["Control", "TH"];
groupLabels = ["Control", "hM4D TH"];
groupColors = [TransferLearning.Color12h; TransferLearning.ColorTH] / 255;
metricLabels = ["Transfer💡", "Recall🔊"];

values = cell(2, 2);
for groupIndex = 1:2
	firstBlockRates = firstBlockMice.HitRate(firstBlockMice.Group == learningGroups(groupIndex));
	values{1, groupIndex} = firstBlockRates(isfinite(firstBlockRates));

	dataTable = dataSets{groupIndex}.TableQuery(["Mouse", "Phase", "Stimulus", "Behavior"]);
	dataTable.Mouse = string(dataTable.Mouse);
	dataTable.Phase = fillmissing(string(dataTable.Phase), 'constant', "<none>");
	dataTable.Stimulus = fillmissing(string(dataTable.Stimulus), 'constant', "<none>");
	dataTable = dataTable(dataTable.Stimulus == "AudioWater" & dataTable.Phase == "Recall", :);

	mice = unique(dataTable.Mouse, 'stable');
	perMouseRecall = nan(numel(mice), 1);
	for mouseIndex = 1:numel(mice)
		mouseMask = dataTable.Mouse == mice(mouseIndex);
		perMouseRecall(mouseIndex) = mean(double(dataTable.Behavior(mouseMask)) == 1, 'omitnan');
	end
	values{2, groupIndex} = perMouseRecall(isfinite(perMouseRecall));
end

PValues = nan(numel(metricLabels), 1);
for metricIndex = 1:numel(metricLabels)
	[controlRates, inhibitedRates] = values{metricIndex, :};
	PValues(metricIndex) = TransferLearning.BehaviorSessions.iRanksumSafe(controlRates, inhibitedRates);
	fprintf('\n=== Fig5G %s hit rate ===\n', metricLabels(metricIndex));
	fprintf('%s n=%d mean=%.3f +/- %.3f | %s n=%d mean=%.3f +/- %.3f | ranksum p = %.4g\n', ...
		groupLabels(1), numel(controlRates), mean(controlRates), iSEM(controlRates), ...
		groupLabels(2), numel(inhibitedRates), mean(inhibitedRates), iSEM(inhibitedRates), PValues(metricIndex));
end

HitRates = cell2table(values, VariableNames=cellstr(GroupKeys), RowNames=cellstr(metricLabels));
HitRates.Properties.DimensionNames = {'Metric', 'Group'};
GroupPair = table([metricLabels(:), metricLabels(:)], repmat(GroupKeys, numel(metricLabels), 1), VariableNames=HitRates.Properties.DimensionNames);
ColorTable = array2table(groupColors, VariableNames={'R', 'G', 'B'}, RowNames=cellstr(GroupKeys));
%% 

figureHandle = figure(Color='w', Name='Fig5G first block and recall hit rates', Units='centimeters');
figureHandle.Position(3:4) = [5, 8];
[~, comparisonOptions, bars, errorBars] = UniExp.BarScatterCompare(HitRates, table(GroupPair), ColorTable, gca, UniExp.Flags.IndividualErrorbars, AsteriskThreshold=0.05);
comparisons = comparisonOptions.MultiCompare;
assert(isequal(comparisons.Metric, GroupPair.Metric) && isequal(comparisons.Group, GroupPair.Group), 'Fig5G:UnexpectedComparisons', '比较顺序与各指标的组间秩和检验不一致。');
TransferLearning.Style.SetBarPValues(comparisonOptions, PValues);
ErrorX = arrayfun(@(ErrorBar) ErrorBar.XData(1), errorBars.Object);
for groupIndex = 1:numel(bars)
	bars(groupIndex).LineStyle = 'none';
	bars(groupIndex).FaceColor = groupColors(groupIndex, :);
	bars(groupIndex).BaseLine.Visible = 'off';
	GroupErrors = ismembertol(ErrorX, bars(groupIndex).XEndPoints);
	set(errorBars.Object(GroupErrors), 'Color', groupColors(groupIndex, :));
end
LegendHandle = comparisonOptions.Legend;
LegendHandle.String = cellstr(groupLabels);
LegendHandle.Location = 'northoutside';
LegendHandle.Orientation = 'vertical';
LegendHandle.Box = 'off';
ylabel('Hit rate');
box off;

svgPath = TransferLearning.ExportStandardFigure(figureHandle, 2, 'English_Fig5G_THInhibit_RecallOldTask.svg');
fprintf('Wrote: %s\n', svgPath);

function sem = iSEM(values)
values = double(values(:));
values = values(isfinite(values));
if isempty(values)
	sem = NaN;
else
	sem = std(values) / sqrt(numel(values));
end
end