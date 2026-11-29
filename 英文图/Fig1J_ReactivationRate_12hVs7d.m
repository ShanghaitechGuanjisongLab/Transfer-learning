% Fig1J：12 h vs 7 d 的 reactivation 率对比
%
% Reactivation = P(Transfer active | Learned active) @ cue + 1 s
%   L = Learned 阶段声水（AudioWater）1 s 处 > 基线均值 + 3σ
%   T = Transfer 首个纯光水（LightWater）session，同判据
% 小鼠层面：MOp2/3 与 MOp5 的 P(T|L) 按 learned-active 细胞数加权合并成每鼠一个值。
% 组间比较：ranksum（12 h = AudioLightBaseline，n=11；7 d = Vacation7，n=6）。
%
% 口径与 中文图/Fig46D_Vacation7VsCtrl_ReactivationRate.m 的上面板（Reactivation）一致，
% 样式对齐 1C 的两柱图（无边框柱 + 逐鼠散点 + 单向 SEM + 括号上写 p）。
%
% 样式：BarScatterCompare + MouseScatter + Graphics.PLine（12 h/7 d语义色，双侧秩和p）。
% 输出：English_Fig1J_ReactivationRate_12hVs7d.svg（40 × 80 mm，Scale 2）。


%% 数据
CtrlDS = TransferLearning.AudioLightBaseline();
V7DS = TransferLearning.Vacation7();

RCtrl = iBuildProb_TransferGivenLearnedAudio_1s_PerMouseLayer( ...
	DataSet=CtrlDS, Source="AudioLightBaseline", RequireHitMiss=false);
RV7 = iBuildProb_TransferGivenLearnedAudio_1s_PerMouseLayer( ...
	DataSet=V7DS, Source="Vacation7", RequireHitMiss=false);
if isempty(RCtrl) || isempty(RV7)
	error('Fig1J:EmptyBuild', 'P(T|L) 构建返回空表。');
end

p12 = iWeightedPTL(RCtrl);  p12 = p12(isfinite(p12));
p7d = iWeightedPTL(RV7);    p7d = p7d(isfinite(p7d));

pv = iRS(p12, p7d);
fprintf('\n=== Fig1J reactivation P(T|L) ===\n');
fprintf('12 h : mice n=%2d  mean=%.3f  SEM=%.3f\n', numel(p12), mean(p12), iSEM(p12));
fprintf('7 d  : mice n=%2d  mean=%.3f  SEM=%.3f\n', numel(p7d), mean(p7d), iSEM(p7d));
fprintf('ranksum p = %.4g\n', pv);
fprintf('learned-active cells: 12 h=%d  7 d=%d\n', ...
	sum(RCtrl.NLearnedActive23 + RCtrl.NLearnedActive5, 'omitnan'), ...
	sum(RV7.NLearnedActive23 + RV7.NLearnedActive5, 'omitnan'));

%% 绘图：BarScatterCompare + Graphics.PLine
f = figure('Color', 'w', 'Name', 'English Fig1J Reactivation 12h vs 7d');
f.Units = 'centimeters';
f.Position(3:4) = [5,6];
hold on;
ax = gca;

vals = {p12, p7d};
cols = [TransferLearning.Color12h; TransferLearning.Color7d] / 255;
labels = ["12h", "7d"];

[~, ~, Bars, ErrorBars] = UniExp.BarScatterCompare(vals, UniExp.Flags.empty, UniExp.Flags.empty, ax, UniExp.Flags.IndividualErrorbars);
iApplySemanticColors(Bars, ErrorBars, cols);
hold(ax, 'on');
ScatterHandles = gobjects(1, 2);
for k = 1:2
	ScatterHandles(k) = TransferLearning.MouseScatter(ax, k, vals{k}, cols(k, :));
end
ax.XTick = 1:2;
ax.XTickLabel = cellstr(labels);
ylabel(ax, 'Reactivation');
title('💡💧12 h vs 7 d');
box(ax, 'off');
iDrawScatterPLines(ScatterHandles, pv);

svgPath = TransferLearning.ExportStandardFigure(f, 2, 'English_Fig1J_ReactivationRate_12hVs7d.svg');
fprintf('Wrote: %s\n', svgPath);

%% ================= 局部函数 =================
function p = iWeightedPTL(R)
% 两层按 learned-active 细胞数加权合并成一个每鼠 P(T|L)
n23 = R.NLearnedActive23;  n5 = R.NLearnedActive5;
n23(~isfinite(n23)) = 0;   n5(~isfinite(n5)) = 0;
w23 = n23 .* R.Prob23;     w5 = n5 .* R.Prob5;
w23(~isfinite(w23)) = 0;   w5(~isfinite(w5)) = 0;
nTot = n23 + n5;
p = (w23 + w5) ./ nTot;
p(nTot == 0) = NaN;
end

function p = iRS(a, b)
[p, ~] = TransferLearning.BehaviorSessions.iRanksumSafe(a, b);
end

function s = iSEM(x)
x = double(x(:)); x = x(isfinite(x));
if isempty(x), s = NaN; else, s = std(x) / sqrt(numel(x)); end
end

function iApplySemanticColors(Bars, ErrorBars, Colors)
if isscalar(Bars)
	Bars.FaceColor = 'flat';
	Bars.CData = Colors(1:numel(Bars.YData), :);
else
	for BarIndex = 1:numel(Bars)
		Bars(BarIndex).FaceColor = Colors(BarIndex, :);
	end
end
for Bar = Bars(:)'
	Bar.EdgeColor = 'none';
	if isprop(Bar, 'BaseLine') && isgraphics(Bar.BaseLine)
		Bar.BaseLine.Visible = 'off';
	end
end
if istable(ErrorBars) && ismember('Object', ErrorBars.Properties.VariableNames)
	for ErrorIndex = 1:height(ErrorBars)
		ErrorBar = ErrorBars.Object(ErrorIndex);
		if isgraphics(ErrorBar) && ErrorIndex <= size(Colors, 1)
			ErrorBar.Color = Colors(ErrorIndex, :);
		end
	end
end
end

function iDrawScatterPLines(ScatterHandles, PValue)
ObjectA = ScatterHandles(1);
ObjectB = ScatterHandles(2);
[~, IndexA] = max(ObjectA.YData);
[~, IndexB] = max(ObjectB.YData);
Descriptors = table(ObjectA, ObjectB, IndexA, IndexB, string(iFormatPValue(PValue)), 0, ...
	VariableNames={'ObjectA', 'ObjectB', 'IndexA', 'IndexB', 'Text', 'ExtraOffset'});
[PLines, PTexts] = MATLAB.Graphics.PLine(Descriptors);
for LineIndex = 1:numel(PLines)
	PLines(LineIndex).Tag = 'PLine';
	PTexts(LineIndex).Tag = 'PText';
end
end

function Text = iFormatPValue(PValue)
if ~isfinite(PValue) || PValue >= 0.05
	Text = 'n.s.';
elseif PValue < 0.001
	Text = 'p < 0.001';
else
	Text = sprintf('p = %.3f', PValue);
end
end
