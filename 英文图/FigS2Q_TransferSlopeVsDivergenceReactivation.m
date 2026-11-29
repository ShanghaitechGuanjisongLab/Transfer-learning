% 英文图S2Q：Transfer 12 h队列的Sigmoid slope与Divergence/Reactivation相关性。
% 左：Divergence = 首个Transfer光水会话cue+1 s全部细胞的sqrt(Σvar/Σmean²)，复用CollectSlopeMetrics。
% 右：Reactivation = P(Transfer active | Learned active)，活跃判据为cue+1 s > 基线均值+3σ；两层按learned-active细胞数加权合并。
% 两图均每鼠一点，不分层；散点用Color12h，灰色拟合线，双侧Spearman统计。

ThisDir = fileparts(mfilename('fullpath'));
if ~exist('UniExp.DataSet', 'class')
	PrjFile = fullfile(ThisDir, '..', 'Transferlearning.prj');
	if exist(PrjFile, 'file')
		matlab.project.loadProject(PrjFile);
	end
end

%% 逐鼠指标
Metrics = TransferLearning.DelayComparison.CollectSlopeMetrics("Undelayed");
DivergenceTable = Metrics.Divergence(string(Metrics.Divergence.Group) == "Transfer", :);
ReactivationTable = iBuildProb_TransferGivenLearnedAudio_1s_PerMouseLayer( ...
	DataSet=TransferLearning.AudioLightBaseline(), RequireHitMiss=false);
assert(~isempty(ReactivationTable), 'FigS2Q:EmptyReactivation', 'Transfer 12 h队列没有可计算的重激活率。');

ReactivationTable.Reactivation = WeightedReactivation(ReactivationTable);
Slope = DivergenceTable(:, ["Mouse", "Slope"]);
DivergenceData = DivergenceTable(:, ["Mouse", "Divergence", "Slope"]);
ReactivationData = innerjoin(Slope, ReactivationTable(:, ["Mouse", "Reactivation"]), 'Keys', 'Mouse');

%% 两个相关散点
Fig = figure('Color', 'w', 'Name', 'FigS2Q transfer slope vs divergence and reactivation');
Fig.Units = 'centimeters';
Fig.Position(3:4) = [9, 8];
Layout = tiledlayout(Fig, 1, 2, TileSpacing='tight', Padding='tight');
title(Layout, sprintf('Transfer 12 h; n = %d mice', height(DivergenceData)));
PointColor = TransferLearning.Color12h / 255;
FitColor = [0.5 0.5 0.5];
Stats = table(strings(2, 1), zeros(2, 1), nan(2, 1), nan(2, 1), ...
	'VariableNames', {'Metric', 'N', 'Rho', 'PValue'});

Ax = nexttile(Layout, 1);
Stats(1, :) = PlotCorrelation(Ax, DivergenceData.Divergence, DivergenceData.Slope, PointColor, FitColor, 'Divergence');
ylabel(Ax, 'Sigmoid slope');
Ax = nexttile(Layout, 2);
Stats(2, :) = PlotCorrelation(Ax, ReactivationData.Reactivation, ReactivationData.Slope, PointColor, FitColor, 'Reactivation');
Stats.Metric = ["Divergence"; "Reactivation"];
Axes = findall(Fig, 'Type', 'axes');
MATLAB.Graphics.UnifyAxesLims(Axes(:), @ylim);

SvgPath = TransferLearning.ExportStandardFigure(Fig, 2, 'English_FigS2Q_TransferSlopeVsDivergenceReactivation.svg');
fprintf('Wrote: %s\n', SvgPath);
disp(Stats);
assignin('base', 'FigS2Q_TransferDivergence', DivergenceData);
assignin('base', 'FigS2Q_TransferReactivation', ReactivationData);
assignin('base', 'FigS2Q_TransferStats', Stats);
assignin('base', 'FigS2Q_TransferSvgPath', SvgPath);

function Reactivation = WeightedReactivation(R)
N23 = R.NLearnedActive23;
N5 = R.NLearnedActive5;
N23(~isfinite(N23)) = 0;
N5(~isfinite(N5)) = 0;
W23 = N23 .* R.Prob23;
W5 = N5 .* R.Prob5;
W23(~isfinite(W23)) = 0;
W5(~isfinite(W5)) = 0;
NTotal = N23 + N5;
Reactivation = (W23 + W5) ./ NTotal;
Reactivation(NTotal == 0) = NaN;
end

function Stats = PlotCorrelation(Ax, X, Y, PointColor, FitColor, XLabel)
hold(Ax, 'on');
Use = isfinite(X) & isfinite(Y);
X = double(X(Use));
Y = double(Y(Use));
scatter(Ax, X, Y, 10, PointColor, 'o', 'filled', LineWidth=0.2);
box(Ax, 'off');
xlabel(Ax, XLabel);
Rho = NaN;
PValue = NaN;
if numel(X) >= 3 && std(X) > 0 && std(Y) > 0
	[Rho, PValue] = corr(X, Y, Type='Spearman');
	Fit = polyfit(X, Y, 1);
	XFit = linspace(min(X), max(X), 2);
	plot(Ax, XFit, polyval(Fit, XFit), '-', Color=FitColor, LineWidth=1);
end
% 统计放在图注行，避免压住散点或拟合线；仍位于各自面板上方。
TitleHandle = get(Ax, 'Title');
TitleHandle.String = sprintf('ρ = %.3f; %s', Rho, FormatPValue(PValue));
TitleHandle.FontWeight = 'normal';
TitleHandle.Units = 'normalized';
TitleHandle.HorizontalAlignment = 'left';
TitleHandle.Position(1) = 0.04;
Stats = table(string(XLabel), numel(X), Rho, PValue, ...
	'VariableNames', {'Metric', 'N', 'Rho', 'PValue'});
end

function Text = FormatPValue(PValue)
if ~isfinite(PValue)
	Text = 'p = NaN';
elseif PValue < 0.001
	Text = 'p < 0.001';
elseif PValue < 0.01
	Text = sprintf('p = %.3f', PValue);
else
	Text = sprintf('p = %.2f', PValue);
end
end
