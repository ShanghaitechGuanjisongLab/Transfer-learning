function Data = LoadLearnedCueDecoderWeights()
% 读取Learned声水名义前后各1 s的LASSO系数，正值支持cued判别，负值支持base判别。
WindowDuration = 1;
Source = TransferLearning.LoadLocalWindowCueTransferResults("Learned", "AudioWater", WindowDuration);
DatasetNames = ["AudioLightBaseline", "Vacation7"];
Cohorts = {cell(0, 1); cell(0, 1)};
for ResultIndex = 1:numel(Source.res)
	Result = Source.res{ResultIndex};
	DatasetIndex = double(Result.DS);
	assert(ismember(DatasetIndex, [1, 2]));
	CellUIDs = uint64(Result.cellUIDs(:));
	Weights = double(Result.w(:));
	assert(numel(CellUIDs) == numel(Weights) && numel(unique(CellUIDs)) == numel(CellUIDs) && all(isfinite(Weights)), 'LearnedCueWeights:WeightMapping', '细胞编号和cue解码系数未能一一对应。');
	Model = struct('Mouse', string(Result.Mouse), 'CellUIDs', CellUIDs, 'Weights', Weights, 'NCells', numel(CellUIDs), 'NTrials', double(Result.nTr), 'NBase', nnz(Weights < 0), 'NCued', nnz(Weights > 0), 'NZero', nnz(Weights == 0));
	Cohorts{DatasetIndex}{end + 1, 1} = Model;
end
for DatasetIndex = 1:2
	Models = Cohorts{DatasetIndex};
	assert(~isempty(Models), 'LearnedCueWeights:EmptyCohort', '原缓存缺少%s权重。', DatasetNames(DatasetIndex));
	Mice = cellfun(@(Model) Model.Mouse, Models);
	assert(numel(unique(Mice)) == numel(Mice));
end
Data = struct('Cohorts', {Cohorts}, 'DatasetNames', DatasetNames, 'SourceCache', Source.CachePath, 'TrainingPhase', "Learned", 'TrainingStimulus', "AudioWater", 'PreDuration', WindowDuration, 'PostDuration', WindowDuration, 'HalfWindow', Source.halfWindow, 'WeightType', "StandardizedLassoBeta", 'NegativeClass', "base", 'PositiveClass', "cued", 'ZeroClass', "unweighted");
end