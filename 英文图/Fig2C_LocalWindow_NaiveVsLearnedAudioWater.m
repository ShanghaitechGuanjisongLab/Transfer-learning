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
assert(PlotData.PlotDataVersion == 6 && PlotData.PreDuration == 1.5 && PlotData.PostDuration == 1.5, 'Fig2C:InvalidPlotData', '需要cue前后各1.5 s的解码和±1 s时点概率。');
Source = PlotData.PerMouse;
TestKeys = ["LearnedAudioWater", "Transfer12hLightWater", "Transfer7dLightWater"];
TestLabels = ["Learned🔊💧", "Transfer💡💧", "Gap7d💡💧"];
TestColors = [TransferLearning.ColorLearned; TransferLearning.Color12h; TransferLearning.Color7d] / 255;
Selected = Source(Source.Training == "LearnedAudioWater" & ismember(Source.Test, TestKeys), :);
Selected.PointDelta = Selected.PAtPlus1s - Selected.PAtMinus1s;
PlotValues = cell(1, numel(TestKeys));
for TestIndex = 1:numel(TestKeys)
	LearnedRows = Selected(Selected.Test == TestKeys(TestIndex), :);
	assert(height(LearnedRows) >= 2 && height(LearnedRows) == numel(unique(LearnedRows.Mouse)) && all(isfinite(LearnedRows.PointDelta)), 'Fig2C:InvalidSamples', '%s 需要每鼠一个有效的时点差值。', TestKeys(TestIndex));
	PlotValues{TestIndex} = LearnedRows.PointDelta;
end

%% 绘图
Fig = figure(Color='w', Name='英文图2C：Learned 训练在三个测试条件下的解码差值', Units='centimeters');
Fig.Position(3:4) = [3.5, 4];
Ax = gca;
CompareGroup = table([1 2; 2 3], VariableNames={'GroupPair'});
[~, Optional, Bars, ErrorBars] = UniExp.BarScatterCompare(PlotValues, CompareGroup, Ax, UniExp.Flags.IndividualErrorbars, AsteriskThreshold=0.05);
TransferLearning.Style.SetBarPValues(Optional);
StyleBars(Bars, ErrorBars, TestColors);
ylabel(Ax, 'ΔP(cued), ±1 s');
xlabel(Ax, 'Tested with');
xticks(Ax, 1:numel(TestLabels));
xticklabels(Ax, TestLabels);
title(Ax, 'Trained with learned 🔊💧');
box(Ax, 'off');
grid(Ax, 'off');
Comparisons = Optional.MultiCompare;
TransferLearning.ExportStandardFigure(Fig, 1, 'English_Fig2C_LocalWindow_NaiveVsLearnedAudioWater.svg');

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
for ErrorIndex = 1:height(ErrorBars)
	ErrorBar = ErrorBars.Object(ErrorIndex);
	if isgraphics(ErrorBar)
		[~, GroupIndex] = min(abs((1:size(GroupColors, 1)) - double(ErrorBar.XData(1))));
		ErrorBar.Color = GroupColors(GroupIndex, :);
	end
end
end
