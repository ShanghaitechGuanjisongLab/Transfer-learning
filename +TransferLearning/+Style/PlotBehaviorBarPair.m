function [Comparison, RetuneCaps] = PlotBehaviorBarPair(Ax, Values, Colors, Labels, AxisLabel, DelayedEdge)
Data = cellfun(@(Group) reshape(double(Group(isfinite(Group))), 1, []), Values(:), UniformOutput=false);
CompareGroups = table([1 2], VariableNames={'GroupPair'});
ObjectIndependence = table([true; true], RowNames={'Bars','ErrorBars'}, VariableNames={'Compare'});
Ranges = table([0.001; 0.05; 1], ["p<0.001"; missing; "n.s."], VariableNames={'UpperBound','Annotation'});
ShowScatter = true;
[Bars, Errors, RetuneCaps, Optional] = UniExp.BarScatterCompare2(Data, Ax, ShowScatter, CompareGroups=CompareGroups, ObjectIndependence=ObjectIndependence, PAnnotationRanges=Ranges);
set(Optional.ScatterLines, Marker='.');
for Index = 1:2
	set(Bars(Index), FaceColor=Colors(Index,:), EdgeColor='none');
	Bars(Index).BaseLine.Visible = 'off';
	Errors(Index).Color = Colors(Index,:);
	set(Optional.ScatterLines(Index), Marker='.', MarkerEdgeColor=Colors(Index,:) / TransferLearning.BarColorDivide);
end
if nargin == 6
	set(Bars(2), EdgeColor=DelayedEdge, LineStyle='--');
	set(Errors, Color=DelayedEdge);
end
xticks(Ax, 1:2);
xticklabels(Ax, Labels);
ylabel(Ax, AxisLabel);
box(Ax, 'off');
Comparison = Optional.CompareGroups;
end