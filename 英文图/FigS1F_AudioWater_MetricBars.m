% FigS1F：Undelayed光→声声水Naive/Transfer首block和Blocks to 50%柱图。
% Naive来自AudioLightBaseline和ALPureBehavior的Naive→Learned声水阶段；
% Transfer来自LightAudioBaseline和LAPureBehavior的Transfer→Final声水阶段。
% 仅使用AudioWater回合；每个Mouse×DateTime先计算命中率，再计算逐鼠指标。
% 两项指标均采用非配对ranksum检验。
%
% 输出（SVG）：
%   English_FigS1F_AudioWater_MetricBars_FirstBlockAndBlocksTo50.svg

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
if isempty(allSessions), error('FigS1F:EmptyData', '没有有效的声水学习会话。'); end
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
metricTag = ["FirstBlock", "BlocksTo50"];
%% 
metricYlab = ["First block hit rate", "Blocks to 50%"];
Pm = nan(1, 2);
fprintf('\n=== 两个指标（Naive vs Transfer）===\n');
for m = 1:2
	a = V{m}{1};
	b = V{m}{2};
	a = a(isfinite(a));
	b = b(isfinite(b));
	Pm(m) = TransferLearning.BehaviorSessions.iRanksumSafe(a, b);
	fprintf('%-14s Naive %.3f ± %.3f (n=%d) | Transfer %.3f ± %.3f (n=%d) | ranksum p = %.4g\n', ...
		metricTag(m), mean(a), iSEM(a), numel(a), mean(b), iSEM(b), numel(b), Pm(m));
end
%% 

barScale = 2;
barWcm = 2.0;
barHcm = 3.75;
fb = figure('Color', 'w', 'Name', 'FigS1F AudioWater metric bars first block over blocks to 50');
fb.Units = 'centimeters';
fb.Position(3:4) = [barWcm barHcm] * barScale;
Layout = tiledlayout(fb, 2, 1, TileSpacing="tight", Padding="tight");
axT = nexttile(Layout, 1);
[TopPLine, TopPText] = iBarPair(axT, V{1}{1}, V{1}{2}, groupColor, cohorts, Pm(1), metricYlab(1));
axT.XTickLabel = [];
axB = nexttile(Layout, 2);
[BottomPLine, BottomPText] = iBarPair(axB, V{2}{1}, V{2}{2}, groupColor, cohorts, Pm(2), metricYlab(2));
title(Layout,'🔊');
TransferLearning.ApplyStandardExportStyle(fb, barScale);
MATLAB.Graphics.PLineRetune(TopPLine, TopPText);
MATLAB.Graphics.PLineRetune(BottomPLine, BottomPText);
svgPath = TransferLearning.StandardFigureSvgPath('English_FigS1F_AudioWater_MetricBars_FirstBlockAndBlocksTo50.svg');
print(fb, svgPath, '-dsvg');
fprintf('Wrote: %s\n', svgPath);

assignin('base', 'FigS1F_AudioWaterData', struct('Sessions', allSessions, 'V', {V}, 'P', Pm, 'PerMouse', perMouse));

%% ================= 局部函数 =================
function sessions = iAudioSessions(DS, source, startPhase, endPhase, group, imagingCohort)
sessions = TransferLearning.DelayComparison.LightSessionTable(DS, "AudioWater", startPhase, endPhase);
sessions = sessions(isfinite(sessions.Performance) & sessions.NTrial > 0, :);
sessions.Source = repmat(source, height(sessions), 1);
sessions.Group = repmat(group, height(sessions), 1);
sessions.ImagingCohort = repmat(imagingCohort, height(sessions), 1);
end

function [PLine, PText] = iBarPair(ax, va, vb, cols, grpLabels, pVal, ylab)
hold(ax, 'on');
y = [mean(va), mean(vb)];
e = [iSEM(va), iSEM(vb)];
h = bar(ax, 1:2, y, 0.5, 'FaceColor', 'flat');
h.CData = cols;
h.EdgeColor = 'none';
h.LineWidth = 0.5;
setappdata(ax, 'BarPairData', struct('y', y, 'e', e, 'cols', cols));
ax.XTick = 1:2;
ax.XTickLabel = cellstr(grpLabels);
ylabel(ax, ylab);
iDrawErrorBars(ax, y, e, cols, 0.16);
EB = errorbar(ax, 1:2, y, [0 0], e, 'LineStyle', 'none', 'Color', 'none', 'CapSize', 0.01);
D = table(repmat(EB, 1, 1), repmat(EB, 1, 1), 1, 2, ...
	TransferLearning.Style.FormatPValueText(pVal), ...
	'VariableNames', ["ObjectA", "ObjectB", "IndexA", "IndexB", "Text"]);
[PLine,PText]=MATLAB.Graphics.PLine(D);
PLine.Tag="PLine";
PText.Tag="PText";
box(ax, 'off');
end

function iFixBarWidths(f, figWmm, lw)
drawnow;
fpx = getpixelposition(f);
barWmm = 3.0;
capHalfMm = 0.95;
for ax = findall(f, 'Type', 'axes').'
	apx = getpixelposition(ax);
	axesWmm = apx(3) / fpx(3) * figWmm;
	xSpan = diff(ax.XLim);
	set(findall(ax, 'Type', 'bar'), 'BarWidth', barWmm * xSpan / axesWmm);
	delete(findall(ax, 'Type', 'line', '-regexp', 'Tag', '^barWhisker|^barCap'));
	D = getappdata(ax, 'BarPairData');
	iDrawErrorBars(ax, D.y, D.e, D.cols, capHalfMm * xSpan / axesWmm, lw);
end
drawnow;
end

function iDrawErrorBars(ax, y, e, cols, capHalf, lw)
if nargin < 6
	lw = 1;
end
for k = 1:2
	yTopBar = y(k) + e(k);
	plot(ax, [k k k], [y(k) yTopBar yTopBar], '-', 'Color', cols(k, :), ...
		'LineWidth', lw, 'Tag', 'barWhisker');
	plot(ax, [k - capHalf, k, k + capHalf], [yTopBar yTopBar yTopBar], '-', ...
		'Color', cols(k, :), 'LineWidth', lw, 'Tag', 'barCap');
end
end

function iExactPaper(f, wCm, hCm)
f.PaperUnits = 'centimeters';
f.PaperSize = [wCm hCm];
f.PaperPosition = [0 0 wCm hCm];
f.PaperPositionMode = 'manual';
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
