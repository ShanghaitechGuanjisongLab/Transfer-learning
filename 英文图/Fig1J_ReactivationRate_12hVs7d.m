% Fig1J：12 h vs 7 d 的 reactivation 率对比
%
% Reactivation = P(Transfer active | Learned active) @ cue + 1 s
%   L = Learned 阶段声水（AudioWater）1 s 处 > 基线均值 + 3σ
%   T = Transfer 首个纯光水（LightWater）session，同判据
% 小鼠层面：MOp2/3 与 MOp5 的 P(T|L) 按 learned-active 细胞数加权合并成每鼠一个值。


%% 数据
CtrlDS = TransferLearning.AudioLightBaseline();
V7DS = TransferLearning.Vacation7();

RCtrl = iBuildProb_TransferGivenLearnedAudio_1s_PerMouseLayer( ...
	DataSet=CtrlDS, Source="AudioLightBaseline", RequireHitMiss=false);
RV7 = iBuildProb_TransferGivenLearnedAudio_1s_PerMouseLayer( ...
	DataSet=V7DS, Source="Vacation7", RequireHitMiss=false);
if isempty(RCtrl) || isempty(RV7)
	error([TransferLearning.FigureId(mfilename), ':EmptyBuild'], 'P(T|L) 构建返回空表。');
end

p12 = iWeightedPTL(RCtrl);  p12 = p12(isfinite(p12));
p7d = iWeightedPTL(RV7);    p7d = p7d(isfinite(p7d));

fprintf(['\n=== ', TransferLearning.FigureId(mfilename), ' reactivation P(T|L) ===\n']);
fprintf('12 h : mice n=%2d  mean=%.3f  SEM=%.3f\n', numel(p12), mean(p12), iSEM(p12));
fprintf('7 d  : mice n=%2d  mean=%.3f  SEM=%.3f\n', numel(p7d), mean(p7d), iSEM(p7d));
fprintf('learned-active cells: 12 h=%d  7 d=%d\n', ...
	sum(RCtrl.NLearnedActive23 + RCtrl.NLearnedActive5, 'omitnan'), ...
	sum(RV7.NLearnedActive23 + RV7.NLearnedActive5, 'omitnan'));

%% 绘图
f = figure('Color', 'w', 'Name', ['English ', TransferLearning.FigureId(mfilename), ' Reactivation Transfer vs Gap7d']);
f.Units = 'centimeters';
f.Position(3:4) = [5,6];
hold on;
ax = gca;

vals = {p12, p7d};
cols = [TransferLearning.Color12h; TransferLearning.Color7d] / 255;
labels = [" Transfer", "    Gap7d"];

[Comparison, RetuneCaps] = TransferLearning.Style.PlotBehaviorBarPair(ax, vals, cols, labels, 'Reactivation');
pv = Comparison.PValue;
fprintf('双侧独立样本 t 检验 p = %.6g\n', pv);
title('💡💧');
TransferLearning.ApplyStandardExportStyle(f, 2);
MATLAB.Graphics.PLineRetune(Comparison.PLine, Comparison.PText);
RetuneCaps();
if exist('SkipFigurePrint','var') && SkipFigurePrint
	return;
end
svgPath = TransferLearning.StandardFigureSvgPath(['English_', TransferLearning.FigureId(mfilename), '_ReactivationRate_12hVs7d.svg']);
print(f, svgPath, '-dsvg');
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

function s = iSEM(x)
[~, s] = MATLAB.DataFun.MeanSem(x);
end
