% 英文图3G：剔除声水Learned活跃细胞前后，Transfer光水散度的逐鼠配对比较。
% 每层用一个 Patch 绘制逐鼠配对线和两组标记。
ThisDir = fileparts(mfilename('fullpath'));
if ~exist('TransferLearning', 'class')
	matlab.project.loadProject(fullfile(ThisDir, '..', 'Transferlearning.prj'));
end
Result = TransferLearning.ComputeDivergenceWithoutLearnedActive();
Layers = ["MOp2/3", "MOp5"];
GroupLabels = ["Within", "Without"];
Colors = [TransferLearning.ColorLearned; TransferLearning.Color12h] / 255;
DataSets = cell(2, 2);
MouseSets = cell(2, 1);
for LayerIndex = 1:2
	R = Result.Rows(Result.Rows.Layer == Layers(LayerIndex), :);
	DataSets(LayerIndex, :) = {R.DivFull, R.DivRemoved};
	MouseSets{LayerIndex} = R.Mouse;
end
[HasStats, StatIndices] = ismember(Layers, Result.Stats.Layer);
assert(all(HasStats), '汇总缺少绘图所需层。');
PValues = Result.Stats.PValueSignrank(StatIndices);
assert(isequaln(PValues(:), arrayfun(@(Index)signrank(DataSets{Index,1}, DataSets{Index,2}), 1:2)'), '图中配对检验与汇总不一致。');
%% 

Figure = figure(Color='w', Name=['English ', TransferLearning.FigureId(mfilename), ' divergence after active-cell removal'], Units='centimeters');
Figure.Position(3:4) = [4.5 3.5];
Layout = tiledlayout(Figure, 1, 2, TileSpacing='tight', Padding='tight');
Axes = gobjects(1, 2);
for LayerIndex = 1:2
	Ax = nexttile(Layout, LayerIndex);
	hold(Ax, 'on');
	Full = DataSets{LayerIndex, 1};
	Removed = DataSets{LayerIndex, 2};
	PairX = repmat([1; 2; NaN], 1, numel(Full));
	PairY = [Full, Removed, nan(size(Full))].';
	PairColors = repmat([Colors; TransferLearning.ColorPairLine], numel(Full), 1);
	PairPatch = patch(Ax, PairX(:), PairY(:), NaN, FaceColor='none', EdgeColor=TransferLearning.ColorPairLine, LineWidth=TransferLearning.ThinLine, Marker='.', MarkerSize=TransferLearning.OtherScatterSize, MarkerEdgeColor='flat', MarkerFaceColor='flat', HandleVisibility='off');
	PairPatch.FaceVertexCData = PairColors;
	setappdata(PairPatch, 'TransferLearningPreserveLineWidth', true);
	Ax.XTick = [1 2];
	Ax.XTickLabel = GroupLabels;
	title(Ax, Layers(LayerIndex));
	if LayerIndex == 1
		ylabel(Ax, 'Transfer💡 divergence');
	else
		Ax.YAxis.Visible=false;
	end
	box(Ax, 'off');
	xlim([0.5,2.5]);
	[~, PeakIndices] = max(PairY, [], 2, 'linear');
	Descriptors = table(PairPatch, PeakIndices(1), PeakIndices(2), TransferLearning.Style.FormatPValueText(PValues(LayerIndex)), 0, VariableNames={'ObjectA','IndexA','IndexB','Text','ExtraOffset'});
	[PLines, PTexts] = MATLAB.Graphics.PLine(Descriptors);
	for PLine = PLines(:)'
		PLine.LineWidth = 1;
		PLine.Tag = 'PLine';
	end
	for PText = PTexts(:)'
		PText.Tag = 'PText';
	end
	Axes(LayerIndex) = Ax;
	fprintf('%s：n=%d，全部=%.6f±%.6f，剔除=%.6f±%.6f，配对signrank p=%.9g。\n', Layers(LayerIndex), numel(Full), mean(Full), std(Full)/sqrt(numel(Full)), mean(Removed), std(Removed)/sqrt(numel(Removed)), PValues(LayerIndex));
end
title(Layout,'🔊 active cells');
TransferLearning.ApplyStandardExportStyle(Figure, 1);
MATLAB.Graphics.UnifyAxesLims(Axes, @xlim, @ylim);
for LayerIndex = 1:2
	MATLAB.Graphics.PLineRetune(findall(Axes(LayerIndex), 'Tag', 'PLine'), findall(Axes(LayerIndex), 'Tag', 'PText'));
end
SvgPath = TransferLearning.StandardFigureSvgPath(['English_', TransferLearning.FigureId(mfilename), '_DivergenceWithoutLearnedActive.svg']);
print(Figure, SvgPath, '-dsvg');