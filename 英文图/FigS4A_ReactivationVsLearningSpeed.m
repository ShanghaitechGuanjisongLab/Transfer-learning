% FigS4A：复用率（reactivation）与学习速度（learning speed）的相关性（12 h 队列，合并层）。
% 由旧脚本 FigSup2_SlopeVsDivergenceAndReactivation.m 的「图 B」段拆出，一脚本一图。
%
% reactivation = P(Transfer active | Learned active) @ cue+1 s（活跃判据 cue+1 s > 基线均值+3σ），
%   两层按 learned-active 细胞数加权合并成一个每鼠值。
% learning speed = 逐鼠 sigmoid 斜率，取自 TransferLearning.Metrics.LightWaterMetricData().Slope
%   （与主图 1C 的 Learning speed 同源）。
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
SlopeT = TransferLearning.Metrics.LightWaterMetricData(ForceRebuild = false).Slope;
Reactivation = iBuildProb_TransferGivenLearnedAudio_1s_PerMouseLayer( ...
	DataSet = ALB, Source = "AudioLightBaseline", RequireHitMiss = false);
if isempty(Reactivation)
	error('FigS4A:EmptyReactivation', '12 h 队列没有可计算的重激活率。');
end
Reactivation.PAll = iWeightedPTL(Reactivation);

[x, y] = iPair(Reactivation.PAll, Reactivation.Mouse, "Transfer", SlopeT);
fprintf('FigS4A：12 h 队列 %d 只鼠（重激活 × 学习速度）\n', sum(isfinite(x) & isfinite(y)));

%% ---------------- 作图（与 Fig1K 同一样式）----------------
PanelColor = TransferLearning.Color12h / 255;
Fig = iPanelFigure('English FigS4A reactivation vs learning speed', 3.0, 4.0);
Ax = axes(Fig, 'Position', [0.225, 0.155, 0.705, 0.775]);
St = iPanel1K(Ax, x, y, PanelColor, '12 h', 'reactivation', iCommonYLim({y}), true);
fprintf('  n = %d, ρ = %+.3f, p = %.4g\n', St.N, St.Rho, St.PValue);

SvgPath = TransferLearning.ExportStandardFigure(Fig, 1, 'English_FigS4A_ReactivationVsLearningSpeed.svg');
fprintf('Wrote: %s\n', SvgPath);

assignin('base', 'FigS4A_Stats', table("12 h", "All", St.N, St.Rho, St.PValue, ...
	'VariableNames', {'Group', 'Layers', 'N', 'Rho', 'PValue'}));
assignin('base', 'FigS4A_Reactivation', Reactivation);

%% ================= 局部函数 =================
function [x, y] = iPair(val, mouseNames, slopeGroup, SlopeT)
%把细胞指标与 learning speed 按鼠名对齐（只在同一队列内匹配）
x = double(val(:));
y = nan(size(x));
Sg = SlopeT(string(SlopeT.Group) == string(slopeGroup), :);
[has, loc] = ismember(string(mouseNames(:)), string(Sg.Mouse));
y(has) = double(Sg.Slope(loc(has)));
end

function st = iPanel1K(ax, x, y, col, ttl, xlab, yLim, doYLabel)
%与 Fig1K 完全一致的单面板散点样式：实心圆点 + 淡灰拟合线 + 左上角 ρ/p + 彩色粗标题
x = double(x(:)); y = double(y(:));
ok = isfinite(x) & isfinite(y);
x = x(ok); y = y(ok);
n = numel(x);
hold(ax, 'on');

plot(ax, x, y, 'o', 'MarkerSize', 3.6, 'MarkerFaceColor', col, 'MarkerEdgeColor', 'none');

rho = NaN; pv = NaN;
if n >= 3 && std(x) > 0 && std(y) > 0
	pFit = polyfit(x, y, 1);
	xf = linspace(min(x), max(x), 60).';
	hFit = plot(ax, xf, polyval(pFit, xf), '-', 'Color', [0.62 0.62 0.62], 'LineWidth', 0.5);
	setappdata(hFit, 'TransferLearningPreserveLineWidth', true);
	[rho, pv] = corr(x, y, 'Type', 'Spearman');
end

ax.Box = 'off';
ax.LineWidth = 0.75;
ax.TickDir = 'out';
ax.TickLength = [0.025 0.025];
ax.FontSize = 6;
if n > 0 && std(x) > 0
	xPad = 0.06 * (max(x) - min(x));
	xlim(ax, [min(x) - xPad, max(x) + xPad]);
end
ylim(ax, yLim);
xlabel(ax, xlab);
if doYLabel
	ylabel(ax, 'learning speed');
end
title(ax, ttl, 'Color', col, 'FontWeight', 'bold', 'FontSize', 6);

if isfinite(rho)
	star = '';
	if pv < 0.05, star = ' *'; end
	if pv < 1e-3
		labelStr = {sprintf('\\rho = %.2f%s', rho, star), 'p < 0.001'};
	elseif pv < 0.01
		labelStr = {sprintf('\\rho = %.2f%s', rho, star), sprintf('p = %.3f', pv)};
	else
		labelStr = {sprintf('\\rho = %.2f%s', rho, star), sprintf('p = %.2f', pv)};
	end
	text(ax, 0.04, 0.96, labelStr, 'Units', 'normalized', 'FontSize', 6, ...
		'Color', [0.1 0.1 0.1], 'HorizontalAlignment', 'left', 'VerticalAlignment', 'top');
end
st = struct('N', n, 'Rho', rho, 'PValue', pv);
end

function f = iPanelFigure(name, wCm, hCm)
%固定画布与纸张尺寸（cm），与 Fig1K 同一套尺寸逻辑
f = figure('Color', 'w', 'Name', name, 'Units', 'centimeters');
f.Position(3:4) = [wCm hCm];
f.PaperUnits = 'centimeters';
f.PaperSize = [wCm hCm];
f.PaperPosition = [0 0 wCm hCm];
f.PaperPositionMode = 'manual';
end

function yl = iCommonYLim(YV)
%顶部多留空间给 ρ/p 文字，避免压住散点
v = cellfun(@(x) x(isfinite(x)), YV, 'UniformOutput', false);
v = vertcat(v{:});
yl = [0, max(v) * 1.45];
end

function p = iWeightedPTL(R)
%两层按 learned-active 细胞数加权合并成一个每鼠 P(T|L)
n23 = double(R.NLearnedActive23);  n5 = double(R.NLearnedActive5);
n23(~isfinite(n23)) = 0;           n5(~isfinite(n5)) = 0;
w23 = n23 .* double(R.Prob23);
w5  = n5  .* double(R.Prob5);
w23(~isfinite(w23)) = 0;           w5(~isfinite(w5)) = 0;
nTot = n23 + n5;
p = (w23 + w5) ./ nTot;
p(nTot == 0) = NaN;
end
