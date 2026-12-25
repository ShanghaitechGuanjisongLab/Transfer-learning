function ApplyStandardFigureStyle(Fig, Scale, options)
arguments
	Fig (1,1) matlab.ui.Figure
	Scale (1,1) double {mustBePositive}
	options.PreserveScatterStyle (1,1) logical = false
end

fontSize = 6 * Scale;
axisLineWidth = 0.5 * Scale;
otherLineWidth = 1 * Scale;

iSetAllFontSizes(Fig, fontSize);
iSetLegendBoxesOff(Fig);
if options.PreserveScatterStyle
	iSetAllNonScatterLineWidths(Fig, otherLineWidth, axisLineWidth);
else
	iSetAllLineWidths(Fig, otherLineWidth, axisLineWidth);
end
iSetMarkerSizes(Fig, Scale);
iSetAxisLineWidths(Fig, axisLineWidth);
iSetConstantLineWidths(Fig, axisLineWidth);
iSetBarBaseLineWidths(Fig, Scale);
iStyleSupplementalLines(Fig);
end

function iSetAllFontSizes(Fig, fontSize)
handles = findall(Fig, '-property', 'FontSize');
for iH = 1:numel(handles)
	if isprop(handles(iH), 'LineWidth') && iShouldPreserveLineWidth(handles(iH))
		OriginalLineWidth = handles(iH).LineWidth;
		handles(iH).FontSize = fontSize;
		handles(iH).LineWidth = OriginalLineWidth;
	else
		handles(iH).FontSize = fontSize;
	end
end
iSetAxesFontMultipliers(Fig);
iSetTiledLayoutTextFontSizes(Fig, fontSize);
end

function iSetAxesFontMultipliers(Fig)
axesHandles = findall(Fig, 'Type', 'axes');
for axisIndex = 1:numel(axesHandles)
	ax = axesHandles(axisIndex);
	ax.LabelFontSizeMultiplier = 1;
	ax.TitleFontSizeMultiplier = 1;
end
end

function iSetTiledLayoutTextFontSizes(Fig, fontSize)
layouts = findall(Fig, '-isa', 'matlab.graphics.layout.TiledChartLayout');
for layoutIndex = 1:numel(layouts)
	layout = layouts(layoutIndex);
	iSetObjectFontSize(layout, 'Title', fontSize);
	iSetObjectFontSize(layout, 'XLabel', fontSize);
	iSetObjectFontSize(layout, 'YLabel', fontSize);
end
end

function iSetObjectFontSize(parentObject, propertyName, fontSize)
if isprop(parentObject, propertyName) && isprop(parentObject.(propertyName), 'FontSize')
	parentObject.(propertyName).FontSize = fontSize;
end
end

function iSetLegendBoxesOff(Fig)
legends = findall(Fig, '-isa', 'matlab.graphics.illustration.Legend');
for iL = 1:numel(legends)
	legends(iL).EdgeColor = 'none';
end
end

function iSetAllLineWidths(Fig, lineWidth, axisAlignedLineWidth)
handles = findall(Fig, '-property', 'LineWidth');
for iH = 1:numel(handles)
	if iShouldPreserveLineWidth(handles(iH)) || iIsBidirectionalErrorBar(handles(iH))
		continue;
	end
	if iIsTwoPointAxisAlignedLine(handles(iH))
		handles(iH).LineWidth = axisAlignedLineWidth;
		continue;
	end
	handles(iH).LineWidth = lineWidth;
end
end

function iSetAllNonScatterLineWidths(Fig, lineWidth, axisAlignedLineWidth)
handles = findall(Fig, '-property', 'LineWidth');
for iH = 1:numel(handles)
	if iShouldPreserveLineWidth(handles(iH)) || isa(handles(iH), 'matlab.graphics.chart.primitive.Scatter') || iIsBidirectionalErrorBar(handles(iH))
		continue;
	end
	if iIsTwoPointAxisAlignedLine(handles(iH))
		handles(iH).LineWidth = axisAlignedLineWidth;
		continue;
	end
	handles(iH).LineWidth = lineWidth;
end
end

function tf = iShouldPreserveLineWidth(handleObj)
if ~isgraphics(handleObj)
	tf = false;
	return;
end
tf = isappdata(handleObj, 'TransferLearningPreserveLineWidth') && isequal(getappdata(handleObj, 'TransferLearningPreserveLineWidth'), true);
end

function tf = iIsBidirectionalErrorBar(handleObj)
tf = isa(handleObj, 'matlab.graphics.chart.primitive.ErrorBar') && ...
	(iHasBidirectionalDelta(handleObj, 'X') || iHasBidirectionalDelta(handleObj, 'Y'));
end

function tf = iHasBidirectionalDelta(handleObj, axisName)
negativeProp = [axisName, 'NegativeDelta'];
positiveProp = [axisName, 'PositiveDelta'];
if ~isprop(handleObj, negativeProp) || ~isprop(handleObj, positiveProp)
	tf = false;
	return;
end
negativeDelta = double(handleObj.(negativeProp));
positiveDelta = double(handleObj.(positiveProp));
hasNegativeDelta = any(isfinite(negativeDelta(:)) & abs(negativeDelta(:)) > 0);
hasPositiveDelta = any(isfinite(positiveDelta(:)) & abs(positiveDelta(:)) > 0);
tf = hasNegativeDelta && hasPositiveDelta;
end

function tf = iIsTwoPointAxisAlignedLine(handleObj)
if ~isa(handleObj, 'matlab.graphics.chart.primitive.Line')
	tf = false;
	return;
end
xData = handleObj.XData;
yData = handleObj.YData;
tf = iIsFinitePair(xData) && iIsFinitePair(yData) && (iIsEqualPair(xData) || iIsEqualPair(yData));
end

function tf = iIsFinitePair(data)
if numel(data) ~= 2
	tf = false;
	return;
end
if isdatetime(data)
	tf = ~any(isnat(data(:)));
elseif isduration(data)
	tf = all(isfinite(seconds(data(:))));
elseif isnumeric(data) || islogical(data)
	tf = all(isfinite(double(data(:))));
else
	tf = false;
end
end

function tf = iIsEqualPair(data)
tf = data(1) == data(2);
end

function iSetAxisLineWidths(Fig, lineWidth)
axesHandles = findall(Fig, 'Type', 'axes');
for iA = 1:numel(axesHandles)
	ax = axesHandles(iA);
	if iShouldPreserveLineWidth(ax)
		continue;
	end
	ax.LineWidth = lineWidth;
	axisObjects = iAxesRulerObjects(ax);
	for axisObj = axisObjects(:).'
		if ~iShouldPreserveLineWidth(axisObj)
			axisObj.LineWidth = lineWidth;
		end
	end
end

colorBars = findall(Fig, '-isa', 'matlab.graphics.illustration.ColorBar');
for iC = 1:numel(colorBars)
	if ~iShouldPreserveLineWidth(colorBars(iC))
		colorBars(iC).LineWidth = lineWidth;
	end
end
end

function axisObjects = iAxesRulerObjects(ax)
axisObjects = [ax.XAxis(:); ax.YAxis(:); ax.ZAxis(:)];
axisObjects = axisObjects(isgraphics(axisObjects));
end

function iSetConstantLineWidths(Fig, lineWidth)
handles = findall(Fig, '-isa', 'matlab.graphics.chart.decoration.ConstantLine');
for iH = 1:numel(handles)
	if ~iShouldPreserveLineWidth(handles(iH))
		handles(iH).LineWidth = lineWidth;
	end
end
end

function iSetMarkerSizes(Fig, Scale)
AxesHandles = findall(Fig, 'Type', 'axes');
BarSize = TransferLearning.BarScatterSize * Scale;
OtherSize = TransferLearning.OtherScatterSize * Scale;
for AxisIndex = 1:numel(AxesHandles)
	Ax = AxesHandles(AxisIndex);
	Bars = findall(Ax, 'Type', 'bar');
	if isempty(Bars)
		MarkerSize = OtherSize;
	else
		MarkerSize = BarSize;
		iStyleBarMarkers(Ax, Bars, MarkerSize, TransferLearning.ThinLine * Scale);
	end
	set(findall(Ax, '-isa', 'matlab.graphics.chart.primitive.Scatter'), SizeData=MarkerSize^2);
	set(findall(Ax, 'Type', 'line'), MarkerSize=MarkerSize);
end
end

function iStyleBarMarkers(Ax, Bars, MarkerSize, PairLineWidth)
Markers = findall(Ax, '-regexp', 'Type', '^(scatter|line|patch)$', '-not', 'Marker', 'none');
if isempty(Markers), return; end
Count = sum(arrayfun(@(Bar) numel(Bar.XEndPoints), Bars));
Centers = nan(Count, 1);
Colors = zeros(Count, 3);
Offset = 0;
for Bar = Bars(:).'
	RGB = Bar.FaceColor;
	if isequal(RGB, 'flat'), RGB = Bar.CData; end
	if ~isnumeric(RGB) || size(RGB, 2) ~= 3, continue; end
	if isrow(RGB), RGB = repmat(RGB, numel(Bar.XEndPoints), 1); end
	if size(RGB, 1) ~= numel(Bar.XEndPoints), continue; end
	Rows = Offset + (1:size(RGB, 1));
	Centers(Rows) = Bar.XEndPoints(:);
	Colors(Rows, :) = RGB / TransferLearning.BarColorDivide;
	Offset = Offset + numel(Rows);
end
if Offset == 0, return; end
Centers = Centers(1:Offset);
Colors = Colors(1:Offset, :);
for Mark = Markers(:).'
	if isgraphics(Mark, 'patch')
		if isempty(Mark.Vertices), continue; end
		Positions = Mark.Vertices(:, 1);
		Valid = isfinite(Positions) & isfinite(Mark.Vertices(:, 2));
	else
		Positions = Mark.XData(:);
		Valid = isfinite(Positions) & isfinite(Mark.YData(:));
	end
	if ~any(Valid), continue; end
	[~, Group] = min(abs(Positions - Centers.'), [], 2);
	PointColors = Colors(Group, :);
	if isgraphics(Mark, 'scatter')
		set(Mark, CData=PointColors, MarkerEdgeColor='flat', MarkerFaceColor='flat');
		continue;
	end
	if ~iShouldPreserveLineWidth(Mark)
		Mark.LineWidth = PairLineWidth;
	end
	if isgraphics(Mark, 'line')
		MarkerColor = mean(Colors(unique(Group(Valid)), :), 1);
		set(Mark, Color=TransferLearning.ColorPairLine, MarkerEdgeColor=MarkerColor, MarkerFaceColor=MarkerColor);
	else
		set(Mark, FaceColor='none', EdgeColor=TransferLearning.ColorPairLine, FaceVertexCData=PointColors, MarkerEdgeColor='flat', MarkerFaceColor='flat', MarkerSize=MarkerSize);
	end
end
end

function iSetBarBaseLineWidths(Fig, Scale)
barHandles = findall(Fig, 'Type', 'Bar');
for barIndex = 1:numel(barHandles)
	barHandle = barHandles(barIndex);
	if isprop(barHandle, 'BaseLine') && isgraphics(barHandle.BaseLine) && ~iShouldPreserveLineWidth(barHandle.BaseLine)
		barHandle.BaseLine.LineWidth = 0.5 * Scale;
	end
end
end

function iStyleSupplementalLines(Fig)
handles = findall(Fig, 'Tag', 'TransferLearningSupplementalLine');
for iH = 1:numel(handles)
	h = handles(iH);
	if isprop(h, 'LineWidth') && ~iShouldPreserveLineWidth(h)
		h.LineWidth = h.LineWidth / 2;
	end
	if isprop(h, 'Color')
		h.Color = (h.Color + [1, 1, 1]) / 2;
	end
end
end