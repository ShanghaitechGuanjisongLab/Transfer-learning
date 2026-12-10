% English Fig5C（cFos 抑制 vs Control）：Blocks to 50% 柱图
%   逐鼠一个值 + 单向 SEM 误差棒 + 秩和检验（两柱对比，口径同 Fig1 柱图）。
%
% 配色（最新 Catppuccin）：
%   Control = #8C8C8C 中性灰；cFos = ColorcFos #B4BEFE（柱用浅色）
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
	error('Fig2HcFos:EmptyMiceTable', 'DS.Mice is empty.');
end
if ~ismember('Mouse', S.Properties.VariableNames)
	if ~isempty(S.Properties.RowNames)
		S.Mouse = string(S.Properties.RowNames);
	else
		error('Fig2HcFos:MissingMouse', 'DS.Mice has no Mouse column or RowNames.');
	end
end
S.Mouse = string(S.Mouse);
needVars = ["ExpressedBrain", "MarkTimes"];
for k = 1:numel(needVars)
	if ~ismember(needVars(k), string(S.Properties.VariableNames))
		error('Fig2HcFos:MissingMiceVar', 'DS.Mice lacks required var: %s', needVars(k));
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
	error('Fig2HcFos:EmptyGroups', 'No mice left after filtering to Control/MOp.');
end

% --- 3) Query LightWater behavior blocks -> session level
B = TransferLearning.BehaviorSessions.iQueryLightWaterBlocks(DS, false);
if isempty(B)
	error('Fig2HcFos:EmptyBehavior', 'No LightWater behavior rows found.');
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
barColor = [[140, 140, 140] / 255; TransferLearning.ColorcFos / 255];

% --- 5) 逐鼠指标：Blocks to half
PerMouse = TransferLearning.Metrics.PerMouseSessionSummary(Sess);   % FirstPerf | BlocksToHalf
vHalf = cell(1, numel(grpOrder));
for g = 1:numel(grpOrder)
	vHalf{g} = double(PerMouse.BlocksToHalf(PerMouse.Group == grpOrder(g)));
	vHalf{g} = vHalf{g}(isfinite(vHalf{g}));
end
pHalf = iRanksum(vHalf{1}, vHalf{2});
fprintf('Blocks to 50%%：Control %.2f±%.2f (n=%d) | cFos %.2f±%.2f (n=%d) | p=%.4g\n', ...
	mean(vHalf{1}), iSEM(vHalf{1}), numel(vHalf{1}), mean(vHalf{2}), iSEM(vHalf{2}), numel(vHalf{2}), pHalf);

%% ================= 出图：Blocks to 50% =================
iMetricBar(vHalf, barColor, 'Blocks to 50%', pHalf, 'English_Fig5C_cFos_BlocksTo50.svg');

assignin('base', 'Fig5C_cFos_Sessions', Sess);
assignin('base', 'Fig5C_cFos_PerMouse', PerMouse);
assignin('base', 'Fig5C_cFos_P', struct('BlocksTo50', pHalf));

%% ================= 局部函数 =================
function iMetricBar(vals, barColor, ylab, pVal, outName)
% 两柱对比图：单面板 BarScatterCompare，外部 P 值使用逐鼠秩和检验结果。
barScale = 2;
barWcm = 2;
barHcm = 4.0;
fb = figure('Color', 'w', 'Name', outName);
fb.Units = 'centimeters';
fb.Position(3:4) = [barWcm barHcm] * barScale;
axb = axes(fb, 'Position', [0.44 0.13 0.52 0.82]);
compareGroup = table([1 2], 'VariableNames', {'GroupPair'});
[~, optional, bars, errorBars] = UniExp.BarScatterCompare(vals, compareGroup, axb, ...
	UniExp.Flags.IndividualErrorbars, 'AsteriskThreshold', 0.05);
ax = axb;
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
for iError = 1:height(errorBars)
	errorBar = errorBars.Object(iError);
	if isgraphics(errorBar)
		groupIndex = round(errorBar.XData);
		errorBar.Color = barColor(groupIndex, :);
		errorBar.YPositiveDelta = iSEM(vals{groupIndex});
	end
end
ax.XTick = 1:2;
ax.XTickLabel = {'Ctrl', 'cFos'};
ylabel(ax, ylab);
box(ax, 'off');
grid(ax, 'off');
legend(ax, 'off');
TransferLearning.Style.SetBarPValues(optional, pVal);
TransferLearning.ApplyStandardExportStyle(fb, barScale);
MATLAB.Graphics.PLineRetune(optional.MultiCompare.PLine, optional.MultiCompare.PText);
svgBar = TransferLearning.StandardFigureSvgPath(outName);
print(fb, svgBar, '-dsvg');
fprintf('Wrote: %s\n', svgBar);
end

function p = iRanksum(a, b)
[p, ~] = TransferLearning.BehaviorSessions.iRanksumSafe(a, b);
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
