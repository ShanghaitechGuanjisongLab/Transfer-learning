ThisDir = fileparts(mfilename('fullpath'));
if ~exist('TransferLearning', 'class')
	matlab.project.loadProject(fullfile(ThisDir, '..', 'Transferlearning.prj'));
end
ModelData = TransferLearning.LoadRnnFigureData();
%%
Figure = TransferLearning.PlotPreFormalConnectionWeightDistributions(ModelData.PreFormalWeightValues, CompactLayout=true);
Figure.Name = ['English ', TransferLearning.FigureId(mfilename), ' pre-formal connection weight distributions'];
CanvasSizeMm = [40, 35];
Figure.Position(3:4) = CanvasSizeMm / 10;
TransferLearning.ApplyStandardExportStyle(Figure, 1);
Legend = findall(Figure, Type='legend');
Legend.IconColumnWidth = 8;
SvgPath = TransferLearning.Style.PrintSizedSvg(Figure, ['English_', TransferLearning.FigureId(mfilename), '_PreFormalConnectionWeightDistributions.svg'], CanvasSizeMm);
fprintf('已导出：%s\n', SvgPath);