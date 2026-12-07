function [l23DeltaActivity, l5RewardRecvDeltaActivity, l5ReadDeltaActivity, InhibitoryDelta] = DecisionIterationDeltaActivity(processHistory, ~, Params, ~, InhibitoryHistory)
iterationWeights = Params.DecisionIterationEarlyWeightDecay .^ (Params.RecurrentPasses - 1:-1:0);
iterationWeights = iterationWeights ./ sum(iterationWeights);
deltaActivity = WeightedDelta(processHistory, iterationWeights);
[l23DeltaActivity, l5RewardRecvDeltaActivity, l5ReadDeltaActivity] = TransferLearning.THModel.SplitInternalActivity(deltaActivity, Params);
InhibitoryDelta = struct();
if nargin >= 5
	for Population = ["L23", "L5RewardRecv", "L5Read"]
		InhibitoryDelta.(Population) = WeightedDelta(InhibitoryHistory.(Population), iterationWeights);
	end
end
end

function Delta = WeightedDelta(History, Weights)
Delta = History(:, 2:numel(Weights) + 1) * Weights(:) - History(:, 1);
end