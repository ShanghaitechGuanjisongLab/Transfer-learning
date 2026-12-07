% Fig3E数据依赖：ALB光水迁移全程的逐block散度、Spearman相关与普通线性回归。
% 散度使用 QueryNTS ZScore(1:24) 标准化后的 cue+1 s 响应。

if ~exist('TransferLearning', 'class') || ~exist('UniExp.DataSet', 'class')
	thisDir = fileparts(mfilename('fullpath'));
	prjFile = fullfile(thisDir, '..', 'Transferlearning.prj');
	if exist(prjFile, 'file')
		matlab.project.loadProject(prjFile);
	end
end

ALB = TransferLearning.AudioLightBaseline();
xsSec = seconds(TransferLearning.Xs);
[idx1s, ok1s] = iFindTimeIndex(xsSec, 1, 0.25);
if ~ok1s
	error('BlockDivergence:TimeIndexMissing', '找不到 cue 后 1 s 的采样点。');
end

Sess = iLearningSessions(ALB, 'ALB');
if isempty(Sess)
	error('BlockDivergence:NoSessions', '未找到 ALB 光水迁移训练 block。');
end

ResultAll = iBlockDivergenceTable(Sess, ALB, idx1s);
ResultAll = sortrows(ResultAll, {'Mouse','DateTime'});
ResultAll.Properties.VariableNames{'Divergence'} = 'DivergenceAll';
ResultAll.Properties.VariableNames{'DivergenceL23'} = 'DivergenceMOp23';
ResultAll.Properties.VariableNames{'DivergenceL5'} = 'DivergenceMOp5';

measureNames = ["DivergenceAll","DivergenceMOp23","DivergenceMOp5"];
measureLabels = ["All cells","MOp2/3","MOp5"];
Stats = table();
ModelStats = struct();
for iM = 1:numel(measureNames)
	[StatRow, Model] = iTestAssociation(ResultAll, measureNames(iM), measureLabels(iM));
	Stats = [Stats; StatRow]; %#ok<AGROW>
	ModelStats.(measureNames(iM)) = Model;
end

fprintf('\n=== ALB 光水迁移 block 覆盖 ===\n');
fprintf('Behavior blocks: %d; mice: %d; blocks with valid all-cell divergence: %d\n', ...
	height(ResultAll), numel(unique(ResultAll.Mouse)), nnz(isfinite(ResultAll.DivergenceAll)));
for status = unique(ResultAll.Status)'
	R = ResultAll(ResultAll.Status == status, :);
	fprintf('Status %-18s: %d blocks\n', status, height(R));
end
fprintf('\nExcluded/no-divergence blocks:\n');
disp(ResultAll(ResultAll.Status ~= "OK", {'Mouse','Source','DateTime','Block','Performance','Status'}));
fprintf('\n=== 光水迁移：block 散度与命中率 ===\n');
disp(Stats);

Stats.Properties.UserData = "ALBLightWaterTransferOLSBlockSpearman";
cachePath = TransferLearning.CachePath('Fig3E_LightWater_BlockDivergenceData_Results.mat');
save(cachePath, 'ResultAll', 'Stats', 'ModelStats');
fprintf('Wrote: %s\n', cachePath);
assignin('base', 'LightWaterBlockDivergence', ResultAll);
assignin('base', 'LightWaterBlockDivergenceStats', Stats);
assignin('base', 'LightWaterBlockDivergenceModels', ModelStats);

function S = iLearningSessions(DS, sourceName)
T = DS.TableQuery(["Mouse","DateTime","Stimulus","Phase","Behavior"]);
if isempty(T)
	S = table();
	return;
end
T.Mouse = string(T.Mouse);
T.DateTime = iNormalizeDateTime(T.DateTime);
T.Stimulus = string(T.Stimulus);
T.Phase = string(T.Phase);
T = T(T.Stimulus == "LightWater", :);
[G, mouseList, dtList] = findgroups(T.Mouse, T.DateTime);
performance = splitapply(@(x) mean(double(x), 'omitnan'), T.Behavior, G);
nBehavior = splitapply(@(x) nnz(isfinite(double(x))), T.Behavior, G);
phase = splitapply(@iModalPhase, T.Phase, G);
S = table(mouseList, dtList, performance, nBehavior, phase, ...
	'VariableNames', {'Mouse','DateTime','Performance','NBehaviorTrials','Phase'});
S = sortrows(S, {'Mouse','DateTime'});
keep = false(height(S), 1);
for mouse = unique(S.Mouse)'
	idx = find(S.Mouse == mouse);
	ph = S.Phase(idx);
	FirstTransfer = find(ph == "Transfer", 1, 'first');
	if isempty(FirstTransfer)
		continue;
	end
	FirstFinal = find(ph == "Final" & (1:numel(ph))' >= FirstTransfer, 1, 'first');
	if isempty(FirstFinal)
		FirstFinal = numel(ph);
	end
	keep(idx(FirstTransfer:FirstFinal)) = true;
end
S = S(keep, :);
S = iExcludeAudioWaterSessions(S, DS);
S.Source = repmat(string(sourceName), height(S), 1);
S = sortrows(S, {'Mouse','DateTime'});
S.Block = zeros(height(S), 1);
for mouse = unique(S.Mouse)'
	idx = find(S.Mouse == mouse);
	S.Block(idx) = (1:numel(idx))';
end
end

function S = iExcludeAudioWaterSessions(S, DS)
Q = DS.TableQuery(["Mouse","DateTime","Stimulus"]);
Q.Mouse = string(Q.Mouse);
Q.DateTime = iNormalizeDateTime(Q.DateTime);
Q.Stimulus = string(Q.Stimulus);
Q = Q(Q.Stimulus == "AudioWater", {'Mouse','DateTime'});
if isempty(Q)
	return;
end
Q = unique(Q, 'rows');
keep = true(height(S), 1);
for i = 1:height(Q)
	keep = keep & ~(S.Mouse == Q.Mouse(i) & S.DateTime == Q.DateTime(i));
end
S = S(keep, :);
end

function R = iBlockDivergenceTable(S, DS, idx1s)
R = table();
CellTbl = DS.Cells(:, {'Mouse','CellUID','ZLayer'});
CellTbl.Mouse = string(CellTbl.Mouse);
CellTbl.CellUID = uint64(CellTbl.CellUID);
CellTbl.ZLayer = string(CellTbl.ZLayer);
for i = 1:height(S)
	row = S(i, :);
	row.Divergence = NaN;
	row.DivergenceL23 = NaN;
	row.DivergenceL5 = NaN;
	row.NTrialsImaging = 0;
	row.NCells = 0;
	row.NCellsMOp23 = 0;
	row.NCellsMOp5 = 0;
	row.Status = "NoNTS";
	ntsCell = DS.QueryNTS(struct('Stimulus', "LightWater", 'Mouse', row.Mouse, ...
		'DateTime', row.DateTime), UniExp.Flags.ZScore, 1:24);
	if iscell(ntsCell)
		nts = ntsCell{1};
	else
		nts = ntsCell;
	end
	if isempty(nts)
		R = [R; row]; %#ok<AGROW>
		continue;
	end
	[ctt, cellUIDs, status] = iBuildCTT(nts);
	row.Status = status;
	if isempty(ctt)
		R = [R; row]; %#ok<AGROW>
		continue;
	end
	row.NTrialsImaging = size(ctt, 2);
	row.NCells = size(ctt, 1);
	cellMeta = CellTbl(CellTbl.Mouse == row.Mouse, :);
	[tf, loc] = ismember(cellUIDs, cellMeta.CellUID);
	layers = strings(numel(cellUIDs), 1);
	layers(tf) = cellMeta.ZLayer(loc(tf));
	X = ctt(:, :, idx1s);
	[row.Divergence, statusAll] = iDivergence(X);
	row.NCellsMOp23 = nnz(layers == "MOp2/3");
	row.NCellsMOp5 = nnz(layers == "MOp5");
	[row.DivergenceL23, status23] = iDivergence(X(layers == "MOp2/3", :));
	[row.DivergenceL5, status5] = iDivergence(X(layers == "MOp5", :));
	row.Status = iCombineStatus(statusAll, status23, status5);
	R = [R; row]; %#ok<AGROW>
end
end

function [ctt, cellUIDs, status] = iBuildCTT(nts)
ctt = [];
cellUIDs = uint64([]);
trialUIDs = unique(uint64(nts.TrialUID), 'stable');
if numel(trialUIDs) < 2
	status = "TooFewTrials";
	return;
end
allCells = unique(uint64(nts.CellUID), 'stable');
traceCell = cell(numel(allCells), 1);
keepUID = zeros(numel(allCells), 1, 'uint64');
nKeep = 0;
for iC = 1:numel(allCells)
	rows = uint64(nts.CellUID) == allCells(iC);
	uid = uint64(nts.TrialUID(rows));
	sig = double(nts.TrialSignal(rows, :));
	[tf, loc] = ismember(trialUIDs, uid);
	if ~all(tf)
		continue;
	end
	ordered = sig(loc, :);
	if any(~isfinite(ordered), 'all')
		continue;
	end
	nKeep = nKeep + 1;
	traceCell{nKeep} = ordered;
	keepUID(nKeep) = allCells(iC);
end
if nKeep < 3
	status = "TooFewCells";
	return;
end
traceCell = traceCell(1:nKeep);
cellUIDs = keepUID(1:nKeep);
nTrial = size(traceCell{1}, 1);
nTime = size(traceCell{1}, 2);
ctt = nan(nKeep, nTrial, nTime);
for iC = 1:nKeep
	ctt(iC, :, :) = traceCell{iC};
end
status = "OK";
end

function [value, status] = iDivergence(X)
value = NaN;
if size(X, 1) < 3 || size(X, 2) < 2
	status = "TooFewCells";
	return;
end
totalSignal = sum(mean(X, 2).^2, 'omitnan');
totalNoise = sum(var(X, [], 2), 'omitnan');
if ~(isfinite(totalSignal) && totalSignal > 0 && isfinite(totalNoise))
	status = "ZeroMeanSignal";
	return;
end
value = sqrt(totalNoise / totalSignal);
status = "OK";
end

function status = iCombineStatus(statusAll, status23, status5)
if statusAll == "OK"
	status = "OK";
elseif status23 == "OK" || status5 == "OK"
	status = "LayerOnly";
else
	status = statusAll;
end
end

function [Stats, Model] = iTestAssociation(T, measure, label)
use = isfinite(T.(measure)) & isfinite(T.Performance) & T.(measure) > 0;
T = T(use, :);
[SpearmanRho, SpearmanP] = corr(T.Performance, T.(measure), Type='Spearman', Tail='both');
Model = fitlm(T, string(measure) + " ~ Performance");
SlopeIndex = strcmp(Model.CoefficientNames, 'Performance');
SlopeCI = coefCI(Model);
Stats = table(string(label), height(T), numel(unique(T.Mouse)), SpearmanRho, SpearmanP, ...
	Model.Coefficients.Estimate(SlopeIndex), ...
	SlopeCI(SlopeIndex, 1), SlopeCI(SlopeIndex, 2), Model.Coefficients.pValue(SlopeIndex), ...
	'VariableNames', {'Measure','NBlocks','NMiceModel','SpearmanRho','SpearmanP', ...
	'OLSSlope','OLSSlopeCI95Low','OLSSlopeCI95High','OLSP'});
end

function phase = iModalPhase(phases)
phases = phases(~ismissing(phases) & phases ~= "");
if isempty(phases)
	phase = "";
	return;
end
[u, ~, ic] = unique(phases);
counts = accumarray(ic, 1);
[~, idx] = max(counts);
phase = u(idx);
end

function dt = iNormalizeDateTime(dt)
dt = datetime(dt);
if ~isempty(dt.TimeZone)
	dt.TimeZone = '';
end
end

function [idx, ok] = iFindTimeIndex(xsSec, targetSec, tolSec)
[distance, idx] = min(abs(xsSec(:) - targetSec));
ok = isfinite(distance) && distance <= tolSec;
end
