function Result = ComputeDivergenceWithoutLearnedActive(options)
%COMPUTEDIVERGENCEWITHOUTLEARNEDACTIVE 比较12 h Transfer剔除Learned活跃细胞前后的逐鼠相对散度。
% 活跃判定沿用中文Fig45E：每细胞Learned跨trial均值响应在cue+1 s超过基线均值+3SD。
% Transfer与Learned均使用基线标准化的响应，保留完整trial的细胞；剔除只发生在Transfer光水侧。
arguments
	options.RandomDraws (1, 1) double {mustBeInteger, mustBeNonnegative, mustBeFinite} = 0
end

DS = TransferLearning.ImagingData(TransferLearning.AudioLightBaseline());
Xs = seconds(TransferLearning.Xs);
[~, IndexOne] = min(abs(Xs - 1));
BaseMask = Xs >= -3 & Xs < 0;
Layers = ["MOp2/3"; "MOp5"];
Conditions = table(["Transfer"; "Learned"], ["LightWater"; "AudioWater"], VariableNames={'Phase','Stimulus'});
Signals = DS.QueryNTS(Conditions, UniExp.Flags.ZScore, 1:24, ExtraColumns=["Mouse","DateTime","TrialIndex","ZLayer"]);
[TransferGroups, TransferMice] = findgroups(string(Signals{1}.Mouse));
[LearnedGroups, LearnedMice] = findgroups(string(Signals{2}.Mouse));
[Mice, TransferIndex, LearnedIndex] = intersect(TransferMice, LearnedMice);
assert(~isempty(Mice), '两个阶段没有共同的成像鼠。');
Rows = table();
if options.RandomDraws > 0
	RandomStream = RandStream('mt19937ar', 'Seed', 0);
	RandomDivergence = zeros(0, options.RandomDraws);
end
for MouseIndex = 1:numel(Mice)
	Mouse = Mice(MouseIndex);
	[NtsTransfer, TransferTrials, TransferDate] = SelectSession(Signals{1}, TransferGroups == TransferIndex(MouseIndex), @min);
	[NtsLearned, LearnedTrials, LearnedDate] = SelectSession(Signals{2}, LearnedGroups == LearnedIndex(MouseIndex), @max);
	[CttTransfer, UidTransfer] = iBuildCtt(NtsTransfer, TransferTrials);
	[CttLearned, UidLearned] = iBuildCtt(NtsLearned, LearnedTrials);
	if isempty(CttTransfer) || isempty(CttLearned)
		continue;
	end
	LearnedMean = reshape(mean(CttLearned, 2, 'omitnan'), size(CttLearned, 1), []);
	BaseMu = mean(LearnedMean(:, BaseMask), 2, 'omitnan');
	BaseSd = std(LearnedMean(:, BaseMask), 0, 2, 'omitnan');
	LearnedActive = isfinite(LearnedMean(:, IndexOne)) & isfinite(BaseMu) & isfinite(BaseSd) & (LearnedMean(:, IndexOne) > BaseMu + 3*BaseSd);
	ActiveUIDs = UidLearned(LearnedActive);
	[~, LayerIndices] = ismember(UidTransfer, uint64(NtsTransfer.CellUID));
	TransferLayers = string(NtsTransfer.ZLayer(LayerIndices));
	IsActive = ismember(UidTransfer, ActiveUIDs);
	AtOne = CttTransfer(:, :, IndexOne);
	for LayerIndex = 1:numel(Layers)
		Layer = Layers(LayerIndex);
		InLayer = TransferLayers == Layer;
		NAll = nnz(InLayer);
		NActive = nnz(InLayer & IsActive);
		NRemoved = nnz(InLayer & ~IsActive);
		if NActive == 0 || NRemoved == 0
			continue;
		end
		[DivFull, NoiseFull, SignalFull] = iRelativeDivergence(AtOne(InLayer, :));
		[DivRemoved, NoiseRemoved, SignalRemoved] = iRelativeDivergence(AtOne(InLayer & ~IsActive, :));
		[DivActive, NoiseActive, SignalActive] = iRelativeDivergence(AtOne(InLayer & IsActive, :));
		NewRow = table(Mouse, TransferDate, LearnedDate, Layer, DivFull, DivRemoved, DivActive, NAll, NActive, NRemoved, NoiseFull, SignalFull, NoiseRemoved, SignalRemoved, NoiseActive, SignalActive, VariableNames=["Mouse", "DateTimeTransfer", "DateTimeLearned", "Layer", "DivFull", "DivRemoved", "DivActive", "NAll", "NActive", "NRemoved", "NoiseFull", "SignalFull", "NoiseRemoved", "SignalRemoved", "NoiseActive", "SignalActive"]);
		Rows = [Rows; NewRow]; %#ok<AGROW>
		if options.RandomDraws > 0
			RandomDivergence(end+1, :) = iRandomRemovalDivergence(AtOne(InLayer, :), NActive, options.RandomDraws, RandomStream); %#ok<AGROW>
		end
	end
end
Stats = table();
for LayerIndex = 1:numel(Layers)+1
	if LayerIndex <= numel(Layers)
		Layer = Layers(LayerIndex);
		R = Rows(Rows.Layer == Layer, :);
	else
		Layer = "All";
		R = table();
		for MouseIndex = 1:numel(Mice)
			MouseRows = Rows(Rows.Mouse == Mice(MouseIndex), :);
			if height(MouseRows) ~= numel(Layers)
				continue;
			end
			CombinedRow = MouseRows(1, :);
			CombinedRow.Layer = Layer;
			PowerVariables = ["NoiseFull", "SignalFull", "NoiseRemoved", "SignalRemoved", "NoiseActive", "SignalActive"];
			CombinedRow{:, PowerVariables} = sum(MouseRows{:, PowerVariables}, 1);
			CombinedRow.NAll = sum(MouseRows.NAll);
			CombinedRow.NActive = sum(MouseRows.NActive);
			CombinedRow.NRemoved = sum(MouseRows.NRemoved);
			CombinedRow.DivFull = sqrt(CombinedRow.NoiseFull / CombinedRow.SignalFull);
			CombinedRow.DivRemoved = sqrt(CombinedRow.NoiseRemoved / CombinedRow.SignalRemoved);
			CombinedRow.DivActive = sqrt(CombinedRow.NoiseActive / CombinedRow.SignalActive);
			R = [R; CombinedRow]; %#ok<AGROW>
		end
	end
	Valid = isfinite(R.DivFull) & isfinite(R.DivRemoved) & isfinite(R.DivActive);
	R = R(Valid, :);
	PValue = signrank(R.DivFull, R.DivRemoved);
	PActiveRemoved = signrank(R.DivActive, R.DivRemoved);
	MeanReduction = mean((R.DivFull - R.DivRemoved) ./ R.DivFull);
	NewStat = table(Layer, height(R), PValue, PActiveRemoved, mean(R.DivFull), mean(R.DivRemoved), mean(R.DivActive), MeanReduction, median((R.DivFull - R.DivRemoved) ./ R.DivFull), nnz(R.DivRemoved < R.DivFull), nnz(R.DivRemoved > R.DivFull), nnz(R.DivRemoved == R.DivFull), sum(R.NActive), sum(R.NRemoved), sum(R.NoiseFull)/sum(R.SignalFull), sum(R.NoiseRemoved)/sum(R.SignalRemoved), sum(R.NoiseActive)/sum(R.SignalActive), VariableNames=["Layer", "NMouse", "PValueSignrank", "PActiveVsRemovedSignrank", "MeanFull", "MeanRemoved", "MeanActive", "MeanRelativeReduction", "MedianRelativeReduction", "NDecrease", "NIncrease", "NSame", "NActiveTotal", "NRemovedTotal", "PooledD2Full", "PooledD2Removed", "PooledD2Active"]);
	Stats = [Stats; NewStat]; %#ok<AGROW>
end
Result = struct('Rows', Rows, 'Stats', Stats, 'Dataset', "AudioLightBaseline", 'Selection', "earliest Transfer LightWater and latest Learned AudioWater", 'ActiveThreshold', "mean trial response at cue+1 s > baseline mean+3SD", 'IndexOne', IndexOne);
if options.RandomDraws > 0
	Result.RandomDivergence = RandomDivergence;
end
assignin('base', 'TransferDivergenceActiveRemoval', Result);
disp(Stats);
end

function [Nts, TrialUIDs, SessionDate] = SelectSession(Signals, MouseRows, SelectDate)
SessionDate = SelectDate(Signals.DateTime(MouseRows));
Nts = Signals(MouseRows & Signals.DateTime == SessionDate, :);
SessionDate = iNormalizeDateTime(SessionDate);
[TrialUIDs, FirstRows] = unique(uint64(Nts.TrialUID), 'stable');
[~, Order] = sort(Nts.TrialIndex(FirstRows));
TrialUIDs = TrialUIDs(Order);
end

function [Ctt, CellUIDs] = iBuildCtt(Nts, TrialUIDs)
Ctt = [];
CellUIDs = uint64([]);
if numel(TrialUIDs) < 2
	return;
end
AllCells = unique(uint64(Nts.CellUID), 'stable');
TraceCell = cell(numel(AllCells), 1);
KeepUID = zeros(numel(AllCells), 1, 'uint64');
NKeep = 0;
for CellIndex = 1:numel(AllCells)
	CellID = AllCells(CellIndex);
	Rows = uint64(Nts.CellUID) == CellID;
	UIDs = uint64(Nts.TrialUID(Rows));
	Signals = double(Nts.TrialSignal(Rows, :));
	[Found, Locations] = ismember(TrialUIDs, UIDs);
	if ~all(Found)
		continue;
	end
	Ordered = Signals(Locations, :);
	if any(~isfinite(Ordered), 'all')
		continue;
	end
	NKeep = NKeep + 1;
	TraceCell{NKeep} = Ordered;
	KeepUID(NKeep) = CellID;
end
if NKeep < 1
	return;
end
TraceCell = TraceCell(1:NKeep);
KeepUID = KeepUID(1:NKeep);
Ctt = nan(NKeep, numel(TrialUIDs), size(TraceCell{1}, 2));
for CellIndex = 1:NKeep
	Ctt(CellIndex, :, :) = reshape(TraceCell{CellIndex}, 1, numel(TrialUIDs), size(TraceCell{1}, 2));
end
CellUIDs = KeepUID;
end

function [Div, NoisePower, SignalPower] = iRelativeDivergence(X)
SignalPower = sum(mean(X, 2, 'omitnan').^2, 'omitnan');
NoisePower = sum(var(X, 0, 2, 'omitnan'), 'omitnan');
if size(X, 2) < 2 || SignalPower <= 0 || ~isfinite(SignalPower) || ~isfinite(NoisePower)
	Div = NaN;
else
	Div = sqrt(NoisePower / SignalPower);
end
end

function Values = iRandomRemovalDivergence(Responses, RemovalCount, DrawCount, Stream)
CellCount = size(Responses, 1);
CellNoise = var(Responses, 0, 2, 'omitnan');
CellSignal = mean(Responses, 2, 'omitnan').^2;
Values = nan(1, DrawCount);
for DrawIndex = 1:DrawCount
	Keep = true(CellCount, 1);
	Keep(randperm(Stream, CellCount, RemovalCount)) = false;
	SignalPower = sum(CellSignal(Keep));
	NoisePower = sum(CellNoise(Keep));
	if SignalPower > 0 && isfinite(SignalPower) && isfinite(NoisePower)
		Values(DrawIndex) = sqrt(NoisePower / SignalPower);
	end
end
end

function DateTimeValue = iNormalizeDateTime(DateTimeValue)
DateTimeValue = datetime(DateTimeValue);
if ~isempty(DateTimeValue.TimeZone)
	DateTimeValue.TimeZone = '';
end
end
