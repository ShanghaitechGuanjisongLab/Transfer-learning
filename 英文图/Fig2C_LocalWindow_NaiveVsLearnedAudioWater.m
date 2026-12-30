% 英文图2C：固定 Learned 声水训练，比较三个测试条件在 cue 前后 1 s 的读出概率差值。
% 显示 Learned 与 Transfer、Transfer 与 Gap7d 两项比较。

ThisDir = fileparts(mfilename('fullpath'));
if ~exist('UniExp.DataSet', 'class')
	PrjFile = fullfile(ThisDir, '..', 'Transferlearning.prj');
	if exist(PrjFile, 'file')
		matlab.project.loadProject(PrjFile);
	end
end
PlotData = TransferLearning.ComputeLocalWindowGapDecoderMatrix();
assert(PlotData.PlotDataVersion == 6 && PlotData.PreDuration == 1.5 && PlotData.PostDuration == 1.5, [TransferLearning.FigureId(mfilename), ':InvalidPlotData'], '需要cue前后各1.5 s的解码和±1 s时点概率。');
Source = PlotData.PerMouse;
TestKeys = ["LearnedAudioWater", "Transfer12hLightWater", "Transfer7dLightWater"];
TestLabels = [" Learned🔊💧", " Transfer💡💧", " Gap7d💡💧"];
TestColors = [TransferLearning.ColorLearned; TransferLearning.Color12h; TransferLearning.Color7d] / 255;
Selected = Source(Source.Training == "LearnedAudioWater" & ismember(Source.Test, TestKeys), :);
Selected.PointDelta = Selected.PAtPlus1s - Selected.PAtMinus1s;
TestRows = cell(1, numel(TestKeys));
for TestIndex = 1:numel(TestKeys)
	Rows = Selected(Selected.Test == TestKeys(TestIndex), :);
	assert(height(Rows) >= 2 && height(Rows) == numel(unique(Rows.Mouse)) && all(isfinite(Rows.PointDelta)), [TransferLearning.FigureId(mfilename), ':InvalidSamples'], '%s 需要每鼠一个有效的时点差值。', TestKeys(TestIndex));
	TestRows{TestIndex} = Rows;
end
[Matched, LearnedIndex] = ismember(string(TestRows{2}.Mouse), string(TestRows{1}.Mouse));
assert(all(Matched) && ~any(ismember(string(TestRows{2}.Mouse), string(TestRows{3}.Mouse))), [TransferLearning.FigureId(mfilename), ':InvalidCohorts'], 'Transfer 鼠必须都有 Learned 数据，且不能与 Gap7d 鼠重叠。');
PairedValues = [TestRows{1}.PointDelta(LearnedIndex), TestRows{2}.PointDelta];
IndependentValues = {TestRows{2}.PointDelta.'; TestRows{3}.PointDelta.'};

%% 绘图
Fig = figure(Name=['英文图', erase(TransferLearning.FigureId(mfilename), 'Fig'), '：Learned 训练在三个测试条件下的解码差值'], Units='centimeters');
Fig.Position(3:4) = [5,4];
Layout = tiledlayout(Fig, 1,2, TileSpacing='tight', Padding='tight'); 
Axes(1)=nexttile(Layout, 1);
[LeftRetune,Left] = PlotComparison(Axes(1), array2table(PairedValues, VariableNames=TestLabels(1:2)), [1 2], TestColors(1:2, :));
Axes(1).YTick(yticks>1.1)=[];
Axes(2)=nexttile(Layout, 2);
[RightRetune,Right] = PlotComparison(Axes(2), array2table(IndependentValues, RowNames=TestLabels(2:3)), cat(3, [1 2], [1 1]), TestColors(2:3, :));
ylabel(Layout, 'ΔP(cued), ±1 s');
xlabel(Layout, 'Tested with');
title(Layout, 'Trained with learned 🔊💧');
ComparisonFields = {'PValue','PLine','PText'};
Comparisons = [Left.CompareGroups(:, ComparisonFields); Right.CompareGroups(:, ComparisonFields)];

MATLAB.Graphics.UnifyAxesLims(Axes,@ylim);
Axes(2).YAxis.Visible=false;
TransferLearning.ApplyStandardExportStyle(Fig, 1);
for ComparisonIndex = 1:height(Comparisons)
	MATLAB.Graphics.PLineRetune(Comparisons.PLine(ComparisonIndex), Comparisons.PText(ComparisonIndex));
end
LeftRetune();
RightRetune();
SvgPath = TransferLearning.StandardFigureSvgPath(['English_', TransferLearning.FigureId(mfilename), '_LocalWindow_NaiveVsLearnedAudioWater.svg']);
print(Fig, SvgPath, '-dsvg');

function [CapsizeRetune,Optional] = PlotComparison(Ax, Values, GroupPair, Colors)
CompareGroups = table(GroupPair);
ObjectIndependence = table(true, RowNames={'ErrorBars'}, VariableNames={'Compare'});
ShowScatter = true;
[Bars, ErrorBars, CapsizeRetune,Optional] = UniExp.BarScatterCompare2(Values, Ax, ShowScatter, UniExp.Flags.LineType_Patch, CompareGroups=CompareGroups, ObjectIndependence=ObjectIndependence, LowerthanThreshold=0.001);
set(Optional.ScatterLines, Marker='.');
for GroupIndex = 1:size(Colors, 1)
	set(Optional.ScatterLines(GroupIndex), MarkerEdgeColor=Colors(GroupIndex, :) / TransferLearning.BarColorDivide);
end
StyleBars(Bars, ErrorBars, Colors);
box(Ax, 'off');
end

function StyleBars(Bars, ErrorBars, GroupColors)
for BarIndex = 1:numel(Bars)
	Bars(BarIndex).LineStyle = 'none';
	if isscalar(Bars)
		Bars(BarIndex).FaceColor = 'flat';
		Bars(BarIndex).CData = GroupColors;
	else
		Bars(BarIndex).FaceColor = GroupColors(BarIndex, :);
	end
	if isprop(Bars(BarIndex), 'BaseLine') && isgraphics(Bars(BarIndex).BaseLine)
		Bars(BarIndex).BaseLine.Visible = 'off';
	end
end
for ErrorIndex = 1:numel(ErrorBars)
	ErrorBars(ErrorIndex).Color = GroupColors(ErrorIndex, :);
end
end
