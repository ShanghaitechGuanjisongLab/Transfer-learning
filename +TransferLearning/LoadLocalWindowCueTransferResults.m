function S = LoadLocalWindowCueTransferResults(trainPhase, trainStimulus, PostDuration)
% 加载或生成逐鼠局部均值cue前后解码结果；测试始终为Transfer LightWater，合并hit/miss。
% 主图使用 cue 前后 1.5 s 的训练外边界和读出范围，各时窗分别缓存。
arguments
	trainPhase (1,1) string
	trainStimulus (1,1) string
	PostDuration (1,1) double {mustBeMember(PostDuration, [0.3, 1, 1.5])} = 1.5
end
halfWindow = 0.250;
nPermutation = 200;
ReadoutLimit = 1.5;
PreDuration = 1;
if trainPhase == "Learned" && trainStimulus == "AudioWater"
	cacheName = 'CueModel_LocalWindow250ms_TransferAudioToLight_Results.mat';
elseif trainPhase == "Naive" && trainStimulus == "AudioOnly"
	cacheName = 'CueModel_LocalWindow250ms_NaiveAudioOnlyToTransferLightWater_12h7d_Results.mat';
elseif trainPhase == "Naive" && trainStimulus == "AudioWater"
	cacheName = 'CueModel_LocalWindow250ms_NaiveAudioWaterToTransferLightWater_12h7d_Results.mat';
else
	error('LocalWindowCueTransfer:UnsupportedContext', '不支持的训练情境：%s %s。', trainPhase, trainStimulus);
end
if PostDuration == ReadoutLimit
	PreDuration = ReadoutLimit;
	cacheName = strrep(cacheName, '_Results.mat', '_Window1500ms_Results.mat');
elseif PostDuration == 0.3
	cacheName = strrep(cacheName, '_Results.mat', '_Post300ms_Results.mat');
end
xs = seconds(TransferLearning.Xs);
ReadoutEnd = ReadoutLimit;
if PostDuration == 0.3
	ReadoutEnd = PostDuration;
end
tIdx = find(xs >= -ReadoutLimit & xs <= ReadoutEnd);
tVec = reshape(xs(tIdx), 1, []);
radius = round(halfWindow / median(diff(xs)));
if PostDuration == ReadoutLimit
	tPre = xs >= -ReadoutLimit & xs < 0;
	tPost = xs >= 0 & xs <= ReadoutLimit;
else
	tPre = xs >= -1 - halfWindow & xs <= halfWindow;
	tPost = xs >= -halfWindow & xs <= PostDuration + halfWindow;
end
matPath = TransferLearning.CachePath(cacheName);
if isfile(matPath)
	S = load(matPath);
	if S.halfWindow ~= halfWindow || S.nPermutation ~= nPermutation
		error('LocalWindowCueTransfer:CacheSettings', '缓存参数与±250 ms、200次置换不一致：%s。', matPath);
	end
	if (PostDuration ~= 1 && ~isfield(S, 'PostDuration')) || (isfield(S, 'PostDuration') && S.PostDuration ~= PostDuration)
		error('LocalWindowCueTransfer:CacheSettings', '缓存的线索后时间窗不一致：%s。', matPath);
	end
	if PostDuration == ReadoutLimit
		assert(all(isfield(S, {'PreDuration','FeaturePreTimes','FeaturePostTimes'})) && S.PreDuration == PreDuration && isequal(S.FeaturePreTimes, xs(tPre)) && isequal(S.FeaturePostTimes, xs(tPost)) && isequal(S.tVec, tVec), 'LocalWindowCueTransfer:CacheSettings', '缓存与 cue 前后 1.5 s 的特征或读出时间窗不一致：%s。', matPath);
	end
	S.CachePath = matPath;
	return;
end

datasets = {TransferLearning.AudioLightBaseline(), TransferLearning.Vacation7()};
tasks = {};
for datasetIndex = 1:numel(datasets)
	DS = datasets{datasetIndex};
	trainMetadata = DS.TableQuery(["Mouse", "BlockUID"], Phase=trainPhase, Stimulus=trainStimulus);
	testMetadata = DS.TableQuery(["Mouse", "BlockUID"], Phase="Transfer", Stimulus="LightWater");
	trainMetadata.Mouse = string(trainMetadata.Mouse); testMetadata.Mouse = string(testMetadata.Mouse);
	trainMetadata.BlockUID = uint64(trainMetadata.BlockUID); testMetadata.BlockUID = uint64(testMetadata.BlockUID);
	if ismember('MustWarn', DS.Blocks.Properties.VariableNames)
		% 2/5 层亮度反相的成像 block 不用于解码（如 vtf0353 的光水迁移 block 111）。
		ReversedBlocks = uint64(DS.Blocks.BlockUID(contains(string(DS.Blocks.MustWarn), "2/5层亮度反相")));
		trainMetadata = trainMetadata(~ismember(trainMetadata.BlockUID, ReversedBlocks), :);
		testMetadata = testMetadata(~ismember(testMetadata.BlockUID, ReversedBlocks), :);
	end
	mice = intersect(trainMetadata.Mouse, testMetadata.Mouse)';
	for mouse = mice
		trainBlocks = unique(trainMetadata.BlockUID(trainMetadata.Mouse == mouse));
		testBlocks = unique(testMetadata.BlockUID(testMetadata.Mouse == mouse));
		trainTable = TransferLearning.QueryZScoreNts(DS, mouse, trainStimulus);
		testTable = TransferLearning.QueryZScoreNts(DS, mouse, "LightWater");
		if isempty(trainTable) || isempty(testTable), continue; end
		trainTable = trainTable(ismember(uint64(trainTable.BlockUID), trainBlocks), :);
		testTable = testTable(ismember(uint64(testTable.BlockUID), testBlocks), :);
		if trainStimulus == "AudioWater", trainTable = trainTable(~isnan(trainTable.Behavior), :); end
		if isempty(trainTable) || isempty(testTable), continue; end
		cellUIDs = intersect(unique(uint64(trainTable.CellUID)), unique(uint64(testTable.CellUID)));
		if isempty(cellUIDs), continue; end
		XTrain = TransferLearning.BuildTrialMatrix(trainTable, cellUIDs);
		XTest = TransferLearning.BuildTrialMatrix(testTable, cellUIDs);
		if isempty(XTrain) || isempty(XTest) || size(XTrain, 1) < 5, continue; end
		if ReadoutEnd == ReadoutLimit
			SmoothedTrain = iLocalMean(XTrain(:, :, tIdx), radius);
			SmoothedTest = iLocalMean(XTest(:, :, tIdx), radius);
		else
			SmoothedTrain = iLocalMean(XTrain, radius);
			SmoothedTest = iLocalMean(XTest, radius);
			SmoothedTrain = SmoothedTrain(:, :, tIdx);
			SmoothedTest = SmoothedTest(:, :, tIdx);
		end
		tasks{end+1} = struct('DS', datasetIndex, 'Mouse', char(mouse), 'NCells', numel(cellUIDs), 'CellUIDs', cellUIDs, 'preTr', mean(XTrain(:, :, tPre), 3), 'postTr', mean(XTrain(:, :, tPost), 3), 'preTe', mean(XTest(:, :, tPre), 3), 'postTe', mean(XTest(:, :, tPost), 3), 'XTrT', SmoothedTrain, 'XTeT', SmoothedTest, 'TrainTrialUIDs', unique(trainTable.TrialUID), 'TestTrialUIDs', unique(testTable.TrialUID), 'TrainBlockUIDs', trainBlocks, 'TestBlockUIDs', testBlocks);
	end
end
if isempty(tasks), error('LocalWindowCueTransfer:NoTasks', '%s %s没有可解码的配对鼠。', trainPhase, trainStimulus); end
res = cell(numel(tasks), 1);
WorkerLimit = 0;
Pool = gcp('nocreate');
if ~isempty(Pool)
	WorkerLimit = min(Pool.NumWorkers, 8);
end
parfor (taskIndex = 1:numel(tasks), WorkerLimit)
	fprintf('%s %s解码 %d/%d：%s\n', trainPhase, trainStimulus, taskIndex, numel(tasks), tasks{taskIndex}.Mouse);
	rng(42 + taskIndex, 'twister');
	res{taskIndex} = TransferLearning.DecodeCuePrePostTransfer(tasks{taskIndex}, tVec, nPermutation);
end
S = struct('res', {res}, 'tasks', {tasks}, 'tVec', tVec, 'halfWindow', halfWindow, 'nPermutation', nPermutation, 'trainPhase', trainPhase, 'trainStimulus', trainStimulus, 'testPhase', "Transfer", 'testStimulus', "LightWater", 'datasets', ["AudioLightBaseline", "Vacation7"]);
S.PostDuration = PostDuration;
S.PreDuration = PreDuration;
S.FeaturePreTimes = xs(tPre);
S.FeaturePostTimes = xs(tPost);
S.CachePath = matPath;
save(matPath, '-struct', 'S');
fprintf('Saved: %s\n', matPath);
end

function Y = iLocalMean(X, radius)
Y = zeros(size(X));
for timeIndex = 1:size(X, 3)
	indices = max(1, timeIndex - radius):min(size(X, 3), timeIndex + radius);
	Y(:, :, timeIndex) = mean(X(:, :, indices), 3);
end
end