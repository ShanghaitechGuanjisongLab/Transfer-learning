% Fig5A_cFosTRAP_Schematic.m
% Fig5A 示意：cFos-CreER 小鼠 MOp 双侧注射 AAV-hSyn-DIO-hM4D(Gi)-mCherry，
% 实验组在声-水训练期间给 TM（活动依赖标记 engram），对照组 TM 只在家笼给；
% 随后光-水转移时腹腔注射 CNO 抑制被标记的 MOp engram。
% 画风参考 \\Data-Server-2\个人数据\杨青宁\202612\范文示意图素材.svg：
% 米色（#FFE0C2）直角步骤框、无描边、粗黑箭头 + 间隔标注、顶部日期括号时间轴、彩色基因名、emoji 图标。
% 尺寸：75 × 40 mm（viewBox 750 × 400，1 单位 = 0.1 mm），正文字号 21 单位 ≈ 6 pt，基因名 18 单位 ≈ 5 pt。
% 只画流程；共聚焦组化图另行放置。
ThisDir = fileparts(mfilename('fullpath'));
if ~exist('TransferLearning', 'class')
	matlab.project.loadProject(fullfile(ThisDir, '..', 'Transferlearning.prj'));
end

BoxFill = '#FFE0C2';
Ink = '#231815';
Gray = '#6E6A86';
% 实验组与 Fig5B 曲线同色，对照组沿用中性灰。
ExpColor = sprintf('#%02X%02X%02X', round(TransferLearning.ColorcFos * 0.65));
CtrlColor = '#8C8C8C';

% 三列 / 两行的几何位置（单位 0.1 mm）
Col1 = [20 210];
Col2 = [280 475];
Col3 = [530 740];
Row1 = [118 232];
Row2 = [248 362];

Lines = strings(0, 1);
Lines(end+1) = '<?xml version="1.0" encoding="UTF-8"?>';
Lines(end+1) = '<svg xmlns="http://www.w3.org/2000/svg" width="75mm" height="40mm" viewBox="0 0 750 400">';
Lines(end+1) = '<rect width="750" height="400" fill="#ffffff"/>';

% ---------- 顶部时间轴（Day n + 阶段说明） ----------
AxisY = 66;
Lines(end+1) = sprintf('<path d="M%g %g L%g %g" fill="none" stroke="%s" stroke-width="2.2"/>', Col1(1), AxisY, Col3(2), AxisY, Ink);
TimeSegs = {Col1, 'Day 1', '(surgery)'; Col2, 'Days 21–26', '(label days)'; Col3, 'Day 28', '(test day)'};
for k = 1:size(TimeSegs, 1)
	X1 = TimeSegs{k, 1}(1);
	X2 = TimeSegs{k, 1}(2);
	Lines(end+1) = sprintf('<path d="M%g %g L%g %g M%g %g L%g %g" fill="none" stroke="%s" stroke-width="2.2"/>', ...
		X1, AxisY, X1, AxisY - 8, X2, AxisY, X2, AxisY - 8, Ink);
	Lines(end+1) = iTxt((X1 + X2) / 2, 22, TimeSegs{k, 2}, 20, Ink, 'bold', 'middle');
	Lines(end+1) = iTxt((X1 + X2) / 2, 47, TimeSegs{k, 3}, 17, Gray, 'normal', 'middle');
end

% ---------- 阶段 1：手术与注射（跨两行共用） ----------
Lines(end+1) = sprintf('<rect x="%g" y="112" width="%g" height="250" fill="%s"/>', Col1(1), Col1(2) - Col1(1), BoxFill);
Lines(end+1) = iTxt(115, 146, 'surgery &amp;', 19, Ink, 'bold', 'middle');
Lines(end+1) = iTxt(115, 170, 'injection', 19, Ink, 'bold', 'middle');
Lines(end+1) = iTxt(85, 212, '💉', 34, Ink, 'normal', 'middle');
Lines(end+1) = iTxt(145, 212, '💉', 34, Ink, 'normal', 'middle');
Lines(end+1) = iTxt(85, 248, 'MOp', 16, Gray, 'normal', 'middle');
Lines(end+1) = iTxt(145, 248, 'MOp', 16, Gray, 'normal', 'middle');
Lines(end+1) = iTxt(115, 286, 'AAV hSyn-DIO-', 18, Ink, 'normal', 'middle');
Lines(end+1) = iTxt(115, 312, 'hM4D(Gi)-mCherry', 18, Ink, 'normal', 'middle');
Lines(end+1) = iTxt(115, 346, 'Fos-CreER mice', 18, Ink, 'normal', 'middle');

% ---------- 阶段 2：TM 标记 ----------
Lines(end+1) = iBoxRect(Col2, Row1, BoxFill);
Lines(end+1) = iTxt(mean(Col2), 154, 'Exp', 21, ExpColor, 'bold', 'middle');
Lines(end+1) = iTxt(mean(Col2), 182, 'TM + 🔊💧', 21, Ink, 'normal', 'middle');
Lines(end+1) = iTxt(mean(Col2), 210, 'audio–water', 21, Ink, 'normal', 'middle');

Lines(end+1) = iBoxRect(Col2, Row2, BoxFill);
Lines(end+1) = iTxt(mean(Col2), 284, 'Ctrl', 21, CtrlColor, 'bold', 'middle');
Lines(end+1) = iTxt(mean(Col2), 312, 'TM in', 21, Ink, 'normal', 'middle');
Lines(end+1) = iTxt(mean(Col2), 340, 'home cage', 21, Ink, 'normal', 'middle');

% ---------- 阶段 3：光-水转移 + CNO ----------
Lines(end+1) = iBoxRect(Col3, Row1, BoxFill);
Lines(end+1) = iTxt(mean(Col3), 154, '💡💧 transfer', 21, Ink, 'normal', 'middle');
Lines(end+1) = iTxt(mean(Col3), 182, '+ CNO i.p.', 21, Ink, 'normal', 'middle');
Lines(end+1) = iTxt(mean(Col3), 210, '→ engram silenced', 21, Ink, 'normal', 'middle');

Lines(end+1) = iBoxRect(Col3, Row2, BoxFill);
Lines(end+1) = iTxt(mean(Col3), 284, '💡💧 transfer', 21, Ink, 'normal', 'middle');
Lines(end+1) = iTxt(mean(Col3), 312, '+ CNO i.p.', 21, Ink, 'normal', 'middle');
Lines(end+1) = iTxt(mean(Col3), 340, '→ no effect', 21, Ink, 'normal', 'middle');

% ---------- CNO 腹腔注射标注（指向测试阶段） ----------
Lines(end+1) = iTxt(mean(Col3), 88, '💉 CNO (i.p.)', 18, Ink, 'normal', 'middle');
Lines(end+1) = iArrowDown(mean(Col3), 94, 114);

% ---------- 箭头 ----------
ForkX = 222;
Lines(end+1) = iLine(Col1(2), 175, ForkX, 175);
Lines(end+1) = iLine(ForkX, 175, ForkX, 305);
Lines(end+1) = iArrow(ForkX, 175, Col2(1), 175);
Lines(end+1) = iArrow(ForkX, 305, Col2(1), 305);
Lines(end+1) = iTxt((ForkX + Col2(1)) / 2, 159, '3 wk', 18, Ink, 'normal', 'middle');

Lines(end+1) = iArrow(Col2(2), 175, Col3(1), 175);
Lines(end+1) = iArrow(Col2(2), 305, Col3(1), 305);

Lines(end+1) = '</svg>';

SvgPath = TransferLearning.StandardFigureSvgPath(['English_', TransferLearning.FigureId(mfilename), '_cFosTRAP_Schematic.svg']);
FileID = fopen(SvgPath, 'w', 'n', 'UTF-8');
assert(FileID >= 0, ['无法写入 ', TransferLearning.FigureId(mfilename), ' 示意图 SVG。']);
FileCleanup = onCleanup(@()fclose(FileID));
fprintf(FileID, '%s\n', Lines);
clear FileCleanup;
fprintf('已导出：%s\n', SvgPath);

function Str = iBoxRect(Col, Row, Fill)
Str = string(sprintf('<rect x="%g" y="%g" width="%g" height="%g" fill="%s"/>', ...
	Col(1), Row(1), Col(2) - Col(1), Row(2) - Row(1), Fill));
end

function Str = iTxt(X, Y, Text, Size, Color, Weight, Anchor)
Str = string(sprintf('<text x="%g" y="%g" font-family="Arial, Helvetica, sans-serif" font-size="%g" font-weight="%s" fill="%s" text-anchor="%s">%s</text>', ...
	X, Y, Size, Weight, Color, Anchor, Text));
end

function Str = iLine(X1, Y1, X2, Y2)
Str = string(sprintf('<path d="M%g %g L%g %g" fill="none" stroke="#231815" stroke-width="3"/>', X1, Y1, X2, Y2));
end

function Str = iArrow(X1, Y1, X2, Y2)
Head = 13;
Str = string(sprintf(['<path d="M%g %g L%g %g" fill="none" stroke="#231815" stroke-width="3"/>' ...
	'<path d="M%g %g L%g %g L%g %g Z" fill="#231815"/>'], ...
	X1, Y1, X2 - Head + 2, Y2, ...
	X2, Y2, X2 - Head, Y2 - Head * 0.55, X2 - Head, Y2 + Head * 0.55));
end

function Str = iArrowDown(X, Y1, Y2)
Head = 12;
Str = string(sprintf(['<path d="M%g %g L%g %g" fill="none" stroke="#231815" stroke-width="2.4"/>' ...
	'<path d="M%g %g L%g %g L%g %g Z" fill="#231815"/>'], ...
	X, Y1, X, Y2 - Head + 2, ...
	X, Y2, X - Head * 0.55, Y2 - Head, X + Head * 0.55, Y2 - Head));
end
