% 英文图4J：RNN模拟Naive/Transfer学习曲线，沿用固定种子的模型表现、拟合与统计。
ThisDir = fileparts(mfilename('fullpath'));
if ~exist('TransferLearning', 'class')
	matlab.project.loadProject(fullfile(ThisDir, '..', 'Transferlearning.prj'));
end
ModelData = TransferLearning.LoadRnnFigureData();
Colors = [TransferLearning.ColorNaiveLight; TransferLearning.Color12h] / 255;
%%
[Figure, Stats] = TransferLearning.PlotRnnLearningCurve(ModelData.Performance.Naive, ModelData.Performance.Transfer, ModelData.Sigmoid.Fig54C, ["Naive", "Transfer"], Colors);
Figure.Name = 'English Fig4J model Naive Transfer learning';
SvgPath = TransferLearning.ExportStandardFigure(Figure, 2, 'English_Fig4J_ModelNaiveTransferLearningCurve.svg');