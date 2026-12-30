% FigS1G：Undelayed光→声声水Naive/Transfer首block和Blocks to 50%柱图。
% Naive来自AudioLightBaseline和ALPureBehavior的Naive→Learned声水阶段；
% Transfer来自LightAudioBaseline和LAPureBehavior的Transfer→Final声水阶段。
% 仅使用AudioWater回合；每个Mouse×DateTime先计算命中率，再计算逐鼠指标。
% 两项指标均采用双侧独立样本 t 检验。
%
% 输出（SVG）：
%   English_FigS1G_AudioWater_MetricBars_FirstBlockAndBlocksTo50.svg

thisDir = fileparts(mfilename('fullpath'));
if ~exist('UniExp.DataSet', 'class') || isempty(which('TransferLearning.DelayComparison.LightSessionTable'))
	prjFile = fullfile(thisDir, '..', 'Transferlearning.prj');
	if exist(prjFile, 'file'), matlab.project.loadProject(prjFile); end
end
warning('off', 'UniExp:Exception:Block_must_warn');

sessionParts = {
	iAudioSessions(TransferLearning.AudioLightBaseline(), "AudioLightBaseline", "Naive", "Learned", "Naive", true)
	iAudioSessions(TransferLearning.ALPureBehavior(), "ALPureBehavior", "Naive", "Learned", "Naive", false)
	iAudioSessions(TransferLearning.LightAudioBaseline(), "LightAudioBaseline", "Transfer", "Final", "Transfer", true)
	iAudioSessions(TransferLearning.LAPureBehavior(), "LAPureBehavior", "Transfer", "Final", "Transfer", false)
};
allSessions = vertcat(sessionParts{:});
if isempty(allSessions), error([TransferLearning.FigureId(mfilename), ':EmptyData'], '没有有效的声水学习会话。'); end
allSessions = TransferLearning.DelayComparison.AddBlockIndex(allSessions);
% Audio-water Transfer is a separate experiment from the 12 h light-water cohort.
groupColor = [TransferLearning.ColorNaiveAudio; TransferLearning.ColorSpare(1, :)] / 255;
cohorts = ["Naive", "Transfer"];

for k = 1:2
	use = allSessions.Group == cohorts(k);
	fprintf('%s：%d 只鼠，%d 个会话\n', cohorts(k), numel(unique(allSessions.Mouse(use))), nnz(use));
end

perMouse = table(strings(0, 1), strings(0, 1), nan(0, 1), nan(0, 1), ...
	'VariableNames', {'Group', 'Mouse', 'FirstPerf', 'BlocksToHalf'});
for k = 1:2
	Sg = allSessions(allSessions.Group == cohorts(k), :);
	ms = unique(Sg.Mouse, 'stable');
	for i = 1:numel(ms)
		r = sortrows(Sg(Sg.Mouse == ms(i), :), 'Block');
		y = double(r.Performance);
		b = double(r.Block);
		half = iBlocksToHalf(b, y);
		perMouse = [perMouse; table(cohorts(k), ms(i), y(1), half, ...
			'VariableNames', {'Group', 'Mouse', 'FirstPerf', 'BlocksToHalf'})]; %#ok<AGROW>
	end
end

V = cell(1, 2);
V{1} = {perMouse.FirstPerf(perMouse.Group == cohorts(1)), perMouse.FirstPerf(perMouse.Group == cohorts(2))};
V{2} = {perMouse.BlocksToHalf(perMouse.Group == cohorts(1)), perMouse.BlocksToHalf(perMouse.Group == cohorts(2))};
%% 
metricYlab = ["First block hit rate", "Blocks to 50%"];
%% 

barScale = 2;
barWcm = 2.0;
barHcm = 3.75;
fb = figure('Color', 'w', 'Name', [TransferLearning.FigureId(mfilename), ' AudioWater metric bars first block over blocks to 50']);
fb.Units = 'centimeters';
fb.Position(3:4) = [barWcm barHcm] * barScale;
Layout = tiledlayout(fb, 2, 1, TileSpacing="tight", Padding="tight");
axT = nexttile(Layout, 1);
[TopComparison, TopCaps] = TransferLearning.Style.PlotBehaviorBarPair(axT, V{1}, groupColor, {}, metricYlab(1));
Ax=gca;
Ax.YTick(yticks>1.1)=[];
axB = nexttile(Layout, 2);
[BottomComparison, BottomCaps] = TransferLearning.Style.PlotBehaviorBarPair(axB, V{2}, groupColor, cohorts, metricYlab(2));
Pm = [TopComparison.PValue, BottomComparison.PValue];
title(Layout,'🔊💧');
TransferLearning.ApplyStandardExportStyle(fb, barScale);
MATLAB.Graphics.PLineRetune(TopComparison.PLine, TopComparison.PText);
MATLAB.Graphics.PLineRetune(BottomComparison.PLine, BottomComparison.PText);
TopCaps();
BottomCaps();
svgPath = TransferLearning.StandardFigureSvgPath(['English_', TransferLearning.FigureId(mfilename), '_AudioWater_MetricBars_FirstBlockAndBlocksTo50.svg']);
print(fb, svgPath, '-dsvg');
fprintf('Wrote: %s\n', svgPath);

assignin('base', 'FigS1G_AudioWaterData', struct('Sessions', allSessions, 'V', {V}, 'P', Pm, 'PerMouse', perMouse));

%% ================= 局部函数 =================
function sessions = iAudioSessions(DS, source, startPhase, endPhase, group, imagingCohort)
sessions = TransferLearning.DelayComparison.LightSessionTable(DS, "AudioWater", startPhase, endPhase);
sessions = sessions(isfinite(sessions.Performance) & sessions.NTrial > 0, :);
sessions.Source = repmat(source, height(sessions), 1);
sessions.Group = repmat(group, height(sessions), 1);
sessions.ImagingCohort = repmat(imagingCohort, height(sessions), 1);
end

function half = iBlocksToHalf(x, y)
x = double(x(:));
y = double(y(:));
use = isfinite(y);
x = x(use);
y = y(use);
if isempty(y)
	half = NaN;
	return;
end
ic = find(y >= 0.5, 1, 'first');
if isempty(ic)
	half = max(x) + 1;
elseif ic == 1
	half = x(1);
else
	half = x(ic - 1) + (0.5 - y(ic - 1)) / (y(ic) - y(ic - 1));
end
end

function s = iSEM(x)
x = double(x(:));
x = x(isfinite(x));
if isempty(x)
	s = NaN;
else
	s = std(x) / sqrt(numel(x));
end
end
