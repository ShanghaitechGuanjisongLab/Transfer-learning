function [Bars, Optional] = PlotModelGroupBars(Ax, Data, Colors, PValues, CapRatio)
Labels = Data.Properties.RowNames;
GroupLabels = Data.Properties.VariableNames;
Items = height(Data);
Values = Data;
Values.Properties.DimensionNames = {'平行','对照'};
GroupPair = cat(3, repmat([1 2], Items, 1), repmat((1:Items).', 1, 2));
ObjectIndependence = table(true, RowNames={'ErrorBars'}, VariableNames={'Compare'});
ShowScatter = false;
[Bars, Errors, CapsizeRetune, Optional] = UniExp.BarScatterCompare2(Values, Ax, ShowScatter, CompareGroups=table(GroupPair), ObjectIndependence=ObjectIndependence, CapSize=CapRatio);
setappdata(Ax, 'ModelCapsizeRetune', CapsizeRetune);
xticks(Ax, 1:Items);
xticklabels(Ax, Labels);
for Group = 1:numel(Bars)
	set(Bars(Group), FaceColor=Colors(Group,:), EdgeColor='none', DisplayName=GroupLabels{Group});
	Bars(Group).BaseLine.Visible = 'off';
	set(Errors(Group,:), Color=Colors(Group,:), LineStyle='none');
end
Optional.Legend.String = GroupLabels;
Optional.Legend.Box = 'off';
Optional.Legend.AutoUpdate = 'off';
Optional.CompareGroups.PValue = PValues(:);
for Item = 1:Items
	set(Optional.CompareGroups.PText(Item), String=TransferLearning.Style.FormatPValueText(PValues(Item)), Tag='PText');
	set(Optional.CompareGroups.PLine(Item), Tag='PLine');
end
end