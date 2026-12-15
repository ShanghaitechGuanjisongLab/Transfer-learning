% FigS4F: TH inhibition versus Control for recall of the learned audio-water task
%
% Recall hit rate is computed per mouse from AudioWater trials in the Recall phase.
% Control = AudioLightBaseline; TH = THInhibit.
% The plot follows Fig5F: bars, individual mice, SEM and a P-value line.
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

dataSets = {TransferLearning.AudioLightBaseline(), TransferLearning.THInhibit()};
groupNames = ["Ctrl", "TH"];
groupLabels = ["Control", "TH"];
groupColors = [TransferLearning.Color12h; TransferLearning.ColorTH] / 255;

values = cell(1, 2);
for groupIndex = 1:2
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
	values{groupIndex} = perMouseRecall(isfinite(perMouseRecall));
end

[pValue, ~] = TransferLearning.BehaviorSessions.iRanksumSafe(values{1}, values{2});
fprintf('\n=== FigS4F Recall hit rate ===\n');
fprintf('Ctrl n=%d mean=%.3f +/- %.3f | TH n=%d mean=%.3f +/- %.3f | ranksum p = %.4g\n', ...
	numel(values{1}), mean(values{1}), iSEM(values{1}), ...
	numel(values{2}), mean(values{2}), iSEM(values{2}), pValue);

figScale = 2;
figW = 4;
figH = 4;
figureHandle = figure('Color', 'w', 'Name', 'FigS4F TH recall hit rate');
figureHandle.Units = 'centimeters';
figureHandle.Position(3:4) = [figW figH] * figScale;
axesHandle = axes(figureHandle, 'Position', [0.24 0.18 0.62 0.70]);

compareGroup = table([1 2], 'VariableNames', {'GroupPair'});
[~, comparisonOptions, bars, errorBars] = UniExp.BarScatterCompare( ...
	{values{1}, values{2}}, compareGroup, axesHandle, UniExp.Flags.IndividualErrorbars);
styleBars(bars, errorBars, groupColors);
axesHandle.XTick = 1:2;
axesHandle.XTickLabel = cellstr(groupLabels);
ylabel(axesHandle, 'Recall hit rate');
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

TransferLearning.ExportStandardFigure(figureHandle, figScale, ...
	'English_FigS4F_THInhibit_RecallOldTask.svg');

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
	bar.BarWidth = 0.5;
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