function trialTable = BuildTHInhibitComparisonTrials()
% Light-water learning trials for the 12 h control and TH inhibition cohorts.

[intervalCurves, intervalTrials] = TransferLearning.BuildIntervalBehaviorCurves();
controlTrials = intervalTrials(intervalTrials.Group == "12h", :);
controlCurves = intervalCurves(intervalCurves.Group == "12h", {'Group', 'Mouse', 'DateTime', 'Block'});
controlTrials = innerjoin(controlTrials, controlCurves, 'Keys', {'Group', 'Mouse', 'DateTime'});
thImagingTrials = TransferLearning.BuildTHInhibitTrialTable();
thBehaviorTrials = TransferLearning.BuildPOBehaviorTrialTable();
commonVariables = {'Group', 'Mouse', 'DateTime', 'Block', 'Behavior', 'Source', 'TrialIndex', 'BlockUID'};
trialTable = [controlTrials(:, commonVariables); ...
	thImagingTrials(:, commonVariables); thBehaviorTrials(:, commonVariables)];
trialTable.Stimulus = repmat("LightWater", height(trialTable), 1);
end