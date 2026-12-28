function [Comparisons, CapsizeRetune, Optional] = PlotDivergenceBarsByLayer(Ax, Data, Colors, GroupLabels, LayerLabels, ManualP)
LayerCount = numel(LayerLabels);
GroupPair = cat(3, repmat([1 2], LayerCount, 1), repmat((1:LayerCount).', 1, 2));
CompareGroups = table(GroupPair);
ObjectIndependence = table(true, RowNames={'ErrorBars'}, VariableNames={'Compare'});
ShowScatter = true;
PAnnotationRanges = table([0.001;0.05;1], ["p<0.001";missing;"n.s."], VariableNames=["UpperBound","Annotation"]);
[Bars, ErrorBars, CapsizeRetune, Optional] = UniExp.BarScatterCompare2(Data, Ax, ShowScatter, UniExp.Flags.LineType_Patch, CompareGroups=CompareGroups, ObjectIndependence=ObjectIndependence, PAnnotationRanges=PAnnotationRanges);
set(Optional.ScatterLines, Marker='.');
for BarIndex = 1:numel(Bars)
	Bars(BarIndex).LineStyle = 'none';
	Bars(BarIndex).FaceColor = Colors(BarIndex, :);
	Bars(BarIndex).BaseLine.Visible = 'off';
	set(ErrorBars(BarIndex, :), Color=Colors(BarIndex, :));
	set(Optional.ScatterLines(BarIndex), Marker='.', MarkerEdgeColor=Colors(BarIndex, :) / TransferLearning.BarColorDivide);
end
if isfield(Optional, 'Legend')
	Optional.Legend.String = cellstr(GroupLabels);
else
	Optional.Legend = legend(Ax, Bars, cellstr(GroupLabels));
end
Optional.Legend.Title.String = '';
Optional.Legend.Location = 'eastoutside';
Optional.Legend.Box = 'off';
xticks(Ax, 1:LayerCount);
xticklabels(Ax, LayerLabels);
box(Ax, 'off');
Comparisons = Optional.CompareGroups;
if nargin == 6 && ~isempty(ManualP)
	assert(~ismember('PValue', Comparisons.Properties.VariableNames) && numel(ManualP) == LayerCount && all(isfinite(ManualP(:))), '手动检验仅适用于每层一个有效 P 值的占位符。');
	Comparisons.PValue = ManualP(Comparisons.GroupPair(:, 1, 2));
	RangeIndex = 1 + sum(Comparisons.PValue >= PAnnotationRanges.UpperBound(1:end-1).', 2);
	Labels = PAnnotationRanges.Annotation(RangeIndex);
	Numeric = ismissing(Labels);
	if any(Numeric)
		Labels(Numeric) = "p=" + MATLAB.SignificantFixedpoint(Comparisons.PValue(Numeric), 2);
	end
	for Index = 1:height(Comparisons)
		Comparisons.PText(Index).String = Labels(Index);
	end
end
end