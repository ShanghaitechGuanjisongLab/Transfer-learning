function [Figure, Comparisons, RetuneCaps] = PlotCFosLickWindowRates(Data)
%PLOTCFOSLICKWINDOWRATES Plot last-block post-water lick-positive trial fractions.

RequiredVars = {'Mouse','Group','DateTime','NPostWaterTrials','PostWaterLickTrials','PostWaterLickFraction'};
assert(istable(Data) && all(ismember(RequiredVars, Data.Properties.VariableNames)), ...
	'TransferLearning:CFosLickPlotColumns', 'Lick summary table is missing required columns.');
Figure = figure(Color='w', Name='English Fig5D cFos inhibition lick control', Units='centimeters');
Figure.Position(3:4) = [5, 8];
Ax = axes(Figure);
GroupNames = ["Transfer", "cFos inhibition"];
DataCell = cell(2, 1);
for GroupIndex = 1:2
	DataCell{GroupIndex} = double(Data.PostWaterLickFraction(Data.Group == GroupNames(GroupIndex))).';
end
CompareGroups = table([1 2], VariableNames={'GroupPair'});
ObjectIndependence = table([true; true; true], RowNames={'Bars','ErrorBars','ScatterLines'}, VariableNames={'Compare'});
PAnnotationRanges = table([0.001;0.05;1;2], ["p<0.001";missing;"n.s.";""], VariableNames={'UpperBound','Annotation'});
ShowScatter = true;
if all(cellfun(@(Values) all(Values == Values(1)), DataCell)) && DataCell{1}(1) == DataCell{2}(1)
	[Bars, ErrorBars, RetuneCaps, Optional] = UniExp.BarScatterCompare2(DataCell, Ax, ShowScatter, ...
		ObjectIndependence=ObjectIndependence);
	Comparisons = table(NaN, VariableNames={'PValue'});
	ComparisonY = max(cellfun(@max, DataCell)) + 0.04;
	plot(Ax, [1, 2], [ComparisonY, ComparisonY], 'k-', LineWidth=0.6, HandleVisibility='off');
	text(Ax, 1.5, ComparisonY + 0.015, 'n.s.', HorizontalAlignment='center', ...
		VerticalAlignment='bottom', FontSize=6);
else
	[Bars, ErrorBars, RetuneCaps, Optional] = UniExp.BarScatterCompare2(DataCell, Ax, ShowScatter, ...
		CompareGroups=CompareGroups, ObjectIndependence=ObjectIndependence, PAnnotationRanges=PAnnotationRanges);
	Comparisons = Optional.CompareGroups;
end
Colors = [TransferLearning.Color12h; TransferLearning.ColorcFos] / 255;
for GroupIndex = 1:2
	Bars(GroupIndex).FaceColor = Colors(GroupIndex, :);
	Bars(GroupIndex).EdgeColor = 'none';
	Bars(GroupIndex).BaseLine.Visible = 'off';
	ErrorBars(GroupIndex).Color = Colors(GroupIndex, :);
	set(Optional.ScatterLines(GroupIndex), Marker='.', MarkerEdgeColor=Colors(GroupIndex, :) / TransferLearning.BarColorDivide);
end
xticks(1:2);
xticklabels({'Transfer','cFos inhibition'});
ylabel('Lick-positive trial fraction within 2 s after water');
title('Last 💡💧 block');
box(Ax, 'off');
end