function ReproPLinePairedComparison()
StageOne = [0.12 0.15; 0.19 0.20; 0.16 0.23; 0.17 0.27; 0.20 0.31];
StageTwo = StageOne + [0.04 0.02; 0.03 0.12; 0.07 0.06; 0.02 0.04; 0.05 0.12];
PairedData = permute(cat(3, StageOne, StageTwo), [1 3 2]);
GroupPair = cat(3, repmat([1 2], 2, 1), repmat((1:2).', 1, 2));
Independence = table(true, RowNames={'ErrorBars'}, VariableNames={'Compare'});
AnnotationRanges = table([0.001; 0.05; 1], ["p<0.001"; missing; "n.s."], ...
	VariableNames={'UpperBound', 'Annotation'});

Figure = figure(Visible='off');
CloseFigure = onCleanup(@() close(Figure));
Axes = gca;
UniExp.BarScatterCompare2(PairedData, Axes, true, UniExp.Flags.LineType_Patch, ...
	CompareGroups=table(GroupPair), ObjectIndependence=Independence, PAnnotationRanges=AnnotationRanges);
end