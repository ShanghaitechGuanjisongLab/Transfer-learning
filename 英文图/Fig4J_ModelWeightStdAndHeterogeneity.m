% 英文图4J：RNN模拟两tile连接权重方差与异质性bar图。
ThisDir = fileparts(mfilename('fullpath'));
if ~exist('TransferLearning', 'class')
	matlab.project.loadProject(fullfile(ThisDir, '..', 'Transferlearning.prj'));
end
ModelData = TransferLearning.LoadRnnFigureData();
%%
[Figure, SummaryTable] = TransferLearning.PlotPreFormalConnectionWeightStdBars(ModelData.PreFormalWeightValues);
Figure.Name = ['English ', TransferLearning.FigureId(mfilename), ' weight SD and response heterogeneity'];
CanvasSizeMm = [100, 70];
Figure.Position(3:4) = CanvasSizeMm / 10;
TransferLearning.ApplyStandardExportStyle(Figure, 2);
set(findall(Figure, Tag='PText'), VerticalAlignment='middle');
set(findall(Figure, Type='errorbar'), LineWidth=1, CapSize=3);
drawnow;
TransferLearning.Style.AddModelBarHatching(Figure);
SvgPath = TransferLearning.Style.PrintSizedSvg(Figure, ['English_', TransferLearning.FigureId(mfilename), '_ModelWeightStdAndHeterogeneity.svg'], CanvasSizeMm);