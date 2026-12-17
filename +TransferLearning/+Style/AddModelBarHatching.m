function AddModelBarHatching(Fig)
% Draw vector hatching within the visible bounds of model bars and histograms.
arguments
	Fig (1,1) matlab.ui.Figure
end

delete(findall(Fig, 'Type', 'line', 'Tag', 'ModelBarHatch'));
drawnow;
Charts = findall(Fig, '-regexp', 'Type', '^(bar|histogram)$');
HatchWidth = 0.75;
ModelCharts = gobjects(0, 1);
for Chart = Charts(:).'
	Ax = ancestor(Chart, 'axes');
	if strcmp(Chart.FaceColor, 'none') || strcmp(Chart.Visible, 'off')
		continue;
	end
	if strcmp(Chart.Type, 'bar')
		Vertices = double(Chart.Face.VertexData);
		Horizontal = reshape(Vertices(1, :), 4, []);
		Vertical = reshape(Vertices(2, :), 4, []);
		Bounds = [min(Horizontal).', max(Horizontal).', min(Vertical).', max(Vertical).'];
	else
		if ~strcmp(Chart.DisplayStyle, 'bar')
			continue;
		end
		Edges = Chart.BinEdges(:);
		Baseline = max(0, Ax.YLim(1));
		Bounds = [Edges(1:end-1), Edges(2:end), repmat(Baseline, numel(Edges)-1, 1), Chart.Values(:)];
	end
	ModelCharts(end + 1, 1) = Chart;
	Colors = iHatchColors(Chart, Ax, Fig, size(Bounds, 1));
	[UniqueColors, ~, ColorIndex] = unique(Colors, 'rows', 'stable');
	for ColorSlot = 1:size(UniqueColors, 1)
		[X, Y] = iDiagonalSegments(Ax, Bounds(ColorIndex == ColorSlot, :));
		if ~isempty(X)
			iAddHatch(Ax, Chart, X, Y, UniqueColors(ColorSlot, :), HatchWidth);
		end
	end
end
set(findall(Fig, 'Type', 'line', 'Tag', 'ModelBarHatch'), 'HandleVisibility', 'off');
iAddLegendHatches(Fig, ModelCharts, HatchWidth);
end

function Colors = iHatchColors(Chart, Ax, Fig, BarCount)
Colors = Chart.FaceColor;
if strcmp(Colors, 'flat')
	Colors = Chart.CData;
	if ~isequal(size(Colors), [BarCount, 3])
		VertexColors = double(Chart.Face.ColorData(1:3, :).') / 255;
		Colors = VertexColors(1:4:end, :);
	end
elseif strcmp(Colors, 'auto')
	ColorOrder = Ax.ColorOrder;
	Colors = ColorOrder(mod(Chart.SeriesIndex - 1, size(ColorOrder, 1)) + 1, :);
end
if size(Colors, 1) == 1
	Colors = repmat(Colors, BarCount, 1);
end
Colors = iShadeFill(Colors, Chart.FaceAlpha, Ax.Color, Fig);
end

function Colors = iShadeFill(Colors, Alpha, Background, Fig)
if ~isnumeric(Background)
	Background = Fig.Color;
end
if ~isnumeric(Background)
	Background = [1 1 1];
end
Colors = 0.85 * (Alpha * Colors + (1 - Alpha) * Background);
end

function iAddHatch(Ax, Chart, X, Y, Color, HatchWidth)
Hatch = line(Ax, X, Y, Color=Color, LineWidth=HatchWidth, ...
	Tag='ModelBarHatch', PickableParts='none', HitTest='off');
Hatch.Annotation.LegendInformation.IconDisplayStyle = 'off';
setappdata(Hatch, 'TransferLearningPreserveLineWidth', true);
Children = Ax.Children;
Children(Children == Hatch) = [];
Index = find(Children == Chart, 1);
if ~isempty(Index)
	Ax.Children = [Children(1:Index-1); Hatch; Children(Index:end)];
end
end

function iAddLegendHatches(Fig, ModelCharts, HatchWidth)
drawnow;
for Legend = findall(Fig, 'Type', 'legend', 'Visible', 'on').'
	PreviousListener = getappdata(Legend, 'TransferLearningModelLegendListener');
	if ~isempty(PreviousListener) && isvalid(PreviousListener)
		delete(PreviousListener);
	end
	Previous = getappdata(Legend, 'TransferLearningModelLegendHatches');
	if ~isempty(Previous)
		delete(Previous(isvalid(Previous)));
	end
	Listener = addlistener(Legend, 'MarkedClean', ...
		@(Source, ~) iRefreshLegendHatches(Source, Fig, ModelCharts, HatchWidth));
	setappdata(Legend, 'TransferLearningModelLegendListener', Listener);
	iRefreshLegendHatches(Legend, Fig, ModelCharts, HatchWidth);
end
end

function iRefreshLegendHatches(Legend, Fig, ModelCharts, HatchWidth)
Strokes = getappdata(Legend, 'TransferLearningModelLegendHatches');
if isempty(Strokes)
	Strokes = matlab.graphics.primitive.world.LineStrip.empty;
else
	Strokes = Strokes(isvalid(Strokes));
end
for Entry = Legend.EntryContainer.NodeChildren(:).'
	if ~any(arrayfun(@(Chart) isequal(Chart, Entry.Object), ModelCharts))
		continue;
	end
	IconGroup = Entry.Icon.Transform.Children;
	if ~isscalar(IconGroup) || any(arrayfun(@(Stroke) isequal(Stroke.Parent, IconGroup), Strokes))
		continue;
	end
	Parts = IconGroup.NodeChildren;
	Faces = Parts(arrayfun(@(Part) isa(Part, 'matlab.graphics.primitive.world.Quadrilateral'), Parts));
	if isempty(Faces)
		continue;
	end
	Face = Faces(1);
	Vertices = double(Face.VertexData);
	Origin = min(Vertices(1:2, :), [], 2);
	Size = max(Vertices(1:2, :), [], 2) - Origin;
	Points = Origin + Size .* [0.12 0.32 0.40 0.60 0.68 0.88; 0.18 0.82 0.18 0.82 0.18 0.82];
	Rgba = double(Face.ColorData(:, 1)).' / 255;
	Color = iShadeFill(Rgba(1:3), Rgba(4), Legend.Color, Fig);
	Stroke = matlab.graphics.primitive.world.LineStrip;
	Stroke.VertexData = single([Points; repmat(Vertices(3, 1), 1, size(Points, 2))]);
	Stroke.StripData = uint32(1:2:(size(Points, 2) + 1));
	Stroke.ColorType = 'truecoloralpha';
	Stroke.ColorBinding = 'object';
	Stroke.ColorData = uint8(round(255 * [Color 1].'));
	Stroke.LineWidth = HatchWidth;
	addNode(IconGroup, Stroke);
	Strokes(end + 1) = Stroke;
end
setappdata(Legend, 'TransferLearningModelLegendHatches', Strokes);
end

function [X, Y] = iDiagonalSegments(Ax, Bounds)
XLimits = Ax.XLim;
YLimits = Ax.YLim;
Bounds(:, 1) = max(Bounds(:, 1), XLimits(1));
Bounds(:, 2) = min(Bounds(:, 2), XLimits(2));
Bounds(:, 3) = max(Bounds(:, 3), YLimits(1));
Bounds(:, 4) = min(Bounds(:, 4), YLimits(2));
Bounds = Bounds(all(isfinite(Bounds), 2) & Bounds(:, 1) < Bounds(:, 2) & Bounds(:, 3) < Bounds(:, 4), :);
if strcmp(Ax.XScale, 'log')
	XLimits = log10(XLimits);
	Bounds(:, 1:2) = log10(Bounds(:, 1:2));
end
if strcmp(Ax.YScale, 'log')
	YLimits = log10(YLimits);
	Bounds(:, 3:4) = log10(Bounds(:, 3:4));
end

AxesPixels = getpixelposition(Ax);
ScaleX = AxesPixels(3) / diff(XLimits);
ScaleY = AxesPixels(4) / diff(YLimits);
Spacing = 12 * sqrt(2);
SegmentsX = cell(size(Bounds, 1), 1);
SegmentsY = cell(size(Bounds, 1), 1);
for Index = 1:size(Bounds, 1)
	Width = (Bounds(Index, 2) - Bounds(Index, 1)) * ScaleX;
	Height = (Bounds(Index, 4) - Bounds(Index, 3)) * ScaleY;
	HalfCount = floor((Width + Height) / (2 * Spacing));
	Offsets = (Height - Width) / 2 + (-HalfCount:HalfCount) * Spacing;
	StartX = max(0, -Offsets);
	EndX = min(Width, Height - Offsets);
	Keep = EndX > StartX;
	XEndpoints = [StartX(Keep); EndX(Keep)];
	YEndpoints = XEndpoints + Offsets(Keep);
	SegmentsX{Index} = [XEndpoints / ScaleX + Bounds(Index, 1); nan(1, nnz(Keep))];
	SegmentsY{Index} = [YEndpoints / ScaleY + Bounds(Index, 3); nan(1, nnz(Keep))];
end
X = horzcat(SegmentsX{:});
Y = horzcat(SegmentsY{:});
X = X(:).';
Y = Y(:).';
if strcmp(Ax.XScale, 'log')
	X = 10.^X;
end
if strcmp(Ax.YScale, 'log')
	Y = 10.^Y;
end
end