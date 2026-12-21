% 英文图4H：RNN模拟两tile连接权重方差与异质性bar图。
ThisDir = fileparts(mfilename('fullpath'));
if ~exist('TransferLearning', 'class')
	matlab.project.loadProject(fullfile(ThisDir, '..', 'Transferlearning.prj'));
end
ModelData = TransferLearning.LoadRnnFigureData();
%% 
[Figure, SummaryTable] = TransferLearning.PlotPreFormalConnectionWeightStdBars(ModelData.PreFormalWeightValues);
Figure.Name = 'English Fig4H weight SD and response heterogeneity';
SvgPath = TransferLearning.ExportStandardFigure(Figure, 2, 'English_Fig4H_ModelWeightStdAndHeterogeneity.svg', HatchModelBars=true);