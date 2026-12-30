% 英文图5H：TH 抑制组与 12 h 对照组的分层响应异质性比较。
%
% AudioLightBaseline 和 THInhibit 沿用 4D 的光水会话纳入规则：首次满分前至少一块。
% 逐细胞逐块取 cue 后 +1 s 的中位数，再跨块平均；每鼠每层至少一个绝对值不超过 1 的有效细胞。
%
% 单个面板，横轴为层，图例为组，散点为逐鼠测量值，
% 柱高表示跨鼠均值，误差条表示均值标准误，层内组间对比采用混合效应模型和单步 max-T 校正。
% 语义配色：12 h = Color12h，TH = ColorTH，RGB 原始值除以 255。
%
% 输出（SVG）：
%   - English_Fig5H_THInhibitVsCtrl_HeterogeneityByLayer.svg
%
% 执行要求：
% - 保持脚本形式，不得改为函数。
% - 在 MATLAB 编辑器中打开并运行（F5）。

thisDir = fileparts(mfilename('fullpath'));
if ~exist('UniExp.DataSet', 'class')
	prjFile = fullfile(thisDir, '..', 'Transferlearning.prj');
	if exist(prjFile, 'file')
		matlab.project.loadProject(prjFile);
	end
end

CtrlDS = TransferLearning.AudioLightBaseline();
THDS = TransferLearning.THInhibit();
xs = TransferLearning.Xs;
if isduration(xs)
	xsSec = seconds(xs);
else
	xsSec = double(xs);
end
[idx1s, ok1s] = iFindTimeIndex(xsSec, 1, 0.25);
if ~ok1s
		error([TransferLearning.FigureId(mfilename), ':No1s'], '无法找到接近 cue 后 1 s 的采样点。');
end

[sdCtrl23, sdCtrl5, ControlIDs] = iCohortData(CtrlDS, idx1s, "Transfer", "Final");
[sdTH23, sdTH5, InhibitedIDs] = iCohortData(THDS, idx1s, "Transfer", "Final");
dataCell = {sdCtrl23, sdTH23; sdCtrl5, sdTH5};
layerLabels = ["MOp2/3", "MOp5"];
groupLabels = ["Control", "hM4D TH"];
groupColors = [TransferLearning.Color12h; TransferLearning.ColorTH] / 255;

dataTable = table([sdCtrl23, sdCtrl5].', [sdTH23, sdTH5].', VariableNames=groupLabels, RowNames=layerLabels, DimensionNames={'平行','对照'});
[pLayers, RawP, Model5H] = TransferLearning.CompareDivergenceByLayer(dataTable, {ControlIDs, InhibitedIDs});
fprintf(['=== 英文图', erase(TransferLearning.FigureId(mfilename), 'Fig'), '：Transfer 光水阶段的分层响应异质性 ===\n']);
for iLayer = 1:2
	vCtrl = dataCell{iLayer, 1};
	vTH = dataCell{iLayer, 2};
	vCtrl = vCtrl(isfinite(vCtrl));
	vTH = vTH(isfinite(vTH));
	if numel(vCtrl) < 2 || numel(vTH) < 2
		error([TransferLearning.FigureId(mfilename), ':InsufficientData'], '%s 数据不足：12 h n=%d，TH n=%d。', ...
			layerLabels(iLayer), numel(vCtrl), numel(vTH));
	end
	dataCell{iLayer, 1} = vCtrl;
	dataCell{iLayer, 2} = vTH;
	fprintf('%s：%s %.3f ± %.3f（n=%d）| %s %.3f ± %.3f（n=%d）| max-T p=%.4g\n', ...
		layerLabels(iLayer), groupLabels(1), mean(vCtrl), iSem(vCtrl), numel(vCtrl), ...
		groupLabels(2), mean(vTH), iSem(vTH), numel(vTH), pLayers(iLayer));
end

%% ---------- 绘图：单面板，横轴为层，图例为组 ----------
f = figure('Color', 'w', 'Name', ['English ', TransferLearning.FigureId(mfilename), ' TH inhibition response heterogeneity by layer']);
f.Units = 'centimeters';
f.Position(3:4) = [5, 8];

ax = gca;
[Comparisons, CapsizeRetune, optional] = TransferLearning.PlotDivergenceBarsByLayer(ax, dataTable, groupColors, groupLabels, layerLabels, pLayers(:));
legendHandle = optional.Legend;
legendHandle.String = cellstr(groupLabels);
legendHandle.Location = 'northoutside';
legendHandle.Box = 'off';
ylabel(ax, 'Response heterogeneity');
title(ax, '💡💧 Transfer');
box(ax, 'off');
grid(ax, 'off');
TransferLearning.ApplyStandardExportStyle(f, 2);
drawnow;
MATLAB.Graphics.PLineRetune(Comparisons.PLine, Comparisons.PText);
CapsizeRetune();

svgPath = TransferLearning.StandardFigureSvgPath(['English_', TransferLearning.FigureId(mfilename), '_THInhibitVsCtrl_HeterogeneityByLayer.svg']);
print(f, svgPath, '-dsvg');

%% ========== 局部函数 ==========
function [sdL23Vec, sdL5Vec, mice] = iCohortData(DS, idx1s, phaseStart, phaseEnd)
% 每块内取中位数，再按细胞跨块平均。
Sess = TransferLearning.DelayComparison.LightSessionTable(DS, "LightWater", phaseStart, phaseEnd);
Sess = TransferLearning.DelayComparison.ExcludeCeilingSessions(Sess, MinSessions=1);
if isempty(Sess)
	mice = strings(0, 1);
	sdL23Vec = [];
	sdL5Vec = [];
	return;
end

mice = unique(string(Sess.Mouse));
nMice = numel(mice);
allUsedDTs = unique(Sess.DateTime);
sdL23Vec = nan(nMice, 1);
sdL5Vec = nan(nMice, 1);

q = struct('Stimulus', 'LightWater', 'DateTime', allUsedDTs);
try
	ntsCell = DS.QueryNTS(q, UniExp.Flags.ZScore, 1:24, 'ExtraColumns', ["DateTime"]);
catch
	sdL23Vec = [];
	sdL5Vec = [];
	return;
end
if isempty(ntsCell) || isempty(ntsCell{1})
	sdL23Vec = [];
	sdL5Vec = [];
	return;
end
rawTbl = ntsCell{1};
ReversedTrials = TransferLearning.ReversedBrightnessTrialUIDs(DS);
rawTbl = rawTbl(~ismember(uint64(rawTbl.TrialUID), uint64(ReversedTrials)), :);
rawTbl.CellUID = uint64(rawTbl.CellUID);
rawTbl.DateTime = iNormDT(datetime(rawTbl.DateTime));
rawTbl = iAttachLayer(rawTbl, DS.Cells);
sig = double(rawTbl.TrialSignal);
z1s = sig(:, idx1s);

[G1, cellU1, dtU1] = findgroups(rawTbl.CellUID, rawTbl.DateTime);
med1s = splitapply(@(x) median(x, 'omitnan'), z1s, G1);

dtMouseMap = Sess(:, {'DateTime', 'Mouse'});
dtMouseMap.Mouse = string(dtMouseMap.Mouse);
[~, iU] = unique(dtMouseMap.DateTime);
dtMouseMap = dtMouseMap(iU, :);

medTbl = table(cellU1, dtU1, med1s, 'VariableNames', {'CellUID', 'DateTime', 'Med1s'});
medTbl = innerjoin(medTbl, dtMouseMap, 'Keys', 'DateTime');

rawCellLayer = rawTbl(:, {'CellUID', 'ZLayer'});
[~, loc] = ismember(medTbl.CellUID, rawCellLayer.CellUID);
medTbl.ZLayer = strings(height(medTbl), 1);
has = loc > 0;
medTbl.ZLayer(has) = string(rawCellLayer.ZLayer(loc(has)));

for iM = 1:nMice
	m = mice(iM);
	mRows = medTbl(string(medTbl.Mouse) == m, :);
	if isempty(mRows)
		continue;
	end
	mRows23 = mRows(mRows.ZLayer == "MOp2/3", :);
	if ~isempty(mRows23)
		[~, ~, cellID23] = unique(mRows23.CellUID);
		meanPerCell23 = accumarray(cellID23, mRows23.Med1s, [], @mean);
		vals23 = meanPerCell23(isfinite(meanPerCell23) & meanPerCell23 >= -1 & meanPerCell23 <= 1);
		if ~isempty(vals23)
			sdL23Vec(iM) = std(vals23);
		end
	end
	mRows5 = mRows(mRows.ZLayer == "MOp5", :);
	if ~isempty(mRows5)
		[~, ~, cellID5] = unique(mRows5.CellUID);
		meanPerCell5 = accumarray(cellID5, mRows5.Med1s, [], @mean);
		vals5 = meanPerCell5(isfinite(meanPerCell5) & meanPerCell5 >= -1 & meanPerCell5 <= 1);
		if ~isempty(vals5)
			sdL5Vec(iM) = std(vals5);
		end
	end
end

end

function dt = iNormDT(dt)
try
	if isdatetime(dt) && ~isempty(dt.TimeZone)
		dt.TimeZone = '';
	end
catch
end
end

function T = iAttachLayer(T, cellMap)
cellMap = cellMap(:, {'CellUID', 'ZLayer'});
cellMap.CellUID = uint64(cellMap.CellUID);
[~, loc] = ismember(T.CellUID, cellMap.CellUID);
T.ZLayer = strings(height(T), 1);
has = loc > 0;
T.ZLayer(has) = string(cellMap.ZLayer(loc(has)));
end

% ---------- 柱状图与显著性样式 ----------
function s = iSem(v)
v = v(:);
ok = isfinite(v);
if ~any(ok)
	s = NaN;
	return;
end
[~, s] = MATLAB.DataFun.MeanSem(v(ok));
end

function [idx, ok] = iFindTimeIndex(xsSec, tSec, tolSec)
[d, idx] = min(abs(xsSec(:) - tSec));
ok = isfinite(d) && (d <= tolSec);
end
