% Fig3I：12 h 与 7 d 队列中 Transfer -> Final 的分层光水散度。
%
% 上排 = Transfer 队列，下排 = Gap7d 队列。
% 横轴 = MOp2/3、MOp5，颜色 = Transfer、Final。
% 每鼠每阶段仅有一个 LightWater 会话，按鼠号配对比较两阶段。
% 散度定义、cue+1 s 取值和 Fig3F 一致：
%   div = sqrt(sum(var(X,[],2)) / sum(mean(X,2).^2))。
%
% 输出：English_Fig3I_DivergenceByLayer_TransferFinal_12hVs7d.svg。
% 保持为脚本，在 MATLAB Editor 中直接 Run/F5。

thisDir = fileparts(mfilename('fullpath'));
addpath(fullfile(thisDir, '..'));
if ~exist('UniExp.DataSet', 'class')
	prjFile = fullfile(thisDir, '..', 'Transferlearning.prj');
	if exist(prjFile, 'file')
		matlab.project.loadProject(prjFile);
	end
end

cohortLabels = ["Transfer", "Gap7d"];
datasets = {TransferLearning.ImagingData(TransferLearning.AudioLightBaseline()), TransferLearning.Vacation7()};
stageLabels = ["Transfer", "Final"];
stageColorsByCohort = { ...
	[TransferLearning.Color12h; TransferLearning.ColorFinal] / 255, ...
	[TransferLearning.Color7d; TransferLearning.ColorFinal] / 255};
layerLabels = ["MOp2/3", "MOp5"];
layerFields = ["DivL23", "DivL5"];
idxT = iFindTimeIndex(1.0);

plotData = cell(1, numel(datasets));
MouseIDs = cell(size(plotData));
for iCohort = 1:numel(datasets)
	SessionDiv = iSessionDivergenceByLayer(datasets{iCohort}, "LightWater", stageLabels, idxT);
	transferDiv = SessionDiv(SessionDiv.Phase == stageLabels(1), :);
	finalDiv = SessionDiv(SessionDiv.Phase == stageLabels(2), :);
	[CommonMice, transferRows, finalRows] = intersect(transferDiv.Mouse, finalDiv.Mouse);
	PairedData = nan(numel(CommonMice), numel(stageLabels), numel(layerLabels));

	fprintf('%s：Transfer/Final 分层散度\n', cohortLabels(iCohort));
	for iLayer = 1:numel(layerLabels)
		field = layerFields(iLayer);
		values = [transferDiv{transferRows, field}, finalDiv{finalRows, field}];
		Valid = all(isfinite(values), 2);
		PairedData(Valid, :, iLayer) = values(Valid, :);
		values = values(Valid, :);
		if size(values, 1) < 2
			error([TransferLearning.FigureId(mfilename), ':InsufficientPairedMice'], '%s / %s 有效配对鼠少于 2 只。', ...
				cohortLabels(iCohort), layerLabels(iLayer));
		end
		vTransfer = values(:, 1);
		vFinal = values(:, 2);
		fprintf('  %-6s Transfer %.3f ± %.3f -> Final %.3f ± %.3f, n=%d\n', layerLabels(iLayer), mean(vTransfer), iSEM(vTransfer), mean(vFinal), iSEM(vFinal), numel(vTransfer));
	end
	Included = any(isfinite(PairedData), [2 3]);
	MouseIDs{iCohort} = CommonMice(Included);
	plotData{iCohort} = PairedData(Included, :, :);
end

%% ---------- figure ----------
f = figure('Color', 'w', 'Name', ['English ', TransferLearning.FigureId(mfilename), ' transfer-final divergence by layer']);
f.Units = 'centimeters';
f.Position(3:4) = [9, 8];
layout = tiledlayout(f, 2, 1, 'TileSpacing', 'tight', 'Padding', 'tight');
axAll = gobjects(2, 1);
CapsizeRetune = cell(2, 1);
comparisonsAll = cell(2, 1);

for iCohort = 1:numel(datasets)
	stageColors = stageColorsByCohort{iCohort};
	ax = nexttile(layout, iCohort);
	[comparisonsAll{iCohort}, CapsizeRetune{iCohort}, Optional] = TransferLearning.PlotDivergenceBarsByLayer(ax, plotData{iCohort}, stageColors, stageLabels, layerLabels);
	Optional.Legend.Title.String = cohortLabels(iCohort);
	Optional.Legend.Title.FontWeight = 'normal';

	if iCohort == 1
		xticklabels(ax, {});
	end
	axAll(iCohort) = ax;
end

ylabel(layout, 'Divergence');
TransferLearning.ApplyStandardExportStyle(f, 2);
MATLAB.Graphics.UnifyAxesLims(axAll, @xlim, @ylim);
drawnow;
for iCohort = 1:numel(comparisonsAll)
	comparisons = comparisonsAll{iCohort};
	MATLAB.Graphics.PLineRetune(comparisons.PLine, comparisons.PText);
	CapsizeRetune{iCohort}();
end
MATLAB.Graphics.UnifyAxesLims(axAll, @ylim);

if exist('SkipFigurePrint','var') && SkipFigurePrint
	return;
end
svgPath = TransferLearning.StandardFigureSvgPath(['English_', TransferLearning.FigureId(mfilename), '_DivergenceByLayer_TransferFinal_12hVs7d.svg']);
print(f, svgPath, '-dsvg');
fprintf('Wrote: %s\n', svgPath);

%% ================= local functions =================
function rows = iSessionDivergenceByLayer(DS, stimName, phases, idxT)
Query = table(phases(:), repmat(stimName, numel(phases), 1), VariableNames={'Phase','Stimulus'});
Signals = DS.QueryNTS(Query, UniExp.Flags.ZScore, 1:24, ExtraColumns=["Mouse","DateTime","ZLayer"]);
StageRows = cell(numel(phases), 1);
for Stage = 1:numel(phases)
	StageRows{Stage} = iStageDivergence(Signals{Stage}, phases(Stage), idxT);
end
rows = vertcat(StageRows{:});
end

function rows = iStageDivergence(Signals, Stage, idxT)
[Groups, Mouse] = findgroups(string(Signals.Mouse));
Phase = repmat(Stage, numel(Mouse), 1);
DivL23 = nan(numel(Mouse), 1);
DivL5 = nan(numel(Mouse), 1);
for iSession = 1:numel(Mouse)
	nts = Signals(Groups == iSession, :);
	assert(isscalar(unique(nts.DateTime)), [TransferLearning.FigureId(mfilename), ':MultipleSessions'], '%s 在 %s 阶段存在多个光水会话。', Mouse(iSession), Stage);
	trialUIDs = unique(uint64(nts.TrialUID), 'stable');
	if numel(trialUIDs) < 2, continue; end
	[CTT, layers] = iBuildCtt(nts, trialUIDs);
	if isempty(CTT), continue; end
	X = CTT(:, :, idxT);
	mask23 = layers == "MOp2/3";
	mask5 = layers == "MOp5";
	if sum(mask23) >= 3
		DivL23(iSession) = iDivFromX(X(mask23, :));
	end
	if sum(mask5) >= 3
		DivL5(iSession) = iDivFromX(X(mask5, :));
	end
end
rows = table(Mouse, Phase, DivL23, DivL5);
end

function [CTT, layers] = iBuildCtt(nts, trialUIDs)
[allCells, FirstRows] = unique(uint64(nts.CellUID));
traces = cell(numel(allCells), 1);
Keep = false(numel(allCells), 1);
nKeep = 0;
for iCell = 1:numel(allCells)
	cid = allCells(iCell);
	rowsCell = uint64(nts.CellUID) == cid;
	uid = uint64(nts.TrialUID(rowsCell));
	sig = double(nts.TrialSignal(rowsCell, :));
	[tf, loc] = ismember(trialUIDs, uid);
	if ~all(tf), continue; end
	so = sig(loc, :);
	if any(~isfinite(so), 'all'), continue; end
	nKeep = nKeep + 1;
	traces{nKeep} = so;
	Keep(iCell) = true;
end
if nKeep < 3
	CTT = [];
	layers = strings(0, 1);
	return;
end
traces = traces(1:nKeep);
layers = string(nts.ZLayer(FirstRows(Keep)));
nTrial = numel(trialUIDs);
nTime = size(traces{1}, 2);
CTT = nan(nKeep, nTrial, nTime);
for iCell = 1:nKeep
	CTT(iCell, :, :) = reshape(traces{iCell}, 1, nTrial, nTime);
end
end

function div = iDivFromX(X)
totalSignal = sum(mean(X, 2).^2);
totalNoise = sum(var(X, [], 2));
if totalSignal > 0
	div = sqrt(totalNoise / totalSignal);
else
	div = NaN;
end
end

function idx = iFindTimeIndex(targetSec)
xsSec = seconds(TransferLearning.Xs);
[~, idx] = min(abs(xsSec(:) - targetSec));
end

function s = iSEM(x)
x = double(x(:));
x = x(isfinite(x));
if isempty(x)
	s = NaN;
else
	s = std(x) / sqrt(numel(x));
end
end
