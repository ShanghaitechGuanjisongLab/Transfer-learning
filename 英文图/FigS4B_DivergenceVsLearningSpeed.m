% FigS4B：散度（divergence）与学习速度（learning speed）的相关性（12 h 队列，合并层）。
% 由旧脚本 FigSup2_SlopeVsDivergenceAndReactivation.m 的「图 A」段拆出，一脚本一图。
%
% divergence = 首个 Transfer 光水会话 cue+1 s 的群体散度，
%   div = sqrt( sum(var(X,[],2)) / sum(mean(X,2).^2) )，X 为 细胞×试次 的 ZScore 响应（基线 1:24）。
% learning speed = 逐鼠 sigmoid 斜率，取自 TransferLearning.Metrics.LightWaterMetricData().Slope
%   （与主图 1C 的 Learning speed 同源）。
%
% 输出（\\Data-Server-2\个人数据\杨青宁\<yyyyMM>\）：
%   English_FigS4B_DivergenceVsLearningSpeed.svg
%
% 执行：直接 Run（脚本）

ThisDir = fileparts(mfilename('fullpath'));
if ~exist('UniExp.DataSet', 'class')
	PrjFile = fullfile(ThisDir, '..', 'Transferlearning.prj');
	if exist(PrjFile, 'file')
		matlab.project.loadProject(PrjFile);
	end
end
warning('off', 'UniExp:Exception:Block_must_warn');

%% ---------------- 数据 ----------------
ALB = TransferLearning.AudioLightBaseline();
SlopeT = TransferLearning.Metrics.LightWaterMetricData(ForceRebuild = false).Slope;
Divergence = iDivPhase(ALB, "Transfer");      % 只算 12 h 队列，与原脚本口径一致

[x, y] = iPair(Divergence.DivAll, Divergence.Mouse, "Transfer", SlopeT);
fprintf('FigS4B：12 h 队列 %d 只鼠（散度 × 学习速度）\n', sum(isfinite(x) & isfinite(y)));

%% ---------------- 作图（与 Fig1K 同一样式）----------------
PanelColor = TransferLearning.Color12h / 255;
Fig = iPanelFigure('English FigS4B divergence vs learning speed', 3.0, 4.0);
Ax = axes(Fig, 'Position', [0.225, 0.155, 0.705, 0.775]);
St = iPanel1K(Ax, x, y, PanelColor, '12 h', 'divergence', iCommonYLim({y}), true);
fprintf('  n = %d, ρ = %+.3f, p = %.4g\n', St.N, St.Rho, St.PValue);

SvgPath = TransferLearning.ExportStandardFigure(Fig, 1, 'English_FigS4B_DivergenceVsLearningSpeed.svg');
fprintf('Wrote: %s\n', SvgPath);

assignin('base', 'FigS4B_Stats', table("12 h", "All", St.N, St.Rho, St.PValue, ...
	'VariableNames', {'Group', 'Layers', 'N', 'Rho', 'PValue'}));
assignin('base', 'FigS4B_Divergence', Divergence);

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

%% ---------- divergence ----------
function T = iDivPhase(DS, phaseName)
%12 h：每鼠第一个 phaseName 相位里的 LightWater 会话
Tq = DS.TableQuery(["Mouse","DateTime","TrialUID","TrialIndex","Phase","Stimulus"]);
Tq = iNormTable(Tq);
mice = unique(Tq.Mouse);
Rows = cell(numel(mice), 1);
for i = 1:numel(mice)
	Tm = Tq(Tq.Mouse == mice(i) & Tq.Phase == string(phaseName) & Tq.Stimulus == "LightWater", :);
	if isempty(Tm)
		Rows{i} = iEmptyDiv();
		continue;
	end
	dt = min(Tm.DateTime);
	Tss = sortrows(Tq(Tq.Mouse == mice(i) & Tq.DateTime == dt & Tq.Stimulus == "LightWater", :), 'TrialIndex');
	Rows{i} = iDivOneSession(DS, mice(i), Tss);
end
T = vertcat(Rows{:});
T = T(T.Mouse ~= "", :);
end

function T = iDivOneSession(DS, mouseName, SessTbl)
%一个会话内：构建 1 s 响应矩阵，算合并 / L2-3 / L5 三套散度
T = iEmptyDiv();
if height(SessTbl) < 2, return; end
T.Mouse = string(mouseName);

trialUIDs = unique(uint64(SessTbl.TrialUID), 'stable');
if numel(trialUIDs) < 2, return; end
dt = SessTbl.DateTime(1);

[X, layers, cellUIDs] = iResponseMatrix(DS, mouseName, dt, trialUIDs);
if isempty(X) || size(X, 1) < 3, return; end

T.DivAll  = iDivergence(X);
T.NCells  = size(X, 1);
m23 = layers == "MOp2/3";
m5  = layers == "MOp5";
if sum(m23) >= 3, T.DivL23 = iDivergence(X(m23, :)); end
if sum(m5)  >= 3, T.DivL5  = iDivergence(X(m5,  :)); end
T.CellUID = numel(cellUIDs);
end

function [X, layers, cellUIDs] = iResponseMatrix(DS, mouseName, dt, trialUIDs)
%X = 细胞 × 试次 的 ZScore 响应（cue 后 1 s 那一个时间点）
sampleRate = 8;
idx1s = 4 * sampleRate;   % Xs 第 32 点 ≈ 0.96 s
X = []; layers = strings(0, 1); cellUIDs = uint64([]);

nts = DS.QueryNTS(struct('Stimulus', "LightWater", 'Mouse', string(mouseName), 'DateTime', dt), ...
	UniExp.Flags.ZScore, 1:24);
if iscell(nts), nts = nts{1}; end
if isempty(nts), return; end

nts = nts(ismember(uint64(nts.TrialUID), trialUIDs), :);
if isempty(nts), return; end
trialUIDs = trialUIDs(ismember(trialUIDs, unique(uint64(nts.TrialUID), 'stable')));
if numel(trialUIDs) < 2, return; end

allC = unique(uint64(nts.CellUID), 'stable');
tr = cell(numel(allC), 1);
keep = zeros(numel(allC), 1, 'uint64');
nk = 0;
for c = 1:numel(allC)
	rows = uint64(nts.CellUID) == allC(c);
	uid  = uint64(nts.TrialUID(rows));
	sig  = double(nts.TrialSignal(rows, :));
	[tf, loc] = ismember(trialUIDs, uid);
	if ~all(tf), continue; end
	so = sig(loc, :);
	if size(so, 2) < idx1s || any(~isfinite(so), 'all'), continue; end
	nk = nk + 1;
	tr{nk} = so;
	keep(nk) = allC(c);
end
if nk < 3, return; end
tr = tr(1:nk); keep = keep(1:nk);

X = zeros(nk, numel(trialUIDs));
for c = 1:nk
	X(c, :) = tr{c}(:, idx1s).';
end
cellUIDs = keep;

CellTbl = DS.Cells(:, {'Mouse','CellUID','ZLayer'});
CellTbl.Mouse = string(CellTbl.Mouse);
CellTbl.CellUID = uint64(CellTbl.CellUID);
CellTbl.ZLayer = string(CellTbl.ZLayer);
mc = CellTbl(CellTbl.Mouse == string(mouseName), :);
[has, loc] = ismember(cellUIDs, mc.CellUID);
layers = strings(nk, 1);
layers(has) = mc.ZLayer(loc(has));
end

function div = iDivergence(X)
totalSignal = sum(mean(X, 2).^2);
totalNoise  = sum(var(X, [], 2));
if totalSignal > 0
	div = sqrt(totalNoise / totalSignal);
else
	div = NaN;
end
end

function T = iEmptyDiv()
T = table("", nan, nan, nan, 0, 0, ...
	'VariableNames', {'Mouse','DivAll','DivL23','DivL5','NCells','CellUID'});
end

function T = iNormTable(T)
T.Mouse = string(T.Mouse);
T.Phase = string(T.Phase);
T.Stimulus = string(T.Stimulus);
T.DateTime = datetime(T.DateTime);
if ~isempty(T.DateTime.TimeZone)
	T.DateTime.TimeZone = '';
end
end
