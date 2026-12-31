function [Stats, Model] = FitBlockDivergence(Blocks, Measure)
Use = isfinite(Blocks.Performance) & isfinite(Blocks.(Measure)) & Blocks.(Measure) > 0;
Rows = Blocks(Use, :);
Groups = findgroups(Rows.Source, Rows.Mouse);
assert(~any(ismissing(Groups)), 'TransferLearning:MissingSubject', '有效 block 缺少小鼠或数据来源标识。');
Counts = accumarray(Groups, 1);
Rows = Rows(Counts(Groups) >= 2, :);
Groups = findgroups(Rows.Source, Rows.Mouse);
Rows.Subject = categorical(Groups);
MouseRate = splitapply(@mean, Rows.Performance, Groups);
MouseDivergence = splitapply(@mean, Rows.(Measure), Groups);
CenteredRate = Rows.Performance - MouseRate(Groups);
CenteredDivergence = Rows.(Measure) - MouseDivergence(Groups);
R = dot(CenteredRate, CenteredDivergence) / (norm(CenteredRate) * norm(CenteredDivergence));
Model = fitlm(Rows, char(string(Measure) + " ~ Subject + Performance"));
Test = Model.Coefficients('Performance', :);
assert(isfinite(R) && Model.DFE == height(Rows) - numel(MouseRate) - 1 && Model.DFE > 0, 'TransferLearning:InvalidRmCorr', '鼠内变异或残差自由度不足，无法估计重复测量相关。');
Stats = table(height(Rows), numel(MouseRate), R, Test.pValue, Model.DFE, Test.Estimate, VariableNames={'NBlocks','NMiceModel','R','P','DF','Slope'});
HitRate = linspace(min(Rows.Performance), max(Rows.Performance), 101)';
Offset = HitRate - mean(Rows.Performance);
Trend = mean(Rows.(Measure)) + Test.Estimate * Offset;
HalfWidth = tinv(0.975, Model.DFE) * sqrt(Model.MSE / height(Rows) + (Test.SE * Offset).^2);
CI = [Trend - HalfWidth, Trend + HalfWidth];
assert(all(isfinite(Trend)) && all(isfinite(CI), 'all'), '散度总体趋势预测含非有限值。');
Stats.HitRate = {HitRate};
Stats.Trend = {Trend};
Stats.CI = {CI};
end