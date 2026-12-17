% 补充分析（无正式图号）：无延迟光水Naive/Transfer双组学习曲线，首block表现为附属输出。
% 注意：本文件不是S1E；S1E为光→声Undelayed声水学习曲线。
%
% LightWater learning curve: Naive vs Transfer
% - Naive 组：LightAudioBaseline(成像行为) + LAInterspersed(穿插，成像行为) + LAPureBehavior(纯行为)
% - Transfer 组：AudioLightBaseline(成像行为) + ALPureBehavior(纯行为)
%
% 口径：
% - 每只鼠内按 DateTime 排序，将 LightWater 的每个 DateTime 视为一个“会话”；
%   若同一 DateTime 有多个 block，则对该会话内 block 的 Performance 取均值。
% - 之后按每鼠会话序号对齐，计算组均值±SEM。
% - 作图采用中文图31B 样式：errorbar 均值±SEM + 组水平 sigmoid 拟合曲线 +
%   横跨 block 1–7 的 LME 组效应 p 线（用户 2026-09-13 指定）。
% - 显示只取前 10 个 block（用户 2026-10-04 指定）。
%
% 执行方式（硬性要求，不要忘）：
% - 本文件必须保持为脚本（严禁改写成 function）。
% - 不要使用 run。
% - 在 MATLAB Editor 里打开后直接 Run/F5 执行。


% --- 0) Ensure project loaded (for UniExp)
if ~exist('UniExp.DataSet','class')
	thisFile = mfilename('fullpath');
	thisDir = fileparts(thisFile);
	prjFile = fullfile(thisDir, '..', 'Transferlearning.prj');
	if exist(prjFile,'file')
		matlab.project.loadProject(prjFile);
	end
end

% --- 1) Load datasets
LAB  = TransferLearning.LightAudioBaseline();   % 成像：光→声（LightWater 是 Naive）
ALB  = TransferLearning.AudioLightBaseline();   % 成像：声→光（LightWater 是 Transfer）
LAPB = TransferLearning.LAPureBehavior();       % 纯行为：光→声（LightWater 是 Naive）
ALPB = TransferLearning.ALPureBehavior();       % 纯行为：声→光（LightWater 是 Transfer）
LAI  = TransferLearning.LAInterspersed();       % 交替任务：含 Naive LightWater（需排除混入 AudioWater 的鼠）

% --- 2) Query and blockize (one row per mouse per block)
% 注意：在这些数据库里 Phase 往往表示训练阶段：
%   - Naive 组的后续 LightWater 会话通常标为 Learned
%   - Transfer 组的后续 LightWater 会话通常标为 Final
% 若只筛 Phase="Naive"/"Transfer" 会导致每鼠只剩首会话，曲线退化成 1 个点。
% 重要：部分数据库会在 Naive→Learned / Transfer→Final 之间存在未标注 Phase 的 LightWater 会话。
% 为了与“学习曲线”一致，这里以 Phase 作为锚点，纳入两锚点之间所有 LightWater 会话（无论 Phase 是否缺失/其他值）。
naiveAnchors = ["Naive","Learned"];      % Naive LightWater 轨迹锚点
tranAnchors  = ["Transfer","Final"];     % Transfer LightWater 轨迹锚点

naiveA = iLightWaterBlocksByMouse(LAB,  "LightAudioBaseline", true,  naiveAnchors(1), naiveAnchors(2));
naiveB = iLightWaterBlocksByMouse(LAPB, "LAPureBehavior",     false, naiveAnchors(1), naiveAnchors(2));
naiveC = iLightWaterBlocksByMouse_LAInterspersed(LAI, "LAInterspersed", false, naiveAnchors(1), naiveAnchors(2)); %[output:2a2e2127]

tranA  = iLightWaterBlocksByMouse(ALB,  "AudioLightBaseline", true,  tranAnchors(1), tranAnchors(2));
tranB  = iLightWaterBlocksByMouse(ALPB, "ALPureBehavior",     false, tranAnchors(1), tranAnchors(2));

naive = [naiveA; naiveB; naiveC];
tran  = [tranA;  tranB];
naive.Group(:) = "Naive";
tran.Group(:)  = "Transfer";

% 不同数据库之间理论上不应有重复鼠名；若发生则直接报错
iAssertNoCrossSourceDuplicateMice(naive, "Naive");
iAssertNoCrossSourceDuplicateMice(tran,  "Transfer");

allBlocks = [naive; tran];
iAssertNoMouseAppearsInMultipleGroups(allBlocks);
if isempty(allBlocks)
	warning('Fig_LightWater:EmptyData', '%s', 'No LightWater blocks found.');
	SummaryCurve = table();
	assignin('base', 'Fig_LightWaterLearningCurve_Raw', allBlocks);
	assignin('base', 'Fig_LightWaterLearningCurve_Summary', SummaryCurve);
	return;
end

allBlocks = sortrows(allBlocks, ["Group","Mouse","DateTime"]);
allBlocks = iAddBlockIndex(allBlocks);

% --- 3) Build curves via UniExp.LearningSummarize (required)
blockForSummary = allBlocks(:, ["Mouse","DateTime","Performance","Group"]);
blockForSummary.Group = string(blockForSummary.Group);
blockForSummary = sortrows(blockForSummary, ["Group","Mouse","DateTime"]);

[~, SummaryL] = evalc('UniExp.LearningSummarize(blockForSummary)');

[meanMat, semMat, x] = iUnpackLearningSummarize(SummaryL, ["Naive","Transfer"]);

% --- 3a) 显示只取前 10 个 block ---
nBlocksShow = 10;
nBlocksPlot = min(nBlocksShow, height(meanMat));
meanMat = meanMat(1:nBlocksPlot, :);
semMat  = semMat(1:nBlocksPlot, :);
x       = (1:nBlocksPlot).';
nMat = iComputeNByBlock(allBlocks, x, ["Naive","Transfer"]);

% --- 3b) Group-level sigmoid fits (lower fixed at 0, same spec as Fig1B) ---
displayNaive = iFilterToDisplayedMice(allBlocks(string(allBlocks.Group) == "Naive", :));
displayTransfer = iFilterToDisplayedMice(allBlocks(string(allBlocks.Group) == "Transfer", :));
fitNaive = iFitSigmoidCurve(displayNaive, "Naive");
fitTransfer = iFitSigmoidCurve(displayTransfer, "Transfer");

% --- 3c) LME group effect over blocks 1-7 (for the p-line, as in Chinese Fig31B) ---
blocks7 = allBlocks(allBlocks.Block <= 7, :);
groupP7 = TransferLearning.Style.TwoWayAnovaGroupPValue(blocks7, 'Performance', 'Block', 'Group', 'Mouse');
%%

% --- 4) Plot（中文图31B 样式：errorbar 均值±SEM + 组水平 sigmoid + 1–7 block LME p 线）
f = figure('Color','w', 'Name', 'Undelayed LightWater Naive vs Transfer learning curve'); %[output:5c266b7f]
f.Units = 'centimeters';
f.Position(3:4) = [12, 8]; %[output:5c266b7f]
f.PaperUnits = 'centimeters';
f.PaperSize = [12, 8];
f.PaperPositionMode = 'auto';
ax = axes(f); %[output:5c266b7f]
ax.FontSize = 12; %[output:5c266b7f]
ax.LineWidth = 2; %[output:5c266b7f]
ax.Color = 'none'; %[output:5c266b7f]
hold(ax,'on'); %[output:5c266b7f]
axes(ax); %[output:5c266b7f]

% Group colors: Naive vs Transfer (current named palette)
colorNaive = TransferLearning.ColorNaiveLight / 255;
colorTransfer = TransferLearning.Color12h / 255;

xSummary = x;
xFit = linspace(1, nBlocksPlot, 200).';
hNaiveMean = errorbar(ax, xSummary, meanMat(:, 1), semMat(:, 1), 'o', ... %[output:5c266b7f]
	'Color', colorNaive, 'MarkerFaceColor', 'w', 'MarkerEdgeColor', colorNaive, ... %[output:5c266b7f]
	'MarkerSize', 4.5, 'LineWidth', 1.5, 'CapSize', 4, 'LineStyle', 'none'); %[output:5c266b7f]
hTransferMean = errorbar(ax, xSummary, meanMat(:, 2), semMat(:, 2), 'o', ... %[output:5c266b7f]
	'Color', colorTransfer, 'MarkerFaceColor', 'w', 'MarkerEdgeColor', colorTransfer, ... %[output:5c266b7f]
	'MarkerSize', 4.5, 'LineWidth', 1.5, 'CapSize', 4, 'LineStyle', 'none'); %[output:5c266b7f]
hNaiveFit = plot(ax, xFit, iSigmoidFromParams(fitNaive.ParamRaw, xFit), '-', ... %[output:5c266b7f]
	'Color', colorNaive, 'LineWidth', 2.2, 'Tag', 'TransferLearningSupplementalLine'); %[output:5c266b7f]
hTransferFit = plot(ax, xFit, iSigmoidFromParams(fitTransfer.ParamRaw, xFit), '-', ... %[output:5c266b7f]
	'Color', colorTransfer, 'LineWidth', 2.2, 'Tag', 'TransferLearningSupplementalLine'); %[output:5c266b7f]

% --- 4b) LME p-line spanning blocks 1-7（同中文图31B；曲线本身画全部 block） ---
max7 = min(7, nBlocksPlot);
max7Naive = max(meanMat(1:max7, 1), [], 'omitnan');
max7Transfer = max(meanMat(1:max7, 2), [], 'omitnan');
yTop7 = max(max7Naive, max7Transfer);
yl = ylim(ax); yrange = yl(2) - yl(1);
yPLine = yTop7 + 0.08 * yrange;
textY = yPLine + 0.1 * yrange;
plot(ax, [1, 7], [yPLine, yPLine], 'k-', 'LineWidth', 1, 'HandleVisibility', 'off'); %[output:5c266b7f]
% 与 Fig1B 一致：p<0.001 用四星，其余用 iFormatPText
if groupP7 < 0.001, starStr = '＊＊＊＊'; else, starStr = TransferLearning.Style.iFormatPText(groupP7); end
text(ax, 4, textY, starStr, ... %[output:5c266b7f]
	'HorizontalAlignment', 'center', 'VerticalAlignment', 'top', 'FontSize', 12, 'HandleVisibility', 'off'); %[output:5c266b7f]
yt = yticks(ax);
yticks(ax, yt(yt <= 1 + 1e-6)); %[output:5c266b7f]

% 扩展 y 上限避免 P 值标注遮挡
yl_ = ylim(ax);
ylim(ax, [yl_(1), yl_(2) + 0.12 * (yl_(2) - yl_(1))]); %[output:5c266b7f]

% 图例与 Fig1B 一致：内置 southeast、Transfer 在前（用户 2026-09-16 口径）
lg = legend(ax, [hTransferFit, hNaiveFit], {'Transfer', 'Naive'}, ... %[output:5c266b7f]
	'Location', 'southeast'); %[output:5c266b7f]
lg.Box = 'off'; %[output:5c266b7f]
lg.FontSize = 10; %[output:5c266b7f]
lg.AutoUpdate = 'off'; %[output:5c266b7f]

xlabel(ax, 'Block', 'FontSize', 12); %[output:5c266b7f]
ylabel(ax, 'Hit rate', 'FontSize', 12); %[output:5c266b7f]
xlim(ax, [0.5, nBlocksPlot + 0.5]); %[output:5c266b7f]
box(ax, 'off'); %[output:5c266b7f]
grid(ax, 'off'); %[output:5c266b7f]
title(ax, ''); %[output:5c266b7f]

% --- 5) Export (SVG only)
outDirUNC = fullfile('\\Data-Server-2\个人数据\张天夫', char(datetime('now', 'Format', 'yyyyMM')));
if ~isfolder(outDirUNC)
	mkdir(outDirUNC);
end

svgPath = 'English_Fig_LightWater_NaiveVsTransfer_LearningCurve.svg';
if isprop(ax, 'Toolbar') && ~isempty(ax.Toolbar) %[output:5c266b7f]
	ax.Toolbar.Visible = 'off'; %[output:5c266b7f]
end
svgPath = TransferLearning.ExportStandardFigure(f, 2, svgPath); %[output:5c266b7f]
fprintf('Wrote: %s\n', svgPath); %[output:85d28524]
%%
fprintf('\n=== LightWater sigmoid (group level) ===\n'); %[output:6ab8c284]
fprintf('Naive  : slope=%.4f midpoint=%.4f R^2=%.4f (n=%d mice)\n', ... %[output:group:28ba9223] %[output:41184eed]
	fitNaive.Slope, fitNaive.Midpoint, fitNaive.RSquared, numel(unique(string(displayNaive.Mouse)))); %[output:group:28ba9223] %[output:41184eed]
fprintf('Transfer: slope=%.4f midpoint=%.4f R^2=%.4f (n=%d mice)\n', ... %[output:group:7d768d28] %[output:13792177]
	fitTransfer.Slope, fitTransfer.Midpoint, fitTransfer.RSquared, numel(unique(string(displayTransfer.Mouse)))); %[output:group:7d768d28] %[output:13792177]
fprintf('LME Group P (blocks 1-7) = %.6g\n', groupP7); %[output:1a19636a]
%%

SummaryCurve = table;
SummaryCurve.Block = x(:);
SummaryCurve.NaiveMean = meanMat(:,1);
SummaryCurve.TransferMean = meanMat(:,2);
SummaryCurve.NaiveSem = semMat(:,1);
SummaryCurve.TransferSem = semMat(:,2);
SummaryCurve.NaiveN = nMat(:,1);
SummaryCurve.TransferN = nMat(:,2);

assignin('base', 'Fig_LightWaterLearningCurve_Raw', allBlocks);
assignin('base', 'Fig_LightWaterLearningCurve_Summary', SummaryCurve);

%% --- 6) First-block performance bar comparison (computed from allBlocks)
firstSess = allBlocks(allBlocks.Block == 1, :);
naiveFirst = double(firstSess.Performance(string(firstSess.Group) == "Naive"));
tranFirst  = double(firstSess.Performance(string(firstSess.Group) == "Transfer"));
naiveFirst = naiveFirst(isfinite(naiveFirst));
tranFirst  = tranFirst(isfinite(tranFirst));
%%

if ~isempty(naiveFirst) && ~isempty(tranFirst) %[output:group:9039a271]
	naiveA = naiveFirst;
	tranA  = tranFirst;

	DataCell = {tranA(:), naiveA(:)}; % {Transfer, Naive}，列向量（顺序与 Fig1B 一致）
	CompareGroup = table([1 2], 'VariableNames', {'GroupPair'});

	% --- Plot（与 Fig1B 首块柱状图同规格：4.5×4 cm，显示组名，P 线贴柱顶）
	f2 = figure('Color', 'w', 'Name', 'LightWater Naive vs Transfer first-block performance'); %[output:65991d64]
	f2.Units = 'centimeters';
	f2.Position(3:4) = [4.5, 4]; %[output:65991d64]
	f2.PaperUnits = 'centimeters';
	f2.PaperSize = [4.5, 4];
	f2.PaperPositionMode = 'auto';

	ax2 = axes(f2); %[output:65991d64]
	% IndividualErrorbars 旗帜：每根误差条独立对象，逐根与所属 bar 同色
	[~, optional2, Bars2, ErrorBars2] = UniExp.BarScatterCompare(DataCell, UniExp.Flags.empty, CompareGroup, UniExp.Flags.IndividualErrorbars, 'AsteriskThreshold', 0.05); %[output:65991d64]
	ax2.Color = 'none'; %[output:65991d64]
	ax2.XTick = [1, 2]; %[output:65991d64]
	ax2.XTickLabel = {'Transfer', 'Naive'}; %[output:65991d64]
	ax2.XTickLabelRotation = 45; %[output:65991d64]
	legend(ax2, 'off');

	% Bar styling：bar 与 errorbar 同色，bar 无边框（Transfer 在前）
	palette2 = [TransferLearning.Color12h; TransferLearning.ColorNaiveLight] / 255;
	colorTrans = palette2(1,:);
	colorNaive = palette2(2,:);
	if isscalar(Bars2)
		Bars2.FaceColor = 'flat'; %[output:65991d64]
		nBars = numel(Bars2.YData);
		reps = ceil(nBars/2);
		Bars2.CData = repmat([colorTrans; colorNaive], reps, 1); %[output:65991d64]
		Bars2.CData = Bars2.CData(1:nBars, :); %[output:65991d64]
	else
		Bars2(1).FaceColor = colorTrans;
		Bars2(2).FaceColor = colorNaive;
	end
	for kB = 1:numel(Bars2)
		Bars2(kB).BarWidth = 0.5; %[output:65991d64]
		Bars2(kB).EdgeColor = 'none';
		Bars2(kB).FaceAlpha = 1;
	end
	if istable(ErrorBars2) && ~isempty(ErrorBars2) && ismember('Object', ErrorBars2.Properties.VariableNames)
		barColors = [colorTrans; colorNaive];
		for kE = 1:height(ErrorBars2)
			eb = ErrorBars2.Object(kE);
			if isgraphics(eb) && kE <= size(barColors, 1)
				eb.Color = barColors(kE, :); %[output:65991d64]
			end
		end
	end
	ax2.XLim = [0.5, 2.5]; %[output:65991d64]

	% P 线/文本：与 Fig1B 同一处理（Tag + SetBarPValues）
	if isfield(optional2, 'MultiCompare') && ismember('PLine', optional2.MultiCompare.Properties.VariableNames)
		for pl = optional2.MultiCompare.PLine(:)'
			pl.LineWidth = 2; %[output:65991d64]
			pl.Tag = 'PLine';
		end
	end
	if isfield(optional2, 'MultiCompare') && ismember('PText', optional2.MultiCompare.Properties.VariableNames)
		for pt = optional2.MultiCompare.PText(:)'
			pt.Tag = 'PText';
		end
	end
	TransferLearning.Style.SetBarPValues(optional2); %[output:65991d64]

	ylabel(ax2, 'Hit rate', 'FontSize', 12); %[output:65991d64]
	title(ax2, 'First block', 'FontSize', 12, 'FontWeight', 'normal'); %[output:65991d64]
	box(ax2, 'off'); %[output:65991d64]
	grid(ax2, 'off'); %[output:65991d64]

	% P 线降到柱顶（mean+SEM）×1.10，YLim 固定为柱顶 ×1.5（与 Fig1B 一致）
	semTransFirst = std(tranA, 'omitnan') / sqrt(numel(tranA));
	semNaiveFirst = std(naiveA, 'omitnan') / sqrt(numel(naiveA));
	yTopBar = max(mean(tranA, 'omitnan') + semTransFirst, mean(naiveA, 'omitnan') + semNaiveFirst);
	if isfield(optional2, 'MultiCompare') && ismember('PLine', optional2.MultiCompare.Properties.VariableNames) ...
			&& ~isempty(optional2.MultiCompare.PLine)
		for pl = optional2.MultiCompare.PLine(:)'
			pl.YData(:) = yTopBar * 1.10; %[output:65991d64]
		end
	end
	if isfield(optional2, 'MultiCompare') && ismember('PText', optional2.MultiCompare.Properties.VariableNames) ...
			&& ~isempty(optional2.MultiCompare.PText)
		for pt = optional2.MultiCompare.PText(:)'
			pt.Position(2) = yTopBar * 1.05; %[output:65991d64]
		end
	end
	ax2.YLim = [0, yTopBar * 1.5]; %[output:65991d64]

	% Export SVG (transparent)
	svgPath2 = 'English_Fig_LightWater_NaiveVsTransfer_FirstBlockBar.svg';
	if ~isfolder(outDirUNC)
		mkdir(outDirUNC);
	end
	if isprop(ax2, 'Toolbar') && ~isempty(ax2.Toolbar) %[output:65991d64]
		ax2.Toolbar.Visible = 'off'; %[output:65991d64]
	end
	svgPath2 = TransferLearning.ExportStandardFigureTransparent(f2, 2, svgPath2); %[output:65991d64]
	fprintf('Wrote: %s\n', svgPath2); %[output:1d92987d]
end %[output:group:9039a271]

%% --- local functions
function out = iLightWaterBlocksByMouse(DS, sourceName, imagingCohort, startPhase, endPhase)
	T = iQueryLightWaterBehaviorAll(DS);
	if isempty(T)
		out = table(string.empty(0,1), NaT(0,1), nan(0,1), strings(0,1), false(0,1), nan(0,1), ...
			'VariableNames', {'Mouse','DateTime','Performance','Source','ImagingCohort','NBlocksInBlock'});
		return;
	end

	T.Mouse = string(T.Mouse);
	T.DateTime = iNormalizeDateTime(T.DateTime);

	T = iBlockizeByDateTime(T);
	T = iSelectBlocksBetweenPhases(T, startPhase, endPhase);
	T.Source = repmat(string(sourceName), height(T), 1);
	T.ImagingCohort = repmat(logical(imagingCohort), height(T), 1);

	out = T(:, {'Mouse','DateTime','Performance','Source','ImagingCohort','NBlocksInBlock'});
end

function out = iLightWaterBlocksByMouse_LAInterspersed(DS, sourceName, imagingCohort, startPhase, endPhase)
	% 排除 Naive 阶段掺杂了 AudioWater 回合的鼠（整只鼠剔除）

	% 混入判定只针对 Naive 阶段（需求：排除 Naive 会话中掺杂 AudioWater 的鼠）
	if string(startPhase) == "Naive" || string(endPhase) == "Naive"
		badMice = iFindMiceWithAudioWaterInPhase(DS, "Naive");
	else
		badMice = string.empty(0,1);
	end

	T = iQueryLightWaterBehaviorAll(DS);
	if isempty(T)
		out = table(string.empty(0,1), NaT(0,1), nan(0,1), strings(0,1), false(0,1), nan(0,1), ...
			'VariableNames', {'Mouse','DateTime','Performance','Source','ImagingCohort','NBlocksInBlock'});
		return;
	end

	T.Mouse = string(T.Mouse);
	if ~isempty(badMice)
		keep = ~ismember(T.Mouse, badMice);
		T = T(keep, :);
		fprintf('FigS1E: LAInterspersed excluded %d mice with AudioWater mixed into Naive phase.\n', numel(badMice));
		fprintf('  Excluded mice: %s\n', char(strjoin(string(badMice), ', ')));
	end

	T.DateTime = iNormalizeDateTime(T.DateTime);
	T = iBlockizeByDateTime(T);
	T = iSelectBlocksBetweenPhases(T, startPhase, endPhase);
	T.Source = repmat(string(sourceName), height(T), 1);
	T.ImagingCohort = repmat(logical(imagingCohort), height(T), 1);
	out = T(:, {'Mouse','DateTime','Performance','Source','ImagingCohort','NBlocksInBlock'});
end

function dt = iNormalizeDateTime(dt)
	% Unify timezone to avoid vertcat errors across datasets.
	dt = datetime(dt);
	if isdatetime(dt) && ~isempty(dt.TimeZone)
		dt.TimeZone = '';
	end
end

function T = iQueryLightWaterBehaviorAll(DS)
	% 必须使用 Stimulus=LightWater（不回退到 Design）。Phase 仅作为锚点，不作为过滤条件。
	% 先尝试 trial-level Behavior 列，不存在则回退到 Performance
	varsTry = ["Mouse","DateTime","Stimulus","Phase","Behavior"];
	varsFallback = ["Mouse","DateTime","Stimulus","Phase","Performance"];
	try
		T = DS.TableQuery(varsTry, Stimulus="LightWater");
	catch
		T = DS.TableQuery(varsFallback, Stimulus="LightWater");
	end

	if isempty(T)
		return;
	end

	if ~ismember('Stimulus', T.Properties.VariableNames)
		error('FigS1E:MissingStimulus', 'TableQuery result lacks Stimulus; cannot enforce Stimulus=LightWater for %s.', class(DS));
	end
	T.Stimulus = string(T.Stimulus);
	T = T(T.Stimulus == "LightWater", :);
end

function S = iSelectBlocksBetweenPhases(S, startPhase, endPhase)
	% 在每只鼠内，找到第一次 startPhase 会话作为锚点，然后纳入直到第一次 endPhase（含）为止的所有会话。
	% endPhase 不存在时：纳入 startPhase 之后所有可用会话。
	startPhase = string(startPhase);
	endPhase = string(endPhase);
	if isempty(S)
		return;
	end

	S.Mouse = string(S.Mouse);
	S.Phase = string(S.Phase);
	S = sortrows(S, {'Mouse','DateTime'});

	mice = unique(S.Mouse);
	keepRows = false(height(S),1);
	for i = 1:numel(mice)
		m = mice(i);
		idx = find(S.Mouse == m);
		ph = S.Phase(idx);
		st = find(ph == startPhase, 1, 'first');
		if isempty(st)
			continue;
		end
		ed = find(ph == endPhase & (1:numel(ph))' >= st, 1, 'first');
		if isempty(ed)
			ed = numel(ph);
		end
		keepRows(idx(st:ed)) = true;
	end
	S = S(keepRows, :);
end

function badMice = iFindMiceWithAudioWaterInPhase(DS, phaseName)
	% 在给定 Phase 内，只要出现过 AudioWater（Stimulus 或 Design），就判定该鼠混入并剔除
	badMice = string.empty(0,1);
	Ta = DS.TableQuery("Mouse", Stimulus="AudioWater", Phase=phaseName);
	if ~isempty(Ta) && ismember("Mouse", string(Ta.Properties.VariableNames))
		badMice = unique(string(Ta.Mouse));
	end
end


function S = iBlockizeByDateTime(T)
	% Collapse within-block rows (trials/blocks) into one block.
	% 如果存在 Behavior（trial-level 0/1），优先用它来计算会话内 LightWater 表现。
	useBehavior = ismember('Behavior', string(T.Properties.VariableNames));
	% 保留 Phase（用于锚点定位）；若没有 Phase，则置为空字符串。
	if ~ismember('Phase', T.Properties.VariableNames)
		T.Phase = repmat(missing, height(T), 1);
	end

	if useBehavior
		T = T(:, {'Mouse','DateTime','Behavior','Phase'});
	else
		T = T(:, {'Mouse','DateTime','Performance','Phase'});
	end
	T.Mouse = string(T.Mouse);
	T = sortrows(T, {'Mouse','DateTime'});
	% 重要：必须在 sortrows 之后再取 val，避免 val 与表行错位。
	if useBehavior
		val = double(T.Behavior);
	else
		val = double(T.Performance);
	end

	[G, mouseKeys, dtKeys] = findgroups(T.Mouse, T.DateTime);
	perf = splitapply(@(x) mean(x, 'omitnan'), val, G);
	nBlocks = splitapply(@(x) sum(isfinite(x)), val, G);
	phaseBlock = splitapply(@(x) iPickBlockPhase(x), string(T.Phase), G);

	S = table(mouseKeys, dtKeys, perf, nBlocks, phaseBlock, ...
		'VariableNames', {'Mouse','DateTime','Performance','NBlocksInBlock','Phase'});
end

function ph = iPickBlockPhase(phases)
	% phases: string array for blocks/trials within one block.
	phases = string(phases);
	phases = phases(~ismissing(phases) & phases ~= "");
	if isempty(phases)
		ph = "";
		return;
	end
	[u,~,ic] = unique(phases);
	counts = accumarray(ic, 1);
	[~,ix] = max(counts);
	ph = u(ix);
end

function iAssertNoCrossSourceDuplicateMice(T, groupName)
	if isempty(T)
		return;
	end
	T.Mouse = string(T.Mouse);
	T.Source = string(T.Source);
	[G, mice] = findgroups(T.Mouse);
	nSrc = splitapply(@(x) numel(unique(string(x))), T.Source, G);
	dup = mice(nSrc > 1);
	if ~isempty(dup)
		msgLines = strings(numel(dup),1);
		for i = 1:numel(dup)
			m = dup(i);
			srcs = unique(T.Source(T.Mouse == m));
			msgLines(i) = m + ": " + strjoin(srcs, ",");
		end
		error('FigS1E:DuplicateMouseAcrossSources', ...
			'Group %s has duplicated mice across sources (should not happen).\n%s', char(string(groupName)), char(strjoin(msgLines, newline)));
	end
end

function iAssertNoMouseAppearsInMultipleGroups(T)
	if isempty(T)
		return;
	end
	T.Mouse = string(T.Mouse);
	T.Group = string(T.Group);
	[G, mice] = findgroups(T.Mouse);
	nG = splitapply(@(x) numel(unique(string(x))), T.Group, G);
	dup = mice(nG > 1);
	if ~isempty(dup)
		msgLines = strings(numel(dup),1);
		for i = 1:numel(dup)
			m = dup(i);
			gs = unique(T.Group(T.Mouse == m));
			msgLines(i) = m + ": " + strjoin(gs, ",");
		end
		error('FigS1E:MouseInMultipleGroups', 'Some mice appear in multiple groups (Naive/Transfer):\n%s', char(strjoin(msgLines, newline)));
	end
end

function T = iAddBlockIndex(T)
	% Add per-mouse block index based on DateTime ordering.
	T.Mouse = string(T.Mouse);
	T = sortrows(T, {'Group','Mouse','DateTime'});
	[G, ~] = findgroups(T.Group, T.Mouse);
	% splitapply 要求每组返回标量；这里返回 cell(1) 再拼接。
	sessCell = splitapply(@(x) {(1:numel(x))'}, T.DateTime, G);
	T.Block = vertcat(sessCell{:});
end

function [meanMat, semMat, x, nMat] = iComputeMeanSemByBlock(T)
	% Compute mean±SEM per block index across mice, separately for Naive/Transfer.
	groups = ["Naive","Transfer"];
	T.Group = string(T.Group);
	T.Block = double(T.Block);

	maxN = 0;
	for g = 1:numel(groups)
		maxN = max(maxN, max(T.Block(T.Group == groups(g)), [], 'omitnan'));
	end
	if ~isfinite(maxN) || isempty(maxN)
		maxN = 0;
	end

	meanMat = nan(maxN, 2);
	semMat  = nan(maxN, 2);
	nMat    = zeros(maxN, 2);

	for g = 1:numel(groups)
		rowsG = (T.Group == groups(g));
		for s = 1:maxN
			xv = double(T.Performance(rowsG & T.Block == s));
			xv = xv(isfinite(xv));
			nMat(s,g) = numel(xv);
			if isempty(xv)
				continue;
			end
			meanMat(s,g) = mean(xv, 'omitnan');
			if numel(xv) <= 1
				semMat(s,g) = 0;
			else
				semMat(s,g) = std(xv, 'omitnan') / sqrt(numel(xv));
			end
		end
	end

	x = (1:maxN).';
	if isempty(semMat)
		semMat = zeros(size(meanMat));
	end
end

function [meanMat, semMat, x] = iUnpackLearningSummarize(SummaryL, groupOrder)
	% UniExp.LearningSummarize 输出在不同版本里可能是 table/struct；这里做兼容解包。
	if nargin < 2 || isempty(groupOrder)
		groupOrder = ["Naive","Transfer"];
	end
	groupOrder = string(groupOrder);

	if ~istable(SummaryL)
		if isstruct(SummaryL)
			SummaryL = struct2table(SummaryL);
		else
			error('FigS1E:InvalidLearningSummarizeOutput', 'LearningSummarize output must be table or struct.');
		end
	end

	if ~ismember('MeanCurve', SummaryL.Properties.VariableNames) || ~ismember('SemCurve', SummaryL.Properties.VariableNames)
		error('FigS1E:MissingLearningSummarizeFields', 'LearningSummarize output lacks MeanCurve/SemCurve.');
	end

	meanCurve = SummaryL.MeanCurve;
	semCurve = SummaryL.SemCurve;
	if iscell(meanCurve) && numel(meanCurve) == 1, meanCurve = meanCurve{1}; end
	if iscell(semCurve) && numel(semCurve) == 1, semCurve = semCurve{1}; end

	% 常见形式：SummaryL 为 table，行名=组名；MeanCurve/SemCurve 为 cell 列，每行一个向量
	if iscell(meanCurve)
		% 若 meanCurve 不是按行存储（例如 1xN），也先转为列向量便于处理
		meanCells = meanCurve(:);
		semCells = semCurve(:);
		if numel(semCells) ~= numel(meanCells)
			error('FigS1E:LearningSummarizeCellMismatch', 'MeanCurve/SemCurve cell sizes mismatch.');
		end

		if ~isempty(SummaryL.Properties.RowNames)
			rn = string(SummaryL.Properties.RowNames);
		else
			rn = strings(numel(meanCells),1);
		end

		idx = nan(1, numel(groupOrder));
		for k = 1:numel(groupOrder)
			if all(rn == "")
				% 无行名：假定输出顺序已与 groupOrder 对齐（或只有一组）
				if k <= numel(meanCells)
					idx(k) = k;
				end
			else
				ix = find(rn == groupOrder(k), 1, 'first');
				if ~isempty(ix)
					idx(k) = ix;
				end
			end
		end

		% pad 到最长曲线
		maxLen = 0;
		for k = 1:numel(groupOrder)
			if ~isfinite(idx(k))
				continue;
			end
			mv = meanCells{idx(k)};
			sv = semCells{idx(k)};
			if iscell(mv) && numel(mv) == 1, mv = mv{1}; end
			if iscell(sv) && numel(sv) == 1, sv = sv{1}; end
			maxLen = max(maxLen, numel(mv));
			maxLen = max(maxLen, numel(sv));
		end
		meanMat = nan(maxLen, numel(groupOrder));
		semMat  = nan(maxLen, numel(groupOrder));
		for k = 1:numel(groupOrder)
			if ~isfinite(idx(k))
				continue;
			end
			mv = meanCells{idx(k)};
			sv = semCells{idx(k)};
			if iscell(mv) && numel(mv) == 1, mv = mv{1}; end
			if iscell(sv) && numel(sv) == 1, sv = sv{1}; end
			mv = double(mv(:));
			sv = double(sv(:));
			meanMat(1:numel(mv), k) = mv;
			if isempty(sv)
				semMat(:, k) = 0;
			else
				semMat(1:numel(sv), k) = sv;
			end
		end
		x = (1:maxLen).';
		return;
	end

	% 若按组返回（RowNames=Group），则按 groupOrder 重排。
	if istable(SummaryL) && ~isempty(SummaryL.Properties.RowNames)
		rn = string(SummaryL.Properties.RowNames);
		idx = nan(1, numel(groupOrder));
		for k = 1:numel(groupOrder)
			ix = find(rn == groupOrder(k), 1, 'first');
			if isempty(ix)
				% 允许缺组：用 NaN 列补齐
				idx(k) = NaN;
			else
				idx(k) = ix;
			end
		end

		if isnumeric(meanCurve) && isnumeric(semCurve) && size(meanCurve,2) == numel(rn)
			% 形如 (block x group)
			M = nan(size(meanCurve,1), numel(groupOrder));
			S = nan(size(semCurve,1), numel(groupOrder));
			for k = 1:numel(groupOrder)
				if isfinite(idx(k))
					M(:,k) = meanCurve(:, idx(k));
					S(:,k) = semCurve(:, idx(k));
				end
			end
			meanMat = double(M);
			semMat = double(S);
		else
			% 若不是矩阵形式，直接尝试转 numeric
			meanMat = double(meanCurve);
			semMat = double(semCurve);
		end
	else
		meanMat = double(meanCurve);
		semMat = double(semCurve);
	end

	if isempty(semMat)
		semMat = zeros(size(meanMat));
	end
	if size(meanMat,2) == 1 && numel(groupOrder) == 2
		% 极端情况：只返回一列，按 Naive/Transfer 习惯补齐
		meanMat(:,2) = nan(size(meanMat,1),1);
		semMat(:,2) = nan(size(semMat,1),1);
	end

	x = (1:size(meanMat,1)).';
end

function nMat = iComputeNByBlock(T, x, groups)
	% 每组每个 Block 的样本量（以“该 block 有数据的鼠数”为准）
	groups = string(groups);
	x = double(x(:));
	maxN = numel(x);
	nMat = zeros(maxN, numel(groups));
	T.Group = string(T.Group);
	T.Block = double(T.Block);

	for g = 1:numel(groups)
		rowsG = (T.Group == groups(g));
		for s = 1:maxN
			rowsS = rowsG & (T.Block == s) & isfinite(double(T.Performance));
			if ~any(rowsS)
				nMat(s,g) = 0;
			else
				nMat(s,g) = numel(unique(string(T.Mouse(rowsS))));
			end
		end
	end
end

function out = iFitMixedEffectPValue(T)
	% Fit LME: Performance ~ Block*Group + (1+Block|Mouse)
	out = struct('PGroup', nan, 'PInteraction', nan);
	if isempty(T)
		return;
	end
	use = isfinite(double(T.Performance)) & isfinite(double(T.Block));
	if nnz(use) < 10
		return;
	end
	Tbl = table;
	Tbl.Performance = double(T.Performance(use));
	Tbl.Block = double(T.Block(use));
	Tbl.Group = categorical(string(T.Group(use)), ["Naive","Transfer"]);
	Tbl.Mouse = categorical(string(T.Mouse(use)));

	% 更稳健：避免随机斜率导致奇异/不收敛，从而 p=NaN
	lme = fitlme(Tbl, 'Performance ~ Block*Group + (1|Mouse)');
	A = anova(lme);
	% Terms might be named "Group" and "Block:Group"
	if istable(A) && ismember('Term', A.Properties.VariableNames)
		rowG = find(string(A.Term) == "Group", 1, 'first');
		rowI = find(string(A.Term) == "Block:Group", 1, 'first');
		if ~isempty(rowG) && ismember('pValue', A.Properties.VariableNames)
			out.PGroup = A.pValue(rowG);
		end
		if ~isempty(rowI) && ismember('pValue', A.Properties.VariableNames)
			out.PInteraction = A.pValue(rowI);
		end
	end
end

function [yCells, sCells, xCells] = iBuildCellsForMultiShadowedLines(meanMat, semMat)
	% Convert padded matrices into per-line column vectors.
	if ~isnumeric(meanMat) || ~isnumeric(semMat)
		error('FigS1E:InvalidCurveType', 'meanMat/semMat must be numeric matrices.');
	end
	if ~isequal(size(meanMat), size(semMat))
		error('FigS1E:CurveSizeMismatch', 'meanMat and semMat must have the same size.');
	end

	nLines = size(meanMat, 2);
	yCells = cell(1, nLines);
	sCells = cell(1, nLines);
	xCells = cell(1, nLines);

	for j = 1:nLines
		y = meanMat(:, j);
		s = semMat(:, j);
		last = find(isfinite(y) & isfinite(s), 1, 'last');
		if isempty(last)
			yCells{j} = nan(0,1);
			sCells{j} = nan(0,1);
			xCells{j} = nan(0,1);
		else
			yCells{j} = y(1:last);
			sCells{j} = s(1:last);
			xCells{j} = (1:last).';
		end
	end
end

function T = iFilterToDisplayedMice(T)
	% 纳入条件（与 Fig1B 相同）：每鼠 ≥2 个 block 且 ≥2 个不同 Performance 值
	T.Mouse = string(T.Mouse);
	mice = unique(T.Mouse, 'stable');
	keep = false(height(T), 1);
	for i = 1:numel(mice)
		r = T.Mouse == mice(i);
		y = double(T.Performance(r));
		y = y(isfinite(y));
		if numel(y) >= 2 && numel(unique(y)) >= 2
			keep(r) = true;
		end
	end
	T = T(keep, :);
end

function fitOut = iFitSigmoidCurve(T, groupName)
	T = sortrows(T, {'Mouse','DateTime'});
	xObs = double(T.Block(:)); yObs = double(T.Performance(:));
	use = isfinite(xObs) & isfinite(yObs); xObs = xObs(use); yObs = yObs(use);
	if isempty(xObs), error('FigS1E:NoDataForGroup', 'No data for %s.', char(groupName)); end
	% lower 固定为 0（与 Fig1B 一致）；参数 p = [log(slope); midpoint]
	p0 = [log(0.8); max(median(xObs), 1)];
	obj = @(p) sum((yObs - iSigmoidFromParams(p, xObs)).^2, 'omitnan');
	opt = optimset('Display', 'off', 'MaxFunEvals', 10000, 'MaxIter', 10000);
	p = fminsearch(obj, p0, opt);
	yHat = iSigmoidFromParams(p, xObs);
	SSE = sum((yObs - yHat).^2, 'omitnan'); SST = sum((yObs - mean(yObs, 'omitnan')).^2, 'omitnan');
	rSquared = NaN; if SST > 0, rSquared = 1 - SSE / SST; end
	[lower, upper, slope, midpoint] = iDecodeSigmoidParams(p);
	fitOut = struct; fitOut.Group = string(groupName); fitOut.ParamRaw = p;
	fitOut.Lower = lower; fitOut.Upper = upper; fitOut.Slope = slope; fitOut.Midpoint = midpoint;
	fitOut.SSE = SSE; fitOut.RSquared = rSquared; fitOut.XObserved = xObs; fitOut.YObserved = yObs;
end

function y = iSigmoidFromParams(p, x)
	[~, ~, slope, midpoint] = iDecodeSigmoidParams(p);
	y = 1 ./ (1 + exp(-slope .* (x - midpoint)));
end

% 参数 p = [log(slope); midpoint]；下渐近线固定 0、上渐近线固定 1
function [lower, upper, slope, midpoint] = iDecodeSigmoidParams(p)
	lower = 0; upper = 1; slope = exp(p(1)); midpoint = p(2);
end

%[appendix]{"version":"1.0"}
%---
%[metadata:view]
%   data: {"layout":"inline"}
%---
%[output:2a2e2127]
%   data: {"dataType":"text","outputData":{"text":"FigS1E: LAInterspersed excluded 4 mice with AudioWater mixed into Naive phase.\n  Excluded mice: vtf0045, vtf0101, yqn0051, yqn0052\n","truncated":false}}
%---
%[output:5c266b7f]
%   data: {"dataType":"image","outputData":{"dataUri":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAAcYAAAEuCAYAAAAUdbLGAAAQAElEQVR4AeydfYxU533vf7PsGhuDwW28JAZary\/F0gWbe+VgaOxiRbUr1IRaNbeNjJDsuirBCZUq2bXqSiiu+MOSwZKRkLCQihKJgipXqK6DggRRCw0UheS2GLaKMfI6ZsGG2Lq82AQvL3vP59l9hrNnzszOzM6ZOS9fy795zvOc5\/Vzhvnu83q6hvWfCIiACIiACIhAmUCX6T8REAEREAEREIEyAQljGUUOLtQEERABERCBCROQME4YoTIQAREQARHIEwEJY56eptqSJwJqiwiIQIcISBg7BF7FioAIiIAIpJOAhDGdz0W1EgERyBMBtSVTBCSMmXpcqqwIiIAIiEDSBCSMSRNW\/iIgAiIgApkiMI4wZqotqqwIiIAIiIAITJiAhHHCCJWBCIiACIhAnghIGPP0NMdpi26LgAiIgAiMT0DCOD4jxRABERABESgQAQljgR62mponAmqLCIhAUgQkjEmRVb4iIAIiIAKZJCBhzORjU6VFQATyREBtSRcBCWO6nodqIwIiIAIi0GECEsYOPwAVLwIiIAIikC4CExPGdLVFtREBERABERCBCROQME4YoTIQAREQARHIEwEJY56e5sTaotQiIAIiIAIBAQljAEH\/i4AIiIAIiIAnIGH0JOSKQJ4IqC0iIAJNEyiMMA4ODtqmTZsMt2laSigCIiACIpB7AoUTxtw\/UTVQBEQgbwTUnjYTKIwwtpmrihMBERABEcgoAQljRh+cqi0CIiACIpAMgUSFMZkqK1cREAEREAERSI6AhDE5tspZBERABEQggwQkjBl8aJ2pskoVAREQgWIQkDAW4zmrlSIgAiIgAnUSkDDWCUrRRCBPBNQWERCB6gQkjNXZ6I4IiIAIiEABCUgYC\/jQ1WQREIE8EVBbWk1AwthqospPBERABEQg0wQkjJl+fKq8CIiACIhAqwl0Uhhb3RblJwIiIAIiIAITJiBhnDBCZSACIiACIpAnAhLGPD3NTrZFZYuACIhATghIGHPyINUMERABERCB1hCQMLaGo3IRgTwRUFtEoNAEJIyFfvxqvAiIgAiIQJSAhDFKRH4REAERyBMBtaVhAhLGhpEpgQiIgAiIQJ4JSBjz\/HTVNhEQAREQgYYJpFgYG26LEoiACIiACIjAhAlIGCeMUBmIgAiIgAjkiYCEMU9PM8VtUdVEQAREICsEJIxZeVKqpwiIgAiIQFsISBjbglmFiECeCKgtIpBvAhLGfD9ftU4EREAERKBBAhLGBoEpugiIgAjkiYDaUklAwljJRCEJE\/jss88Ma7YY0mJZTd9svZVOBESgPQQkjO3hrFJCBLZv325YKKihS9JiDSUKRSYtFgpq6JK0WEOJFFkERCAzBLIrjJlBrIrGEZhIj4\/8sp6eNshEQATSSUDCmM7nkptanT592v7zP\/\/ThoeHx7Tp448\/Lvu5d+TIERsYGCiH+Yusp\/ftkCsCIpAdAhLG7DyrTNb0zJkz9td\/\/df2p3\/6p3bixAnXhl\/+8pfO5YOwZ555xr7zne\/Ye++9R9AYy3r6MY2RRwREIBMEJIyZeEzZreSiRYvsn\/\/5n23BggW2fPlyJ4CnTp0yeowIJmH33HOP\/fjHP7Y\/+IM\/qGho1tNXNEgBIiACqScgYUz9I8p+BadOnWrf+9737O2337aPPvrIDh065OzkyZMu7O\/+7u\/sjjvuqNrQrKev2rC83lC7RCDjBCSMGX+AWak+84iffPKJffrpp+Uq03P8xS9+YdevXy+HVbvIevpq7VK4CIhA+ghIGNP3THJXIxbQfPe737XnnnvOVq1aZX\/4h3\/o7Nvf\/rbrSf7lX\/6lEadaw7mX5fTV2qVwEcgAgUJWUcJYyMfevkbv3r3b\/uiP\/shmzpxp\/\/7v\/26rV6+2adOm2a233mp\/8Rd\/Yfv377fZs2fbH\/\/xH9uuXbsqKpb19BUNUoAIiEDqCUgYU\/+Isl3B3\/u937O9e\/e6nqGfR\/zt3\/7tcqMI+9u\/\/VtDAL\/+9a+Xw\/1F1tP7dsgVARHIDoHcCmN2HkG+a4rw\/cZv\/EZFI1mJGg6866677M477wwHueusp3eN0IcIiECmCEgYM\/W48lPZ7u7uCTUm6+kn1HglFgERSJSAhDFRvMo8jsCaNWsMi7sXHzY2lLTY2ND6faTF6k8xNiZpsbGh8omACOSFgIQxL09S7RABERABEWgJAQljSzAqExEQgXoJKJ4IpJ2AhDHtT0j1EwEREAERaCsBCWODuP\/t3\/7N+vr6ZGKg78AEvwN\/9md\/1uC\/PkVPH4F81kjC2OBzZZsB537Kvuf2JoqDODT7HXj00Ucb\/Nen6CLQHgISxgY5I4zPPPOMPSMTA30HJvwdaPCfn6KLQFsIFFUY2wJXhYiACIiACGSPgIQxe89MNRYBERABEUiQgIQxQbjKuk0EVIwIiIAItJCAhLGFMJWVCIiACIhA9glIGLP\/DNUCEcgTAbVFBDpOIPPCeOzYMVu+fLmdO3eu4zBVAREQAREQgewTyLQwIoZr1661ixcvZv9JqAUiIAIikDcCGW1PZoVx3759tmTJEjt16lRG0avaIlBMAsOXL9iNU8fs+omfOLeYFNTqNBPIpDAiiqtXr7YXX3zRWZoBq24ikAYCaREj6nH9P3bY9aO77UYgjLjXfrzFhj\/9MA2YVAcRcAQyKYyPPfaYvf\/++xN6p59rfdUP3RCB\/BBIixi5egSCOPzrC1aadpd1zXvEufiv\/9fu\/ABXSzJPIJPCOBHqg4ODhk0kD6UVgawQSJUYBYLoeoa3TLHSV+5zCJ0b+BFHhlddoD5EoMMECieMK1eutKVLl9qmTZs6jF7Ft4tAp8pBlPix7+hcWlrE6OoVG7541qxnstnwdbsxcKRs+F04dQ3mH+FW04J8yKthC4ZrEeaW2McnbDhjxnexGeNZdOrfUKfK7epUwZ0qd8OGDbZjxw5bsWJFp6qgcgtAgB+Tjs+lhcSoNKnHhk8dG7HgB71061Qr3dHrxMoJTFg0gvvRH\/3YH9SQuJWFLpg3ZO6wwgZ+Znb1C5vUt6iq8bUYHgzqOJ59\/F4gSjUs3JbwdaOCWkukg7YMJ2iwaLWVgj9KmrFW1yML+RVOGBcvXuxWs86ePTsLz0d1zCABJ4qjc2nh6jNcOO5cWiBmFhh5OAv\/mPMjHxKtMWLlRSosTCEx6ppzv5Xty\/OsC\/vN37LSlOlu4YsTR8pCDEI\/+L7+Y35QgzSkK90xMxDXUSMv7Mu\/Y6Wozb7fSqNGm1y9Pz1lw0HmN869b9epe9Curr6vWqwFc5HMR47YI25usuZ1IL5drbAwszZfl4LnkxoLnnfwqAr1f+GEsVBPV43tDAGGBAMRQzy6+LEPRKELsZjxFbPgR4beFT0yJxBBLw5\/uYcViNmNwMo9J3pHQV5u+A\/hGhUtGlYWqyBPJ1JhYQrKLItRkO464hOIkBOjj94d2SoR5N0VFZCIAMT+OFNO1MIiGb2mfqOGoFH34U9\/6ValDp8\/Y6XuW23SV4MRnJ5bzeKMBDIRaCOBrjaWpaJEIFEC9EaYz4sa4S0tOOjRlXt1gei43lbQ4\/FihzuJXg7iFPzQI5AIV1fv\/7CuYPjSAnGjPmVhQ0gQTow0gXUhqOSBhcVrVLjGCJYXKfLxNipElN31Px9z4oMIIcDDl35lpdum26TfXUk12mrUp\/v3n7PuoGxEctLCbxh+wttaERWWCgJprYSEMa1PRvVqigA\/\/FFrOKOo8IVEz+Ud9OhuBOZ6db43FxI71ysM0tz46BeGKA8H+dFTu\/7B\/w2GDX9mJYQsPFSGPyJorufUcMXjEyA6iE+axAgG7o+HQOjja61QEegcgcwL45o1a2z\/\/v3W29vbOYoqOd0EgqHN2AoiWMyp0etDyPywZiB6Y4RvNL3r4YV7deHeXPAD73txXUEPD2EbvvSJ3Rg8ZuSFoNrQZddTQxRi65NwIOVOos5BXRMuStmLQKYJZF4YO0JfhaaOAD0zTlGhYuHN4\/iv9+8b6bmFBZBFKoEAlnt9QY\/PCR+9t1HxY6gPkcO86DEkSg8MI+9qxhAhw5Xh+\/g7MXwZroOuRUAExicgYRyfkWJkgUDQq2OBSmnG3Tbpf3\/TugKB67r3IXM9pGDYskIAo+IX9KKc+IWGNCfSbIQzbcOXE2mP0opAkQhIGIv0tPPW1vBQaNAbdCLYe+\/IHrfATw+QuT1Wf+LS82PLQlkAp0yHSKKm4ctE8SrzhAjcuPC5DR06XmGEJ1RkqrKVMKbqcagyNQkghIHgseoTsWPuzvcESXeDecJPT43scwvm+RDA4Y\/eNfYP0oMkjkwERKA+AkOH+gNhHGv1pcx+LAlj9p9hfluAELI45tMP3euJnBB+\/J4TOnqDbCTv6mNT+CLrCoTQLXj59Jd2bf\/fu316uH5rAj23\/IJSy8oEdNESAl3Tb7fu+X1WuuN2lx\/uLV+bb4S7gJx\/SBhz\/oCTbJ5b8HLiJ06EwnsHCW+6XMQw6BWO6REG\/rIQsqoyEEF6gyyEQQx9WQylco0YsgoUF\/+k\/\/UNHJkIiECdBBgyvX7qnA1f\/NylwL16\/AMjzAXk\/EPCmPMHnHTzEKCoNVRmIIQWGAtnymIY9BDLQjjaIywLYa3Mb6syZ1gtvFZeupcIAX5whwo8d5UI1BZnyjP6Ys9PnSh2fWm6uZ5i4CKOV3700xaXVjO7jt2UMHYMffYLZuWl29IQ9OJ8a\/AT7v2xLkLIEClzggM\/c\/v8OD3GiaE79WWRlYWw59bYLOICKZfyo0Z4XHyFdYbAUErmrhCAIYl0xZcAAaRniChOeWZZIIwLDBc\/964eH6hIk7cACWPenmib2zMpEEXMFxu+9mFlF0EMeoNurnDw2Mhc4W\/+ljtgmjlCJ4YTXClK+VErl6+LjhNgjooeCPNXVKbTc1dDKRFpWKTFEEXq0j1v7IsWvB9x5H6eTcKYwNNVliECZTHk\/Xs\/C4Znzo4cieZ7hgjjBMUwVJouM0Dglq8tsJ4F97iajgjlAnfd7o+RsucbQu3L5ppw7y+iyx8rtPvaiUGcsnn\/pDn5P2VMwlh+7LpoGQHE8OLZmytJg2sWyvC2B9czlBi2DLUymhgBRBrzuYSvfVjR3J4FfYb43fjkgl3+\/h4bCoabcfEjmtzLOxMJY96fcMLtYwUqi2ZcMT2T3bv93FBpMGTq5gy\/\/DtuK0Ups2LoWqYPESgUgcnLHnJbNRDDoWC4GRdRvO1bXy8EBwljIR5zMo1EFK\/\/xw7jfYJdwdDopL5FxuZ7u2264XdzhnfMTKZw5ZpZAix68fNYXHeyIZRfhMUkzTDuWXBPORmiGPaXb+T0QsKY0webeLOC4VIniPQIvzzPWPk5fP5j91oltm+E9xcmXhcVkBkCCNGv\/\/Ffg+G5fldnFnJ8vvWHbdsf5wod\/fB1YWvCaJB1qi6+\/LS4pVt77NrJ09bVO8P1HHlO9BzTUr+k6yFhTJpwi\/N3vbQTLd5U30gd+e\/MrgAAEABJREFUA0F0ew4Hj1kpSDd87YuRVaXzHrFJD\/0f480WHMFWHl4N4uh\/EYAAQoQI8SPL0n+30KVD++PSVBfYdMqGvxgyWNw49\/8CIRw0es9DwZzi1Z+fsO65s6xn\/j12y4PzjGeFFWVhkoSxU9\/ICZRLjyxqE8iuvqReEAdGVpYOXzhn1wNxZNiU3qLPpPSV+9wl4ugu9CECowQQRIZQEcUpHd4fl6a6jOJxAoUoRQ3h8nGadRFALE4Ar\/UPuB778JWrRk8RQWQ7DQuReh68z3qcMC4IxHFBs8UnlC65bCWMybFNJGdEyG1gD+b0KIB3\/OEnHH\/LLSKILKLxK0vt6hfGId3hMr1fh3aHqegaAogibve8zu+PS1NdYOJt6NDYQ7vx+3v1uk4AL3xuYRGkB4jR7uHgXqwALugLeomzg+HTOwtzJmo1phLGamRSHD5p3iPG65NcFadMd+8cdNet\/KgliEE5lI9Ich4ph3VzVioufsSae0E0\/S8CZQIs4MDj98NxjXl\/O7cBpKkuMMAYpmS40tdtpNdW++DuaiJYrRfY43qA90kAAV7DJIw14CR0K93ZekEMhkndMW2\/+Vvl7RbRik9a+A1DBBFDhnZx8U\/63ZXRqPKLgPUEPRLEj6X\/7IsbCuaycPEjBtxrF6Y01SXcZoYvEUjCehbcY\/i5xipE8OfvGr1AL4LEIS2C2hMMf\/YgggHz7rnqBcKmEZMwNkIr53ERwhteEO+YWVUQPQaGb7t\/\/znrDgkhfsJ9HLkiECaQpv1xaapLmBHXpck9bs4xOhwaFkH+kEAEEU9EEAEkDHEsTb6FbGRNEpAwNgmuk8lYmXrj0w9HqnD5wog7kc+gl8gq0uGP33M9QLcHMegp1ptloYdN64WkeI4AP9q3r\/5m0BOa7\/z8kOMn3AW08YMyKTu8aR0\/4W2shivK9QZHV4ZOmnOXW\/DiFwgRgTpFRbCrV3OBsEnCJIxJUE0wT0TRbao\/8RNXCqs\/r\/14iztxxgU08hEIott6MfAzs2tX3LYLNuVrD2IjENMfl1WNDFtGjfBO1R5B7FTZ0XLbXRcnghc+dytBrx4fMJ4LQ6JuYcyVq3bj3Hkb2UN4ZyCQI\/OB1BFxjNZd\/mQIpEIY33jjDbv33nudLVy40I4dOzZua8NpSLtv375x02Q9ghPFo7tH3kox7S5zq1EDF3G8\/l+7G2qeE0Q\/bBr0Dt1K0ylV3mfYUM6KnEYCQy1Y7ZjGdrW4Tolk54RwtDeIECKCDIkyTBpeHcpwKAI4\/MWIOHI\/kQop03EJdFwYEbidO3fa4cOH7f3337fnnnvO1q5da+fOnataeURwy5Yt9tZbb7k0W7dutdWrVxvhVRPl4cavL7ieIZvoux\/9c7caFRc\/4shw6LjNDHqJxGM+kYO9nSAGwjhuupgITqiDnuv1wPxtrgn3frmdJ0BPg9WODMVRGxa64Cccv6x1BIZDG+YRwaFDx90CGd8bdEI4vy8YSl5Q7g36IVF68JwKRFxqNBT8MaOTeCDRfuuoMJ4LxA9RfOqpp6y3t9e1ftWqVTZr1izbtWuX80c\/PvvsM9u2bZs9\/vjjdv\/997vbjz32mD355JO2Z88e58\/rh59X9JvofTu9H3H0YRVuIIiul+iHTWfOc69\/qojXYACrUTGfLHztw+R2ngALNJi7oib0SvBz3W7jx38IsTj+gSva+3FdQBs\/KJO6YL5Yrgn3\/vFcL4SIGULoe4P4nQjOnWX8QUJvsMevEJ1+e0W2lJmWU4EqKpfVgAnUu6PCePbsWRseHraHH3643ISpU6fa0qVL7cCBA4YIlm\/owi2MAYPfRM815v1VN9UHolhebRr0Dl0vsQXDpqw+ZTg3aoRTL5kIxBEYCnpCDCVyjwUm+LnuhFE25ssOX\/uwsOuEsM5hUVaJ+t5gOI+4azggpmk4FSiufkUL67gwlkolmzlzZgX306dP2+XLlyvCEc5nn33W9u7dW56LZAiVHuayZcsq4ucpoOFN9YEglnuJAYhGV5sGScb9f9K8R9yQbtgdN5EiFJYAw7cM40aN8HZDocxoPfAT7usSK4QnT1v49Bh63\/QIGxFCn793EUWuu+d1\/lQg6lF0a1oYGQZ99NFH3YKZlStXut7dCy+8YMwZJg2VodPt27cbw64svHn++efdfCPhSZedfP61S6h7U30gitFeolab1maru+0hgJBErT0lV5YSrUfPg\/Pc\/kGEqjw0Oo4QVubaeAjzvqTypwBxjXk\/w9\/4Ze0h0JQw0kNjjm\/z5s324osvlmvKNXOGSYsjAswCHXqNLNjxIllPuYODg4aVK52xC4Yp2UTP8CVVZw8hfsLxY0n3EilDJgJ5IECPEBsjhP0DxopQP0eIePY8OLJtoqv3zkSazfwj4scpQJwGNBTMw+LiRzS5l0jByjSWQMPCyLwfi19YPeoXv\/ice3t7jYU0iCM9Sh\/eSpetHAjiunXrygt2qAf1qadcerfMYW7atKmV1Wp7XrHziUEvEVF0K05H5xLVS2z7oxlTYFo8LO64fupXrjrMZ7mLgn4ghAjftZODbsUoC2bwt1MI49Cn+SSeuPrmOaxhYWTej\/m\/uXPnxnKpFh4XmblFFt+wCCd6n5WpU6ZMiQY7\/\/Tp0yvmJSn3\/PnzFpeXSzT6sWHDBtuxY4etWLFiNCQnTiCK5aHTFq04zQmZwjcDUWQbgF\/wcv3UuUK9kHeMEB4fcGIIA74Y\/hVLSfcIKWs8Y26Tk3foIRKX+U78hOOXtY9Aw8KIWCFaJ0+ejK0lWya4T7zYCKFAhLFUKtnBgwfLofRIWZFKr46FNuUboYsLFy7ECuCMGTMqBDOUzF0uXrzYlixZYrNnj53kdjcz8MEewesnfmLsRXTVRRBPHbMbbMPovnXkfNMWrDh1eesj8wQQxSJuA0AMEb+rISFkwQwi47dPNL5Ypj1fB+pISRo+hUJnrGFhRKxYFcoGe4Y1w9Vmjo\/VodwnXvhe3LUfeg3nxXwhPVL2JcalYdiU+c3169eXDwGgHizAYRiXPOPS5SmMvYL0Dq1nsrmh0otn3Z5EVq3mqZ1qy8QJMGyKQOR9GwBCyHAow6PMz0WHR+kRYoiNF56J01UOeSXQ1UzDWP3JPB8LYF599VV3as0DDzxgCByn0XC\/3nzXrFnjTrt54okn3ApX8mBRT1jgWGyD+Tw3btzo5jLp+bEqlbTMMZKXj5NXl0U2LLzp6vuqTZp9v3V9+XfMgh5iKZhTzGub1a7mCSCKpO7O4TYAxJD2jekVXrlqiF+0VwgDmQiECdS6bkoYyRDh2r9\/v7Eq1NvRo0fLp9EQp15D0GrlgRBi4fzCaUiLP3w\/z9csvCn13GrGq6EQx75FeW5uJtvGECY9l6gR3s4G+fkqv+zfl+39iIgPS7uLEI7bK1zQ54RRvcK0P810169pYUx3s3Jau2A+0a06\/fTDm0OnCGROm5v1Zg0d6reotbtNPaNCwbJ\/lv8PZWwbgBfDMb3CC5878ctbr5A\/mng+uHxPrh7\/IPj+HHf7KvHL2kegYWE8d+6cLV++vHzqTLSq7HFk4z\/xovfknwABL4qj84klDZ1OAGbySemxsKrQ98hw8ROefOljS5i87CGj54g4DgVijYs\/\/B7CsSk660MMo0OkfisF84QYPDvBMmkyPB\/mhSmHVcT4uZa1l0DDwjhe9aqtVh0vne7XIBCIIottOCQ8iWPdapSsWxMgwMZwBIgsuuffY\/i5brchICz7R5gpG1HBTzj+ThtCSC8pduHM\/L4xb6HodF2TLJ\/nwTOKGuFJlqu8KwnULYwsfmGhCwte+vv7jQUv+KPGYpyirA6txNn6ELZnuK0YQdaIoluFGlzr\/1wQaGsjvEh7t62FRwpzYugP4\/75CaN3xHYKRLs7LIYxb6KIZJUrL388RS1XDcxIY+oWRha\/sMiF9ybOnz\/fnU2KP86KtBAmyefs5hMHj43MJ7LARvOJSeJW3gkT8GI4Zr7wylVjk33Pg\/NczxBhVA8p4Qeh7MclULcw+px6e3vt7bffbmr1qc9D7jgEgqFTJ4qji2w0nzgOL91OLYE4MRwzX7igz7p677TS5FtS24a6K6aIuSHQsDDSchbWsMAmOozq\/dwjDnFlDRJAFC+eM3\/eqUSxQX6K3nECiGGtxTP+xJmOV1QVEIEqBJoSRuYROfbtnXfecW\/X4JQahlTZ3D9t2jQLH\/BdpVwFxxEIRPHGx++NiKLOO40jpLCUEoiKIfsNXc8wPF8Y9AxTWn1VSwTGEOgyG+Mf10NP8MiRI+bPMuXw7jNnzhhnnHJcGyfQ8PYN\/ONmpgg3CSCKwXyiXbtiLLLhhJubN3WVRQKstPRL772bxXZUq3NdYliwxTPVWCk8WwSa6jHSRAQRl4PAL126ZLx1A\/\/DDz9sYT9hsnEIeFEMoiGKWnkagMj4\/4gib7RgSJGmsB\/t860\/NO8nrF1GXYYOHbdr\/R+4IhFp\/IS7gAY+EEN6g34BDdcVPUOJYQNEFTWNBBoWRt6awTCq36+IMNKw8V73RBxZDIGwKLZg5WlMCQpqMwEEJ21vtBg61F8WZcQZf71YomJIeolhvfQUL4sEGhZG3prBMOrOnTvd2y1YpXrfffeVXx3FK6SYZ0RAswikrXVGFAd+ZqXbprvXRbW1bBWWGAF6ZIhHWt5owfaH6KZx\/IRXg1BVDOfOctsq3AIa9Qyr4VN4xgk0LIy0l32KixYtMhbh4H\/xxRcNoWRVKu7rr79uCCj3ZPEEWHXKxv3SHb1W+vK8+EgKzSQBRJGKd0\/4jRbk0hqLbhrHH83ZiyEn0PDaJtrheoZhMdQCmig2+XNIoClhhAMb\/jGu6TX6N23g4idcFk8AURz++D23cV+iGM+omVCGMIeCubSoEd5Mfs2m8SfL+DdY+Hy8n03sPqzTrhPDC59bWAyHy5vu7zPXM5QYdvoxqfw2E2hYGFltunLlSuOlxG2uay6Kcxv3vSjqIPCWP9OhYC4tai0vZJwMs\/BGCwSRHuG14wMWPo6t58H7jPp3SQzHecqN31aK7BBoWBhZfXr69Gnzq1Kz09TO19SJok6zSexBMGfG3JnvsXHmJn7CEyu0SsZpfKOFF8PwilIEEE4IYpp6slWwKlgE2kKgYWFkmJQN\/OvXr3eLb9pSyxwUIlFsz0Nk7swLYc+Cewx\/e0oeWwp14A0WXmwQH\/yEj42ZrA8xZEtFWAzdvOHoxnvq1+46Jdti5S4CEycwvjBGymCDP6J46tQp400bLLiJmo6EGwtNojiWR5F8vvc6ac5dbWu2F8PwvKETw\/AiGq0obdvzUEHZI9CwMPb29hoLbDgCrppxn3jZw9H6GksUW89UOcYTQBDL84YnTxuvcRp5c8V9pkU08cwUKgJxBBoWxrhMFBZPIIWiGF9RhWaWAGIYHSoNzxtyndnGqeIi0CECEsaEwEsUEwKrbM2LYcVQqeYN9e0QgZYQkDC2BOPYTCSKY3nI112HoIAAABAASURBVBoCCOKYodILnwdDpDqJpjV0lYsI3CQgYbzJoiVXEsWWYMx8JhwqMHToeOh80l8ZfsIbaRxiGDdU2vPgPHc0m4ZKG6GpuCJQH4FUCCOHBfiVrQsXLrRjx46NW\/t9+\/aZT4NLHuMmSjiCO9FG+xQTplw7+7Dw0LuqHTvZu0OH+o1zUymFTfT4ua7HEMRaQ6WlybfUk43iZIeAapoiAg0LI9s1li9fXlW8EKxGtmsgaJyvevjwYWOVK+9zXLt2bc09kpSxevVq27p1q0vz1ltv2ZYtWzp6Go8TRZ1o09GvNqKYllc9sTeQwwWiRng1SIghYu73HLKqlH2GPQ+OrirVFotq6BQuAi0l0LAwjle6fx3VePG4j8giik899ZT57R2rVq0yXmu1a9cuolQYR9LxImQOLn\/sscfcff+C5AMHDrgXJrvAFn4MX75g10\/8pMIIpxiJIhQ6a4hi2l71xOECUYtSQgwZKvW9Q67dnsPQQppoGvlFQASSJVC3ML7wwgtu6JJN\/f39\/fbEE084P8OYYeONG2Ghq1X9s2fP2vDwsD388MPlaLyVg9daVRO5gYEBGxwcHJOGxLzxY8eOHYm91eNGIIxRo1y7esXKB4Lr7FOHpBMfDFnS20rLq57GY4AgUl93Vil7DqMHd6t3OB5C3ReBxAjULYy8SYOhToY858+fbwxf4o8zRKqeGiOMpVLJZs6cWRGd81g5lzV6w6cplUrGkK0XZYZko3Fb5S9NmW5d8x6xrtn3uyzd+xMDf6lnspVfHSVRdGw69YHIUHb3vNk4ZfN+hLMc2KELxJAeoR8q5bqr907rYSHNgj7jukNVU7EiIAIhAnULo0\/DkOfbb79tDF\/6sHa6DNVyHN13v\/tde\/PNNw1hRqTrnWOkt4k1WudJ8x5xr4kiXSkQwUl9X7WyKObmfYq0rn5j+HLo0HG32jLsEl5\/Lq2J6Y9e86928rl6P3N1PqzdLoKIcMe945B6aSFNu5+IyhOB2gTqEsZz58653hm9Mn\/te2pxLj054tUuuvm706ZNs82bN5fnJRFpFu0wXzleubwyi6HaTZs2NV+Ba1fsxuAxs6DHWPT3KQ4d6g+Ecaw1D7b5lD1BjwuRufHJBbv8\/T1BnY47Fz+iyb3mc288JWJIj\/Dq8QFDELmmDt1BPXU8W+M8lUIE2kmgq57CekfPR2WI1F\/TU6tmSZ+VOmPGjIrhV16Ddf78eWOotVabNmzYYMxFrlixola06vcQw9umu\/tdfYucW9QPVlj6VZeeAX7Cvb+d7uRlDxkiiBgi2Lj4b\/vW19tWDQSxoncYWkjTzt5h2xqtgkQgZwTqEsak2szcIotv4sSMlalTpkypKBoBrAhsIGDx4sXGAqLZs8fORY2XBStQ2bzfFQyjErfooggDzK+65BrDj9sJQ5B5tRNiSPmINH7C8SdliCE9wqq9Qy2kSQq98hWBRAjUJYwMTzI8GjdsGhdGXNKMV2OEsVQq2cGDB8tR2Y7BilSGO1mhWr4xevHAAw+4q3feece5\/oO5x7iepL8\/ERdRvP4fO9zw6Y2P37PrwTDqtR9vMYRyIvkqbTIEvBAydJlMCSO5IojqHY6w0GfSBJR\/OwnUJYxxw6esTp0zZ055k314WLXeoVTyZWsHC2f8aTfbt283VqQ++eSTsRx8Gt4J6cWXDf+NbBOJzbhKoBPFo7tt+NcXrDTtLrc6tXTrHc5\/\/b92V0ml4LwSQAzVO8zr01W7RGCEQF3COBI1mU\/mLVk44\/dFIpLhhTWUyh5KjGuMNOvWrXNDovRY\/Sk4hHO\/pRYIIj1DRLH70T+3SfMeMVz8iOWNU8daWpwySycBBFG9w3Q+G9VKBFpNIGlhrKu+CJrvcR49erRiKwh7KLFwZpx649Pg4g\/fb9X1jU8\/dFmVvnKfc\/2H9yOOPkxuvggghuod5uuZqjUiUA+BVAhjPRXtVBw281P28Efv4pTN+\/1inPINXWSeAIJI75BTaXDdEW1zZ1nPg\/cZ85ZaWZr5R6wGiEBNAhLGmnjMuubc7zb2D1\/6lV3b\/\/fuvFRc\/IhmaXSV6jjZ5ON2zlvBwQThM0s5iUb7DnP+0NU8EYghIGGMgRINmrTwG4YIIoacl4qLf9LvroxGLZwfMbl6fCCz7fa9w6s\/f9d4NRRvtOhW7zCzz1MVF4FWEJAw1kGRs1K7f\/85tyKV6PQS8ROOv6iGKPKaJ95q4Rl8vvWH5Zfz+rB2udRn6NBxw6XMq8c\/cCfgeD9h3hDEit7h6EZ8eoo+Xo5dNU0ERKAKAQljFTBxwfQSCfcu10U1xAZB5HBu3mjBZnpc\/Fd+9NOOYRk61G\/UgQrQA8TPNYYYhhfTRHuHfv8jcWUiIALFJVCXMLJfkE37bI3wxukxHObNVgkf5l3ikqa4WPPfcsSHhSmI4ZRnlhkn3uDi514nhlcRNgQ6aiyeoa6cWYqLv1u9w\/x\/SYvUQrW1pQTqEsbe0bNS2RZRj9W7wb+lLVFmbSWAwFBg97yxR+t5P+LI\/XYbAo31PDjPmCvkeDgEkZ4iK0p7HrwvCJ9tiGi766byREAEskGgLmHMRlNUy3YSQHAoz7\/WiWvM+xEh\/O02hksRbcQQN9w77FSd2s1A5YmACEyMQIeFcWKVb1dqdyzciZ+4s1Ipk0391wM\/4fiLaGl7zRM9wvBiGkSwvNVCh3gX8SuqNotA0wQkjHWic9s0Rk\/B4Yg4\/HUmzW20yR1+zdPN3uG7du3kaYsuptFG\/Nx+9dQwEUiUgISxDrxsy+ia94jbrhF2Ca8jeW6jME\/Ha538+w5pKH7CuU7KEMRrJweN4VJ6il29d5oW0yRFW\/mKQPEISBjrfOaTAmGMWp1Jcx+NYcukG4kYIoKsdkUQ6R1SLotpcJMW46Tbp\/xFQATSQ0DCmJ5noZrEEEAQWUSDGOJqMU0MpESClKkIFJeAhLG4zz61LUcMw71DrukV0jvsnqutFql9cKqYCOSEgIQxJw8yD81AEOkVVnurRR7aqDaIQCcIqMzGCEgYG+Ol2AkQQBArFtMs6BvZiN97ZwIlKksREAERqE5Awlidje4kSAAxpHcYXkzDSTUMlzJsqq0WCcJX1iIgAjUJpFsYa1ZdN7NIAEEM9w7Di2nYdpHFNqnOIiAC+SIgYczX82xra3jDxtCh4+7VTr5g\/IR7Py5iyAKacO+QXiG9Qy2mgZBMBEQgTQQkjGl6Ghmsy9Ch\/kAY+8s1x+89CKIbLv35Cd7RaOHeIcLo48kVAREQgTQRkDCm6WlkrC5sqo++4qnnwXlmXwyZ7x3SU0QEe\/RWi4w9XVVXBIpLQMJY3GffkpbziiesJxBEBLDrjinqHbaEbMozUfVEIMcEUiGMb7zxht17773OFi5caMeOHWsI+QsvvGArV660zz77rKF0ijwxAgyV0iMML6ZhAY3eajExrkotAiLQWQIdF0ZEcefOnXb48GHjJcjPPfecrV271s6dO1cXmX379tmuXbvqiqtIrSGAIDJ3yEb8a7zV4spV01aL1rBVLiLQAQIqMkKgo8KI+CGKTz31lPX29rqqrVq1ymbNmlWX2JF+\/fr1Lp0+kifAatNrcW+1WNBn9BSTr4FKEAEREIHkCXRUGM+ePWvDw8P28MMPl1s6depUW7p0qR04cGDcodFXX33VFi1aZE8++WQ5vS5aS8D3Dq\/+\/F271j9Q8c5DFuC0tkTlJgIiIAKdJdBxYSyVSjZz5swKCqdPn7bLly9XhPsAhlD37t1rTz\/9tA+S20IC0d5hafrteudhC\/kqKxEQgfQS6KgwNouFRTbbtm0z5iPvv\/\/+ZrNRugiBWr1DbcSPwJJXBEQgtwQyKYzbt293D4T5SHfRwMfg4KBhDSRJVVR6ckOjp82EXcKbrShpw3OHnekdNlt7pRMBERCB1hLInDCylWPHjh320ksvGfORjeJgWwdzmJs2bWo0aWriD42eNhN2G62ceoeNElN8ERCBohDoqDAyt8jiGxbhRIGzMnXKlCnRYDt48KDr8T3xxBNu3yP7H9muwXYPFvEgnBWJQgEbNmwwhHXFihWh0OxcstiF02a65\/e5SpfuuN3wE+4CanwghrH7DoO8eh68TytLa7DTrcYIKLYIZJlAx4WxVCo5sfMQmT9kRSq9urge4Zo1a9x+R\/Y8emNV6pIlS1w+4805Ll682Ig7e\/ZsX2TmXHfSzIJ7XL0RRPzOU+UDQay175A8qiRVsAiIgAgUjkBHhbG3t9fYw7hly5byaTfMH7IiFbEr3NNoYYMRQ3qH4TNL2WvY8+A869G+wxaSVlYikHcCxWtfR4UR3PQAWV3qh0YRyc2bN5c3\/BOHI98wrmW1CSCI9A6vht9oMXeW9QRDpZxlWpp8S+0MdFcEREAECk6g48IIf8TRD4sePXrUosOhGzduNIy4ccY95g3jhl7j4uctDDGM9g4RwfKZpb135q3Jao8IiIAIJEYgFcKYUOtyny0Lb0qTe2xM73B0IQ3CqN5h7r8CaqAIiEACBCSMCUBNMkt6hwyV0kPsWXCPTZpzV\/kAb23CT5K88hYBESgKAQljBp40YogQXj0+4HqH106eNuzq8Q9s6OfvFWObRQaek6ooAiKQDwISxhQ\/RwTx2ujbLOgllm7tcSJ47b3Tdv3Ur2z44ufOPt\/6w8Bf32u6UtxcVU0EREAEUkFAwpiKx3CzEojh9VPngp7hu4GdcG+zYL6QVaVdd905EhYIYteXppvb2B+4COSVH\/30Zia6EoF0E1DtRCDVBCSMKXg8iGF4qJRr9hxyug2CiDBSTQQQ0UQUpzyzLBDGBYaLn3sMtRJPJgIiIAIi0DwBCWPz7CaU0othdKg0LIbRE2kQRQrtnjf21B7vRxy5LxMBERCBthHIYUESxjY\/VAQRgWOLxbWTp234ytW6V5WyPYPqXjsxiFM27\/c9y\/INXYiACIiACDRMQMLYMLLGE5TFcHRVKUOliFhPg8ez9SzoM9Ld+OSCXf7+Hhs6dNy5+BFN7jVeO6UQAREQAREIEyiwMIYxtP4aMUQAmfejd8g1Q6PhodJmNuBPXvaQIYKI4dChfsPFf9u3vt76RihHERABESggAQljCx96VAwZMmWLRVgMEceJFEn621d\/01iRSj70EvETjl8mAiIgAiIwMQISxonxMy+G1yL7DbtHD+5O6jQaBHGCVc9VcjVGBERABFpFQMLYBMk4MaxYRKODu5sgqyQiIAIi0HkCEsYGnwFzhcwZXmNF6YXPyytKWRjTJTFskKaii0AcAYWJQGcJSBgb5T\/5Frcy1K0offA+d0Rbo1kovgiIgAiIQHoJSBgbfDYscmF+r5kVpQ0WpegiIAIikHkCWWyAhDFjT+1GMHw7dOi48WYNqu79uPhlIiACIiACEyMgYZwYv46kHjrUb9f6B1zZHAOH33n0IQIiIAIiMGECEsZqCEPh9MaGgl5a1AgPRWvLJUO57GGMGuFtqYAKEQEREIGcE5A53b3aAAAQAElEQVQw1vmAh4JeWtTqTNryaLd8bYFFreWFKEMREIFxCbzwwgt277331rQ33nhj3HySjkAdfD337duXdHGZz1\/CWMcjpDdGD40TbIjOEWz4CccvSz0BVVAEEiGwceNGe\/\/995298847tmTJEnvyySed34evWbMmkbLrzfTYsWO2ZcsW27p1q6vXY489Vm\/SwsaTMNb56OmhTZpzl4vNqlT8zqMPERABERCBXBGQMObqcaoxIlAAAhlsIkOZ3\/72t23lypVu2JUhWJpBb27hwoUuLG6ok2HPRx991P7hH\/6hapzPPvusnG80D9I\/8cQTdunSJVu9erWLR3zKpg4+PnWgLoRj586ds+XLl9trr73myo3eJ06eLRXCyJem2gOKg8+D9V8wn44vQFxchYmACIhAGgjs3bvXli5d6oYzGYJFiFatWuXExw+7vvjii\/b8888b93ydT506Zbt37zaGaonHUO369esN8eK3EMG7++67Xb7cZ8jU58Gw6VtvvWXTpk1zQ6k7duywqVOnGqJ45MgRO3z4sEuHACKg4d\/Rixcv2r\/8y7+4OEePHrX777\/fVyn3bseFEVHcuXOng89Dfe6552zt2rXuocfR918E7vkvCl8Evhzhh8r9VhorUK+f+pXLki0S7kIfIiACIlAngTlz5rj5Rx\/94MGDNn\/+fDcv6cMefvhhd3n27Fnn8oGovfTSS07Q8D\/99NN2\/vx5J5SXL1+206dP29y5c7nlDDGsJWSILiK9bt066+3tLadBcLdt22b8xrrA4OOpp54qxwm8Sfyfyjw7Koz8xYMohuHzF9SsWbNs165dscAGBgZscHDQwl8UvghxDzU2gyYCEcVf\/+O\/lvcOXj91zj7f+kPDbSI7JREBEahBYPjyBUuz1ah6zVv8rk2ZMqUch0U5vgdHB4HRL3ptDHuWIwUXM2bMsJkzZwZXlf8jbIsWLbJXX311zDBpZcybIQgyeT7wwAM3A4OrZcuWOZFFbAOv+z8suC6gIB8dFUb+KhoeHjb\/VxLM6eYz3HDgwIExf7lwD6M7zz1c\/N6SeoCI4hd7fmr0Eru+NN3catTAxX\/lRz\/1xcsVARFoEYHhwWOWZmtRM91wKXN3CCLCxsiXH\/ZspAyGZRmCZVgUsSM\/hkpr5cHwLCtoieuNUbdaaYp0r+PCWCqVYv8aYngg\/JdLrYdC1x+xZJwdYa0Vt9F7CCA9Q0RxyjPLAmFcYLj4uXf1+MgJNI3mq\/giIALxBLrmPWJptvhaNx76gx\/8wA2l+ikhRr4az2UkBb1PpqIwRJIRN3qhI3crPxnWRUiJH7b9+\/cXcug0SqijwhitTLN+HjDGUMB4eQwGw7DYePH8fUSR6+55s3HK5v2IYzlQFyIgAiJQBwH+mD9z5oxbjBP+Y55hzuhQah3ZjYmCSDK1dPLkyTHh3sPoGnOUjNj5MFyElEWN1A1\/kS3zwshEMiuw+CLU8xcXD56h2k2bNtX13NnMT8RrJwZxyub97GksB+oiowRUbRFoLwHEkBEu1liw1oLS+S1jIz7X1USNe2EjLds5EDUfTj4srqnWUeB38vHHHx+zyJE0lP3ss8+WF\/n4\/IroZloYeZgs1uEhM85ezwPcsGGDMeG9YsWKeqJbz4I+9\/7FG59csMvf32NDh447Fz+iKWGsC6MiiYAIRAi8\/PLLxoIcP9fHbxnbJhjmrFcYe3t77c033zQE1s8VsoCH1f0IYKTIspffSxbt+LJJQ9m10pQTF+Cio8LISisW30S79HDnCxNewUVY2JoRRdIvXrzYLY+ePXvs0Cj3qtnkZQ8ZIogYDh3qN1z8t33r69WSKFwERKBDBDpVLL1A\/uhGdKJ1YHiTe8Tx97gmzM\/xscUCYWKez+fh\/QigT8fCQx+XMO6RxueDS3ncw6LxCcMog7jeKItwzOcZDiO8KNZxYSyVSsa4ugfO+DYLaRju5Ivjw8Nus6IYzqORa85EvX31N40VqaSjl4ifcPwyERABERCB\/BDoqDD2BsMA7GFkbBuxA+v27dvdXhrmDPFHjTF1DgBoZPg0mkezfnqJpPUu1zIREAEREIGkCHQm344KI02my894OGPcjJEjkps3bx6zZJg9ORjxWYbMHhxc4oeNSWiEk3gyERABERABEWiGQMeFkUojjn6cm7FzxsQJ98ZYOIY\/HNen8S7j7PRCiScTAREQAREQgWYIpEIYm6l4O9Nw+s3QoeN2rf8DVyx7F\/ET7gIqPxQiAiIgAiKQUQISxjof3NCh\/vLZqGz6x19nUkUTARHIMQGmeTjaza+TCDeVMO418oID4mpaKEyx\/dcSxjqYs\/qUFalRI7yO5IqSdQKqvwiMQ4DTal555ZXY853HSVpxmy0SmhaqwNLWAAljnbhv+doCi1qdSRVNBESgAAQ4lpJV9QVoau6bKGHM\/SNWA0VABEIEErnkBBm2kHECzXgr4\/3wanhFPcOnvmJc+6FUhmk5xpL93f4+LuEY1xhHwlXLj\/uyxghIGBvjpdgiIAIiEEvgb\/7mb1w4r5ByFzEfiKI\/+s2vpudtGJz3zL1oEs477e\/vN95D6+8hvEeOHDHuEYYoss2NV1aRJy75Ec59WeMEJIyNM1MKERABEaggcNdddxkHlrDHml5fRYQggFO+5s+fb0uWLAl8I\/\/799HGHY3J+xV5qTDpRmJb+SXu3EMk6aWyF9xvc8PFTzj3fbpcugk1SsKYEFhlKwIi0ByBoUPH3WH9aXVrtYreIKK3fv16ixMl9mFzPirHXdKjY\/iTw01YvBOXb29vr3HYN8dkMpyKcU0Y93iXI6+Q8uLq88Bf7RxqH0dudQISxupsdEcERKADBLrn91marRYSBO+ll14yxCpuSJXhUrZvIIjc37p1qzH0OW3atKrZMmTqh1MZUuWaMJ8AUUVcydMb\/gsXLvgochskIGFsEFhroisXERCBagTYBpVmq1ZvH+6HMnknIj06H477gx\/8wBhKJZz5QLZmEF7LGDL1w6kMqXJNmE+DqCKu5Be2uFPEfBq5tQlIGGvz0V0REAERaJgAQ6oI4Lp164weHRkwDHrmzBmLvjkIsfNxiBc1hkyZu9y9e7dhfhiVeLy6Dzc6P8kcp1\/Zyn1ZYwQkjI3xUmwRqCCgABGIEvBDqvTm\/D3C7r77bgsvimFolRWlxDl58iROrDFn+OGHH1p0GNX3TlmFSl4kZm6TOU7EFFElTNYYAQljY7wUWwREQATqIoBosbcxHPnll1+2WbNmuVWpzAfSs3zttddszpw5VksY+\/r63BAs8cLDqOTNgh5WoTKvSJ4s\/kEUCee+rHECEsbGmSmFCIhAbgk03jDe\/ONXmkZTc495Pz+XSK+RuIRhzANyb\/\/+\/UZc0nt\/uLfn0xEvHE58DBEkP2\/4CZc1R0DC2Bw3pRIBERABEcgpAQljTh+smiUCIiACRSfQbPsljM2SUzoREAEREIFcEpAw5vKxqlEiIAIiIALNEpAwNksuyXTKWwREQAREoGMEJIwdQ6+CRUAEREAE0khAwpjGp6I65YmA2iICIpAxAhLGjD0wVVcEREAERCBZApkVRs4C5JQHb\/iTRaXcRUAECk9AAApBIJPCiAhyNqA\/UZ5Xt+D3ZwUW4smpkSIgAiIgAokQyJwwckL9tm3bjDMIOYsQKhyhhJ9XuuCXiYAIiIAIiMA4BKrezpwwXr582U6fPm3Lli0b0yj8R44cMU6WH3Mjp57BwUHbtGmT4ea0iU03CyZiU4lPXCqZECIuUIi3orLJnDDy3rHh4WHz7yELP87z588b98Nheb32X9i8tm8i7RKbeHriIi7xBKqHFvU7kzlhrP4I67vDg866UX\/fWq5lg67n7DmIzVge4hLPQ1xqc4FPq\/4t+Xyy4hZGGGfPnm2LFy+2lStX2tKlSzNvtIMvGW4e2tPKNsBEbCq\/4+JSyYTvnbjEc2klG6Y2+DeZFSuUMG7YsMF4F5pshzjsSAsD1UP\/HvP\/HVixYkVWNNHVM3PCyNxiqVSKnUucMWNG7Nyja2nwQa9xyZIlJhMDfQf0HdB3oH3fAX57g5\/gzPyfOWGcMmWKzZo1y\/bs2TMGMv5FixZZ3Nutx0SURwREQAQSIqBs80Egc8I4depUe\/bZZ23Xrl3GRn8eA+7evXvt6aefxisTAREQAREQgaYJZE4YaSkb+jntZvXq1caRcLivvfaa+Q3\/xJGJgAiIgAiIQDMERoSxmZQdToM4vv\/+++YNf4erpOJFQAREQARyQCCzwpgD9mqCCIiACIhACglIGFP4UMarEnOqDCF7Yx8WZ8iOppMTEOBA+YULF5bnoYOgQv\/P94Pvif\/OPProo4U5PrHWg+cISVh4LjCCVa00eb7Hv5vly5fHfjeivzv488pCwpixJ8uXkTlV5lgZRn7nnXdcCwgr8j9oB2H0Aw6vvPKKXbp0aTSk2A48+H5Age8L3xtWcP\/Jn\/xJ7A8g8YpgcPmrv\/orgwVMYEO7YcU9rotk\/JGwdu1au3jxYkWz+d3hDUZFeaORhLHiK5DuALalPPnkk+bnVFml+9JLL1l\/f78dPnw43ZVvU+22b9+eHxYtYMb3goP3X3\/9deP7QpYvvvgijnkxcJ6CfcCFfzd+NTts+LfEUWgDAwOFooHwsa\/z1KlTFe3mj4SivdFIwljxNUh3wMaNGw0L15JDDzjcIBxW1GuGgjhJZf369TZt2rSiYhjTbv6YolcU3uPL9f79+8t\/YI1JIE+hCCCK9JL5YwmLNr6IbzSSMEa\/BRn081c\/bxZBIDNY\/ZZVmb9sGUJ96KGH7IEHHmhZvlnOCCZnzpyxuXPn2htvvOG2NzGfxrwaQ2dZbttE604Paf78+ebf4worvj+c0tLX1zfR7OPSpzKM0SeGktesWRNbP95YVLQ3GkkYY78K2QnkHzPDHPwDL9I\/5rgnxNAYQ4Zxf\/XGxS9CmP9r\/9VXX3XN5QcQowdZ9DlGhk4ZXQAMfyzwx9Tdd9\/tzhHmHuGyYhKQMGb8ub\/88stufpG5kSL\/Y6b3w\/DpunXrdCxgzHeaeelwj8D\/8cAJUjHRCxHEsDsrl+lN88cCRsPVm4ZCsa0uYSw2ovS2\/oUXXjCOwmOxSdFP\/aFHRC+IYaH0PrHO1Ywf\/3Dp\/szhkydPhoMLdc0QKiMtq1atKrdbfzCUURT6QsKY0ccvUbz54OgtHjlyxJ2fy5AY9sQTT7jtGiwqgNXN2MW68gJYrFbX31qGTsMjLZ5Xkf9giNJj7UKp1NwbjaJ5ZcUvYczKkwrVkx\/65nuKoYxyculXWDIU5o39VqxKZb9ndBVvTppdVzP40V+6dKkdOHDAmI\/2ifzcY7Qn6e8XxWVhUpiLb3fRuXgOuP6PBVY34\/eGn1Ea\/v35sLy4EsaMPUlWFkoUM\/bQOlxd5hdZlMSQO1VBCNjYzjX3cIto7F9kH6PnAgPm7GFVZC5wCBt\/XBXtjUYSxvA3IOXXDBnu3LnTDREyVMiQYdgQwW0L6AAABApJREFUzZQ3QdVrMYF6suMv+t27d7teI98XVl+SjjDucV1EY16ePzL5NwUXjCH5N998Uwu4Il8I5u4ZfWFqAk64eX6jkYQx8gVIs5cfMTZl++HCqBtedZjmdrSjbvzoHT16VBvYR2HzVz9bE\/x3hmvCRm8X1on+m+LfF2FFBcJvSDUGiKP\/\/uDizysnCWNen6zaJQIikDECqm5aCEgY0\/IkVA8REAEREIFUEJAwpuIxqBIiIAIiIAJpIdAKYUxLW1QPERABERABEZgwAQnjhBEqAxEQAREQgTwRkDDm6Wm2oi3Ko6UE\/HmcLHGPWnh7DXsLV65c6d6A0aoKkL\/O\/WwVTeVTJAISxiI9bbW1YwTYA8YSd2+czLNly5aWCmHHGqeCRSBnBCSMOXugak42CLDP8vHHH7eEz+TMBgzVUgRSRkDCmLIHouqIQJgA5+KGh2D37dsXvm2chsRwqY\/DNWFjIo16COc+xvVosBwREIEIAQljBIi8ItAOAsw9vvvuu+ZfcxQt0885ckQZL2BmCJbhWI7i8uJIHvQ6n3rqKeM+xnXcC4gRQsI59LnaySbROsifMgKqTtsISBjbhloFFZkAguZ7dbicdfvhhx\/a2bNnY7EghhxwvXnz5vK5nRzBxeHW27Ztc2\/KOHjwoEXfJxh3pJcXxVmzZhmHZMcWqEAREIEyAQljGYUuRCA5AvT26NF5Q\/hmzJhhr7zyihO5aMnMPXKfd+GF7y1btswQzP\/+7\/92h4JH3ycYjsv1+fPn7Tvf+Q6X9vrrr5vOR3Uo9CECNQm0QRhrlq+bIlBIAhxUvW7dOidyAwMDsQzo4fEuvNibo4HjvTfw0qVLLiYC+eqrr7prfYiACNQmIGGszUd3RaBjBHgvIC8UjlaAniTCSjg9S9xqNmfOHPunf\/on4xVBu3btMj8\/WS2+wkVABMwkjPoWNERAkVtLAJGLDpdSAj1BennROcg9e\/YYPckvfelLxjDqmTNnYodiySNsS5YsMczPT4bv6VoERGAsAQnjWB7yiUBbCLAgZv369cYqUt\/7CxeMiLGwZu3atW5LBvfo7dHre\/bZZ91c4dNPP+2GYrdv385tZ8RZuHChsWLVBYx+MLf40ksvVcQfvS1HBEQgREDCGIKhSxFIikB0VSrChyiyijSuTISMlwmzvYK4rGR9\/vnnjRNzWJ1KGg4JiL6BnjgIJfeIEzbC2N7BiTsjwhm+q2sREAFPQMLoScgVgQQIIEZHjx4t7zP0q1Jxw6LohTAcRnU2btxYTks+5Ee4N3qb7EskPywch7y4Rxwfn\/zCcXy4XBEQgZsEJIw3WehKBERABDJLQBVvHQEJY+tYKicREAEREIEcEJAw5uAhqgkiIAIiIAKtI\/D\/AQAA\/\/+6CkapAAAABklEQVQDABLkoW+IiH1nAAAAAElFTkSuQmCC","height":302,"width":454}}
%---
%[output:85d28524]
%   data: {"dataType":"text","outputData":{"text":"Wrote: \\\\Data-Server-2\\个人数据\\张天夫\\202612\\English_FigS1E_UndelayedLearningCurve.svg\n","truncated":false}}
%---
%[output:6ab8c284]
%   data: {"dataType":"text","outputData":{"text":"\n=== FigS1E sigmoid (group level) ===\n","truncated":false}}
%---
%[output:41184eed]
%   data: {"dataType":"text","outputData":{"text":"Naive  : slope=0.3288 midpoint=3.7557 R^2=0.3241 (n=27 mice)\n","truncated":false}}
%---
%[output:13792177]
%   data: {"dataType":"text","outputData":{"text":"Transfer: slope=0.8858 midpoint=0.5995 R^2=0.2904 (n=22 mice)\n","truncated":false}}
%---
%[output:1a19636a]
%   data: {"dataType":"text","outputData":{"text":"LME Group P (blocks 1-7) = 3.17211e-07\n","truncated":false}}
%---
%[output:65991d64]
%   data: {"dataType":"image","outputData":{"dataUri":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAAKoAAACXCAYAAACFksDxAAAQAElEQVR4AezdS6tcV3YH8H3ktyzbV7Jl2fJDOCGThJ4kmSYNcQL5AA0hCZ1JZ5AMAhkFEmgINHSgRwEHHEgyCqQJ9CQQCKS7v0CbHvaooYVkS7Ys68qyZPkhP\/r+TmuVd5176lbVvVW39jm1QUv7tfZr7f9Za+199ql7IqX0ZaUqg9IxAKh7Y6z\/qgTKlkAF6v31efjhh9NLL72UXnnllV568sknW07huXPn2vhR\/jt9+nTSZ18bDzzwQHrhhReSvvrKI8845vEE7yKhtvSr\/0X4j5OnArUj7XfeeSddvHhxH33wwQctp\/DatWtt\/LD\/PfbYY+nUqVOHrb6V9SpQt3LZhzfpCtQl14x5ZHKjmjgzHm4DbalMfu5GRL76zz33XHrwwQfnmncmmCmOdtTV9izq8qsrL+eXlh9tisvLeSIuXzkSj\/xNhF8BdRO9j6RPZpw7wGX46KOPEpB+\/vnnE\/eBO\/HMM8+0PinXQfqzzz5LV65cSdKzxLCzs5N2d3fbdvA+9dRTM\/1W\/u758+fTJ5980vIbi7iHIkAWPLdv357wiOc8MRZ15GtD3+YTZZsIK1BXIHXg\/PTTT9uWLDBtGWmZyt98882U58mfR0CkLj51b926lZ544omkD3k50bZ43nvvvUn2zZs32\/jjjz\/eho8++mg7hvzhEO8CUftA6mHK22sb2dB\/FagdwVugMIsR0oYdtqkkgEQGzUMLPf30061mjfzDhB9++OFUtY8\/\/rhNA1Ibyf6Tp+8sK0kbS7gdQnk5Tzd+4sSJdPbs2Ta7FJAaTAUqKWTELDObOS27YPhv3LiRTp48OTnqmgf2bAiHjuYPzKxG5vGwBuoCLN9bvASqQF3TKjCpAXagZbKZ56N0R2sC0Kw2+KB9ZbkWncUT9QDZw+phM2ZaOMo2GVagHoP0gZa\/OQ8k3aE89NBDU1nSX3zxRWvSpwr2EsAIyHvRyT\/pRx55pPVLZfbxyO8jvvHdu3dnbt766qwzrw+o6+xv9G0Dh+OcXHsCKM3U9TnnCYOfqx4+bdj1AzzAycvJw4AndzHCdEe\/wZOPTfuO1tTN2xO3GZOf88vfBFWgrljqQMR0MpuxGQNcO3ZaSndCJlZ+DixlOTG\/Z86caf1cvNLAlvNEXHtXr15NNGj066HJd\/TBk49N\/47WlEVbEcozVg8IwEb+JsITm+h00T4J5\/nnn+89jlm0jUX5LIojJAtzUB1AsbDBIy4v0kJgBZDwUYVdHvXkA586OUV92jNvpzs2beTtRj3tIuV5u+JdHnM2d2Xa0h8eaWR8OY+8TVCxQKUNHJMctHnYhMBqn5uRQJFA5Te9\/PLL7ZuczYil9lqaBIoDKpA6dHekg0oTWB3PZiRwMFA3MCZ+GP+Kv7SB7muXhUqgOKAWKqc6rA1LYDRAjVd\/G5Zn7X5NEhgFUIHUCcHOzs6axFSb3bQERgNUV9jidtGmhVr7X70ERgHUEIv7kxGv4bgksChQxzXrOpvBSaACdXBLtp0DLhqozlK77563c5nqrIsG6liXx9u3uOEklF5krj4axI\/Eu3Xcj3DLSjlyM6rLk6e1sWjfeb1NxCtQj1nqgAFALIU3cK4ESrspdtBQgMqtJnUQXvWECEi9enbjSvnly5fbK3+z7pKq61MZdYdAFajHvEqA4zVxXK0TR\/JnDQW4AZkrFDwuNbt7Kl9efGkal6SB2qfW7p4CMR4kTuvKlx4KLQ\/UocxsheMEhlhct+GZVQRA87oJYOAV93IiwBR1pYFOeeTloU9QABtFvrjjOOfH8ozRF6cAKo3wCJUJtU\/rqvf2228nofwhUC9QTcjCWAwmx0SYioOeejxjJvdivflyGZlpZbItOgD2zZusyM+PQly\/fj3RmuSKNweTNNJ+lEvnBGh9dfAoE6obwJTOCdCltcHlMAffXskbCu0DKsGHcPNrdkwNc2EBhjK5VY\/T5yQBBsDjD+byAJZ4wAEIoEu4Hb9qOWyivX1AJfh8QWJQnkYLA6wWJPK3JaSBuq9omWymnDzyBxxAfcKxLbI5jnlOAZXACf7evXu9fc\/K72Xeskwa1sd1Lscw+VylLRPBWqc7BVRak4MdPk23ZztL5fi6ZduY7sqJXPiANCoXAWBtvrgB5KNcSCEIc6KxozzPF9dWX50oE6ob\/UjnNAYFMwVUk3ME0vd5LJeA2VeOL6W0VYHNTuywY+KA0d1pRxk5AWxoWa4BMHnQPfDBJ5Se1Y5yQNMXkkbirF+4I8DcPTnAg1eZcMi0D6i5CfMDCA6FaQbgpS2UD3nCRxk7GcTiAx4CyIPaBM5cbvg98OqqJ0TypfuIzIEtflACjzhwy5fmLwvlC2lgvwlgX2EM8oZM+4BqMiZGuDRCUN29pnTnzp32F\/o8uHxQxzwBFHJbhIAujra044jLxitvh\/WKY8FoU1\/i6iBx9YTImmmXVlXuK15APugBUG8o1AvUoQz+uMfJzHpgPbzCHFzLjAVYtREkndcHrgBmni8v6ojnZeLAmiuYHMjKczJ2c+j2nfOUFJ8CKnPhl0nCvHUHykQ5J8TXLavpKoF1SmAKqPM66u5y5\/HX8iqBVUmgBSp\/K\/waO1taU7pLNle9zvmqRlNoO0Mzk4WK8UjDaoHKl+H7uBrGD8v9HPk58Z+O1GOtXCVwCAm0QI16nHG3amiQyKthlUAJEpgCqgHZKM0y\/VwBZXjwVqoSOC4J7AOqA2NvT5h7t6f4pOLcAfku49K8xzXATfTz7T99Nf38P\/5uYfr3v\/3GJoa5VX1OAZWmdGAcZ2te3ckjEe6AW1UOo6XHTBfOnU4Xnl2cxiyLUuY2BdQYFICK05zecQdYbbTyNJ4OjSJ56drNdOndacondlBZzlfjq5PAFFABk3mP81JpXQVQxZclGphvi\/KbRLPa0Rc\/GH9O2plVZ9X53\/n+j9NvfOt7U\/SX\/\/yDSTff+a\/p8rxswlQjK5XAFFC1zOy7NAEwgEq7OltVJjzoOhqenIBLW469+LlcB\/c1tZ3z5fEo4xOrE1SPxXIpbV98H1ABwmUGmyriiE9QaDegc+Yqfx4BHH6bMYDHr20a27U26T5ST37UEV8X2TQtSt989bcnw\/j9r72SFq2Hb1KxRg4tgX1A1RIwInGACe0mlJY\/jwJw\/Nqcl8Z2ZyDPy+PcDg\/Kov3kdZeNf\/vP\/jAtSl\/\/2q9Nmv+LV39n4Xran1SskUNLYB9QXS9jsg\/d4v2KAdQ+wLnwG+X32ScBENPENHjQKsYz6aBGBimBKaACDxDxS488m0M0EP3fvXs3hW9Ki7uwXMF6CIGOqMoUUGk\/B\/puhgPNcc9T\/4CZ37WM81tadhNjOm4Z1P76JTAFVEAAUvdR3RAP05uHjo7w9Te3nlwafpHz21OnTq1nALXVjUtgCqih0cLs9oU0Hr55Iw+ePlDb+Uf5vHaWKe9u3JapW3nLlsAUUFc51ACis9e8XZslO\/88L+I0uZcCeCJP6CSAC4CkZ5EHYFZZzR+2BNYKVGeoNkIASEw2RDZr8cWkvJwAEYi5H6GJgdaFbWewOW+Nb5cE1gZUYgSuW7duJX4tPxdo\/WBYaFs8vi5A4sj5rXPU8JF9penrSgBWXmk7JbBWoBIpsIav66tHWlN+EGCiSAulo46wgpRUtpvWDtTtFm+d\/aokMAVUfmH9XHpVoq3trFICU0Cd17Dd9zyeWl4lsA4JtEC1mbHZsYFxnBSbH3k52X3byeeboXUMqrZZJdCVQAvU2Ly4N+rQ3KG+TUwf2Rx1G1k4XRmrBA4pgRaoUZemrJ9LhzRqWJIETthAMfUO4yOem\/tuHC++kiZRxzJ+CZygRZl6Jj3ifSY\/8vDiG79o6gxLksCU6S9pYHUsVQK5BCamv2viZ6Wr6c\/FV+PHJYGJ6Q\/TLrT796rTO3bpnFZk+o9rfrWfPQn8\/R99I\/3sH15bmP71T\/56r1ZZ\/6rpL2s91jKaC2fOppdPL05rGcQRG61APaIAh1D90u71dPnmNOXjPqgs59tkvAJ1k9I\/pr7\/6Yc\/SL\/13b+Zor\/679cnvX\/3\/6fL87IJ04YjFagbXoBVdv\/nv\/v1tCj93q\/\/5qRr8UXr4ZtUPMZIBeoxCnvdXdkELUo54MQXrYdv3fPoa3\/zQO0bVc2rEuhIoAK1I5CaLFMCvQf+rvv5IM\/3St2D\/3rgX+ZCjn1UvQf++QF\/N14P\/McOiTLnV01\/metSR9WRQAVqRyA1WaYESgLqREJ+dCL3jaUnhTWylRIoDqhA6RsuvjD\/2MUYaZu7rVyhOulWAsUB1ZcGfnDC7S0jFEfypSttpwSKAqpPXPp+m8pvVfn7V8q3c5nqrIsDqiXp+9Rlkd9HVbfSOCVQFFCPKmLaeBm6sns7LUOv\/d9P009+fnWpOtpfZkxH4b16+2Zahl5\/40fpjSu\/WKqO9pcd41HXVf0ygWpkS1D8LqqfI\/L7qovSH\/zj99My9C97QP3ma\/+7VB3tLzqeo\/L98X9+Ly1Dr7\/x4\/St\/\/m3pepo\/zDjXGI5e1lHA9Q7d+6kSmXKwI+a9KJvicyigBq+ad+mad5fDPS7q5Wup1JlsAQme1mLAyoz3v3LftJ+3DeA3DuTmjlqCRQFVJL2Qxj+VI+Df2khki9daTslUBxQHe57GxVXDIV+xC1eAGznMtVZFwdUSwKsXp9evHix\/Qt+0vIrba8EigTq9i5HnfksCVSgzpJMzS9KAhWoRS1HHcwsCVSgzpLMAvnOe5umWYCzshxVAhWoh5SgIzSvEoWHbKJWW0ICwwHqEpM6DlbXDr2yHcP5rptpzqpPnjyZxI9Dfsv2UYG6pMTcHHrxxRcToLonu2T14tgBlGXwF2+QT+V3dnaKG2cF6pJL4hXv+++\/n\/inQzf7\/m6Yz3zcD3jrrbeSPwHqzzP5m7X+jNOSolkrewXqIcTL5O\/u7iaLefr06UO0UEaVU6dOJXco7t692w6I6Xev4t13300eSFajLSjgvwrUBRaB5gFIptFiqhJgpVWVyRsasQpffvllO2zzCu3qTaBv1EqaVwVqu0yz\/7OA7hvwTW00LKafNZIeIlg9dMiM3RPlowKkeXEBgFQZjRoglt40DRGoa5EZENpEAGB0YEEt4o0bNyb3PPmneJXhC7DSQBZdXsnE\/zQnY7QZBEh55hggNT9z4RbgK4EqUO+vQpj1XIvw0dyBjQXk0wGk21z37t1LgK06sNqMBJ+8UslY+dZ+J8FcaVFzMX\/zMUcWpGmaVNLRWwXqHqJoR6C8detWAsy9rPYfzdI0TWqaJllACxmaB7+NBz8Pc15PulRi7hHf2hiB1J8VBWCaFWA9cK5a+qoCTwlUgbq3ChYLWSjaxkeCwGtBuQLPPvtsqz0DpHtVkkVsmibRStKlkDkYc4zHwxYPU+Q5guJ7m6M8c3GKcenSpYRu3rwpuyiqQL2\/HEAoyuzx3QDXZW1x\/hozSNPgsfgAocwiyyuBAJTmD21pnB4yB\/rCACbf0\/xYhBLGd+AJgQAABXBJREFUvcgYKlDvS6lpmjYGeBbbosugaWggG5Dz588nu2MhPq4CnlLIxshvdtGIQNk0TWLCnYtKG\/e5c+falxUePEAF5lLGf9A4hg3Ug2a2ZBkNQ6tevXq1rUkDBVhtniw2IFhwO39pYG2ZC\/uvaZp09uzZBJTm4EAfgPmiXBXHa\/xtLgGwFjb83uFsPVAtlAVlyplEYARC0srByuzLt9g2HspLJWA0VuPL58CVkX\/58uX2jZRyQBaWTlsLVCbPItIsFlY6FmsWWKO81NAcHDs1TdO+AgVKYzXPHJAsAesBsNwEPKXT1gLVeaiFpSEtqAWTtutnEnOwMqPKSl5MfrVNE7POF+Wi5HPogrXkufSNbSuBCnRMvs0Q7UIwNkuuuDmastg0Uyx0abt7483JURPLQEu6AWXc3JkxgXUrgQqcFpNWdcB94cKFJG6H7w0TX04aGPDZIYuXSEz6zs5OMna+s\/Ei+V2wNk2THLWVOI95YxoLUOfNc1+5hWXiaVbHTzQRQNr9l\/qWieZsml8do8WEaM2maSabIzzemjm98ECyENLAa+dvrlF3SOHWAJWGOXPmTPuGiekHSItpQwG0FtXCWVRmH2ilSyFjcoZLSzbNV2D1UJmPhw4PC+H4jFXgd8sH1qFq0pD\/VgCVlrHBEDLp4oAbQnA0BQA2TTYdQGqho7yE0Hgc3gOjsTbNr8Aqn6YUmptjNOemMWZzUS4\/8oYYjh6otA0fzqE9\/5MWpYW8Kg2wWuSmadrLJ9euXUulmkfj7AMra0BzsgYBSPP2KhVoWY8hgjMf86iByn9zbMM\/iwUUB8YcrMoAwDEVMOQCKi1ufMba1azmA5Dh3ngQ5ZlbaXM4zHhGDVRnohaO5myaZiIfGqgL1klhIRFjN+6+4cwCK59UGU0KoI6r+uoPMW98QM1WgQm3WLSPxcuK2mt6wErD8u3ysk3Hw2d2gO\/ozLku\/9kJRYAXILualUY1JycYQLvpeayy\/9EBla8GlMBJUAFWB\/oAIC+IZrXYdv2RV0JoA+TegVe7zkaB0nzs+nPwmo+XEbRvvsEqYQ6rHsOogAqgFtKC2tlLE9hBYFVeGgEozejiNi0KuHbuLjXTljaGAV4+eNM07Q9ilGYZVinXE6tsbJNtOXqyu6ch\/Qiws0T+Ka1jXEMFK0DSlnb05sFVoUV965SDF7C9EsYzRhoFUB3FACR\/lBayUPKY9tzkAyszH34evpIpNGsXrN0xA2\/Mu1s2lvQogAp4gGnBLAztityMAk6aFiljRgFafAi0KFiHMJejjHHQQLWJoDEBlPYEVmenXiPu7u62dzIB1WLz39BRhLWpusbPtM\/TrJsa33H0Oxig2vXmAqFFbZrkW0jak\/kDRqE3Mvibpkni3unTpvKGSOaYg9W8hziPw455EEClIW0oYnFoTaadJrWpsIghAACmXaVpWCbf4bf00Mk8gTV2\/UOfzzLjLx6oQAqU+eIw+Xb0TfPV26aYtPNHx1JeITqiAma75CgfegisLMTQ57Hs+IsGag7SXCvyO715oWGBMp+0YymgtqDiQ9o45fOo8WkJFAtUIOVvAhytOD3slJwZAqLNlKOpvNzbHCZSmOfX+HAlUCRQgTTMPX+Tf8ov7YoZWGnWPrBO8dbE4CVQHFBzkDLxrt5VsA4eZ0eeQHFAtfHhY4ZPyuwvClY7\/iNLpDZQpASKA6oz0ABpSGxRsNaNU0hsfGFxQJ0l4kXAOqtuzR++BAYDVKKuYCWF7aRBAdUSBVgdWzn4l7cEVdaBSmBwQCVnYHUX06mAdKXxS2CQQB3\/stQZdiVQgdqVSE0XKYEK1CKXpQ6qK4EK1K5EarpICWwvUItcjjqoWRL4JQAAAP\/\/lAJQEgAAAAZJREFUAwBV789mALwMjwAAAABJRU5ErkJggg==","height":151,"width":170}}
%---
%[output:1d92987d]
%   data: {"dataType":"text","outputData":{"text":"Wrote: \\\\Data-Server-2\\个人数据\\张天夫\\202612\\English_FigS1E_UndelayedFirstBlockBar.svg\n","truncated":false}}
%---
