% 英文图4H：RNN模拟Naive/Transfer学习曲线，沿用固定种子的模型表现、拟合与统计。
ThisDir = fileparts(mfilename('fullpath'));
if ~exist('TransferLearning', 'class')
	matlab.project.loadProject(fullfile(ThisDir, '..', 'Transferlearning.prj'));
end
ModelData = TransferLearning.LoadRnnFigureData();
Colors = [TransferLearning.ColorNaiveLight; TransferLearning.Color12h] / 255;
%% 
[Figure, Stats] = TransferLearning.PlotRnnLearningCurve(ModelData.Performance.Naive, ModelData.Performance.Transfer, ModelData.Sigmoid.Fig54C, ["Naive", "Transfer"], Colors);
Figure.Name = ['English ', TransferLearning.FigureId(mfilename), ' model Naive Transfer learning'];
CanvasSizeMm = [70, 70];
Figure.Position(3:4) = CanvasSizeMm / 10;
TransferLearning.ApplyStandardExportStyle(Figure, 2);
set(findall(Figure, 'Type', 'errorbar'), 'MarkerSize', 4.5);
SvgPath = TransferLearning.Style.PrintSizedSvg(Figure, ['English_', TransferLearning.FigureId(mfilename), '_ModelNaiveTransferLearningCurve.svg'], CanvasSizeMm);