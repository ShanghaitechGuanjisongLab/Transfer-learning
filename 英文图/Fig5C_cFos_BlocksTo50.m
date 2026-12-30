% 英文图5C：达到半数命中的块数（上）与末块给水后2秒内舔水概率（下）
%   逐鼠散点、SEM 和双侧独立样本 t 检验。
%
% 配色（最新 Catppuccin）：
%   Control = #8C8C8C 中性灰；cFos 柱使用 ColorcFos 原色
%
% 输出（SVG）：
%   English_Fig5C_cFos_BlocksTo50.svg
%
% 相关面板（各自独立脚本，一脚本一图）：
%   Fig5B_cFos_LearningCurve.m    -> English_Fig5B_cFos_LearningCurve.svg
%   Fig_cFos_SigmoidSlope.m       -> English_Fig5_cFos_SigmoidSlope.svg（暂无字母）
%
% Execution (hard requirement): 保持为脚本（不要转成 function），在编辑器里 Run/F5。

% --- 0) Ensure project loaded (for UniExp)

% --- 1) Load cFos database
matPath = "\\Data-Server-2\个人数据\张天夫\202611\cFos合集.v3.mat";
DS = UniExp.DataSet(matPath);

% --- 2) Build group table (Mouse -> Group)
S = DS.Mice;
if isempty(S)
	error([TransferLearning.FigureId(mfilename), ':EmptyMiceTable'], 'DS.Mice is empty.');
end
if ~ismember('Mouse', S.Properties.VariableNames)
	if ~isempty(S.Properties.RowNames)
		S.Mouse = string(S.Properties.RowNames);
	else
		error([TransferLearning.FigureId(mfilename), ':MissingMouse'], 'DS.Mice has no Mouse column or RowNames.');
	end
end
S.Mouse = string(S.Mouse);
needVars = ["ExpressedBrain", "MarkTimes"];
for k = 1:numel(needVars)
	if ~ismember(needVars(k), string(S.Properties.VariableNames))
		error([TransferLearning.FigureId(mfilename), ':MissingMiceVar'], 'DS.Mice lacks required var: %s', needVars(k));
	end
end
S.Group = string(S.ExpressedBrain);
S.Group(~logical(S.MarkTimes)) = "Control";
try
	bad = arrayfun(@(g) nnz(char(g) == ' ') > 1, S.Group);
	S = S(~bad, :);
catch
end
S = S(ismember(S.Group, ["Control", "MOp"]), :);
[~, ia] = unique(S.Mouse, 'stable');
S = S(ia, :);
if isempty(S)
	error([TransferLearning.FigureId(mfilename), ':EmptyGroups'], 'No mice left after filtering to Control/MOp.');
end

% --- 3) Query LightWater behavior blocks -> session level
B = TransferLearning.BehaviorSessions.iQueryLightWaterBlocks(DS, false);
if isempty(B)
	error([TransferLearning.FigureId(mfilename), ':EmptyBehavior'], 'No LightWater behavior rows found.');
end
B.Mouse = string(B.Mouse);
B.DateTime = TransferLearning.BehaviorSessions.iNormalizeDateTime(B.DateTime);
J = innerjoin(B, S(:, {'Mouse', 'Group'}), 'Keys', 'Mouse');
J.Group = string(J.Group);
vars = intersect(J.Properties.VariableNames, {'Mouse', 'DateTime', 'Performance', 'Group', 'Phase'}, 'stable');
Sess = TransferLearning.BehaviorSessions.iSessionizeByDateTime(J(:, vars));
Sess = sortrows(Sess, {'Group', 'Mouse', 'DateTime'});
Sess = TransferLearning.BehaviorSessions.iAddSessionIndex(Sess);

grpOrder = ["Control", "MOp"];      % 数据里的组名

% --- 4) 配色（柱用浅色）
barColor = [TransferLearning.Color7d / 255; TransferLearning.ColorcFos / 255];

% --- 5) 逐鼠指标：Blocks to half
PerMouse = TransferLearning.Metrics.PerMouseSessionSummary(Sess);   % FirstPerf | BlocksToHalf
vHalf = cell(1, numel(grpOrder));
for g = 1:numel(grpOrder)
	vHalf{g} = double(PerMouse.BlocksToHalf(PerMouse.Group == grpOrder(g)));
	vHalf{g} = vHalf{g}(isfinite(vHalf{g}));
end
LickResult = TransferLearning.Metrics.CFosLickEventSummary();
%% ================= 出图 =================
outName = ['English_', TransferLearning.FigureId(mfilename), '_cFos_BlocksTo50.svg'];
barScale = 2;
barWcm = 2.5;
barHcm = 4;
fb = figure('Color', 'w', 'Name', outName);
fb.Units = 'centimeters';
fb.Position(3:4) = [barWcm barHcm] * barScale;
Layout = tiledlayout(fb, 2, 1, TileSpacing='tight', Padding='tight');
TopAx = nexttile(Layout, 1);
DataCell = {vHalf{1}(:).'; vHalf{2}(:).'};
ObjectIndependence = table([true; true], RowNames={'ErrorBars','ScatterLines'}, VariableNames={'Compare'});
ShowScatter = true;
CompareGroups = table([1 2], VariableNames={'GroupPair'});
PAnnotationRanges = table([0.001; 0.05; 1], ["p<0.001"; missing; "n.s."], VariableNames={'UpperBound','Annotation'});
[bars, errorBars, CapsizeRetune, optional] = UniExp.BarScatterCompare2(DataCell, TopAx, ShowScatter, CompareGroups=CompareGroups, ObjectIndependence=ObjectIndependence, PAnnotationRanges=PAnnotationRanges);
set(optional.ScatterLines, Marker='.');
for groupIndex = 1:size(barColor, 1)
	set(optional.ScatterLines(groupIndex), MarkerEdgeColor=barColor(groupIndex, :) / TransferLearning.BarColorDivide);
end
pHalf = optional.CompareGroups.PValue;
fprintf('达到 50%% 命中率的块数：对照 n=%d，抑制 n=%d，独立样本 t 检验 p=%.6g。\n', numel(vHalf{1}), numel(vHalf{2}), pHalf);
if isscalar(bars)
	bars.FaceColor = 'flat';
	bars.CData = barColor;
else
	for iBar = 1:numel(bars)
		bars(iBar).FaceColor = barColor(iBar, :);
	end
end
for barHandle = bars(:).'
	barHandle.EdgeColor = 'none';
	barHandle.BaseLine.Visible = 'off';
end
for iError = 1:numel(errorBars)
	errorBars(iError).Color = barColor(iError, :);
	errorBars(iError).YPositiveDelta = std(vHalf{iError}) / sqrt(numel(vHalf{iError}));
end
xticks(1:2);
xticklabels(["Control","cFos inhibition"]);
ylabel('Blocks to 50%');
box off;
BottomAx = nexttile(Layout, 2);
[LickComparison, LickCaps] = TransferLearning.Style.PlotCFosLickWindowRates(BottomAx, LickResult.MouseSummary);
disp(LickResult.MouseSummary);
TransferLearning.ApplyStandardExportStyle(fb, barScale);
MATLAB.Graphics.PLineRetune(optional.CompareGroups.PLine, optional.CompareGroups.PText);
MATLAB.Graphics.PLineRetune(LickComparison.PLine, LickComparison.PText);
CapsizeRetune();
LickCaps();
BottomAx.YTick(yticks>1.1)=[];
svgBar = TransferLearning.StandardFigureSvgPath(outName);
print(fb, svgBar, '-dsvg');
