ThisDir = fileparts(mfilename('fullpath'));
if ~exist('TransferLearning', 'class')
	matlab.project.loadProject(fullfile(ThisDir, '..', 'Transferlearning.prj'));
end
Result = TransferLearning.ComputeDivergenceWithoutLearnedActive(RandomDraws=10000);
Layers = ["MOp2/3", "MOp5"];
FullColor = TransferLearning.ColorLearned / 255;
ActiveColor = [0.68 0.28 0.08];
RandomColor = [0.55 0.55 0.55];

Figure = figure(Color='w', Name='Matched random cell removal', Units='centimeters');
Figure.Position(3:4) = [10 8];
Layout = tiledlayout(Figure, 2, numel(Layers), TileSpacing='loose', Padding='compact');
PairAxes = gobjects(size(Layers));
NullAxes = gobjects(size(Layers));
ControlStats = table();
for LayerIndex = 1:numel(Layers)
	Layer = Layers(LayerIndex);
	Valid = Result.Rows.Layer == Layer & isfinite(Result.Rows.DivFull) & ...
		isfinite(Result.Rows.DivRemoved) & isfinite(Result.Rows.DivActive);
	LayerRows = Result.Rows(Valid, :);
	Full = LayerRows.DivFull;
	Random = Result.RandomDivergence(Valid, :);
	Random = Random(:, all(isfinite(Random), 1));
	assert(~isempty(Random), 'No valid random removal draws for %s.', Layer);
	MeanRandom = mean(Random, 2);
	PairP = signrank(Full, MeanRandom);
	ObservedDelta = mean(LayerRows.DivRemoved - Full);
	NullDelta = mean(Random - Full, 1);
	NullInterval = prctile(NullDelta, [2.5 97.5]);
	ObservedP = (1 + nnz(NullDelta >= ObservedDelta)) / (numel(NullDelta) + 1);
	NewStat = table(Layer, height(LayerRows), sum(LayerRows.NAll), sum(LayerRows.NActive), numel(NullDelta), ...
		ObservedDelta, mean(NullDelta), NullInterval(1), NullInterval(2), PairP, ObservedP, ...
		VariableNames=["Layer", "NMouse", "NCells", "NExcluded", "NDraws", "ObservedDelta", ...
		"RandomDeltaMean", "RandomDeltaP025", "RandomDeltaP975", "PFullVsRandomSignrank", "PObservedVsRandom"]);
	ControlStats = [ControlStats; NewStat]; %#ok<AGROW>

	PairAx = nexttile(Layout, LayerIndex);
	PairAxes(LayerIndex) = PairAx;
	hold(PairAx, 'on');
	PairLines = plot(PairAx, [Full, MeanRandom]', '-', LineWidth=1, Color=[0 0 0]);
	for PairLine = PairLines(:)'
		setappdata(PairLine, 'TransferLearningPreserveLineWidth', true);
	end
	FullX = ones(size(Full));
	RandomX = 2 * FullX;
	scatter(PairAx, FullX, Full, 15, FullColor, 'filled', MarkerEdgeColor=FullColor, LineWidth=0.2);
	scatter(PairAx, RandomX, MeanRandom, 15, RandomColor, 'filled', MarkerEdgeColor=RandomColor, LineWidth=0.2);
	PairAx.XTick = [1 2];
	PairAx.XTickLabel = ["Full", "Random"];
	title(PairAx, Layer);
	box(PairAx, 'off');
	PSource = scatter(PairAx, [FullX; RandomX], [Full; MeanRandom], 1, 'k', 'filled', Visible='off');
	Descriptors = table(PSource, 0, 0, TransferLearning.Style.iFormatPText(PairP), 0, ...
		VariableNames={'ObjectA','IndexA','IndexB','Text','ExtraOffset'});
	[PLines, PTexts] = MATLAB.Graphics.PLine(Descriptors);
	set(PLines, 'LineWidth', 1, 'Tag', 'PLine');
	set(PTexts, 'Tag', 'PText');
	delete(PSource);

	NullAx = nexttile(Layout, numel(Layers) + LayerIndex);
	NullAxes(LayerIndex) = NullAx;
	RandomHistogram = histogram(NullAx, NullDelta, 25, FaceColor=RandomColor, FaceAlpha=1, EdgeColor='none');
	ObservedLine = xline(NullAx, ObservedDelta, '-', Color=ActiveColor, LineWidth=1.5);
	box(NullAx, 'off');
	if LayerIndex == 1
		ylabel(PairAx, 'Divergence');
		ylabel(NullAx, 'Draws');
	else
		PairAx.YAxis.Visible = false;
		NullAx.YAxis.Visible = false;
	end
end
Legend = legend(NullAxes(end), [RandomHistogram, ObservedLine], ["Random", "Learned-active"], ...
	Box='off', Orientation='horizontal');
Legend.Layout.Tile = 'south';
xlabel(Layout, 'Mean change in divergence');

TransferLearning.ApplyStandardExportStyle(Figure, 2);
MATLAB.Graphics.UnifyAxesLims(PairAxes, @xlim, @ylim);
MATLAB.Graphics.UnifyAxesLims(NullAxes, @xlim, @ylim);
for PairAx = PairAxes
	MATLAB.Graphics.PLineRetune(findall(PairAx, 'Tag', 'PLine'), findall(PairAx, 'Tag', 'PText'));
end
SvgPath = TransferLearning.StandardFigureSvgPath('English_Fig3G_DivergenceRandomRemovalControl.svg');
print(Figure, SvgPath, '-dsvg');
disp(ControlStats);
fprintf('SVG %s\n', SvgPath);