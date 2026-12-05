% FigS1G_AnticipatoryLick_Quantification
% 量化 FigS1G 所依据的行为：首个无延迟光水 block 中，水到达前（cue 0–1 s）是否已有舔水。
%
% 与 FigS1G_UndelayedLickRaster.m 完全同口径取数：
%   Naive    = LightAudioBaseline + LAInterspersed，Phase "Naive"
%   Transfer = AudioLightBaseline，Phase "Transfer"
%   每鼠取该 phase 中首个含 LightWater 试次的 block。
%
% 逐试次判定（CD2 为舔水标通道，基线≈512，舔水时抬到 ~580–760）：
%   基线       = 该试次 cue 前窗口 (−1 ~ 0 s) 的 CD2 中位数
%   阈         = 基线 + thrDelta（默认 20；实测舔水帧 ≥ +60，噪声 ~0.1）
%   预期性舔水 = cue 后 0 ~ 1 s（水到达前）内任一采样点超过阈
%
% 输出（每只鼠两个指标）：
%   AnticipFrac : 该鼠首个 block 中"水到达前已舔"的试次比例
%   AnticipAmp  : 0–1 s 窗口内 CD2 相对基线的平均抬升（a.u.）
% 组间比较：双侧 Wilcoxon 秩和检验。
%
% 结论仅用于核实正文一句描述，不产出图。
% 保持为脚本，在 MATLAB Editor 中 Run/F5。

thisDir = fileparts(mfilename('fullpath'));
prjFile = fullfile(thisDir, '..', 'Transferlearning.prj');
if isempty(matlab.project.rootProject) && exist(prjFile, 'file')
	matlab.project.loadProject(prjFile);
end

thrDelta = 20;

xsSec = double(seconds(TransferLearning.Xs));
preMask = xsSec >= -1 & xsSec < 0;
cueMask = xsSec >= 0 & xsSec < 1;

groupLabels = ["Naive", "Transfer"];
phaseNames  = ["Naive", "Transfer"];
dsCells = { {TransferLearning.LightAudioBaseline(), TransferLearning.LAInterspersed()}, ...
            {TransferLearning.AudioLightBaseline()} };

Result = table(strings(0, 1), strings(0, 1), nan(0, 1), nan(0, 1), nan(0, 1), ...
	'VariableNames', {'Group', 'Mouse', 'NTrials', 'AnticipFrac', 'AnticipAmp'});

for iG = 1:numel(groupLabels)
	T = iAnticipatoryByMouse(dsCells{iG}, phaseNames(iG), preMask, cueMask, thrDelta);
	T.Group = repmat(groupLabels(iG), height(T), 1);
	Result = [Result; T]; %#ok<AGROW>
end

%% ---------- 汇总与检验 ----------
fprintf('\n=== 水到达前（cue 0–1 s）的舔水：Naive vs Transfer ===\n');
for g = ["Naive", "Transfer"]
	R = Result(Result.Group == g, :);
	fprintf('%-9s n=%2d  AnticipFrac %.3f +- %.3f（有预期性舔的鼠 %d/%d）  AnticipAmp %.1f +- %.1f\n', ...
		g, height(R), mean(R.AnticipFrac), std(R.AnticipFrac)/sqrt(height(R)), ...
		nnz(R.AnticipFrac > 0), height(R), ...
		mean(R.AnticipAmp), std(R.AnticipAmp)/sqrt(height(R)));
end

a = Result.AnticipFrac(Result.Group == "Naive");
b = Result.AnticipFrac(Result.Group == "Transfer");
pFrac = ranksum(a, b);
a2 = Result.AnticipAmp(Result.Group == "Naive");
b2 = Result.AnticipAmp(Result.Group == "Transfer");
pAmp = ranksum(a2, b2);
fprintf('\nAnticipFrac: 秩和 p = %.4g\n', pFrac);
fprintf('AnticipAmp : 秩和 p = %.4g\n', pAmp);

fprintf('\n--- 逐鼠 ---\n');
fprintf('%-9s %-10s %6s %12s %11s\n', 'Group', 'Mouse', 'NTrial', 'AnticipFrac', 'AnticipAmp');
for i = 1:height(Result)
	fprintf('%-9s %-10s %6d %12.3f %11.1f\n', Result.Group(i), Result.Mouse(i), ...
		Result.NTrials(i), Result.AnticipFrac(i), Result.AnticipAmp(i));
end

assignin('base', 'FigS1G_AnticipatoryLick', Result);

%% ========== 子函数 ==========

function T = iAnticipatoryByMouse(DSlist, phaseName, preMask, cueMask, thrDelta)
T = table(strings(0, 1), nan(0, 1), nan(0, 1), nan(0, 1), ...
	'VariableNames', {'Mouse', 'NTrials', 'AnticipFrac', 'AnticipAmp'});

seen = strings(0, 1);
for d = 1:numel(DSlist)
	DS = DSlist{d};
	dt = DS.DateTimes(:, {'DateTime', 'Mouse', 'Phase'});
	dt.DateTime = iNormDT(dt.DateTime);
	dt.Mouse = string(dt.Mouse);
	dt.Phase = string(dt.Phase);

	blk = DS.Blocks;
	blk.DateTime = iNormDT(blk.DateTime);
	blk2 = innerjoin(blk, dt, 'Keys', 'DateTime');
	phaseBlks = blk2(string(blk2.Phase) == string(phaseName), :);
	if isempty(phaseBlks), continue; end

	tr = DS.Trials;
	tr.BlockUID = uint64(tr.BlockUID);

	miceThisDS = unique(string(phaseBlks.Mouse), 'stable');
	for iM = 1:numel(miceThisDS)
		m = miceThisDS(iM);
		if ismember(m, seen), continue; end

		rows = phaseBlks(string(phaseBlks.Mouse) == m, :);
		rows = sortrows(rows, 'DateTime');

		for b = 1:height(rows)
			blkUID = rows.BlockUID(b);
			sessTr = tr(tr.BlockUID == blkUID & string(tr.Stimulus) == "LightWater", :);
			if isempty(sessTr), continue; end
			sessTr = sortrows(sessTr, 'TrialIndex');

			frac = [];
			amp = [];
			for tIdx = 1:height(sessTr)
				rt = sessTr.ResampledTags{tIdx};
				if isempty(rt) || ~ismember('CD2', rt.Properties.VariableNames), continue; end
				cd2 = double(rt.CD2(:)');
				if numel(cd2) ~= numel(preMask), continue; end
				base = median(cd2(preMask));
				lick = cd2(cueMask) > base + thrDelta;
				frac(end+1) = nnz(lick) > 0; %#ok<AGROW>
				amp(end+1) = mean(cd2(cueMask) - base); %#ok<AGROW>
			end
			if ~isempty(frac)
				T = [T; table(string(m), numel(frac), mean(frac), mean(amp), ...
					'VariableNames', T.Properties.VariableNames)]; %#ok<AGROW>
				seen(end+1) = m; %#ok<AGROW>
			end
			break;
		end
	end
end
end

function dt = iNormDT(dt)
dt = datetime(dt);
try
	if ~isempty(dt.TimeZone)
		dt.TimeZone = '';
	end
catch
end
end
