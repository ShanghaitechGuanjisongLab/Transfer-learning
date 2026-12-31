function Result = CFosLickEventSummary()
%CFOSLICKEVENTSUMMARY Summarize last-block post-water licking in Transfer and cFos cohorts.

MouseSummary = table();
OutcomeAudit = table();
MissingLog = table();
TransferData = TransferLearning.AudioLightBaseline();
TransferBlocks = TransferData.Blocks;
TransferDates = iNormalizeDateTime(TransferBlocks.DateTime);
TransferDateMap = TransferData.DateTimes;
TransferDateMap.Mouse = string(TransferDateMap.Mouse);
TransferMapDates = iNormalizeDateTime(TransferDateMap.DateTime);
[TransferDateFound, TransferDateLocation] = ismember(TransferDates, TransferMapDates);
TransferBlockMouse = strings(height(TransferBlocks), 1);
TransferBlockMouse(TransferDateFound) = TransferDateMap.Mouse(TransferDateLocation(TransferDateFound));
TransferBlockDesign = string(TransferBlocks.Design);
TransferMice = unique(TransferBlockMouse(TransferBlockDesign == "LightWater"));
for Mouse = reshape(TransferMice, 1, [])
	CandidateBlocks = find(TransferBlockMouse == Mouse & TransferBlockDesign == "LightWater");
	LastDate = max(TransferDates(CandidateBlocks));
	SessionBlocks = CandidateBlocks(TransferDates(CandidateBlocks) == LastDate);
	PostWaterWithLick = [];
	for BlockIndex = reshape(SessionBlocks, 1, [])
		BlockUID = uint64(TransferBlocks.BlockUID(BlockIndex));
		Rows = find(uint64(TransferData.Trials.BlockUID) == BlockUID & string(TransferData.Trials.Stimulus) == "LightWater");
		Tags = TransferData.Trials.TrialTags(Rows);
		Keep = cellfun(@(Tag) istable(Tag) && ~isempty(Tag) && ismember('CD2', Tag.Properties.VariableNames), Tags);
		Tags = Tags(Keep);
		if isempty(Tags), continue; end
		Ranges = TransferData.Trials.SampleRange(Rows(Keep), :);
		CueSample = double(Ranges.Tag) - double(Ranges.Start) + 1;
		TagLengths = cellfun(@height, Tags);
		SeriesInterval = TransferDateMap.SeriesInterval(find(TransferDateMap.Mouse == Mouse & TransferMapDates == LastDate, 1));
		Groups = findgroups(repmat(SeriesInterval, numel(Tags), 1), TagLengths);
		for TagGroup = reshape(unique(Groups), 1, [])
			GroupRows = find(Groups == TagGroup);
			Signals = cellfun(@(Tag) Tag.CD2(:), Tags(GroupRows), 'UniformOutput', false);
			TagMatrix = horzcat(Signals{:});
			SamplePeriod = seconds(SeriesInterval);
			TimeFromWater = ((1:size(TagMatrix, 1))' - CueSample(GroupRows).') * SamplePeriod - 1;
			Window = TimeFromWater >= 0 & TimeFromWater < 2;
			Complete = TimeFromWater(1, :) <= 0 & TimeFromWater(end, :) + SamplePeriod >= 2 & any(Window, 1) & all(~Window | isfinite(TagMatrix), 1);
			if ~any(Complete), continue; end
			Samples = TagMatrix(:, Complete);
			Samples = Samples(isfinite(Samples));
			TagCutoff = mean2(Samples) + std2(Samples);
			PostWaterWithLick = [PostWaterWithLick, any(Window(:, Complete) & TagMatrix(:, Complete) > TagCutoff, 1)];
		end
	end
	if isempty(PostWaterWithLick), continue; end
	NPostWaterTrials = numel(PostWaterWithLick);
	PostWaterLickTrials = nnz(PostWaterWithLick);
	MouseSummary = [MouseSummary; table(Mouse, "Transfer", LastDate, NPostWaterTrials, PostWaterLickTrials, PostWaterLickTrials / NPostWaterTrials, ...
		VariableNames={'Mouse','Group','DateTime','NPostWaterTrials','PostWaterLickTrials','PostWaterLickFraction'})]; %#ok<AGROW>
end

Dataset = UniExp.DataSet("\\Data-Server-2\个人数据\张天夫\202611\cFos合集.v3.mat");
Mice = Dataset.Mice;
Mice.Mouse = string(Mice.Mouse);
Mice.Group = string(Mice.ExpressedBrain);
Mice.Group(~logical(Mice.MarkTimes)) = "Control";
Mice = Mice(Mice.Group == "MOp", :);
Timing = TransferLearning.BuildTrialTiming(Dataset);
Blocks = Dataset.Blocks;
BlockDates = iNormalizeDateTime(Blocks.DateTime);
DateMap = Dataset.DateTimes;
DateMap.Mouse = string(DateMap.Mouse);
MapDates = iNormalizeDateTime(DateMap.DateTime);
[DateFound, DateLocation] = ismember(BlockDates, MapDates);
BlockMouse = strings(height(Blocks), 1);
BlockMouse(DateFound) = DateMap.Mouse(DateLocation(DateFound));
BlockDesign = string(Blocks.Design);
for Mouse = reshape(unique(Mice.Mouse), 1, [])
		CandidateBlocks = find(BlockMouse == Mouse & BlockDesign == "LightWater");
		if isempty(CandidateBlocks), continue; end
		LastDate = max(BlockDates(CandidateBlocks));
		SessionBlocks = CandidateBlocks(BlockDates(CandidateBlocks) == LastDate);
		Trials = Timing(Timing.Mouse == Mouse & Timing.Design == "LightWater" & Timing.DateTime == LastDate, :);
		if isempty(Trials), continue; end
		Trials = sortrows(Trials, {'BlockUID', 'TrialStart'});
		ValidTrials = 0;
		OutcomeMismatch = 0;
		CueMissing = 0;
		OutcomeMissing = 0;
		WaterMissing = 0;
		RawLickEvents = 0;
		AssignedLickEvents = 0;
		DuplicateAssignments = 0;
		PostWaterWithLick = [];
		for BlockIndex = reshape(SessionBlocks, 1, [])
			BlockUID = uint64(Blocks.BlockUID(BlockIndex));
			BlockTrials = sortrows(Trials(Trials.BlockUID == BlockUID, :), 'TrialStart');
			if isempty(BlockTrials), continue; end
			EventLog = Blocks.EventLog{BlockIndex};
			if ~istimetable(EventLog) || isempty(EventLog), continue; end
			EventNames = strip(string(EventLog.Event));
			EventTimes = seconds(EventLog.Time);
			AllBlockTrials = Dataset.Trials(uint64(Dataset.Trials.BlockUID) == BlockUID, :);
			TrialStarts = sort(seconds(AllBlockTrials.Time));
			RawTimes = sort(EventTimes(EventNames == "舔"));
			RawLickEvents = RawLickEvents + numel(RawTimes);
			if isempty(RawTimes), LickTimes = zeros(0, 1); else, LickTimes = RawTimes([true; diff(RawTimes) > 0.05]); end
			Assignments = zeros(numel(LickTimes), 1);
			for TrialIndex = 1:height(BlockTrials)
				TrialStart = BlockTrials.TrialStart(TrialIndex);
				NextStart = TrialStarts(TrialStarts > TrialStart + 1e-6);
				if isempty(NextStart)
					StopTime = Inf;
				else
					StopTime = NextStart(1);
				end
				CueTime = BlockTrials.CueTime(TrialIndex);
				if ~isfinite(CueTime), CueMissing = CueMissing + 1; continue; end
				EventWindow = EventTimes >= TrialStart - 0.01 & EventTimes < StopTime;
				CueCount = nnz(EventWindow & EventNames == "灯光亮");
				Outcomes = EventNames(EventWindow & ismember(EventNames, ["命中", "错失"]));
				WaterTimes = EventTimes(EventWindow & EventNames == "给水");
				if CueCount ~= 1, CueMissing = CueMissing + 1; continue; end
				if numel(Outcomes) ~= 1, OutcomeMissing = OutcomeMissing + 1; continue; end
				EventHit = Outcomes(1) == "命中";
				OutcomeMismatch = OutcomeMismatch + (EventHit ~= logical(BlockTrials.Behavior(TrialIndex)));
				ValidTrials = ValidTrials + 1;
				InTrial = LickTimes(LickTimes >= TrialStart & LickTimes < StopTime);
				LickMask = LickTimes >= TrialStart & LickTimes < StopTime;
				Assignments(LickMask) = Assignments(LickMask) + 1;
				if numel(WaterTimes) ~= 1, WaterMissing = WaterMissing + 1; continue; end
				WaterTime = WaterTimes(1);
				if min(StopTime, max(EventTimes)) < WaterTime + 2, continue; end
				PostWaterWithLick(end + 1) = any(InTrial >= WaterTime & InTrial < WaterTime + 2); %#ok<AGROW>
			end
			DuplicateAssignments = DuplicateAssignments + nnz(Assignments > 1);
			AssignedLickEvents = AssignedLickEvents + nnz(Assignments == 1);
		end
		GroupName = "cFos inhibition";
		OutcomeAudit = [OutcomeAudit; table(Mouse, GroupName, LastDate, ValidTrials, OutcomeMismatch, CueMissing, OutcomeMissing, WaterMissing, RawLickEvents, AssignedLickEvents, DuplicateAssignments, ...
			VariableNames={'Mouse','Group','DateTime','ValidTrials','OutcomeMismatch','CueMissing','OutcomeMissing','WaterMissing','RawLickEvents','AssignedLickEvents','DuplicateAssignments'})]; %#ok<AGROW>
		if RawLickEvents == 0 || isempty(PostWaterWithLick)
			MissingLog = [MissingLog; table(Mouse, GroupName, LastDate, ValidTrials, VariableNames={'Mouse','Group','DateTime','ValidTrials'})]; %#ok<AGROW>
			continue;
		end
		PostWaterLickTrials = nnz(PostWaterWithLick);
		NPostWaterTrials = numel(PostWaterWithLick);
		MouseSummary = [MouseSummary; table(Mouse, GroupName, LastDate, NPostWaterTrials, PostWaterLickTrials, PostWaterLickTrials / NPostWaterTrials, ...
			VariableNames={'Mouse','Group','DateTime','NPostWaterTrials','PostWaterLickTrials','PostWaterLickFraction'})]; %#ok<AGROW>
end
assert(all(OutcomeAudit.OutcomeMismatch == 0), 'TransferLearning:CFosLickOutcomeMismatch', 'EventLog outcome disagrees with Trials.Behavior.');
assert(all(OutcomeAudit.DuplicateAssignments == 0), 'TransferLearning:CFosLickDuplicateAssignment', 'A lick event was assigned to multiple trials.');
Result = struct('MouseSummary', MouseSummary, 'OutcomeAudit', OutcomeAudit, 'MissingLog', MissingLog);
end

function DateTime = iNormalizeDateTime(DateTime)
DateTime = datetime(DateTime);
if ~isempty(DateTime.TimeZone), DateTime.TimeZone = ''; end
end