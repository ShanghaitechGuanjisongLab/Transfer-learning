% 英文图2D：Learned声水cue前后解码器的base/cued细胞绝对系数分布及逐鼠均值插图。
% 使用名义cue前后各1 s的LASSO缓存，训练窗两端各扩展250 ms；负系数支持base判别，正系数支持cued判别。
% 零系数不归入任一组，但保留在全部解码细胞的比例分母中；两组逐鼠均值采用配对 t 检验。

ThisDir = fileparts(mfilename('fullpath'));
if ~exist('UniExp.DataSet', 'class')
	PrjFile = fullfile(ThisDir, '..', 'Transferlearning.prj');
	if exist(PrjFile, 'file')
		matlab.project.loadProject(PrjFile);
	end
end

CueData = TransferLearning.LoadLearnedCueDecoderWeights();
Models = CueData.Cohorts{1};
WBase = [];
WCued = [];
PerMouseBase = nan(numel(Models), 1);
PerMouseCued = nan(numel(Models), 1);
Mice = strings(numel(Models), 1);
TotalCells = 0;
NZero = 0;
for MouseIndex = 1:numel(Models)
	Model = Models{MouseIndex};
	Weights = Model.Weights;
	BaseWeights = abs(Weights(Weights < 0));
	CuedWeights = Weights(Weights > 0);
	WBase = [WBase; BaseWeights];
	WCued = [WCued; CuedWeights];
	Mice(MouseIndex) = Model.Mouse;
	TotalCells = TotalCells + Model.NCells;
	NZero = NZero + Model.NZero;
	if ~isempty(BaseWeights)
		PerMouseBase(MouseIndex) = mean(BaseWeights);
	end
	if ~isempty(CuedWeights)
		PerMouseCued(MouseIndex) = mean(CuedWeights);
	end
end
assert(numel(WBase) + numel(WCued) + NZero == TotalCells);
PairedMice = isfinite(PerMouseBase) & isfinite(PerMouseCued);
PerMouseBase = PerMouseBase(PairedMice);
PerMouseCued = PerMouseCued(PairedMice);
PairedNames = Mice(PairedMice);
ColorBase = TransferLearning.ColorMiss / 255;
ColorCued = TransferLearning.ColorHit / 255;

%% 主图
Fig = figure('Color', 'w', 'Name', ['英文图', erase(TransferLearning.FigureId(mfilename), 'Fig'), '：base/cued绝对cue权重分布']);
Fig.Units = 'centimeters';
Fig.Position(3:4) = [9, 8];
Fig.PaperUnits = 'centimeters';
Fig.PaperSize = [9, 8];
Fig.PaperPositionMode = 'auto';
hold('on');
AxMain = gca;
Edges = linspace(0, max([WBase; WCued]), 41);
BinCenters = (Edges(1:end - 1) + Edges(2:end)) / 2;
CountsBase = histcounts(WBase, Edges);
CountsCued = histcounts(WCued, Edges);
assert(sum(CountsBase) == numel(WBase) && sum(CountsCued) == numel(WCued));
plot(AxMain, BinCenters, CountsBase / TotalCells, '-', 'Color', ColorBase, 'DisplayName', 'base');
plot(AxMain, BinCenters, CountsCued / TotalCells, '-', 'Color', ColorCued, 'DisplayName', 'cued');
xlabel(AxMain, '|cue decoder weight|');
ylabel(AxMain, 'Proportion of all decoder cells');
box(AxMain, 'off');
AxMain.Color = 'none';
legend(AxMain, 'Location', 'northeast', 'Box', 'off');
if isprop(AxMain, 'Toolbar') && ~isempty(AxMain.Toolbar)
	AxMain.Toolbar.Visible = 'off';
end
SvgPath = TransferLearning.ExportStandardFigure(Fig, 2, ['English_', TransferLearning.FigureId(mfilename), '_WeightDistribution.svg']);
fprintf([TransferLearning.FigureId(mfilename), '细胞：总计%d，base %d，cued %d，未加权零系数%d。\n'], TotalCells, numel(WBase), numel(WCued), NZero);

%% 插图
FigInset = figure;
FigInset.Units = 'centimeters';
FigInset.Position(3:4) = [4, 4];
AxInset = gca;
PairedValues = table(PerMouseBase, PerMouseCued, VariableNames={'    base', '    cued'});
CompareGroups = table([1 2], VariableNames={'GroupPair'});
ObjectIndependence = table(true, RowNames={'ErrorBars'}, VariableNames={'Compare'});
ShowScatter = true;
[Bars, ErrorBars, CapsizeRetune, Optional] = UniExp.BarScatterCompare2(PairedValues, AxInset, ShowScatter, UniExp.Flags.LineType_Patch, CompareGroups=CompareGroups, ObjectIndependence=ObjectIndependence, LowerthanThreshold=0.001);
set(Optional.ScatterLines, Marker='.');
Comparisons = Optional.CompareGroups;
PPaired = Comparisons.PValue;
fprintf([TransferLearning.FigureId(mfilename), '逐鼠绝对cue系数：base %.6f ± %.6f，cued %.6f ± %.6f，n=%d，配对t检验p=%.9g。\n'], mean(PerMouseBase), std(PerMouseBase) / sqrt(numel(PerMouseBase)), mean(PerMouseCued), std(PerMouseCued) / sqrt(numel(PerMouseCued)), numel(PerMouseBase), PPaired);
ylabel(AxInset, 'Mean |w|');
BarColors = [ColorBase; ColorCued];
for GroupIndex = 1:size(BarColors, 1)
	set(Optional.ScatterLines(GroupIndex), MarkerEdgeColor=BarColors(GroupIndex, :) / TransferLearning.BarColorDivide);
end
if isscalar(Bars)
	Bars.FaceColor = 'flat';
	Bars.CData = BarColors;
else
	Bars(1).FaceColor = ColorBase;
	Bars(2).FaceColor = ColorCued;
end
set(Bars, EdgeColor='none', FaceAlpha=1, BarWidth=0.5);
for ErrorIndex = 1:numel(ErrorBars)
	ErrorBars(ErrorIndex).Color = BarColors(ErrorIndex, :);
end
box(AxInset, 'off');
AxInset.Color = 'none';
legend(AxInset, 'off');
FigInset.Color = 'none';
TransferLearning.ApplyStandardExportStyle(FigInset, 2);
drawnow;
MATLAB.Graphics.PLineRetune(Comparisons.PLine, Comparisons.PText);
CapsizeRetune();
SvgInset = TransferLearning.StandardFigureSvgPath(['English_', TransferLearning.FigureId(mfilename), '_PerMouseMeanWeight_Inset.svg']);
exportgraphics(FigInset, SvgInset, ContentType='vector', BackgroundColor='none');