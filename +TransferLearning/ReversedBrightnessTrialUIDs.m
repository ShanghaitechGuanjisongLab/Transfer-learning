function TrialUIDs = ReversedBrightnessTrialUIDs(DS)
TrialUIDs = [];
Blocks = DS.Blocks;
if ~ismember('MustWarn', Blocks.Properties.VariableNames)
	return;
end
Warnings = regexprep(string(Blocks.MustWarn), '\s+', '');
Reversed = Blocks(contains(Warnings, "2/5层亮度反相"), {'BlockUID', 'DateTime'});
if isempty(Reversed)
	return;
end
Trials = DS.Trials;
Exclude = ismember(Trials.BlockUID, Reversed.BlockUID);
Sessions = DS.DateTimes;
SessionTimes = datetime(Sessions.DateTime);
ReversedTimes = datetime(Reversed.DateTime);
if ~isempty(SessionTimes.TimeZone)
	SessionTimes.TimeZone = '';
end
if ~isempty(ReversedTimes.TimeZone)
	ReversedTimes.TimeZone = '';
end
KnownMouse = "vtf0353";
KnownSessionTime = datetime(2025, 4, 13, 8, 8, 0);
for iBlock = 1:height(Reversed)
	if ReversedTimes(iBlock) ~= KnownSessionTime || ...
			~any(string(Sessions.Mouse) == KnownMouse & SessionTimes == ReversedTimes(iBlock))
		continue;
	end
	InBlock = Trials.BlockUID == Reversed.BlockUID(iBlock);
	Frames = Trials.SampleRange(InBlock, :);
	Exclude(InBlock) = Frames.Start <= 8302 & Frames.End >= 1670;
end
TrialUIDs = Trials.TrialUID(Exclude);
end