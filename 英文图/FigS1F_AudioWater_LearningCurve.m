% FigS1F：Undelayed光→声声水Naive/Transfer学习曲线。
% Naive来自AudioLightBaseline和ALPureBehavior的Naive→Learned声水阶段；
% Transfer来自LightAudioBaseline和LAPureBehavior的Transfer→Final声水阶段。
% 仅使用AudioWater回合；每个Mouse×DateTime先计算命中率，再跨鼠汇总。
% 显示前7个block的跨鼠均值±SEM；组效应采用含小鼠随机截距的LMM。
%
% 输出（SVG）：
%   English_FigS1F_AudioWater_NaiveVsTransfer_LearningCurve.svg

thisDir = fileparts(mfilename('fullpath'));
if ~exist('UniExp.DataSet', 'class')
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
maxBlock = 7;

for k = 1:2
	use = allSessions.Group == cohorts(k);
	fprintf('%s：%d 只鼠，%d 个会话\n', cohorts(k), numel(unique(allSessions.Mouse(use))), nnz(use));
end

MU = cell(1, 2);
SEM = cell(1, 2);
X = cell(1, 2);
for k = 1:2
	use = allSessions.Group == cohorts(k) & allSessions.Block <= maxBlock;
	Sg = allSessions(use, :);
	mu = nan(1, maxBlock);
	se = nan(1, maxBlock);
	for b = 1:maxBlock
		y = double(Sg.Performance(Sg.Block == b));
		if isempty(y), continue; end
		mu(b) = mean(y, 'omitnan');
		se(b) = std(y, 'omitnan') / sqrt(numel(y));
	end
	X{k} = 1:maxBlock;
	MU{k} = mu;
	SEM{k} = se;
	SEM{k}(~isfinite(SEM{k})) = 0;
	fprintf('  %s 前 %d block 均值 %s\n', cohorts(k), maxBlock, mat2str(round(mu, 3)));
end

sessions7 = allSessions(allSessions.Block <= maxBlock, :);
pGroup = TransferLearning.Style.TwoWayAnovaGroupPValue(sessions7, 'Performance', 'Block', 'Group', 'Mouse');
pAll = TransferLearning.Style.TwoWayAnovaGroupPValue(allSessions, 'Performance', 'Block', 'Group', 'Mouse');
fprintf('LMM Group p：block 1-%d = %.4g；全部 block = %.4g\n', maxBlock, pGroup, pAll);
%% 

figScale = 2;
figWmm = 35;
figHmm = 40;
f = figure('Color', 'w', 'Name', [TransferLearning.FigureId(mfilename), ' AudioWater learning curve (blocks 1-7)']);
f.Units = 'centimeters';
f.Position(3:4) = [figWmm, figHmm] / 10 * figScale;
hold on;
ax=gca;

hPt = gobjects(2, 1);
for k = 1:2
	hPt(k) = plot(ax, X{k}, MU{k}, '-', Color=groupColor(k, :), LineWidth=1, Tag='connLine', Marker='.', MarkerSize=TransferLearning.OtherScatterSize*figScale, MarkerFaceColor=groupColor(k, :), MarkerEdgeColor='none', DisplayName=cohorts(k));
	iErrorBarCurve(ax, X{k}, MU{k}, SEM{k}, groupColor(k, :), figWmm);
end

xlabel(ax, 'Block');
ylabel(ax, 'Hit rate');
box(ax, 'off');

if pGroup < 0.05
	upBoth = 0;
	for k = 1:2
		upBoth = max(upBoth, max(MU{k} + SEM{k}));
	end
	yPLine = upBoth + 0.08;
	plot(ax, [1, maxBlock], [yPLine, yPLine], 'k-', 'LineWidth', 1);
	text(ax, (1 + maxBlock) / 2, yPLine*1.1, ...
		TransferLearning.Style.FormatPValueText(pGroup), ...
		'HorizontalAlignment', 'center', 'VerticalAlignment', 'top', AffectAutoLimits=true);
end

lg = legend(ax, hPt, cellstr(cohorts), 'Location', 'southeast', 'NumColumns', 1);
lg.Box = 'off';
title('🔊💧');
TransferLearning.ApplyStandardExportStyle(f, figScale);
set(findall(f, 'Type', 'line', '-regexp', 'Tag', '^errBar'), 'LineWidth', 0.5 * figScale);
ax.YLim(1)=0;
ax.XTick(ax.XTick<1)=[];
ax.YTick(ax.YTick>1.1)=[];
svgPath = TransferLearning.StandardFigureSvgPath(['English_', TransferLearning.FigureId(mfilename), '_AudioWater_NaiveVsTransfer_LearningCurve.svg']);
print(f, svgPath, '-dsvg');

%% ================= 局部函数 =================
function sessions = iAudioSessions(DS, source, startPhase, endPhase, group, imagingCohort)
sessions = TransferLearning.DelayComparison.LightSessionTable(DS, "AudioWater", startPhase, endPhase);
sessions = sessions(isfinite(sessions.Performance) & sessions.NTrial > 0, :);
sessions.Source = repmat(source, height(sessions), 1);
sessions.Group = repmat(group, height(sessions), 1);
sessions.ImagingCohort = repmat(imagingCohort, height(sessions), 1);
end

function iErrorBarCurve(ax, x, y, e, col, figWmm)
apx = getpixelposition(ax);
fpx = getpixelposition(ancestor(ax, 'figure'));
xSpan = diff(ax.XLim);
axesWmm = apx(3) / fpx(3) * figWmm;
capHalf = 0.60 * xSpan / axesWmm;
for k = 1:numel(x)
	if ~(e(k) > 0)
		continue;
	end
	yLo = y(k) - e(k);
	yHi = y(k) + e(k);
	xs = [x(k) - capHalf, x(k) + capHalf, x(k), x(k), x(k) - capHalf, x(k) + capHalf];
	ys = [yHi, yHi, yHi, yLo, yLo, yLo];
	plot(ax, xs, ys, '-', 'Color', col, 'LineWidth', 1, 'Tag', 'errBar');
end
end

function iExactPaper(f, wCm, hCm)
f.PaperUnits = 'centimeters';
f.PaperSize = [wCm hCm];
f.PaperPosition = [0 0 wCm hCm];
f.PaperPositionMode = 'manual';
end
