% 英文图1H：12 h与7 d各自声水Learned阶段活跃细胞在迁移光水阶段的两条钙活动均值线。
% 复用1P口径：Learned/AudioWater的cue+1 s响应高于cue前基线均值+3σ，细胞只在各自队列内与Transfer/LightWater配准。
% 迁移阶段不筛选Behavior，合并hit/miss后逐细胞取trial中位数，再跨选中细胞计算均值±SEM。
% 时间窗和自动布局与 Fig1G 一致。

if ~exist('UniExp.DataSet', 'class')
	thisFile = mfilename('fullpath');
	thisDir = fileparts(thisFile);
	prjFile = fullfile(thisDir, '..', 'Transferlearning.prj');
	if exist(prjFile, 'file')
		matlab.project.loadProject(prjFile);
	end
end

datasets = {TransferLearning.ImagingData(TransferLearning.AudioLightBaseline()), TransferLearning.Vacation7()};
cohorts = ["Transfer", "Gap 7d"];
xs = TransferLearning.Xs;
if isduration(xs)
	xsSec = seconds(xs);
else
	xsSec = double(xs);
end

xMask = (xsSec >= -1) & (xsSec <= 3);
xsPlot = xsSec(xMask);
baseMask = (xsSec >= -3) & (xsSec < 0);
kSigma = 3;
[idx1s, ok1s] = iFindTimeIndex(xsSec, 1, 0.25);
if ~ok1s
	error([TransferLearning.FigureId(mfilename), ':No1s'], '找不到接近cue+1 s的采样点。');
end
plotIdx = find(xMask);
pos1s = find(plotIdx == idx1s, 1);
if isempty(pos1s)
	error([TransferLearning.FigureId(mfilename), ':No1sInWindow'], 'cue+1 s 不在绘图窗口内。');
end

qLearnedAudio = struct('Phase', 'Learned', 'Stimulus', 'AudioWater');
qTransfer = struct('Phase', 'Transfer', 'Stimulus', 'LightWater');
Y = nan(numel(xsPlot), 2);
E = nan(numel(xsPlot), 2);
transferSignals = cell(2, 1);
activeMasks = cell(2, 1);
miceOfCellByCohort = cell(2, 1);
sampleCounts = table();
for cohortIndex = 1:numel(datasets)
	DS = datasets{cohortIndex};
	G = struct();
	G.LearnedAudio = DS.QueryNTATS(qLearnedAudio, UniExp.Flags.ZScore, 1:24, UniExp.Flags.Median);
	G.Transfer = DS.QueryNTATS(qTransfer, UniExp.Flags.ZScore, 1:24, UniExp.Flags.Median);
	S = UniExp.NtatsCellStrip(G);
	X = iGetNtats3D(S);
	if isempty(X) || size(X, 2) ~= numel(xsSec) || size(X, 3) ~= 2
		error([TransferLearning.FigureId(mfilename), ':InvalidSignals'], '%s的Learned/Transfer配准数据为空或维度不匹配。', cohorts(cohortIndex));
	end
	XLearned = X(:, :, 1);
	baseMu = mean(XLearned(:, baseMask), 2, 'omitnan');
	baseSd = std(XLearned(:, baseMask), 0, 2, 'omitnan');
	v1 = XLearned(:, idx1s);
	activeMask = isfinite(v1) & isfinite(baseMu) & isfinite(baseSd) & (v1 > (baseMu + kSigma * baseSd));
	if ~any(activeMask)
		error([TransferLearning.FigureId(mfilename), ':NoActiveCells'], '%s中没有符合声水Learned活跃标准的配准细胞。', cohorts(cohortIndex));
	end
	panelNames = ["Learned"; "Transfer"];
	sampleMasks = false(size(X, 1), 2);
	for panelIndex = 1:2
		panelData = X(:, :, panelIndex);
		sampleMasks(:, panelIndex) = activeMask & any(isfinite(panelData(:, xMask)), 2);
	end
	groupCounts = TransferLearning.PanelSampleCountTable(S, panelNames, sampleMasks, DS.Cells);
	transferCounts = groupCounts(string(groupCounts.Panel) == "Transfer", :);
	sampleCounts = [sampleCounts; table(cohorts(cohortIndex), transferCounts.NMouse, transferCounts.NCell, 'VariableNames', {'Cohort', 'NMouse', 'NCell'})];
	transferData = X(activeMask, xMask, 2);
	transferSignals{cohortIndex} = transferData;
	activeMasks{cohortIndex} = activeMask;
	% 细胞→鼠映射，用于逐鼠统计
	cellUIDs = uint64(S.CellUID);
	cellUIDs = cellUIDs(activeMask);
	cellMouseAll = string(DS.Cells.Mouse);
	cellUIDRef = uint64(DS.Cells.CellUID);
	[tfC, locC] = ismember(cellUIDs, cellUIDRef);
	mc = strings(numel(cellUIDs), 1);
	mc(tfC) = cellMouseAll(locC(tfC));
	miceOfCellByCohort{cohortIndex} = mc;
	Y(:, cohortIndex) = mean(transferData, 1, 'omitnan')';
	E(:, cohortIndex) = std(transferData, 0, 1, 'omitnan')' / sqrt(size(transferData, 1));
end

%% cue+1 s 统计检验：12 h vs 7 d（两队列不同鼠，逐鼠取均值后秩和检验）
mPerMouse = cell(2, 1);
for cohortIndex = 1:2
	v = transferSignals{cohortIndex}(:, pos1s);
	mc = miceOfCellByCohort{cohortIndex};
	uMice = unique(mc(strlength(mc) > 0), 'stable');
	vals = nan(numel(uMice), 1);
	for iM = 1:numel(uMice)
		vv = v(mc == uMice(iM));
		vv = vv(isfinite(vv));
		if ~isempty(vv), vals(iM) = mean(vv); end
	end
	mPerMouse{cohortIndex} = vals(isfinite(vals));
end
pMouse12v7 = ranksum(mPerMouse{1}, mPerMouse{2});
a12 = transferSignals{1}(:, pos1s); a12 = a12(isfinite(a12));
a7 = transferSignals{2}(:, pos1s); a7 = a7(isfinite(a7));
pCell12v7 = ranksum(a12, a7);

% 混合效应模型（鼠为随机截距，与项目 Style.TwoWayAnovaGroupPValue 同口径）
Zall = [transferSignals{1}(:, pos1s); transferSignals{2}(:, pos1s)];
Coh = [repmat("12 h", size(transferSignals{1}, 1), 1); repmat("7 d", size(transferSignals{2}, 1), 1)];
Mall = [miceOfCellByCohort{1}; miceOfCellByCohort{2}];
okL = isfinite(Zall) & strlength(Mall) > 0;
TL = table(Zall(okL), categorical(Coh(okL)), categorical(Mall(okL)), ...
	'VariableNames', {'Z', 'Cohort', 'Mouse'});
lmeH = fitlme(TL, 'Z ~ Cohort + (1|Mouse)');
p12v7 = anova(lmeH, 'DFMethod', 'satterthwaite').pValue(2);

fprintf([TransferLearning.FigureId(mfilename), ' cue+%.3f s：12 h vs 7 d\n'], xsPlot(pos1s));
fprintf('  LMM（鼠随机截距，作图标注）：p = %.4g\n', p12v7);
fprintf('  逐鼠（n=%d vs %d 鼠，秩和）：p = %.4g\n', numel(mPerMouse{1}), numel(mPerMouse{2}), pMouse12v7);
fprintf('  细胞层面（n=%d vs %d 细胞，伪重复，仅参照）：p = %.4g\n', numel(a12), numel(a7), pCell12v7);
%% 绘图
Figure = figure(Color='w', Name=['English ', TransferLearning.FigureId(mfilename), ' Transfer vs Gap 7d learned active transfer mean lines'], Units='centimeters');
Figure.Position(3:4) = [10.5, 6];
lineColors = [TransferLearning.Color12h; TransferLearning.Color7d] / 255;
Patches = MATLAB.Graphics.MultiShadowedLines(Y, E, 0.2, X=repmat(xsPlot(:), 1, 2), EdgeColors=lineColors);

hold on;
xline(0, '--', Color=[0.35 0.35 0.35], HandleVisibility='off');
xline(1, '--', Color=[0.80 0.20 0.15], HandleVisibility='off');
Ax = gca;
Ax.YAxis.Visible = false;
Ax.XColor = 'none';
Ax.XAxis.TickLabelColor = [0, 0, 0];
xticks(Ax, [0, 1]);
xticklabels(Ax, ["💡", "💧"]);

% 显著性标记：黑色短竖线跨于 12 h / 7 d 两线之间，位置在 cue+1 s 之后一个采样点
posAnn = min(pos1s + 1, numel(xsPlot));
iBracket(xsPlot(posAnn), Y(posAnn, 1), Y(posAnn, 2), iStars(p12v7), 0.07);
title('🔊💧 learned active cells', FontWeight='normal');
LegendLines = gobjects(1, size(lineColors, 1));
for LineIndex = 1:size(lineColors, 1)
	LegendLines(LineIndex) = plot(NaN, NaN, '-', Color=lineColors(LineIndex, :), LineWidth=1);
end
Legend = legend(LegendLines, cohorts, Box='off');
Legend.Position(1:2) = [0.7, 0.1];
box off;
ScaleBar = MATLAB.Graphics.ScaleBar([-1, 0.5, 0.5, 0.5], Ax, XUnit='s', YUnit='z');

svgPath = TransferLearning.ExportStandardFigure(Figure, 3, ['English_', TransferLearning.FigureId(mfilename), '_12hVs7d_LearnedActive_TransferMeanLines.svg']);
fprintf('Wrote: %s\n', svgPath);
fprintf(['\n=== ', TransferLearning.FigureId(mfilename), '：迁移光水全部回合，不区分hit/miss ===\n']);
disp(sampleCounts);

function X = iGetNtats3D(S)
if istable(S)
	nt = S.NTATS;
elseif isstruct(S) && isfield(S, 'NTATS')
	nt = S.NTATS;
else
	nt = S;
end
if isa(nt, 'MATLAB.DataTypes.NDTable')
	try
		X = nt.Data.Data;
	catch
		X = nt{:,:,:}.Data;
	end
	return;
end
if isnumeric(nt) && ndims(nt) == 3
	X = nt;
	return;
end
error([TransferLearning.FigureId(mfilename), ':BadNTATS'], '不支持的NTATS容器类型：%s。', class(nt));
end

function [idx, ok] = iFindTimeIndex(xsSec, tSec, tolSec)
if isempty(xsSec) || ~isvector(xsSec)
	idx = 1;
	ok = false;
	return;
end
[distance, idx] = min(abs(xsSec(:) - tSec));
ok = isfinite(distance) && distance <= tolSec;
end

function iBracket(x, y1, y2, txt, capW)
% 两线之间的黑色短竖线（无横帽，长度取两线间距的 60%）+ 右侧星号
col = [0 0 0];
lo = min(y1, y2);
hi = max(y1, y2);
mid = (lo + hi) / 2;
halfH = 0.30 * (hi - lo);
plot([x x], [mid - halfH, mid + halfH], '-', Color=col, LineWidth=0.6, Clipping='off', HandleVisibility='off');
text(x + capW * 0.8, mid, txt, FontSize=6, Color=col, HorizontalAlignment='left', VerticalAlignment='middle', Clipping='off');
end

function s = iStars(p)
if ~isfinite(p)
	s = "";
elseif p < 1e-4
	s = "****";
elseif p < 1e-3
	s = "***";
elseif p < 0.01
	s = "**";
elseif p < 0.05
	s = "*";
else
	s = "n.s.";
end
end