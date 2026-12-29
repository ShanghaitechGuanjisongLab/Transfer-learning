function fig = PlotPreFormalConnectionWeightDistributions(WeightValues, options)
arguments
	WeightValues (1, 1) struct
	options.CompactLayout (1, 1) logical = false
end

classNames = ["EE", "EI", "IE", "II"];
classTitles = ["E→E", "E→I", "I→E", "I→I"];
legendLabels = {'Naive', 'CueA learned'};
naiveColor = TransferLearning.ColorNaiveAudio / 255;
afterPretrainColor = TransferLearning.ColorLearned / 255;
binEdges = iSharedBinEdges(WeightValues, classNames);

fig = figure('Color', 'w', 'Name', 'Fig54A pre-formal connection weight distributions');
fig.Units = 'centimeters';
fig.Position(3:4) = [8, 8];

if options.CompactLayout
	frameRows = 80;
	frame = tiledlayout(fig, frameRows, 1, 'TileSpacing', 'none', 'Padding', 'tight');
	gridSize = [100, 37];
	layout = tiledlayout(frame, gridSize(1), gridSize(2), 'TileSpacing', 'none', 'Padding', 'tight');
	layout.Layout.Tile = 1;
	layout.Layout.TileSpan = [70, 1];
	panelRows = [13, 13, 59, 59];
	panelColumns = [1, 21, 1, 21];
	panelTiles = (panelRows - 1) * gridSize(2) + panelColumns;
	panelSpan = [35, 16];
else
	layout = tiledlayout(fig, 2, 2, 'TileSpacing', 'tight', 'Padding', 'tight');
	panelTiles = 1:4;
	panelSpan = [1, 1];
end
axesGrid = gobjects(2, 2);
legendHandles = gobjects(2, 1);

for classIndex = 1:numel(classNames)
	rowIndex = ceil(classIndex / 2);
	columnIndex = mod(classIndex - 1, 2) + 1;
	ax = nexttile(layout, panelTiles(classIndex), panelSpan);
	axesGrid(rowIndex, columnIndex) = ax;
	hold(ax, 'on');
	className = classNames(classIndex);
	naiveValues = WeightValues.Naive.(className);
	afterPretrainValues = WeightValues.AfterPretrain.(className);
	hNaive = histogram(ax, naiveValues, binEdges, 'Normalization', 'probability', ...
		'DisplayStyle', 'bar', 'FaceColor', naiveColor, 'FaceAlpha', 0.48, ...
		'EdgeColor', 'none');
	hAfterPretrain = histogram(ax, afterPretrainValues, binEdges, 'Normalization', 'probability', ...
		'DisplayStyle', 'bar', 'FaceColor', afterPretrainColor, 'FaceAlpha', 0.48, ...
		'EdgeColor', 'none');
	ax.YScale = 'log';
	if classIndex == 1
		legendHandles = [hNaive; hAfterPretrain];
	end
	panelTitle = title(ax, classTitles(classIndex), 'FontWeight', 'normal');
	if options.CompactLayout && rowIndex == 1
		panelTitle.Units = 'normalized';
		panelTitle.Position = [0.5, 1, 0];
		panelTitle.VerticalAlignment = 'top';
	end
	box(ax, 'off');
	grid(ax, 'off');
end

MATLAB.Graphics.UnifyAxesLims(axesGrid(:), @xlim, @ylim);

for columnIndex = 1:2
	axesGrid(1, columnIndex).XAxis.Visible = 'off';
end
for rowIndex = 1:2
	axesGrid(rowIndex, 2).YAxis.Visible = 'off';
end

xlabel(layout, 'Connection weight');
ylabel(layout, 'Probability');
legendObject = legend(axesGrid(1, 1), legendHandles, legendLabels, ...
	'Orientation', 'horizontal', 'Box', 'off');
if options.CompactLayout
	legendObject.Layout.Tile = 1;
	legendObject.Layout.TileSpan = [8, gridSize(2)];
else
	legendObject.Layout.Tile = 'north';
end
end

function binEdges = iSharedBinEdges(WeightValues, classNames)
valueCells = cell(2 * numel(classNames), 1);
for classIndex = 1:numel(classNames)
	className = classNames(classIndex);
	valueCells{2 * classIndex - 1} = WeightValues.Naive.(className)(:);
	valueCells{2 * classIndex} = WeightValues.AfterPretrain.(className)(:);
end
allValues = vertcat(valueCells{:});
[~, binEdges] = histcounts(allValues);
end
