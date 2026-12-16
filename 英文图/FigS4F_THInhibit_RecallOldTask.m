% FigS4F: First light-water block and audio-water recall hit rates.
%
% First block uses the same light-water learning cohorts as Fig5F.
% Recall uses AudioWater trials in the Recall phase of AudioLightBaseline and THInhibit.
%
% Output: English_FigS4F_THInhibit_RecallOldTask.svg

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
groupLabels = ["Control", "hm4Di TH"];
groupColors = [TransferLearning.Color12h; TransferLearning.ColorTH] / 255;
metricLabels = ["First block hit rate", "Recall hit rate"];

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

figScale = 2;
figW = 2.25;
figH = 4;
figureHandle = figure('Color', 'w', 'Name', 'FigS4F first block and recall hit rates');
figureHandle.Units = 'centimeters';
figureHandle.Position(3:4) = [figW figH] * figScale;
layout = tiledlayout(figureHandle, 2, 1, 'TileSpacing', 'tight', 'Padding', 'compact');
axesHandles = gobjects(2, 1);
for metricIndex = 1:2
	[controlRates, inhibitedRates] = values{metricIndex, :};
	pValue = TransferLearning.BehaviorSessions.iRanksumSafe(controlRates, inhibitedRates);
	fprintf('\n=== FigS4F %s ===\n', metricLabels(metricIndex));
	fprintf('%s n=%d mean=%.3f +/- %.3f | %s n=%d mean=%.3f +/- %.3f | ranksum p = %.4g\n', ...
		groupLabels(1), numel(controlRates), mean(controlRates), iSEM(controlRates), ...
		groupLabels(2), numel(inhibitedRates), mean(inhibitedRates), iSEM(inhibitedRates), pValue);

	axesHandles(metricIndex) = nexttile(layout, metricIndex);
	iBarPair(axesHandles(metricIndex), {controlRates, inhibitedRates}, groupColors, ...
		groupLabels, pValue, metricLabels(metricIndex));
	if metricIndex == 1
		axesHandles(metricIndex).XTickLabel = [];
	else
		axesHandles(metricIndex).XTickLabelRotation = 30;
	end
end

TransferLearning.ApplyStandardExportStyle(figureHandle, figScale);
figureHandle.PaperUnits = 'centimeters';
figureHandle.PaperSize = [figW * figScale, figH * figScale];
figureHandle.PaperPosition = [0, 0, figW * figScale, figH * figScale];
figureHandle.PaperPositionMode = 'manual';
svgPath = TransferLearning.StandardFigureSvgPath('English_FigS4F_THInhibit_RecallOldTask.svg');
print(figureHandle, svgPath, '-dsvg');
fprintf('Wrote: %s\n', svgPath);

function iBarPair(axesHandle, rates, colors, labels, pValue, metricLabel)
compareGroup = table([1 2], 'VariableNames', {'GroupPair'});
[~, comparisonOptions, bars, errorBars] = UniExp.BarScatterCompare( ...
	rates, compareGroup, axesHandle, UniExp.Flags.IndividualErrorbars);
styleBars(bars, errorBars, colors);
axesHandle.XTick = 1:2;
axesHandle.XTickLabel = cellstr(labels);
ylabel(axesHandle, metricLabel);
box(axesHandle, 'off');
legend(axesHandle, 'off');

comparisons = comparisonOptions.MultiCompare;
if istable(comparisons) && ismember('PText', comparisons.Properties.VariableNames)
	assert(height(comparisons) == 1, 'FigS4F:UnexpectedComparisons', ...
		'Expected one Control-versus-TH comparison.');
	pText = comparisons.PText(1);
	pText.String = TransferLearning.Style.FormatPValueText(pValue);
	pText.Tag = 'PText';
	if ismember('PLine', comparisons.Properties.VariableNames)
		comparisons.PLine(1).Tag = 'PLine';
	end
end
end

function styleBars(bars, errorBars, colors)
if isscalar(bars)
	bars.FaceColor = 'flat';
	bars.CData = colors(1:numel(bars.YData), :);
else
	for barIndex = 1:numel(bars)
		bars(barIndex).FaceColor = colors(barIndex, :);
	end
end

for bar = bars(:)'
	bar.EdgeColor = 'none';
	bar.FaceAlpha = 1;
	bar.BarWidth = 0.35;
	if isprop(bar, 'BaseLine') && isgraphics(bar.BaseLine)
		bar.BaseLine.Visible = 'off';
	end
end

if istable(errorBars) && ismember('Object', errorBars.Properties.VariableNames)
	for errorIndex = 1:height(errorBars)
		errorBar = errorBars.Object(errorIndex);
		if isgraphics(errorBar) && errorIndex <= size(colors, 1)
			errorBar.Color = colors(errorIndex, :);
		end
	end
end
end

function sem = iSEM(values)
values = double(values(:));
values = values(isfinite(values));
if isempty(values)
	sem = NaN;
else
	sem = std(values) / sqrt(numel(values));
end
end