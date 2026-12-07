function [perf, Signals, perfExpected, Mouse, TrialTable] = SimulateSessionWithInhibitoryStats(Mouse, Params, Cond, usePreCue)
if isfield(Params, 'NoiseFirstStateCarryover') && Params.NoiseFirstStateCarryover ~= 0
	[perf, Signals, perfExpected, Mouse, TrialTable] = TransferLearning.THModel.SimulateSessionNoiseFirstStateCarryoverWithInhibitoryStats(Mouse, Params, Cond, usePreCue);
	return;
end

numTrials = Params.NumTrials;

if usePreCue
	cueInputPattern = Mouse.PreCueInputPattern;
	l23InhibitoryCuePattern = Mouse.PreCueL23InhibitoryPattern;
else
	cueInputPattern = Mouse.CueInputPattern;
	l23InhibitoryCuePattern = Mouse.CueL23InhibitoryPattern;
end
eta = Params.HebbRate;
teachingSignalScale = TransferLearning.THModel.TeachingSignalScale(Cond, Params, usePreCue);

L23DeltaAll = TransferLearning.THModel.Zeros([Params.NL23, numTrials]);
IL23DeltaAll = TransferLearning.THModel.Zeros([Params.NIL23, numTrials]);
IL5RewardRecvDeltaAll = TransferLearning.THModel.Zeros([Params.NIL5RewardRecv, numTrials]);
IL5ReadDeltaAll = TransferLearning.THModel.Zeros([Params.NIL5Read, numTrials]);
l5RewardRecvHeterogeneityAll = TransferLearning.THModel.Zeros([Params.NL5RewardRecv, numTrials]);
l5ReadHeterogeneityAll = TransferLearning.THModel.Zeros([Params.NL5Read, numTrials]);
rL23LearningAll = TransferLearning.THModel.Zeros([Params.NL23, numTrials]);
rL5RewardRecvLearningAll = TransferLearning.THModel.Zeros([Params.NL5RewardRecv, numTrials]);
rL5ReadLearningAll = TransferLearning.THModel.Zeros([Params.NL5Read, numTrials]);
rL5ReadInhibitoryLearningAll = TransferLearning.THModel.Zeros([Params.NIL5Read, numTrials]);
isHit = false(1, numTrials);
decisionDrive = nan(numTrials, 1);

for iTrial = 1:numTrials
	cueInputCue = cueInputPattern + Params.NoiseScale * TransferLearning.THModel.Randn([Params.NCueInput, 1]);
	inputIL23Cue = l23InhibitoryCuePattern + Params.NoiseScale * TransferLearning.THModel.Randn([Params.NIL23, 1]);
	preL23Cue = cueInputCue + Params.NoiseScale * TransferLearning.THModel.Randn([Params.NL23, 1]);
	preL5RewardRecvCue = Params.NoiseScale * TransferLearning.THModel.Randn([Params.NL5RewardRecv, 1]);
	preL5ReadCue = Params.NoiseScale * TransferLearning.THModel.Randn([Params.NL5Read, 1]);
	initialActivityCue = TransferLearning.THModel.Zeros([Params.NL23L5, 1]);
	initialL23InhibitoryActivity = TransferLearning.THModel.Zeros([Params.NIL23, 1]);
	[Mouse, cueDecision] = TransferLearning.THModel.RunCueDecisionLearningFromState(Mouse, Params, initialActivityCue, initialL23InhibitoryActivity, preL23Cue, preL5RewardRecvCue, preL5ReadCue, inputIL23Cue, eta, teachingSignalScale, Params.RecurrentPasses + 1, false);
	decisionDrive(iTrial) = cueDecision.DecisionDrive;
	isHit(iTrial) = cueDecision.Hit;
	[L23Delta, l5RewardRecvHeterogeneity, l5ReadHeterogeneity, InhibitoryDelta] = TransferLearning.THModel.DecisionIterationDeltaActivity(cueDecision.InternalHistory, Mouse, Params, 0, cueDecision.InhibitoryHistory);
	rL23Learning = cueDecision.LearningL23;
	rL5RewardRecvLearning = cueDecision.LearningL5RewardRecv;
	rL5ReadLearning = cueDecision.LearningL5Read;
	rL5ReadInhibitoryLearning = cueDecision.LearningL5ReadInhibitory;

	[Mouse, ~] = TransferLearning.THModel.RunNoiseCueBacktrainingUntilPass(Mouse, Params, eta);

	L23DeltaAll(:, iTrial) = L23Delta;
	IL23DeltaAll(:, iTrial) = InhibitoryDelta.L23;
	IL5RewardRecvDeltaAll(:, iTrial) = InhibitoryDelta.L5RewardRecv;
	IL5ReadDeltaAll(:, iTrial) = InhibitoryDelta.L5Read;
	l5RewardRecvHeterogeneityAll(:, iTrial) = l5RewardRecvHeterogeneity;
	l5ReadHeterogeneityAll(:, iTrial) = l5ReadHeterogeneity;
	rL23LearningAll(:, iTrial) = rL23Learning;
	rL5RewardRecvLearningAll(:, iTrial) = rL5RewardRecvLearning;
	rL5ReadLearningAll(:, iTrial) = rL5ReadLearning;
	rL5ReadInhibitoryLearningAll(:, iTrial) = rL5ReadInhibitoryLearning;
end

perf = mean(isHit);
perfExpected = perf;

Signals.mL23 = TransferLearning.THModel.GatherValue(mean(rL23LearningAll, 2));
Signals.mReward = TransferLearning.THModel.Zeros([Params.NL5RewardRecv, 1]);
Signals.mL5RewardRecv = TransferLearning.THModel.GatherValue(mean(rL5RewardRecvLearningAll, 2));
Signals.mL5Read = TransferLearning.THModel.GatherValue(mean(rL5ReadLearningAll, 2));
Signals.mIL5Read = TransferLearning.THModel.GatherValue(mean(rL5ReadInhibitoryLearningAll, 2));
Signals.ProcessMeanL23 = TransferLearning.THModel.GatherValue(mean(L23DeltaAll, 2));
Signals.ProcessMeanIL23 = TransferLearning.THModel.GatherValue(mean(IL23DeltaAll, 2));
processMeanL5RewardRecv = mean(l5RewardRecvHeterogeneityAll, 2);
processMeanL5Read = mean(l5ReadHeterogeneityAll, 2);
processMeanIL5RewardRecv = mean(IL5RewardRecvDeltaAll, 2);
processMeanIL5Read = mean(IL5ReadDeltaAll, 2);
Signals.ProcessMeanL5 = TransferLearning.THModel.GatherValue([processMeanL5RewardRecv; processMeanL5Read]);
Signals.ProcessMeanL5RewardRecv = TransferLearning.THModel.GatherValue(processMeanL5RewardRecv);
Signals.ProcessMeanL5Read = TransferLearning.THModel.GatherValue(processMeanL5Read);
Signals.ProcessMeanIL5 = TransferLearning.THModel.GatherValue([processMeanIL5RewardRecv; processMeanIL5Read]);
Signals.ProcessMeanIL5RewardRecv = TransferLearning.THModel.GatherValue(processMeanIL5RewardRecv);
Signals.ProcessMeanIL5Read = TransferLearning.THModel.GatherValue(processMeanIL5Read);

if nargout >= 5
	TrialTable = table((1:numTrials)', isHit(:), decisionDrive, 'VariableNames', {'Trial','Hit','DecisionDrive'});
end
end
