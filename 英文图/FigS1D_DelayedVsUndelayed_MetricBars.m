% FigS1D：延迟与无延迟声→光迁移的Blocks to 50%和sigmoid slope柱图。
% Undelayed使用ALPureBehavior纯行为队列；Delayed使用A2L_L_0928。
% Blocks to 50%由每鼠会话级命中率计算；sigmoid slope由每鼠逐trial二值结果拟合。
% sigmoid下限固定0、上限固定1，含Jeffreys/Fisher信息惩罚和log(k)弱惩罚。
% 两项指标均采用非配对ranksum检验。
%
% 输出（SVG）：
%   English_FigS1D_DelayedVsUndelayed_MetricBars_BlocksTo50AndSlope.svg

thisDir = fileparts(mfilename('fullpath'));
if ~exist('UniExp.DataSet', 'class') || isempty(which('TransferLearning.DelayComparison.LightSessionTable'))
	prjFile = fullfile(thisDir, '..', 'Transferlearning.prj');
	if exist(prjFile, 'file'), matlab.project.loadProject(prjFile); end
end
warning('off', 'UniExp:Exception:Block_must_warn');

Tu = TransferLearning.DelayComparison.LightSessionTable(TransferLearning.ALPureBehavior(), ...
	"LightWater", "Transfer", "Final");
Tu = Tu(isfinite(Tu.Performance) & Tu.NTrial > 0, :);
Tu.Source = repmat("ALPureBehavior", height(Tu), 1);
Tu = Tu(:, {'Mouse', 'DateTime', 'Performance', 'Source'});
Td = TransferLearning.DelayComparison.CohortBlocks("DelayedBehaviorTransfer");
Tu.Group = repmat("Undelayed", height(Tu), 1);
Td.Group = repmat("Delayed", height(Td), 1);
Tu = TransferLearning.DelayComparison.AddBlockIndex(Tu);
Td = TransferLearning.DelayComparison.AddBlockIndex(Td);
allSessions = [Tu; Td];
cohorts = ["Undelayed", "Delayed"];
DSu = {TransferLearning.ALPureBehavior()};
DSd = {UniExp.DataSet(TransferLearning.DelayComparison.BehaviorDataPath("A2L_L"))};

for k = 1:2
	use = allSessions.Group == cohorts(k);
	fprintf('%s：%d 只鼠，%d 个会话\n', cohorts(k), numel(unique(allSessions.Mouse(use))), nnz(use));
end

baseRGB = TransferLearning.Color12h;
lineColor = baseRGB / 255;
barFill = [baseRGB / 255; round(baseRGB * 0.35 + 255 * 0.65) / 255];

perMouse = table(strings(0, 1), strings(0, 1), nan(0, 1), ...
	'VariableNames', {'Group', 'Mouse', 'BlocksToHalf'});
for k = 1:2
	Sg = allSessions(allSessions.Group == cohorts(k), :);
	ms = unique(Sg.Mouse, 'stable');
	for i = 1:numel(ms)
		r = sortrows(Sg(Sg.Mouse == ms(i), :), 'Block');
		y = double(r.Performance);
		b = double(r.Block);
		perMouse = [perMouse; table(cohorts(k), ms(i), iBlocksToHalf(b, y), ...
			'VariableNames', {'Group', 'Mouse', 'BlocksToHalf'})]; %#ok<AGROW>
	end
end

slopeTbl = iTrialLevelSlope(allSessions, DSu, DSd);
slope = table(slopeTbl.Group, slopeTbl.Mouse, slopeTbl.Slope, ...
	'VariableNames', {'Group', 'Mouse', 'Slope'});
for k = 1:2
	s = slopeTbl.Slope(slopeTbl.Group == cohorts(k));
	fprintf('  %-10s slope n=%d（共 %d 只鼠，其中 %d 只不足 2 个 block）\n', cohorts(k), ...
		numel(s), numel(unique(allSessions.Mouse(allSessions.Group == cohorts(k)))), ...
		numel(unique(allSessions.Mouse(allSessions.Group == cohorts(k)))) - numel(s));
end

V = cell(1, 2);
V{1} = {perMouse.BlocksToHalf(perMouse.Group == cohorts(1)), perMouse.BlocksToHalf(perMouse.Group == cohorts(2))};
V{2} = {slope.Slope(slope.Group == cohorts(1)), slope.Slope(slope.Group == cohorts(2))};
metricTag = ["BlocksTo50", "SigmoidSlope"];
%% 
metricYlab = ["Blocks to 50%", "Learning speed"];
Pm = nan(1, 2);
fprintf('\n=== Blocks to 50%%与sigmoid slope（Undelayed vs Delayed）===\n');
for m = 1:2
	a = V{m}{1};
	b = V{m}{2};
	a = a(isfinite(a));
	b = b(isfinite(b));
	Pm(m) = TransferLearning.BehaviorSessions.iRanksumSafe(a, b);
	fprintf('%-14s Undelayed %.3f ± %.3f (n=%d) | Delayed %.3f ± %.3f (n=%d) | ranksum p = %.4g %s\n', ...
		metricTag(m), mean(a), iSEM(a), numel(a), mean(b), iSEM(b), numel(b), Pm(m), ...
		string(TransferLearning.Style.iFormatPStars(Pm(m))));
end
%% 

barScale = 2;
barWcm = 2;
barHcm = 4;
barLabel = ["Undelayed", "Delayed"];
fb = figure('Color', 'w', 'Name', 'FigS1D metric bars blocks-to-50 over slope');
fb.Units = 'centimeters';
fb.Position(3:4) = [barWcm barHcm] * barScale;
Layout = tiledlayout(fb, 2, 1, TileSpacing="tight", Padding="tight");
axT = nexttile(Layout, 1);
[TopPLine, TopPText] = iBarPair(axT, V{1}{1}, V{1}{2}, barFill, lineColor, barLabel, Pm(1), metricYlab(1));
axT.XTickLabel = [];
axB = nexttile(Layout, 2);
[BottomPLine, BottomPText] = iBarPair(axB, V{2}{1}, V{2}{2}, barFill, lineColor, barLabel, Pm(2), metricYlab(2));
TransferLearning.ApplyStandardExportStyle(fb, barScale);
MATLAB.Graphics.PLineRetune(TopPLine, TopPText);
MATLAB.Graphics.PLineRetune(BottomPLine, BottomPText);
svgPath = TransferLearning.StandardFigureSvgPath('English_FigS1D_DelayedVsUndelayed_MetricBars_BlocksTo50AndSlope.svg');
print(fb, svgPath, '-dsvg');
fprintf('Wrote: %s\n', svgPath);

%% ================= 局部函数 =================
function T = iTrialLevelSlope(allSessions, dsUndelayed, dsDelayed)
T = table(strings(0, 1), strings(0, 1), zeros(0, 1), zeros(0, 1), false(0, 1), ...
	'VariableNames', {'Group', 'Mouse', 'NTrials', 'Slope', 'AtSlopeBoundary'});
cohortsU = unique(string(allSessions.Group), 'stable');
for ic = 1:numel(cohortsU)
	g = cohortsU(ic);
	if g == "Undelayed"
		dsList = dsUndelayed;
		stims = "LightWater";
	else
		dsList = dsDelayed;
		stims = ["LightLearnWater", "LightLearnWaterAlways"];
	end
	Sg = allSessions(allSessions.Group == g, :);
	ms = unique(string(Sg.Mouse), 'stable');
	for im = 1:numel(ms)
		m = ms(im);
		S = Sg(Sg.Mouse == m, :);
		dt = datetime(S.DateTime);
		if ~isempty(dt.TimeZone), dt.TimeZone = ''; end
		blk = double(S.Block);
		best = [];
		bestN = 0;
		for j = 1:numel(dsList)
			Tq = iQueryTrials(dsList{j}, m, stims);
			if isempty(Tq), continue; end
			tDT = datetime(Tq.DateTime);
			if ~isempty(tDT.TimeZone), tDT.TimeZone = ''; end
			y = double(Tq.Behavior);
			[~, loc] = ismember(tDT, dt);
			ok = isfinite(y) & loc > 0;
			if nnz(ok) > bestN
				bestN = nnz(ok);
				best = struct('x', blk(loc(ok)), 'y', y(ok));
			end
		end
		if isempty(best) || bestN < 2 || numel(unique(best.x)) < 2
			continue;
		end
		fit = TransferLearning.FitPenalizedSigmoid(best.x, best.y, FixLowerZero = true);
		T = [T; table(g, m, bestN, fit.Slope, fit.AtSlopeBoundary, ...
			'VariableNames', {'Group', 'Mouse', 'NTrials', 'Slope', 'AtSlopeBoundary'})]; %#ok<AGROW>
	end
end
end

function Tq = iQueryTrials(DS, mouseName, stims)
Tq = table();
for s = stims
	t = table();
	try
		t = DS.TableQuery(["Mouse", "DateTime", "Stimulus", "Behavior"], ...
			Mouse = mouseName, Stimulus = s);
	catch
		try
			t = DS.TableQuery(["Mouse", "DateTime", "Stimulus", "Performance"], ...
				Mouse = mouseName, Stimulus = s);
			if ~isempty(t)
				t.Behavior = t.Performance;
			end
		catch
			t = table();
		end
	end
	if ~isempty(t)
		Tq = [Tq; t]; %#ok<AGROW>
	end
end
end

function [PLine, PText] = iBarPair(ax, va, vb, fills, edgeCol, grpLabels, pVal, ylab)
hold(ax, 'on');
y = [mean(va), mean(vb)];
e = [iSEM(va), iSEM(vb)];
bar(ax, 1, y(1), 0.5, 'FaceColor', fills(1, :), 'EdgeColor', 'none', 'LineWidth', 0.5);
h2 = bar(ax, 2, y(2), 0.5, 'FaceColor', fills(2, :), 'EdgeColor', edgeCol, 'LineWidth', 1);
try
	h2.LineStyle = '--';
catch
end
setappdata(ax, 'BarPairData', struct('y', y, 'e', e, 'cols', [edgeCol; edgeCol]));
ax.XTick = 1:2;
ax.XTickLabel = cellstr(grpLabels);
ax.FontSize = 6;
ax.LineWidth = 0.5;
ylabel(ax, ylab);
iDrawErrorBars(ax, y, e, [edgeCol; edgeCol], 0.16);
EB = errorbar(ax, 1:2, y, [0 0], e, 'LineStyle', 'none', 'Color', 'none', 'CapSize', 0.01);
D = table(repmat(EB, 1, 1), repmat(EB, 1, 1), 1, 2, ...
	string(TransferLearning.Style.iFormatPStars(pVal)), ...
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
