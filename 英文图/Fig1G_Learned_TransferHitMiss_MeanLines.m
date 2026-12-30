% Fig1G：声水学会、光水迁移命中/错失三条均值线（原 Fig1J，面板重编号后为 1G）
% 曲线、事件线、标题和图例使用同一个自动布局的坐标区。

if ~exist('UniExp.DataSet', 'class')
	thisFile = mfilename('fullpath');
	thisDir = fileparts(thisFile);
	prjFile = fullfile(thisDir, '..', 'Transferlearning.prj');
	if exist(prjFile, 'file')
		matlab.project.loadProject(prjFile);
	end
end

DS = TransferLearning.ImagingData(TransferLearning.AudioLightBaseline());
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
	error([TransferLearning.FigureId(mfilename), ':No1s'], 'Cannot find sample close to 1s.');
end
plotIdx = find(xMask);
pos1s = find(plotIdx == idx1s, 1);
if isempty(pos1s)
	error([TransferLearning.FigureId(mfilename), ':No1sInWindow'], 'cue+1 s 不在绘图窗口内。');
end

qLearnedAudio = struct('Phase', 'Learned', 'Stimulus', 'AudioWater');
qTHit = struct('Phase', 'Transfer', 'Stimulus', 'LightWater', 'Behavior', 1);
qTMiss = struct('Phase', 'Transfer', 'Stimulus', 'LightWater', 'Behavior', 0);

G = struct();
G.LearnedAudio = DS.QueryNTATS(qLearnedAudio, UniExp.Flags.ZScore, 1:24, UniExp.Flags.Median);
G.TransferHit = DS.QueryNTATS(qTHit, UniExp.Flags.ZScore, 1:24, UniExp.Flags.Median);
G.TransferMiss = DS.QueryNTATS(qTMiss, UniExp.Flags.ZScore, 1:24, UniExp.Flags.Median);

S = UniExp.NtatsCellStrip(G);
X = iGetNtats3D(S);

XLearned = squeeze(X(:, :, 1));
baseMu = mean(XLearned(:, baseMask), 2, 'omitnan');
baseSd = std(XLearned(:, baseMask), 0, 2, 'omitnan');
v1 = XLearned(:, idx1s);
activeMask = isfinite(v1) & isfinite(baseMu) & isfinite(baseSd) & (v1 > (baseMu + kSigma * baseSd));
panelNames = ["Learned"; "Hit"; "Miss"];
sampleMasks = false(size(X, 1), numel(panelNames));
for panelIndex = 1:numel(panelNames)
	panelData = squeeze(X(:, :, panelIndex));
	sampleMasks(:, panelIndex) = activeMask & any(isfinite(panelData(:, xMask)), 2);
end
sampleCounts = TransferLearning.PanelSampleCountTable(S, panelNames, sampleMasks, DS.Cells);
X = X(activeMask, xMask, :);

nCells = size(X, 1);
nT = size(X, 2);
Y = nan(nT, 3);
E = nan(nT, 3);
for iL = 1:3
	D = squeeze(X(:, :, iL));
	Y(:, iL) = mean(D, 1, 'omitnan')';
	E(:, iL) = std(D, 0, 1, 'omitnan')' / sqrt(nCells);
end

% cue+1 s 统计检验
% 细胞层面的配对检验（伪重复，仅供参照）与逐鼠检验（每鼠取该鼠细胞均值，
% 跨鼠配对 Wilcoxon，与 Fig1I 同口径，作为图中标注）
cellUIDAll = uint64(S.CellUID);
cellUID = cellUIDAll(activeMask);
cellMouseAll = string(DS.Cells.Mouse);
cellUIDRef = uint64(DS.Cells.CellUID);
[tfC, locC] = ismember(cellUID, cellUIDRef);
miceOfCell = strings(numel(cellUID), 1);
miceOfCell(tfC) = cellMouseAll(locC(tfC));

aHit = X(:, pos1s, 2);
aMiss = X(:, pos1s, 3);
okPair = isfinite(aHit) & isfinite(aMiss);
pCell = signrank(aHit(okPair), aMiss(okPair));

uMice = unique(miceOfCell(strlength(miceOfCell) > 0), 'stable');
mHit = nan(numel(uMice), 1);
mMiss = nan(numel(uMice), 1);
for iM = 1:numel(uMice)
	sel = miceOfCell == uMice(iM);
	vv = aHit(sel); vv = vv(isfinite(vv));
	if ~isempty(vv), mHit(iM) = mean(vv); end
	vv = aMiss(sel); vv = vv(isfinite(vv));
	if ~isempty(vv), mMiss(iM) = mean(vv); end
end
okM = isfinite(mHit) & isfinite(mMiss);
pMouse = signrank(mHit(okM), mMiss(okM));

% 混合效应模型（鼠为随机截距，与项目 Style.TwoWayAnovaGroupPValue 同口径）
Zall = [aHit; aMiss];
Ball = [ones(numel(aHit), 1); zeros(numel(aMiss), 1)];
Mall = [miceOfCell; miceOfCell];
okL = isfinite(Zall) & strlength(Mall) > 0;
TL = table(Zall(okL), categorical(Ball(okL)), categorical(Mall(okL)), ...
	'VariableNames', {'Z', 'Behavior', 'Mouse'});
lmeG = fitlme(TL, 'Z ~ Behavior + (1|Mouse)');
pHitMiss = anova(lmeG, 'DFMethod', 'satterthwaite').pValue(2);

fprintf([TransferLearning.FigureId(mfilename), ' cue+%.3f s：Hit vs Miss\n'], xsPlot(pos1s));
fprintf('  LMM（鼠随机截距，作图标注）：p = %.4g\n', pHitMiss);
fprintf('  逐鼠（n=%d 鼠，配对 signrank）：p = %.4g\n', nnz(okM), pMouse);
fprintf('  细胞层面（n=%d 细胞，伪重复，仅参照）：p = %.4g\n', nnz(okPair), pCell);
%% 绘图
Figure = figure(Color='w', Name=['English ', TransferLearning.FigureId(mfilename), ' Learned Transfer Hit Miss mean lines'], Units='centimeters');
Figure.Position(3:4) = [8.7, 5.8];
lineColors = [TransferLearning.ColorLearned; TransferLearning.ColorHit; TransferLearning.ColorMiss] / 255;
Patches = MATLAB.Graphics.MultiShadowedLines(Y, E, 0.2, X=repmat(xsPlot(:), 1, 3), EdgeColors=lineColors);

hold on;
xline(0, '--',  Color=[0.35 0.35 0.35], HandleVisibility='off');
xline(1, '--',  Color=[0.80 0.20 0.15], HandleVisibility='off');
Ax=gca;
Ax.YAxis.Visible=false;
Ax.XColor='none';
Ax.XAxis.TickLabelColor=[0,0,0];
xticks(Ax,[0,1]);
xticklabels(Ax,["🔊/💡","💧"]);

%显著性标记：黑色短竖线跨于 Hit / Miss 两线之间，位置在 cue+1 s 之后一个采样点
posAnn = min(pos1s + 1, numel(xsPlot));
iBracket(xsPlot(posAnn), Y(posAnn, 2), Y(posAnn, 3), iStars(pHitMiss), 0.07);
title('🔊💧 learned active cells', FontWeight='normal');
LegendLines = gobjects(1, size(lineColors, 1));
for LineIndex = 1:size(lineColors, 1)
	LegendLines(LineIndex) = plot(NaN, NaN, '-', Color=lineColors(LineIndex, :), LineWidth=1);
end
L=legend(LegendLines, ["🔊 Learned", "💡 Hit", "💡 Miss"], Box='off');
L.Position(1:2)=[0.8,0.05];

box off;
SB=MATLAB.Graphics.ScaleBar([-1,1,0.5,0.5],Ax,XUnit='s',YUnit='z');

svgPath = TransferLearning.ExportStandardFigure(Figure, 3, ['English_', TransferLearning.FigureId(mfilename), '_Learned_TransferHitMiss_MeanLines.svg']);
fprintf('Wrote: %s\n', svgPath);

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
	error([TransferLearning.FigureId(mfilename), ':BadNTATS'], 'Unsupported NTATS container type: %s', class(nt));
end

function [idx, ok] = iFindTimeIndex(xsSec, tSec, tolSec)
if isempty(xsSec) || ~isvector(xsSec)
	idx = 1;
	ok = false;
	return;
end
[d, idx] = min(abs(xsSec(:) - tSec));
ok = isfinite(d) && (d <= tolSec);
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