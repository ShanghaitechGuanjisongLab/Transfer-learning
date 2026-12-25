function [Adjusted, RawP, Model] = CompareDivergenceByLayer(Data, MouseIDs)
assert(isequal(size(Data), [2 2]) && numel(MouseIDs) == 2, '每次比较需要两个皮层、两个条件及各列对应的鼠号。');
Values = Data{:,:};
Widths = varfun(@width, Data, OutputFormat='uniform');
assert(isequal(Widths(:), cellfun(@numel, MouseIDs(:))), '鼠号数量与数据列宽不一致。');
Mouse = repelem([string(MouseIDs{1}(:)); string(MouseIDs{2}(:))], 2);
RowIndex = repmat([0; 1], size(Values, 2), 1);
ColumnIndex = repelem([0; 1], 2 * Widths(:));
if isequal(string(Data.Properties.DimensionNames), ["平行", "对照"])
	Layer = RowIndex;
	Condition = ColumnIndex;
	assert(isempty(intersect(MouseIDs{1}, MouseIDs{2})), '独立队列的鼠号不能重叠。');
else
	assert(isequal(string(Data.Properties.DimensionNames), ["对照", "平行"]), '请标明表格的对照和平行维度。');
	Layer = ColumnIndex;
	Condition = RowIndex;
end
Observations = table(Values(:), categorical(Mouse), Layer, Condition, VariableNames={'Divergence','Mouse','Layer','Condition'});
Observations = Observations(isfinite(Observations.Divergence), :);
assert(~any(ismissing(Observations.Mouse)) && height(unique(Observations(:, 2:4))) == height(Observations), '每鼠每层每条件须有唯一的有效观测。');
Model = fitlme(Observations, 'Divergence ~ Layer*Condition + (1|Mouse)', FitMethod='REML');
Design = designMatrix(Model, 'Fixed');
RawP = nan(2, 1);
DenominatorDF = nan(2, 1);
Contrasts = zeros(2, size(Design, 2));
for LayerIndex = 1:2
	InLayer = Observations.Layer == LayerIndex - 1;
	First = find(InLayer & Observations.Condition == 0, 1);
	Second = find(InLayer & Observations.Condition == 1, 1);
	Contrasts(LayerIndex, :) = Design(Second, :) - Design(First, :);
	[RawP(LayerIndex), ~, ~, DenominatorDF(LayerIndex)] = coefTest(Model, Contrasts(LayerIndex, :), 0, DFMethod='satterthwaite');
end
Covariance = Contrasts * Model.CoefficientCovariance * Contrasts.';
StandardErrors = sqrt(diag(Covariance));
Statistics = abs(Contrasts * fixedEffects(Model) ./ StandardErrors);
Correlation = Covariance(1, 2) / prod(StandardErrors);
assert(all(isfinite(Statistics)) && all(isfinite(DenominatorDF) & DenominatorDF > 0) && abs(Correlation) <= 1 + 1e-12, '层内对比的统计量、自由度或相关系数无效。');
Adjusted = BivariateMaxTTail(Statistics, Correlation, min(DenominatorDF));
end

function Probabilities = BivariateMaxTTail(Statistics, Correlation, Degrees)
HalfAngle = acos(min(1, abs(Correlation))) / 2;
Probabilities = zeros(2, 1);
for Index = 1:2
	RadialTail = @(Angle) exp(-Degrees / 2 .* log1p(Statistics(Index)^2 ./ (Degrees .* cos(Angle).^2)));
	Sector = @(Limit) integral(RadialTail, 0, Limit, AbsTol=1e-13, RelTol=1e-11);
	Probabilities(Index) = min(1, (2 / pi) * (Sector(HalfAngle) + Sector(pi/2 - HalfAngle)));
end
end