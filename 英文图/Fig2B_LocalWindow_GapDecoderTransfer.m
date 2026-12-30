% 英文图2B：1×3的cue前后1.5 s局部均值解码曲线，按训练情境区分颜色。
% 三列依次测试Learned声水、12 h光水和7 d光水；第一列合并两队列，所有情境使用共同细胞。
% Learned声水训练在第一列使用trial-aware五折OOF自测，标准化仅用各折训练样本；外部测试trial与训练不重叠。
% 左图短竖线比较两种训练在 +1 s 的读出；线尾星号和 n.s. 按 +1 s 读出与打乱范围的关系标注。

%% 计算
thisDir = fileparts(mfilename('fullpath'));
if ~exist('UniExp.DataSet','class')
	prjFile = fullfile(thisDir,'..','Transferlearning.prj');
	if exist(prjFile,'file')
		matlab.project.loadProject(prjFile);
	end
end
rng(42,'twister');
Fig2B_LocalWindowPlotData = TransferLearning.ComputeLocalWindowGapDecoderMatrix();
assignin('base', 'Fig2B_LocalWindowPlotData', Fig2B_LocalWindowPlotData);

%% 作图
if ~exist('Fig2B_LocalWindowPlotData', 'var') || ~isfield(Fig2B_LocalWindowPlotData, 'PlotDataVersion') || Fig2B_LocalWindowPlotData.PlotDataVersion ~= 6
	PlotDataPath = TransferLearning.CachePath('Fig3B_LocalWindow_GapDecoderTransfer_Window1500ms_PlotData_Results.mat');
	assert(isfile(PlotDataPath), [TransferLearning.FigureId(mfilename), 'Matrix:MissingPlotData'], '没有预计算绘图数据，请先运行计算节。');
	SavedPlotData = load(PlotDataPath, 'PlotData');
	Fig2B_LocalWindowPlotData = SavedPlotData.PlotData;
end
assert(Fig2B_LocalWindowPlotData.PlotDataVersion == 6 && Fig2B_LocalWindowPlotData.PreDuration == 1.5 && Fig2B_LocalWindowPlotData.StarTime == 1, [TransferLearning.FigureId(mfilename), 'Matrix:WindowMismatch'], '需要cue前后1.5 s的读出、训练标签shuffle 95%范围和前后1 s的置换统计，请重新运行计算节。');
Fig2B_LocalWindowDecoderStats = TransferLearning.PlotLocalWindowGapDecoderMatrix(Fig2B_LocalWindowPlotData, "English_" + TransferLearning.FigureId(mfilename) + "_LocalWindow_GapDecoderTransfer.svg");
assignin('base', 'Fig2B_LocalWindowDecoderStats', Fig2B_LocalWindowDecoderStats);

