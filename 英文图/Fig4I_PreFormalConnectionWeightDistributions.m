ThisDir = fileparts(mfilename('fullpath'));
if ~exist('TransferLearning', 'class')
	matlab.project.loadProject(fullfile(ThisDir, '..', 'Transferlearning.prj'));
end
ModelData = TransferLearning.LoadRnnFigureData();
%% 
Figure = TransferLearning.PlotPreFormalConnectionWeightDistributions(ModelData.PreFormalWeightValues);
Figure.Name = 'English Fig4I pre-formal connection weight distributions';
SvgPath = TransferLearning.ExportStandardFigure(Figure, 2, 'English_Fig4I_PreFormalConnectionWeightDistributions.svg', HatchModelBars=true);
fprintf('已导出：%s\n', SvgPath);