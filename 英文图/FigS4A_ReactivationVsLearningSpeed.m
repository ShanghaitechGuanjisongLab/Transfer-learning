% FigS4A：MOp2/3、MOp5 的重激活率与学习速度相关性（12 h 队列）。
% reactivation = P(Transfer active | Learned active) @ cue+1 s（cue+1 s > 基线均值+3σ）。
% learning speed 与主图 1C 完全一致：无惩罚逐 trial logistic 回归，使用相同数据窗和排除规则。
% 两个 tile 分别计算层内重激活率与逐鼠斜率的 Spearman 相关。
%
% 输出（\\Data-Server-2\个人数据\杨青宁\<yyyyMM>\）：
%   English_FigS4A_ReactivationVsLearningSpeed.svg
%
% 执行：直接 Run（脚本）

ThisDir = fileparts(mfilename('fullpath'));
if ~exist('UniExp.DataSet', 'class')
	PrjFile = fullfile(ThisDir, '..', 'Transferlearning.prj');
	if exist(PrjFile, 'file')
		matlab.project.loadProject(PrjFile);
	end
end
if isempty(which('iBuildProb_TransferGivenLearnedAudio_1s_PerMouseLayer'))
	addpath(ThisDir);
end
warning('off', 'UniExp:Exception:Block_must_warn');

%% ---------------- 数据 ----------------
ALB = TransferLearning.AudioLightBaseline();
[~, ~, SlopeT] = TransferLearning.Metrics.Fig1BehaviorTrialData();
Reactivation = iBuildProb_TransferGivenLearnedAudio_1s_PerMouseLayer( ...
	DataSet = ALB, Source = "AudioLightBaseline", RequireHitMiss = false);
if isempty(Reactivation)
	error([TransferLearning.FigureId(mfilename), ':EmptyReactivation'], '12 h 队列没有可计算的重激活率。');
end

%% ---------------- 作图：MOp2/3 与 MOp5 两个 tile ----------------
PanelColor = TransferLearning.Color12h / 255;
LayerNames = ["MOp2/3", "MOp5"];
ProbabilityFields = ["Prob23", "Prob5"];
Fig = figure(Color='w', Name=['English ', TransferLearning.FigureId(mfilename), ' reactivation vs learning speed'], Units='centimeters');
Fig.Position(3:4) = [3.5, 4];
Layout = tiledlayout(Fig, 1, 2, TileSpacing='tight', Padding='tight');
Axes = gobjects(1, 2);
PointHandles = gobjects(1, 2);
Stats = table();
for LayerIndex = 1:2
	[x, y] = iPair(Reactivation.(ProbabilityFields(LayerIndex)), Reactivation.Mouse, "Transfer", SlopeT);
	Ax = nexttile(Layout, LayerIndex);
	[St, PointHandles(LayerIndex)] = iPlotLayer(Ax, x, y, PanelColor, LayerNames(LayerIndex));
	Axes(LayerIndex) = Ax;
	Stats = [Stats; table("12 h", LayerNames(LayerIndex), St.N, St.Rho, St.PValue, ...
		'VariableNames', {'Group', 'Layers', 'N', 'Rho', 'PValue'})]; %#ok<AGROW>
	fprintf('%s：n = %d, R = %+.3f, p = %.4g\n', LayerNames(LayerIndex), St.N, St.Rho, St.PValue);
end
xlabel(Layout, 'Reactivation');
ylabel(Layout, 'Learning speed');
title(Layout,'Transfer💡');
TransferLearning.ApplyStandardExportStyle(Fig,1);
MATLAB.Graphics.UnifyAxesLims(Axes,@ylim);
Axes(2).YAxis.Visible=false;
for PointHandle = PointHandles(:).'
	PointHandle.SizeData = 10;
end

SvgPath = TransferLearning.StandardFigureSvgPath(['English_', TransferLearning.FigureId(mfilename), '_ReactivationVsLearningSpeed.svg']);
print(Fig, SvgPath, '-dsvg');

%% ================= 局部函数 =================
function [x, y] = iPair(val, mouseNames, slopeGroup, SlopeT)
%把细胞指标与 learning speed 按鼠名对齐（只在同一队列内匹配）
x = double(val(:));
y = nan(size(x));
Sg = SlopeT(string(SlopeT.Group) == string(slopeGroup), :);
[has, loc] = ismember(string(mouseNames(:)), string(Sg.Mouse));
y(has) = double(Sg.Slope(loc(has)));
end

function [St, PointHandle] = iPlotLayer(Ax, X, Y, Color, LayerName)
Use = isfinite(X) & isfinite(Y);
X = double(X(Use));
Y = double(Y(Use));
N = numel(X);
hold(Ax, 'on');
PointHandle = scatter(Ax, X, Y, 5, Color, 'o', 'filled', LineWidth=0.2);
if N >= 2 && std(X) > 0
	P = polyfit(X, Y, 1);
	XFit = linspace(min(X), max(X), 60).';
	plot(Ax, XFit, polyval(P, XFit), '-', Color=[0.62 0.62 0.62], LineWidth=0.5);
end
if N >= 3 && std(X) > 0 && std(Y) > 0
	[Rho, PValue] = corr(X, Y, Type='Spearman');
else
	Rho = NaN;
	PValue = NaN;
end
Ax.Box = 'off';
title(Ax, LayerName);
text(Ax, 0.96, 0.96, sprintf('R = %.2f\n%s', Rho, iPLabel(PValue)), Units='normalized', ...
	HorizontalAlignment='right', VerticalAlignment='top');
St = struct('N', N, 'Rho', Rho, 'PValue', PValue);
end

function Text = iPLabel(PValue)
Text = TransferLearning.Style.FormatPValueText(PValue);
end
