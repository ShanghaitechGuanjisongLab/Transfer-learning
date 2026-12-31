% 英文图3C：Transfer光水散度与重激活率的相关性（全细胞单tile）。

outDirUNC = fullfile('\\Data-Server-2\个人数据\张天夫', char(datetime('now', 'Format', 'yyyyMM')));

ALB = TransferLearning.AudioLightBaseline();
R = iBuildTransferReactivationTable(ALB);
if isempty(R)
	error([TransferLearning.FigureId(mfilename), ':EmptyReuse'], 'No valid mice for reactivation summary.');
end

xs = TransferLearning.Xs;
if isduration(xs)
	xsSec = seconds(xs);
else
	xsSec = double(xs);
end
[idx1s, ok1s] = iFindTimeIndex(xsSec, 1, 0.25);
if ~ok1s
	error([TransferLearning.FigureId(mfilename), ':TimeIndexMissing'], '找不到 cue 后 1 s 的采样点。');
end

Div = iBuildTransferDivergenceTable(ALB, string(R.Mouse), R.DateTimeTransfer, idx1s);
M = outerjoin(R(:, {'Mouse','DateTimeTransfer','Reactivation'}), Div, 'Keys', 'Mouse', 'MergeKeys', true, 'Type', 'left');

CohortColor = TransferLearning.Color12h / 255;
%% 

f = figure('Color', 'w', 'Name', ['English ', TransferLearning.FigureId(mfilename), ' transfer divergence vs reactivation']);
f.Units = 'centimeters';

f.Position(3:4) = [4,3.5];
Stats = table("All", nan, nan, nan, 'VariableNames', {'Panel','Rho','PValue','N'});

x = double(M.Divergence);
y = double(M.Reactivation);
use = isfinite(x) & isfinite(y);

pointHandle = scatter(x(use), y(use), [], CohortColor, Marker='.');
hold on;
if nnz(use) >= 2 && std(x(use)) > 0
	pFit = polyfit(x(use), y(use), 1);
	xFit = [min(x(use)), max(x(use))];
	yFit = polyval(pFit, xFit);
	plot(xFit, yFit, '-', 'Color', [0.4 0.4 0.4]);
end
if std(x(use)) > 0 && std(y(use)) > 0
	[rho, p] = corr(x(use), y(use), 'Type', 'Spearman');
else
	rho = NaN;
	p = NaN;
end

ax = gca;
xlabel(ax, 'Divergence');
ylabel(ax, 'Reactivation');
box(ax, 'off');
iText(ax, 1, 1, {sprintf('R = %.2f', rho), iPLabel(p)}, 'Units', 'normalized', 'HorizontalAlignment', 'right', 'VerticalAlignment', 'top');

Stats.Rho(1) = rho;
Stats.PValue(1) = p;
Stats.N(1) = nnz(use);
fprintf('R = %.4f, p = %.4g (n = %d)\n', rho, p, nnz(use));

svgPath = ['English_', TransferLearning.FigureId(mfilename('fullpath')), '_TransferDivergenceVsReactivation.svg'];
title(ax, 'Transfer💡');
TransferLearning.ApplyStandardExportStyle(f, 1);
svgPath = TransferLearning.StandardFigureSvgPath(svgPath);
print(f, svgPath, '-dsvg');

function R = iBuildTransferReactivationTable(DS)
xs = TransferLearning.Xs;
if isduration(xs)
	xsSec = seconds(xs);
else
	xsSec = double(xs);
end
baseMask = (xsSec >= -3) & (xsSec < 0);
[idx1s, ok1s] = iFindTimeIndex(xsSec, 1, 0.25);
if ~ok1s
	error([TransferLearning.FigureId(mfilename), ':No1s'], 'Cannot find sample close to 1 s.');
end

TLearn = DS.TableQuery(["Mouse","DateTime"], Phase="Learned", Stimulus="AudioWater", Design="AudioWater");
TTran = DS.TableQuery(["Mouse","DateTime","Behavior"], Phase="Transfer", Stimulus="LightWater", Design="LightWater");
if isempty(TLearn) || isempty(TTran)
	R = iEmptyReactivationResult();
	return;
end

TLearn.Mouse = string(TLearn.Mouse);
TLearn.DateTime = iNormalizeDateTime(TLearn.DateTime);
TTran.Mouse = string(TTran.Mouse);
TTran.DateTime = iNormalizeDateTime(TTran.DateTime);

dtLearnT = groupsummary(TLearn, "Mouse", "max", "DateTime");
dtLearnT.Properties.VariableNames{end} = 'DateTimeLearned';
dtTranT = groupsummary(TTran(:, ["Mouse","DateTime"]), "Mouse", "min", "DateTime");
dtTranT.Properties.VariableNames{end} = 'DateTimeTransfer';

Sess = innerjoin(dtLearnT(:, ["Mouse","DateTimeLearned"]), dtTranT(:, ["Mouse","DateTimeTransfer"]), 'Keys', 'Mouse');
if isempty(Sess)
	R = iEmptyReactivationResult();
	return;
end

rows = repmat(iEmptyReactivationResult(), 0, 1);
for iRow = 1:height(Sess)
	mouseName = string(Sess.Mouse(iRow));
	dtLearned = Sess.DateTimeLearned(iRow);
	dtTransfer = Sess.DateTimeTransfer(iRow);

	GLearn = DS.QueryNTATS(struct('Mouse', mouseName, 'DateTime', dtLearned, ...
		'Phase', 'Learned', 'Stimulus', 'AudioWater', 'Design', 'AudioWater'), ...
		UniExp.Flags.ZScore, 1:24, UniExp.Flags.Median);
	GTran = DS.QueryNTATS(struct('Mouse', mouseName, 'DateTime', dtTransfer, ...
		'Phase', 'Transfer', 'Stimulus', 'LightWater', 'Design', 'LightWater'), ...
		UniExp.Flags.ZScore, 1:24, UniExp.Flags.Median);

	[XLearn, cellLearn] = iExtractNtats2D(GLearn);
	[XTran, cellTran] = iExtractNtats2D(GTran);
	if isempty(XLearn) || isempty(XTran)
		continue;
	end

	[commonCells, idxL, idxT] = intersect(cellLearn, cellTran, 'stable');
	if isempty(commonCells)
		continue;
	end

	XLearn = XLearn(idxL, :);
	XTran = XTran(idxT, :);
	learnedActive = iIsActiveAt1s(XLearn, baseMask, idx1s, 3);
	transferActive = iIsActiveAt1s(XTran, baseMask, idx1s, 3);
	[nLearnedActive, reactivation] = iConditionalProb(learnedActive, transferActive);

	beh = double(TTran.Behavior(TTran.Mouse == mouseName & TTran.DateTime == dtTransfer));
	transferHitRate = mean(beh, 'omitnan');
	rows = [rows; table(mouseName, dtLearned, dtTransfer, transferHitRate, nLearnedActive, reactivation, "AudioLightBaseline", ...
		'VariableNames', iEmptyReactivationResult().Properties.VariableNames)]; %#ok<AGROW>
	end

	R = rows;
end

function T = iEmptyReactivationResult()
T = table(strings(0, 1), NaT(0, 1), NaT(0, 1), nan(0, 1), nan(0, 1), nan(0, 1), strings(0, 1), ...
	'VariableNames', {'Mouse','DateTimeLearned','DateTimeTransfer','TransferHitRate','NLearnedActive','Reactivation','Source'});
end

function Div = iBuildTransferDivergenceTable(DS, mice, dateTimes, idx1s)
Div = table(strings(0, 1), nan(0, 1), 'VariableNames', {'Mouse','Divergence'});
for i = 1:numel(mice)
	m = string(mice(i));
	dt = iNormalizeDateTime(dateTimes(i));
	T = DS.TableQuery(["TrialUID","TrialIndex","Mouse","DateTime","Stimulus","Phase"], Mouse=m, DateTime=dt, Stimulus="LightWater", Phase="Transfer");
	if isempty(T)
		continue;
	end
	T = sortrows(T, 'TrialIndex');
	trialUIDs = unique(uint64(T.TrialUID), 'stable');
	if numel(trialUIDs) < 2
		continue;
	end
	nts = DS.QueryNTS(struct('Stimulus', "LightWater", 'Mouse', m, 'DateTime', dt), UniExp.Flags.ZScore, 1:24);
	if iscell(nts)
		nts = nts{1};
	end
	if isempty(nts)
		continue;
	end
	[ctt, ~] = iBuildCTT(nts, trialUIDs);
	if isempty(ctt) || size(ctt, 2) < 2
		continue;
	end
	xAt1 = ctt(:, :, idx1s);
	divValue = iAllCellDivergence(xAt1);
	Div = [Div; table(m, divValue, 'VariableNames', Div.Properties.VariableNames)]; %#ok<AGROW>
	end
end

function div = iAllCellDivergence(xAt1)
totalSignal = sum(mean(xAt1, 2).^2);
totalNoise = sum(var(xAt1, [], 2));
if totalSignal > 0
	div = sqrt(totalNoise / totalSignal);
else
	div = NaN;
end
end

function [ctt, cellUIDs] = iBuildCTT(nts, trialUIDs)
ctt = [];
cellUIDs = uint64([]);
keepTrial = ismember(uint64(nts.TrialUID), trialUIDs);
nts = nts(keepTrial, :);
if isempty(nts)
	return;
end
trialUIDs = trialUIDs(ismember(trialUIDs, unique(uint64(nts.TrialUID), 'stable')));
if numel(trialUIDs) < 2
	return;
end
allCells = unique(uint64(nts.CellUID), 'stable');
traceCell = cell(numel(allCells), 1);
keepUID = zeros(numel(allCells), 1, 'uint64');
nKeep = 0;
for iC = 1:numel(allCells)
	cid = allCells(iC);
	rows = uint64(nts.CellUID) == cid;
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
	keepUID(nKeep) = cid;
end
if nKeep < 1
	return;
end
traceCell = traceCell(1:nKeep);
keepUID = keepUID(1:nKeep);
nTrial = size(traceCell{1}, 1);
nTime = size(traceCell{1}, 2);
ctt = nan(nKeep, nTrial, nTime);
for iC = 1:nKeep
	ctt(iC, :, :) = traceCell{iC};
end
cellUIDs = keepUID;
end

function [X, cellUID] = iExtractNtats2D(G)
cellUID = uint64([]);
X = [];
if isempty(G)
	return;
end
nt = G.NTATS;
cellUID = uint64(G.CellUID);
if isa(nt, 'MATLAB.DataTypes.NDTable')
	X = nt.Data;
else
	X = nt;
end
X = double(X);
if ndims(X) == 3
	X = squeeze(X(:, :, 1));
end
end

function active = iIsActiveAt1s(X, baseMask, idx1s, kSigma)
baseMu = mean(X(:, baseMask), 2, 'omitnan');
baseSd = std(X(:, baseMask), 0, 2, 'omitnan');
v1 = X(:, idx1s);
active = isfinite(v1) & isfinite(baseMu) & isfinite(baseSd) & (v1 > (baseMu + kSigma .* baseSd));
end

function [nLearned, prob] = iConditionalProb(learnedActive, transferActive)
use = learnedActive;
	nLearned = nnz(use);
	if nLearned < 1
		prob = NaN;
	else
		prob = mean(double(transferActive(use)), 'omitnan');
	end
end

function [idx, ok] = iFindTimeIndex(xsSec, targetSec, tolSec)
[d, idx] = min(abs(xsSec(:) - targetSec));
ok = isfinite(d) && (d <= tolSec);
end

function dt = iNormalizeDateTime(dt)
dt = datetime(dt);
if ~isempty(dt.TimeZone)
	dt.TimeZone = '';
end
end

function txt = iPLabel(p)
txt = TransferLearning.Style.FormatPValueText(p);
end

function h = iText(varargin)
h = text(varargin{:});
end

