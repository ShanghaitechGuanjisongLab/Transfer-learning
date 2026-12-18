% 英文图4I：RNN模拟两tile连接权重方差与异质性bar图。
ThisDir = fileparts(mfilename('fullpath'));
if ~exist('TransferLearning', 'class')
	matlab.project.loadProject(fullfile(ThisDir, '..', 'Transferlearning.prj'));
end
ModelData = TransferLearning.LoadRnnFigureData();
[Figure, SummaryTable] = TransferLearning.PlotPreFormalConnectionWeightStdBars(ModelData.PreFormalWeightValues);
Figure.Name = 'English Fig4I weight SD and response heterogeneity';
SvgPath = TransferLearning.ExportStandardFigure(Figure, 2, 'English_Fig4I_ModelWeightStdAndHeterogeneity.svg', HatchModelBars=true);
Fig4I_ModelStats = struct('Summary', SummaryTable, 'Weights', ModelData.PreFormalWeightValues, 'Figure', Figure, 'SvgPath', SvgPath);
assignin('base', 'Fig4I_ModelStats', Fig4I_ModelStats);
fprintf('已导出：%s\n', SvgPath);