function [Comparisons, RetuneCaps] = PlotCFosLickWindowRates(Ax, Data)
%PLOTCFOSLICKWINDOWRATES Plot last-block post-water lick-positive trial fractions.

RequiredVars = {'Mouse','Group','DateTime','NPostWaterTrials','PostWaterLickTrials','PostWaterLickFraction'};
assert(istable(Data) && all(ismember(RequiredVars, Data.Properties.VariableNames)), ...
	'TransferLearning:CFosLickPlotColumns', 'Lick summary table is missing required columns.');
GroupNames = ["Transfer", "cFos inhibition"];
DataCell = cell(2, 1);
for GroupIndex = 1:2
	DataCell{GroupIndex} = double(Data.PostWaterLickFraction(Data.Group == GroupNames(GroupIndex))).';
end
CompareGroups = table([1 2],0.1, 'VariableNames',["GroupPair","PLineOffset"]);
ObjectIndependence = table([true; true; true], RowNames={'Bars','ErrorBars','ScatterLines'}, VariableNames={'Compare'});
ShowScatter = true;
PAnnotationRanges = table([0.001; 0.05; 1], ["p<0.001"; missing; "n.s."], VariableNames={'UpperBound','Annotation'});
[Bars, ErrorBars, RetuneCaps, Optional] = UniExp.BarScatterCompare2(DataCell, Ax, ShowScatter, CompareGroups=CompareGroups, ObjectIndependence=ObjectIndependence, PAnnotationRanges=PAnnotationRanges);
Comparisons = Optional.CompareGroups;
Colors = [TransferLearning.Color12h; TransferLearning.ColorcFos] / 255;
for GroupIndex = 1:2
	Bars(GroupIndex).FaceColor = Colors(GroupIndex, :);
	Bars(GroupIndex).EdgeColor = 'none';
	Bars(GroupIndex).BaseLine.Visible = 'off';
	ErrorBars(GroupIndex).Color = Colors(GroupIndex, :);
	set(Optional.ScatterLines(GroupIndex), Marker='.', MarkerEdgeColor=Colors(GroupIndex, :) / TransferLearning.BarColorDivide);
end
xticks(Ax, 1:2);
xticklabels(Ax, {'Transfer','cFos inhibition'});
ylabel(Ax, 'Lick probability after water');
box(Ax, 'off');
end