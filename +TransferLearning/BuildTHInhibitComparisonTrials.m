function [trialTable, RecallTrials] = BuildTHInhibitComparisonTrials()
% 图5E–G：从会话表纳入全部8只已确认的mCherry-only且接受CNO的THControl行为对照。
ControlDS = TransferLearning.THControl();
Sessions = ControlDS.DateTimes(:, {'DateTime','Mouse','Phase'});
Sessions.Mouse = string(Sessions.Mouse);
Sessions.Phase = fillmissing(string(Sessions.Phase), 'constant', "");
Blocks = ControlDS.Blocks(:, {'BlockUID','DateTime','Design'});
Records = ControlDS.Trials(:, {'BlockUID','TrialIndex','Stimulus','Behavior'});
Records = innerjoin(innerjoin(Records, Blocks, Keys='BlockUID'), Sessions, Keys='DateTime');
Records.DateTime.TimeZone = '';
Records.Behavior = double(Records.Behavior);
Records = Records(isfinite(Records.Behavior), :);
Records.Group = repmat("THControl", height(Records), 1);
Records.Source = Records.Group;
controlTrials = Records(string(Records.Design) == "LightWater" & string(Records.Stimulus) == "LightWater" & Records.Phase ~= "Recall", :);
controlTrials = sortrows(controlTrials, {'Mouse','DateTime','BlockUID','TrialIndex'});
controlTrials.Block = zeros(height(controlTrials), 1);
ControlMice = unique(controlTrials.Mouse);
for Mouse = ControlMice'
	Mask = controlTrials.Mouse == Mouse;
	[~, ~, BlockIndex] = unique(controlTrials.DateTime(Mask));
	controlTrials.Block(Mask) = BlockIndex;
end
thImagingTrials = TransferLearning.BuildTHInhibitTrialTable();
thBehaviorTrials = TransferLearning.BuildPOBehaviorTrialTable();
assert(numel(ControlMice) == 8 && isempty(intersect(ControlMice, [thImagingTrials.Mouse; thBehaviorTrials.Mouse])), 'THComparison:ControlCohort', '应有8只独立的THControl行为对照鼠。');
commonVariables = {'Group', 'Mouse', 'DateTime', 'Block', 'Behavior', 'Source', 'TrialIndex', 'BlockUID'};
trialTable = [controlTrials(:, commonVariables); thImagingTrials(:, commonVariables); thBehaviorTrials(:, commonVariables)];
trialTable.Stimulus = repmat("LightWater", height(trialTable), 1);

if nargout > 1
	ControlRecall = Records(Records.Phase == "Recall" & string(Records.Stimulus) == "AudioWater" & ismember(Records.Mouse, ControlMice), {'Group','Mouse','Behavior'});
	THDS = TransferLearning.THInhibit();
	THRecall = THDS.TableQuery(["Mouse","Behavior"], Phase="Recall", Stimulus="AudioWater");
	THRecall.Mouse = string(THRecall.Mouse);
	THRecall.Behavior = double(THRecall.Behavior);
	THRecall.Group = repmat("THInhibit", height(THRecall), 1);
	BehaviorDS = TransferLearning.THBehavior();
	BehaviorRecall = BehaviorDS.TableQuery(["Mouse","Behavior"], Phase="Recall", Stimulus="AudioWater", Mouse=unique(thBehaviorTrials.Mouse));
	BehaviorRecall.Mouse = string(BehaviorRecall.Mouse);
	BehaviorRecall.Behavior = double(BehaviorRecall.Behavior);
	BehaviorRecall.Group = repmat("THInhibit", height(BehaviorRecall), 1);
	assert(isempty(intersect(THRecall.Mouse, BehaviorRecall.Mouse)), '成像与纯行为抑制组的回忆鼠号重复。');
	InhibitedRecall = [THRecall; BehaviorRecall];
	RecallTrials = [ControlRecall; InhibitedRecall(isfinite(InhibitedRecall.Behavior), ControlRecall.Properties.VariableNames)];
end
end