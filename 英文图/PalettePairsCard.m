% PalettePairsCard
% 按正式图配色语义分组展示 Mocha 原色，并打印同图比较的色差。
%
% 颜色值直接读 TransferLearning 的 Constant。
% 输出：标准导出目录和本目录的 PalettePairs.svg。

close all force;

OutDir = fileparts(mfilename('fullpath'));

SpareRgb = TransferLearning.ColorSpare;
SpareNames = arrayfun(@(index) sprintf('ColorSpare(%d)', index), 1:size(SpareRgb, 1), 'UniformOutput', false);
Rows = {
	{'ColorNaiveAudioOnly', 'ColorNaiveAudio', 'ColorNaiveLight', 'Color12h', 'Color7d', 'ColorFinal'}
	{'ColorLearned', 'ColorHit', 'ColorMiss'}
	{'Color12h', 'ColorTH'}
	{'ColorNaiveAudioOnly', 'ColorLearned', 'ColorShuffle'}
	[{'ColorcFos'}, SpareNames]
};
RowTitles = {
	'Naive AudioOnly / AudioWater / Light / 迁移队列 / Final'
	'学会 / 命中 / 未命中'
	'12 h 对照 / 丘脑抑制'
	'解码训练：Audio Naive / Learned / Shuffle'
	'cFos 抑制 / 备用色'
};

%% 读色
AllNames = unique([Rows{:}], 'stable');
Rgb = zeros(numel(AllNames), 3);
[IsSpare, SpareIndex] = ismember(AllNames, SpareNames);
for k = 1:numel(AllNames)
	if IsSpare(k)
		Rgb(k, :) = SpareRgb(SpareIndex(k), :);
	else
		Rgb(k, :) = TransferLearning.(AllNames{k});
	end
end

%% 画布
Fig = figure('Units', 'centimeters', 'Position', [2 2 13 10], 'Color', 'w', ...
	'Name', 'Palette Pairs', 'NumberTitle', 'off');
Ax = axes(Fig, 'Units', 'normalized', 'Position', [0 0 1 1], 'Visible', 'off');
hold(Ax, 'on');
Ax.XLim = [0 1];
Ax.YLim = [0 1];
%铺一层整幅白色底，防止 print 时按内容紧裁掉四周留白
rectangle(Ax, 'Position', [0 0 1 1], 'FaceColor', 'w', 'EdgeColor', 'none');

%% 标题
text(Ax, 0.045, 0.966, '正式图配色（Catppuccin Mocha）', ...
	'FontSize', 7, 'FontWeight', 'bold', 'VerticalAlignment', 'middle');
text(Ax, 0.955, 0.966, '标签省略 Color 前缀', ...
	'FontSize', 5.5, 'HorizontalAlignment', 'right', 'VerticalAlignment', 'middle', ...
	'Color', [0.40 0.40 0.40]);

%% 分组展示
nCol = max(cellfun(@numel, Rows));
xLeft = 0.045;
xRight = 0.955;
gapX = 0.03;
swW = (xRight - xLeft - (nCol - 1) * gapX) / nCol;
rowStep = 0.86 / numel(Rows);
swH = 0.52 * rowStep;

for rowIndex = 1:numel(Rows)
	yLabel = 0.918 - (rowIndex - 1) * rowStep;
	ySw = yLabel - 0.035 - swH;
	rowNames = Rows{rowIndex};
	text(Ax, xLeft, yLabel, RowTitles{rowIndex}, 'FontSize', 6, 'FontWeight', 'bold', ...
		'Color', [0.30 0.30 0.30], 'VerticalAlignment', 'middle');

	for columnIndex = 1:numel(rowNames)
		idx = find(strcmp(AllNames, rowNames{columnIndex}), 1);
		xSw = xLeft + (columnIndex - 1) * (swW + gapX);
		rgb01 = Rgb(idx, :) / 255;

		rectangle(Ax, 'Position', [xSw, ySw, swW, swH], ...
			'FaceColor', rgb01, 'EdgeColor', [0.55 0.55 0.55], 'LineWidth', 0.25);

		text(Ax, xSw + swW / 2, ySw + swH / 2, ...
			strrep(AllNames{idx}, 'Color', ''), 'FontSize', 6, 'FontWeight', 'bold', ...
			'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', ...
			'Color', iTextColor(rgb01));

		text(Ax, xSw + swW / 2, ySw - 0.024, ...
			sprintf('#%02X%02X%02X', round(Rgb(idx, :))), 'FontSize', 5, ...
			'FontName', 'Consolas', 'HorizontalAlignment', 'center', ...
			'VerticalAlignment', 'middle', 'Color', [0.35 0.35 0.35]);
	end
end

%% 页脚
text(Ax, xLeft, 0.040, ...
	'Audio 沿用 NaiveAudio，Light 沿用 NaiveLight；备用色不绑定语义。', ...
	'FontSize', 5.5, 'Color', [0.40 0.40 0.40], 'VerticalAlignment', 'middle');

%% 导出
FileName = 'PalettePairs.svg';
SvgPath = TransferLearning.StandardFigureSvgPath(FileName);
%用 print 而不是 exportgraphics：后者会按内容紧裁，把四周留白裁掉
print(Fig, SvgPath, '-dsvg');
copyfile(SvgPath, fullfile(OutDir, FileName));
fprintf('Wrote: %s\n', fullfile(OutDir, FileName));

%% 校验
fprintf('\n%-14s %-9s %5s %5s %5s %6s %6s\n', 'Name', 'HEX', 'H', 'S', 'L', 'Gray', 'CvsW');
for k = 1:numel(AllNames)
	hsl = iRgb2Hsl(Rgb(k, :) / 255);
	fprintf('%-14s %-9s %5.0f %5.2f %5.2f %6.0f %6.2f\n', AllNames{k}, ...
		sprintf('#%02X%02X%02X', round(Rgb(k, :))), hsl(1), hsl(2), hsl(3), ...
		iGray(Rgb(k, :)), iContrastWhite(Rgb(k, :)));
end

Pairs = {
	'Naive AudioOnly vs Naive AudioWater', 'ColorNaiveAudioOnly', 'ColorNaiveAudio'
	'Naive AudioOnly vs Naive Light', 'ColorNaiveAudioOnly', 'ColorNaiveLight'
	'Naive AudioWater vs Learned', 'ColorNaiveAudio', 'ColorLearned'
	'Naive AudioWater vs 12h', 'ColorNaiveAudio', 'Color12h'
	'Naive Light vs 12h', 'ColorNaiveLight', 'Color12h'
	'Naive Light vs 7d', 'ColorNaiveLight', 'Color7d'
	'Learned vs 12h', 'ColorLearned', 'Color12h'
	'12h vs 7d', 'Color12h', 'Color7d'
	'12h vs Final', 'Color12h', 'ColorFinal'
	'7d vs Final', 'Color7d', 'ColorFinal'
	'12h vs TH', 'Color12h', 'ColorTH'
	'Learned vs Hit', 'ColorLearned', 'ColorHit'
	'Learned vs Miss', 'ColorLearned', 'ColorMiss'
	'Hit vs Miss', 'ColorHit', 'ColorMiss'
	'Naive AudioOnly vs Shuffle', 'ColorNaiveAudioOnly', 'ColorShuffle'
	'Learned vs Shuffle', 'ColorLearned', 'ColorShuffle'
};
fprintf('\n%-30s %7s %7s %7s\n', 'Pair', 'dHue', 'dGray', 'dE76');
for pairIndex = 1:size(Pairs, 1)
	iA = find(strcmp(AllNames, Pairs{pairIndex, 2}), 1);
	iB = find(strcmp(AllNames, Pairs{pairIndex, 3}), 1);
	hA = iRgb2Hsl(Rgb(iA, :) / 255);
	hB = iRgb2Hsl(Rgb(iB, :) / 255);
	dH = abs(hA(1) - hB(1));
	dH = min(dH, 360 - dH);
	fprintf('%-30s %7.0f %7.0f %7.1f\n', Pairs{pairIndex, 1}, dH, ...
		abs(iGray(Rgb(iA, :)) - iGray(Rgb(iB, :))), ...
		iDeltaE76(Rgb(iA, :), Rgb(iB, :)));
end

%% ===== 局部函数 =====
function hsl = iRgb2Hsl(rgb)
mx = max(rgb);
mn = min(rgb);
L = (mx + mn) / 2;
d = mx - mn;
if d == 0
	H = 0;
	S = 0;
else
	S = d / (1 - abs(2 * L - 1));
	switch mx
		case rgb(1)
			H = 60 * mod((rgb(2) - rgb(3)) / d, 6);
		case rgb(2)
			H = 60 * ((rgb(3) - rgb(1)) / d + 2);
		otherwise
			H = 60 * ((rgb(1) - rgb(2)) / d + 4);
	end
end
hsl = [H, S, L];
end

function y = iGray(rgb)
y = 0.2126 * rgb(1) + 0.7152 * rgb(2) + 0.0722 * rgb(3);
end

function c = iContrastWhite(rgb)
c255 = rgb / 255;
lin = c255;
mask = c255 <= 0.03928;
lin(mask) = c255(mask) / 12.92;
lin(~mask) = ((c255(~mask) + 0.055) / 1.055) .^ 2.4;
L = 0.2126 * lin(1) + 0.7152 * lin(2) + 0.0722 * lin(3);
c = 1.05 / (L + 0.05);
end

function dE = iDeltaE76(r1, r2)
L1 = iLab(r1);
L2 = iLab(r2);
dE = sqrt(sum((L1 - L2) .^ 2));
end

function lab = iLab(rgb)
c = rgb / 255;
mask = c <= 0.03928;
lin = c;
lin(mask) = c(mask) / 12.92;
lin(~mask) = ((c(~mask) + 0.055) / 1.055) .^ 2.4;
X = (0.4124564*lin(1) + 0.3575761*lin(2) + 0.1804375*lin(3)) / 0.95047;
Y = (0.2126729*lin(1) + 0.7151522*lin(2) + 0.0721750*lin(3));
Z = (0.0193339*lin(1) + 0.1191920*lin(2) + 0.9503041*lin(3)) / 1.08883;
f = @(t) (t > 0.008856) .* t.^(1/3) + (t <= 0.008856) .* (7.787*t + 16/116);
fx = f(X);
fy = f(Y);
fz = f(Z);
lab = [116*fy - 16, 500*(fx - fy), 200*(fy - fz)];
end

function c = iTextColor(rgb01)
%根据亮度选黑/白字，保证色块内文字可读
lum = 0.2126 * rgb01(1) + 0.7152 * rgb01(2) + 0.0722 * rgb01(3);
if lum > 0.55
	c = [0.15 0.15 0.15];
else
	c = [1 1 1];
end
end
