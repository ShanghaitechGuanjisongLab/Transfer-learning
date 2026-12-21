% English Fig3F: first-session LightWater divergence in naive and transfer mice.
% Top: Naive Light vs Transfer. Bottom: Naive Light vs gap 7d.
% Following Fig3E, use the z-scored response at cue +1 s and plot mean +/- SEM
% across mice, with within-layer comparisons in the grouped bar chart.
% Output: English_Fig3F_DivergenceByLayer_NaiveVsTransfer.svg

thisDir = fileparts(mfilename('fullpath'));
addpath(fullfile(thisDir, '..'));
if ~exist('UniExp.DataSet', 'class')
	matlab.project.loadProject(fullfile(thisDir, '..', 'Transferlearning.prj'));
end

LAB = TransferLearning.LightAudioBaseline();
LAI = TransferLearning.LAInterspersed();
TransferDS = TransferLearning.ImagingData(TransferLearning.AudioLightBaseline());
GapDS = TransferLearning.Vacation7();
naiveSessions = iFirstLightSessions(LAB, "Naive", false);
interspersedSessions = iFirstLightSessions(LAI, "Naive", true);
transferSessions = iFirstLightSessions(TransferDS, "Transfer", false);
gapSessions = iFirstLightSessions(GapDS, "Transfer", false);
stageLabels = ["Naïve Light", "Transfer", "gap 7d"];
stageColors = [TransferLearning.ColorNaiveLight; TransferLearning.Color12h; TransferLearning.Color7d] / 255;
layerLabels = ["MOp2/3", "MOp5"];
layerFields = ["DivL23", "DivL5"];
timeSec = seconds(TransferLearning.Xs);
[~, timeIndex] = min(abs(timeSec(:) - 1));

cohortDivergence = { ...
	[iSessionDivergenceByLayer(LAB, naiveSessions, timeIndex, layerLabels); ...
	iSessionDivergenceByLayer(LAI, interspersedSessions, timeIndex, layerLabels)], ...
	iSessionDivergenceByLayer(TransferDS, transferSessions, timeIndex, layerLabels), ...
	iSessionDivergenceByLayer(GapDS, gapSessions, timeIndex, layerLabels)};
dataCell = cell(numel(layerLabels), numel(stageLabels));
for iStage = 1:numel(stageLabels)
	rows = cohortDivergence{iStage};
	[mouseGroup, ~] = findgroups(rows.Mouse);
	for iLayer = 1:numel(layerLabels)
		values = splitapply(@(items) mean(items, 'omitnan'), rows.(layerFields(iLayer)), mouseGroup);
		values = values(isfinite(values));
		if numel(values) < 2
			error('Fig3F:InsufficientMice', '%s / %s has fewer than two valid mice.', stageLabels(iStage), layerLabels(iLayer));
		end
		dataCell{iLayer, iStage} = values;
		fprintf('%-6s %-8s n=%d, mean=%.4f, SEM=%.4f\n', ...
			layerLabels(iLayer), stageLabels(iStage), numel(values), mean(values), std(values) / sqrt(numel(values)));
	end
end

f = figure('Color', 'w', 'Name', 'English Fig3F light divergence by layer');
f.Units = 'centimeters';
f.Position(3:4) = [9, 8];
layout = tiledlayout(f, 2, 1, 'TileSpacing', 'tight', 'Padding', 'tight');
plotPairs = [1, 2; 1, 3];
axAll = gobjects(size(plotPairs, 1), 1);
barAll = cell(size(axAll));
errorBarsAll = cell(size(axAll));
comparisonsAll = cell(size(axAll));
for iTile = 1:size(plotPairs, 1)
	pair = plotPairs(iTile, :);
	pairLabels = stageLabels(pair);
	pairColors = stageColors(pair, :);
	dataTable = cell2table(dataCell(:, pair), 'VariableNames', cellstr(pairLabels), 'RowNames', cellstr(layerLabels));
	dataTable.Properties.DimensionNames = {'Layer', 'Stage'};
	GroupPair = table([layerLabels(:), layerLabels(:)], repmat(pairLabels, numel(layerLabels), 1), ...
		'VariableNames', dataTable.Properties.DimensionNames);
	compareGroup = table(GroupPair);
	colorTable = array2table(pairColors, 'VariableNames', {'R', 'G', 'B'}, 'RowNames', cellstr(pairLabels));
	ax = nexttile(layout);
	[~, optional, barHandles, errorBars] = UniExp.BarScatterCompare(dataTable, compareGroup, ...
		colorTable, ax, UniExp.Flags.IndividualErrorbars, 'AsteriskThreshold', 0.05);
	TransferLearning.Style.SetBarPValues(optional);
	for iBar = 1:numel(barHandles)
		barHandles(iBar).LineStyle = 'none';
		barHandles(iBar).FaceColor = pairColors(iBar, :);
		barHandles(iBar).BaseLine.Visible = 'off';
	end
	legendHandle = optional.Legend;
	legendHandle.String = cellstr(pairLabels);
	legendHandle.Location = 'eastoutside';
	legendHandle.Box = 'off';
	if iTile == 1
		xticklabels(ax, {});
	else
		xticklabels(ax, layerLabels);
	end
	box(ax, 'off');
	grid(ax, 'off');
	axAll(iTile) = ax;
	barAll{iTile} = barHandles;
	errorBarsAll{iTile} = errorBars;
	comparisonsAll{iTile} = optional.MultiCompare;
end
ylabel(layout, 'Divergence');

TransferLearning.ApplyStandardExportStyle(f, 2);
MATLAB.Graphics.UnifyAxesLims(axAll, @xlim, @ylim);
drawnow;
for iTile = 1:numel(axAll)
	ax = axAll(iTile);
	barHandles = barAll{iTile};
	errorBars = errorBarsAll{iTile};
	pairColors = stageColors(plotPairs(iTile, :), :);
	axisUnits = ax.Units;
	ax.Units = 'points';
	axisWidth = ax.Position(3);
	ax.Units = axisUnits;
	capSize = axisWidth * barHandles(1).BarWidth * barHandles(1).GroupWidth / (2 * diff(xlim(ax)) * numel(barHandles));
	barCenters = [barHandles(1).XEndPoints(:), barHandles(2).XEndPoints(:)];
	for iError = 1:height(errorBars)
		errorBar = errorBars.Object(iError);
		if isgraphics(errorBar)
			[~, iStage] = min(min(abs(barCenters - errorBar.XData(1)), [], 1));
			errorBar.Color = pairColors(iStage, :);
			errorBar.CapSize = capSize;
		end
	end
	comparisons = comparisonsAll{iTile};
	MATLAB.Graphics.PLineRetune(comparisons.PLine, comparisons.PText);
	set(comparisons.PLine(isgraphics(comparisons.PLine)), 'LineWidth', 1, 'Tag', 'PLine');
	set(comparisons.PText(isgraphics(comparisons.PText)), 'Tag', 'PText');
	disp(comparisons(:, {'Layer', 'Stage', 'PValue'}));
end
MATLAB.Graphics.UnifyAxesLims(axAll, @ylim);

svgPath = TransferLearning.StandardFigureSvgPath('English_Fig3F_DivergenceByLayer_NaiveVsTransfer.svg');
print(f, svgPath, '-dsvg');
fprintf('Wrote: %s\n', svgPath);

function sessions = iFirstLightSessions(DS, phase, excludeAudioMice)
trials = DS.TableQuery(["Mouse", "DateTime", "Stimulus"], Phase=phase);
trials.Mouse = string(trials.Mouse);
trials.Stimulus = string(trials.Stimulus);
trials.DateTime = datetime(trials.DateTime);
trials.DateTime.TimeZone = '';
audioTrials = trials.Stimulus == "AudioWater";
lightTrials = trials.Stimulus == "LightWater";
if excludeAudioMice
	lightTrials = lightTrials & ~ismember(trials.Mouse, trials.Mouse(audioTrials));
end
sessions = unique(trials(lightTrials, {'Mouse', 'DateTime'}));
if phase == "Naive"
	sessions = setdiff(sessions, trials(audioTrials, {'Mouse', 'DateTime'}));
end
sessions = sortrows(sessions, {'Mouse', 'DateTime'});
[~, firstRows] = unique(sessions.Mouse, 'stable');
sessions = sessions(firstRows, :);
end

function rows = iSessionDivergenceByLayer(DS, sessions, timeIndex, layerLabels)
divergence = nan(height(sessions), numel(layerLabels));
cellMeta = DS.Cells(:, {'Mouse', 'CellUID', 'ZLayer'});
cellMeta.Mouse = string(cellMeta.Mouse);
cellMeta.CellUID = uint64(cellMeta.CellUID);
for iSession = 1:height(sessions)
	mouse = sessions.Mouse(iSession);
	query = struct('Stimulus', "LightWater", 'Mouse', mouse, 'DateTime', sessions.DateTime(iSession));
	nts = DS.QueryNTS(query, UniExp.Flags.ZScore, 1:24);
	if iscell(nts) && ~isempty(nts)
		nts = nts{1};
	end
	if isempty(nts)
		continue;
	end
	trialIDs = uint64(nts.TrialUID);
	trialUIDs = unique(trialIDs, 'stable');
	if numel(trialUIDs) < 2
		continue;
	end
	[cellUIDs, ~, cellGroup] = unique(uint64(nts.CellUID));
	responses = double(nts.TrialSignal(:, timeIndex));
	X = nan(numel(cellUIDs), numel(trialUIDs));
	for iCell = 1:numel(cellUIDs)
		cellRows = cellGroup == iCell;
		[hasTrial, trialOrder] = ismember(trialUIDs, trialIDs(cellRows));
		if all(hasTrial)
			cellResponses = responses(cellRows);
			X(iCell, :) = cellResponses(trialOrder).';
		end
	end
	mouseMeta = cellMeta(cellMeta.Mouse == mouse, :);
	[hasMeta, metaRows] = ismember(cellUIDs, mouseMeta.CellUID);
	layers = strings(numel(cellUIDs), 1);
	layers(hasMeta) = string(mouseMeta.ZLayer(metaRows(hasMeta)));
	for iLayer = 1:numel(layerLabels)
		layerResponses = X(layers == layerLabels(iLayer) & all(isfinite(X), 2), :);
		signalPower = sum(mean(layerResponses, 2).^2);
		if signalPower > 0
			divergence(iSession, iLayer) = sqrt(sum(var(layerResponses, [], 2)) / signalPower);
		end
	end
end
rows = table(sessions.Mouse, divergence(:, 1), divergence(:, 2), ...
	'VariableNames', {'Mouse', 'DivL23', 'DivL5'});
end