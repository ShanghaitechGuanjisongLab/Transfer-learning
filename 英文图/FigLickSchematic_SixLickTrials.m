% FigLickSchematic_SixLickTrials — 6 个回合的舔水栅格（24 × 20 mm 小图）
%
% 数据：delay 组 TransferLearning.ALDelayed()，鼠 yqn2200
%   舔 = EventLog 的「舔」事件（行为学原始记录），50 ms 去抖 ⇒ 一次舔 = 一根竖线
%   cue = 该回合内第一个「灯光亮」或「声音响」
%
% 三组（自上而下，各 2 个回合）—— 图上不写组名，只靠颜色区分（图注说明）：
%   Audio-water early（block 2，学习初期）/ Audio-water late（block 10，学会后）/ Light-water（block 11）
%
% 版式：竖线略短于整行（行间留一丝分界）、去掉给水实线只留 cue 虚线、
%       顶部一只 7.5 × 7.5 mm 小鼠；x 轴不写标题，只在 0 s 处标 cue
%
% 执行：直接 Run（脚本）

clear variables; close all;
cd('d:\git\Transfer-Learning');
if ~exist('UniExp.DataSet', 'class')
	matlab.project.loadProject('d:\git\Transfer-Learning\Transferlearning.prj');
end
warning('off', 'UniExp:Exception:Block_must_warn');

%% ---------------- 参数 ----------------
WIN       = [-1, 3];        % 数据提取窗口
XLIM      = [-0.6, 3];      % 显示范围
TICK_HALF = 0.40;           % 竖线半高（0.5 = 满行）；0.4 ⇒ 行间留一丝分界
MOUSE     = "yqn2200";

GrpName  = ["Audio-water", "Audio-water", "Light-water"];
GrpSub   = ["early", "late", ""];
GrpColor = [TransferLearning.ColorNaiveAudio; TransferLearning.ColorLearned; TransferLearning.Color12h] / 255;
GrpBlock = [2; 10; 11];
GrpPick  = ["late"; "early"; "early"];
N_PER    = 2;

%% ---------------- 数据 ----------------
DS = TransferLearning.ALDelayed();
B  = DS.Blocks;
DT = DS.DateTimes;
dtd = datetime(DT.DateTime); if ~isempty(dtd.TimeZone), dtd.TimeZone = ''; end
bdt = datetime(B.DateTime);  if ~isempty(bdt.TimeZone),  bdt.TimeZone = ''; end
[tfM, locM] = ismember(bdt, dtd);
bMouse = strings(height(B), 1);
bMouse(tfM) = string(DT.Mouse(locM(tfM)));

nRow = 3 * N_PER;
Ticks = cell(nRow, 1);
Lat   = nan(nRow, 1);
RowOf = zeros(nRow, 1);
row = 0;

for g = 1:3
	iB = GrpBlock(g);
	assert(bMouse(iB) == MOUSE, 'block %d 不属于 %s', iB, MOUSE);
	E  = B.EventLog{iB};
	et = seconds(E.Time);
	ev = string(E.Event);
	tr = DS.Trials(DS.Trials.BlockUID == B.BlockUID(iB), :);
	[~, ord] = sort(double(tr.TrialIndex));
	tr = tr(ord, :);
	ts = seconds(tr.Time);
	nT = height(tr);

	lick = sort(et(ev == "舔"));
	% 行为学「舔」是 400 Hz 的"正在舔"指示（相邻间隔 81% < 10 ms），逐条画线必然糊成实心条。
	% 50 ms 去抖 ⇒ 一个舔动作用一根竖线（舔周期约 150 ms，不会被错误合并）
	if ~isempty(lick)
		keep = lick(1);
		for v = reshape(lick(2:end), 1, [])
			if v - keep(end) > 0.05
				keep(end+1, 1) = v; %#ok<SAGROW>
			end
		end
		lick = keep;
	end

	tk = cell(nT, 1);  lat = nan(nT, 1);
	for j = 1:nT
		lo = ts(j);
		hi = inf; if j < nT, hi = ts(j+1); end
		k = find(et >= lo & et < hi & ismember(ev, ["灯光亮", "声音响"]), 1);
		if isempty(k), continue; end
		rel = lick - et(k);
		w = rel(rel >= WIN(1) & rel <= WIN(2));
		if isempty(w), continue; end
		tk{j} = w(:).';
		lat(j) = w(1);
	end

	ok = find(isfinite(lat));
	switch GrpPick(g)
		case "late",  [~, o] = sort(lat(ok), 'descend');
		otherwise,    [~, o] = sort(lat(ok), 'ascend');
	end
	ok2 = ok(o);
	i2 = max(2, round(numel(ok2) * 0.25));
	pick = ok2([1, min(i2, numel(ok2))]);
	for q = 1:numel(pick)
		row = row + 1;
		Ticks{row} = tk{pick(q)};
		Lat(row)   = lat(pick(q));
		RowOf(row) = g;
	end
end

fprintf('%-12s %-6s %9s %6s\n', 'Group', 'Row', 'Latency', 'nLick');
for i = 1:row
	fprintf('%-12s %-6s %7.2f s %6d\n', GrpName(RowOf(i)), GrpSub(RowOf(i)), Lat(i), numel(Ticks{i}));
end

%% ---------------- 出图 ----------------
f = figure('Color', 'w', 'Name', 'Lick raster (delay cohort)');
f.Units = 'centimeters';
f.Position(3:4) = [4.8, 4.0];              % 先按 2 倍尺寸设计，最后把 SVG 缩到 24×20 mm

ax = axes(f);
% 画布设计尺寸是最终尺寸的2倍，故底部留 0.15（实际 ~3 mm）给 6 pt 刻度文字
ax.Position = [0.04, 0.15, 0.88, 0.44];
hold(ax, 'on');

r = 0;
RasterH = gobjects(0);
for g = 1:3
	rows = find(RowOf == g);
	c = GrpColor(g, :);
	for j = 1:numel(rows)
		r = r + 1;
		tk = Ticks{rows(j)};
		if isempty(tk), continue; end
		n = numel(tk);
		x = reshape([tk; tk; nan(1, n)], [], 1);
		y = reshape([repmat(r - TICK_HALF, 1, n); repmat(r + TICK_HALF, 1, n); nan(1, n)], [], 1);
		RasterH(end+1) = plot(ax, x, y, '-', 'Color', c, 'LineWidth', 0.5); %#ok<SAGROW>
	end
end

xlim(ax, XLIM);
ylim(ax, [0.5, r + 0.5]);
ax.YTick = [];
ax.YTickLabel = {};
ax.YDir = 'reverse';
box(ax, 'off');

% 只保留 cue 虚线（去掉 1 s 给水实线）
xl = xline(ax, 0, ':', 'Color', [0.45 0.45 0.45], 'LineWidth', 0.5);
xl.HandleVisibility = 'off';
xl.Annotation.LegendInformation.IconDisplayStyle = 'off';

TransferLearning.Style.ApplyStandardFigureStyle(f, 2);   % Scale=2 ⇒ 最终 24/48 缩放后：字 6 pt、轴线 0.5 pt
% 栅格竖线不能跟 data 线一样粗（1 pt 会糊成块），单独压到 0.35 pt（最终）
for h = RasterH(:)'
	if isgraphics(h), h.LineWidth = 0.7; end
end
% x 轴：不写轴标题，只在 cue 的位置（0 s）标 Cue；单位标在末刻度上
ax.XTick = [0, 1, 2, 3];
ax.XTickLabel = {'Cue', '1', '2', '3 (s)'};
ax.XTickLabelRotation = 0;      % MATLAB 会自动把长标签转 30°，导致超出画布
ax.XTickLabelRotationMode = 'manual';

% y 轴顶端的 Trials 标注（放在坐标轴左上方外侧）
text(ax, XLIM(1), 0.5 - 0.22, 'Trials', ...
	'HorizontalAlignment', 'left', 'VerticalAlignment', 'bottom', ...
	'FontSize', 12, 'Clipping', 'off');

svgPath = TransferLearning.StandardFigureSvgPath('English_FigLickSchematic_SixLickTrials.svg');
print(f, svgPath, '-dsvg');
fprintf('\nWrote: %s\n', svgPath);

%% ---------------- 后处理：小鼠放在所有 lick 行上方 ----------------
TplPath = TransferLearning.ProjectPath('英文图', 'micelicksample_template.svg');
tpl = iReadUtf8(TplPath);
mouseBody = [iExtractElement(tpl, '<g\s+id="g1"', 'g'), ...
             iExtractElement(tpl, '<g\s+id="g27"', 'g'), ...
             iExtractElement(tpl, '<g\s+id="g38-2"', 'g'), ...
             iExtractElement(tpl, '<path\s+id="path1-3-9"', 'path')];

svgTxt = iReadUtf8(svgPath);
vb = regexp(svgTxt, 'viewBox="0 0 ([\d.]+) ([\d.]+)"', 'tokens', 'once');
SW = str2double(vb{1});  SH = str2double(vb{2});

AP = ax.Position;
axL = AP(1)*SW;
axT = (1 - AP(2) - AP(4))*SH;
axW = AP(3)*SW;

MOUSE_BOX = [2.3, 6.3, 49.3, 52.3];
TARGET_W  = 42.5;               % 设计尺度下的宽度 ⇒ 42.5 × 0.5 = 21.3 pt ≈ 7.5 mm
sc = TARGET_W / (MOUSE_BOX(3) - MOUSE_BOX(1));
mx = axL + axW/2;
yc = axT - sc * (MOUSE_BOX(4) - MOUSE_BOX(2)) / 2 - 0.5;
tx = mx - sc * (MOUSE_BOX(1) + MOUSE_BOX(3)) / 2;
ty = yc - sc * (MOUSE_BOX(2) + MOUSE_BOX(4)) / 2;

svgTxt = regexprep(svgTxt, '<defs>', ['<defs><g id="mouseIcon">' mouseBody '</g>'], 'once');
useStr = sprintf('<use xlink:href="#mouseIcon" transform="translate(%.2f,%.2f) scale(%.4f)"/>\n', tx, ty, sc);
kEnd = strfind(svgTxt, '</svg>');
svgTxt = [svgTxt(1:kEnd(end)-1), useStr, svgTxt(kEnd(end):end)];
% 最后把物理尺寸缩到 24 × 20 mm（viewBox 不变 ⇒ 等比缩放；MATLAB 图窗有最小宽度限制）
svgTxt = regexprep(svgTxt, 'width="[\d.]+mm"', 'width="24mm"', 'once');
svgTxt = regexprep(svgTxt, 'height="[\d.]+mm"', 'height="20mm"', 'once');
iWriteUtf8(svgPath, svgTxt);
fprintf('小鼠已加在顶部（<use>，宽 %.0f pt）\n', TARGET_W);

assignin('base', 'LickSix_Ticks', Ticks);
assignin('base', 'LickSix_Latency', Lat);
assignin('base', 'LickSix_RowOf', RowOf);

%% ================= 子函数 =================
function s = iReadUtf8(p)
fid = fopen(p, 'r', 'n', 'UTF-8');
if fid < 0, error('SixLick:Read', '无法读取 %s', p); end
s = fread(fid, Inf, '*char').';
fclose(fid);
end

function iWriteUtf8(p, s)
fid = fopen(p, 'w', 'n', 'UTF-8');
if fid < 0, error('SixLick:Write', '无法写入 %s', p); end
fwrite(fid, s, 'char');
fclose(fid);
end

function out = iExtractElement(txt, pat, tag)
k0 = regexp(txt, pat, 'once');
out = '';
if isempty(k0), return; end
if strcmp(tag, 'path')
	k1 = regexp(txt(k0:end), '/>', 'once');
	out = txt(k0:k0+k1);
	return
end
[tokS, tokE] = regexp(txt, '<g[\s>]|</g>');
i0 = find(tokS == k0, 1);
depth = 0; iEnd = [];
for i = i0:numel(tokS)
	if strncmp(txt(tokS(i):tokE(i)), '<g', 2)
		depth = depth + 1;
	else
		depth = depth - 1;
	end
	if depth == 0
		iEnd = tokE(i);
		break
	end
end
if ~isempty(iEnd)
	out = txt(k0:iEnd);
end
end
