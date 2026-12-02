% Fig5D_DualColorStrategy_Schematic.m
% Fig5D 示意：MOp 注射 AAV-hSyn-GCaMP6f（绿色）用于双光子成像，
% 同侧丘脑注射 AAV-hSyn-hM4D(Gi)-mCherry（红色）用于化学遗传抑制；
% 恢复后在声-水训练中成像，光-水转移时腹腔注射 CNO 抑制丘脑输入。
% 画风同 Fig5A_cFosTRAP_Schematic（参考 202612\范文示意图素材.svg）。
% 尺寸：75 × 40 mm（viewBox 750 × 400，1 单位 = 0.1 mm），正文字号 21 单位 ≈ 6 pt，基因名 18 单位 ≈ 5 pt。
% 只画流程；冠状切面图另行放置。
ThisDir = fileparts(mfilename('fullpath'));
if ~exist('TransferLearning', 'class')
	matlab.project.loadProject(fullfile(ThisDir, '..', 'Transferlearning.prj'));
end

BoxFill = '#FFE0C2';
Ink = '#231815';
Green = '#009944';
Red = '#E60012';

Col1 = [20 210];
Col2 = [265 495];
Col3 = [545 740];

Lines = strings(0, 1);
Lines(end+1) = '<?xml version="1.0" encoding="UTF-8"?>';
Lines(end+1) = '<svg xmlns="http://www.w3.org/2000/svg" width="75mm" height="40mm" viewBox="0 0 750 400">';
Lines(end+1) = '<rect width="750" height="400" fill="#ffffff"/>';

% ---------- 顶部时间轴（Day n + 阶段说明） ----------
AxisY = 66;
Lines(end+1) = sprintf('<path d="M%g %g L%g %g" fill="none" stroke="%s" stroke-width="2.2"/>', Col1(1), AxisY, Col3(2), AxisY, Ink);
TimeSegs = {Col1, 'Day 1', '(surgery)'; Col2, 'Days 21–35', '(training + imaging)'; Col3, 'Test day', '(light–water)'};
for k = 1:size(TimeSegs, 1)
	X1 = TimeSegs{k, 1}(1);
	X2 = TimeSegs{k, 1}(2);
	Lines(end+1) = sprintf('<path d="M%g %g L%g %g M%g %g L%g %g" fill="none" stroke="%s" stroke-width="2.2"/>', ...
		X1, AxisY, X1, AxisY - 8, X2, AxisY, X2, AxisY - 8, Ink);
	Lines(end+1) = iTxt((X1 + X2) / 2, 22, TimeSegs{k, 2}, 20, Ink, 'bold', 'middle');
	Lines(end+1) = iTxt((X1 + X2) / 2, 47, TimeSegs{k, 3}, 17, '#6E6A86', 'normal', 'middle');
end

% ---------- 阶段 1：双色病毒注射 ----------
Lines(end+1) = sprintf('<rect x="%g" y="112" width="%g" height="262" fill="%s"/>', Col1(1), Col1(2) - Col1(1), BoxFill);
Lines(end+1) = iTxt(115, 146, 'surgery &amp;', 19, Ink, 'bold', 'middle');
Lines(end+1) = iTxt(115, 170, 'injection', 19, Ink, 'bold', 'middle');
Lines(end+1) = iTxt(115, 200, 'MOp', 21, Green, 'bold', 'middle');
Lines(end+1) = iTxt(115, 232, '💉 AAV hSyn-', 18, Ink, 'normal', 'middle');
Lines(end+1) = iTxt(115, 258, 'GCaMP6f', 18, Green, 'normal', 'middle');
Lines(end+1) = iTxt(115, 300, 'Thalamus', 21, Red, 'bold', 'middle');
Lines(end+1) = iTxt(115, 332, '💉 AAV hSyn-', 18, Ink, 'normal', 'middle');
Lines(end+1) = iTxt(115, 358, 'hM4D(Gi)-mCherry', 18, Red, 'normal', 'middle');

% ---------- 阶段 2：训练期双光子成像 ----------
Lines(end+1) = sprintf('<rect x="%g" y="166" width="%g" height="148" fill="%s"/>', Col2(1), Col2(2) - Col2(1), BoxFill);
Lines(end+1) = iTxt(mean(Col2), 205, '🔊💧 audio–water', 21, Ink, 'normal', 'middle');
Lines(end+1) = iTxt(mean(Col2), 233, 'training with', 21, Ink, 'normal', 'middle');
Lines(end+1) = iTxt(mean(Col2), 261, '2-photon imaging', 21, Ink, 'normal', 'middle');
Lines(end+1) = iTxt(mean(Col2), 289, '(MOp2/3 &amp; MOp5)', 21, Ink, 'normal', 'middle');

% ---------- 阶段 3：光-水转移 + 丘脑抑制 ----------
Lines(end+1) = sprintf('<rect x="%g" y="166" width="%g" height="148" fill="%s"/>', Col3(1), Col3(2) - Col3(1), BoxFill);
Lines(end+1) = iTxt(mean(Col3), 205, '💡💧 transfer', 21, Ink, 'normal', 'middle');
Lines(end+1) = iTxt(mean(Col3), 233, '+ CNO i.p.', 21, Ink, 'normal', 'middle');
Lines(end+1) = iTxt(mean(Col3), 261, '(thalamic', 21, Ink, 'normal', 'middle');
Lines(end+1) = iTxt(mean(Col3), 289, 'inhibition)', 21, Ink, 'normal', 'middle');

% ---------- CNO 腹腔注射标注（指向测试阶段） ----------
Lines(end+1) = iTxt(mean(Col3), 136, '💉 CNO (i.p.)', 18, Ink, 'normal', 'middle');
Lines(end+1) = iArrowDown(mean(Col3), 142, 162);

% ---------- 箭头 ----------
Lines(end+1) = iArrow(Col1(2), 240, Col2(1) - 4, 240);
Lines(end+1) = iTxt((Col1(2) + Col2(1)) / 2, 224, '3 wk', 18, Ink, 'normal', 'middle');
Lines(end+1) = iArrow(Col2(2), 240, Col3(1) - 4, 240);

Lines(end+1) = '</svg>';

SvgPath = TransferLearning.StandardFigureSvgPath('English_Fig5D_DualColorStrategy_Schematic.svg');
FileID = fopen(SvgPath, 'w', 'n', 'UTF-8');
assert(FileID >= 0, '无法写入 Fig5D 示意图 SVG。');
FileCleanup = onCleanup(@()fclose(FileID));
fprintf(FileID, '%s\n', Lines);
clear FileCleanup;
fprintf('已导出：%s\n', SvgPath);

function Str = iTxt(X, Y, Text, Size, Color, Weight, Anchor)
Str = string(sprintf('<text x="%g" y="%g" font-family="Arial, Helvetica, sans-serif" font-size="%g" font-weight="%s" fill="%s" text-anchor="%s">%s</text>', ...
	X, Y, Size, Weight, Color, Anchor, Text));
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
