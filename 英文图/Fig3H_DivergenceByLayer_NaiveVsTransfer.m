% English Fig3F: first-session LightWater divergence in naive and transfer mice.
% Top: Naive Light vs Transfer. Bottom: Naive Light vs Gap7d.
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
stageLabels = ["Naïve Light", "Transfer", "Gap7d"];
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
LayerData = table(RowNames=cellstr(layerLabels), DimensionNames={'平行','对照'});
MouseIDs = cell(size(stageLabels));
for iStage = 1:numel(stageLabels)
	rows = cohortDivergence{iStage};
	[mouseGroup, MouseIDs{iStage}] = findgroups(rows.Mouse);
	LayerValues = nan(numel(layerLabels), numel(MouseIDs{iStage}));
	for iLayer = 1:numel(layerLabels)
		values = splitapply(@(items) mean(items, 'omitnan'), rows.(layerFields(iLayer)), mouseGroup);
		LayerValues(iLayer, :) = values.';
		values = values(isfinite(values));
		if numel(values) < 2
			error([TransferLearning.FigureId(mfilename), ':InsufficientMice'], '%s / %s has fewer than two valid mice.', stageLabels(iStage), layerLabels(iLayer));
		end
		fprintf('%-6s %-8s n=%d, mean=%.4f, SEM=%.4f\n', ...
			layerLabels(iLayer), stageLabels(iStage), numel(values), mean(values), std(values) / sqrt(numel(values)));
	end
	LayerData.(stageLabels(iStage)) = LayerValues;
end

plotPairs = [1, 2; 1, 3];
LayerP = nan(numel(layerLabels), size(plotPairs, 1));
for iTile = 1:size(plotPairs, 1)
	pair = plotPairs(iTile, :);
	LayerP(:, iTile) = TransferLearning.CompareDivergenceByLayer(LayerData(:, pair), MouseIDs(pair));
end

%% 绘图
f = figure('Color', 'w', 'Name', ['English ', TransferLearning.FigureId(mfilename), ' light divergence by layer']);
f.Units = 'centimeters';
f.Position(3:4) = [9, 8];
%% 
layout = tiledlayout(f, 2, 1, 'TileSpacing', 'tight', 'Padding', 'tight');
axAll = gobjects(size(plotPairs, 1), 1);
CapsizeRetune = cell(size(axAll));
comparisonsAll = cell(size(axAll));
for iTile = 1:size(plotPairs, 1)
	pair = plotPairs(iTile, :);
	pairLabels = stageLabels(pair);
	pairColors = stageColors(pair, :);
	ax = nexttile(layout);
	[comparisonsAll{iTile}, CapsizeRetune{iTile}] = TransferLearning.PlotDivergenceBarsByLayer(ax, LayerData(:, pair), pairColors, pairLabels, layerLabels, LayerP(:, iTile));
	if iTile == 1
		xticklabels(ax, {});
	end
	axAll(iTile) = ax;
end
ylabel(layout, 'Divergence');

TransferLearning.ApplyStandardExportStyle(f, 2);
MATLAB.Graphics.UnifyAxesLims(axAll, @xlim, @ylim);
for iTile = 1:numel(axAll)
	comparisons = comparisonsAll{iTile};
	MATLAB.Graphics.PLineRetune(comparisons.PLine, comparisons.PText);
	CapsizeRetune{iTile}();
end
MATLAB.Graphics.UnifyAxesLims(axAll, @ylim);

if exist('SkipFigurePrint','var') && SkipFigurePrint
	return;
end
svgPath = TransferLearning.StandardFigureSvgPath(['English_', TransferLearning.FigureId(mfilename), '_DivergenceByLayer_NaiveVsTransfer.svg']);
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