% 英文图2C：Learned训练集在三个测试集上的P(cued)前后时点差值比较。
% 三个测试集使用一维BarScatterCompare进行完整两两比较。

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
Metric = "PPostAtPlus1sMinusPPostAtMinus1s";
TestKeys = ["LearnedAudioWater", "Transfer12hLightWater", "Transfer7dLightWater"];
TrainKey = "LearnedAudioWater";
TestLabels = ["Learned🔊💧", "Transfer💡💧", "Gap7d💡💧"];
TestColors = [TransferLearning.ColorLearned; TransferLearning.Color12h; TransferLearning.Color7d] / 255;
Selected = Source(ismember(Source.Test, TestKeys), :);
Selected.PointDelta = Selected.PAtPlus1s - Selected.PAtMinus1s;
Selected.Metric = repmat(Metric, height(Selected), 1);
PlotValues = cell(1, 3);
for TestIndex = 1:numel(TestKeys)
	LearnedRows = sortrows(Selected(Selected.Test == TestKeys(TestIndex) & Selected.Training == TrainKey, :), {'Dataset', 'Mouse'});
	assert(height(LearnedRows) == numel(unique(LearnedRows.Mouse)) && all(isfinite(LearnedRows.PointDelta)));
	PlotValues{TestIndex} = LearnedRows.PointDelta;
end
%% 
Fig = figure('Color', 'w', 'Name', '英文图2C：Learned训练集在三个测试集中的解码差值');
Fig.Units = 'centimeters';
Fig.Position(3:4) = [3.5,4];
Ax = gca;
[~, Optional, Bars, ErrorBars] = UniExp.BarScatterCompare(PlotValues, table([1 2; 2 3], 'VariableNames', {'GroupPair'}), Ax, UniExp.Flags.IndividualErrorbars, 'AsteriskThreshold', 0.05);
TransferLearning.Style.SetBarPValues(Optional);
StyleBars(Bars, ErrorBars, TestColors);
ylabel(Ax, 'ΔP(cued), ±1 s');
xlabel(Ax, 'Tested with');
xticks(Ax, 1:3);
xticklabels(Ax, TestLabels);
box(Ax, 'off');
Comparisons = Optional.MultiCompare;
RetunePValueLines(Optional);
title('Trained with learned 🔊💧');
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
	if ~isgraphics(ErrorBar)
		continue;
	end
	X = double(ErrorBar.XData(1));
	[~, GroupIndex] = min(abs((1:size(GroupColors, 1)) - X));
	ErrorBar.Color = GroupColors(GroupIndex, :);
end
end

function RetunePValueLines(Optional)
if ~isfield(Optional, 'MultiCompare') || ~istable(Optional.MultiCompare)
	return;
end
if ~all(ismember({'PLine', 'PText'}, Optional.MultiCompare.Properties.VariableNames))
	return;
end
MATLAB.Graphics.PLineRetune(Optional.MultiCompare.PLine, Optional.MultiCompare.PText);
for PLine = Optional.MultiCompare.PLine(:)'
	if isgraphics(PLine)
		PLine.Tag = 'PLine';
	end
end
for PText = Optional.MultiCompare.PText(:)'
	if isgraphics(PText)
		PText.Tag = 'PText';
	end
end
end
