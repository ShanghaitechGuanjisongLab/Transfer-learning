% 英文图4D：Transfer响应异质性与真正逐trial顺序Sigmoid学习斜率的相关性。
% 斜率为无惩罚、无平滑的二项logit MLE；自变量为累计trial序号/每block trial数。
% 排除LightWater/AudioWater混合鼠和完全阶跃鼠；异质性仍按MOp2/3与MOp5分层。

if ~exist('TransferLearning', 'class') || ~exist('UniExp.DataSet', 'class')
	thisFile = mfilename('fullpath');
	thisDir = fileparts(thisFile);
	prjFile = fullfile(thisDir, 'Transferlearning.prj');
	if ~exist(prjFile, 'file')
		prjFile = fullfile(thisDir, '..', 'Transferlearning.prj');
	end
	if exist(prjFile, 'file')
		matlab.project.loadProject(prjFile);
	end
end

ALB = TransferLearning.AudioLightBaseline();
Imaging = TransferLearning.ImagingData(ALB);

trialSessions = TransferLearning.DelayComparison.CohortBlocks("UndelayedRecordingTransfer");
trialTable = ALB.TableQuery(["Mouse","DateTime","BlockUID","TrialUID","TrialIndex","Stimulus","Behavior"],Stimulus=["LightWater","AudioWater"]);
trialTable = trialTable(ismember(trialTable.DateTime,trialSessions.DateTime),:);
trialTable.Group = repmat("Transfer",height(trialTable),1);
trialTable.Source = repmat("AudioLightBaseline",height(trialTable),1);
[sigmoidFitTable,~,excludedMice] = TransferLearning.Metrics.ContinuousTrialSlopePerMouse(trialTable);
if ~isempty(excludedMice)
	disp(excludedMice);
end
assignin('base','Fig4D_ContinuousTrialSlopes',sigmoidFitTable);

layers = ["MOp2/3"; "MOp5"];
layerLabels = ["L2/3"; "L5"];
colorT = TransferLearning.Color12h / 255;
colorFit = [0.5 0.5 0.5];
pointHandles = gobjects(numel(layers), 1);

dataParts = cell(numel(layers), 1);
statsRows = table();

heterogeneitySessions = TransferLearning.DelayComparison.ExcludeCeilingSessions(trialSessions, MinSessions=1);
heterogeneityTable = TransferLearning.Metrics.ResponseHeterogeneity(Imaging, heterogeneitySessions, "LightWater", MinCells=1);
heterogeneityTable = heterogeneityTable(ismember(string(heterogeneityTable.Layer), layers), :);
%% 

f = figure;
f.Units = 'centimeters';
CanvasSizeMm = [50, 35];
f.Position(3:4) = CanvasSizeMm / 10;

tl = tiledlayout(f, 1, 2, 'TileSpacing', 'tight', 'Padding', 'tight');
xlabel(tl, 'Response heterogeneity');
axAll = gobjects(numel(layers), 1);

for iL = 1:numel(layers)
	layerName = layers(iL);
	layerLabel = layerLabels(iL);
	layerHeterogeneity = heterogeneityTable(heterogeneityTable.Layer == layerName & isfinite(heterogeneityTable.SD), :);
	layerHeterogeneity = layerHeterogeneity(ismember(layerHeterogeneity.Mouse, sigmoidFitTable.Mouse), :);
	dataL = table(layerHeterogeneity.Mouse, repmat(layerLabel, height(layerHeterogeneity), 1), layerHeterogeneity.SD, VariableNames={'Mouse','Layer','Heterogeneity'});
	dataL = innerjoin(dataL, sigmoidFitTable, Keys='Mouse');
	dataL.Group = repmat("Transfer", height(dataL), 1);
	dataParts{iL} = dataL;
	use = isfinite(dataL.Slope) & isfinite(dataL.Heterogeneity);
	if nnz(use) >= 3 && std(dataL.Heterogeneity(use)) > 0 && std(dataL.Slope(use)) > 0
		[rho, p] = corr(dataL.Heterogeneity(use), dataL.Slope(use), 'Type', 'Spearman');
	else
		rho = NaN;
		p = NaN;
	end
	statsRows = [statsRows; table(layerLabel, nnz(use & dataL.Group == "Transfer"), rho, p, ...
		'VariableNames', {'Layer','TransferN','SpearmanRho','SpearmanP'})]; %#ok<AGROW>

	pLabel = char(TransferLearning.Style.FormatPValueText(p));
	statLabel = {pLabel, sprintf('ρ = %.2f', rho)};

	ax = nexttile(tl, iL);
	hold(ax, 'on');
	box(ax, 'off');

	maskT = use & (dataL.Group == "Transfer");
	pointHandles(iL) = scatter(ax, dataL.Heterogeneity(maskT), dataL.Slope(maskT), 10, colorT, 'filled');
	if iL == 1
		ylabel(ax, 'Learning speed');
	else
		ax.YAxis.Visible = 'off';
	end
	if nnz(use) >= 2 && std(dataL.Heterogeneity(use)) > 0
		fitP = polyfit(dataL.Heterogeneity(use), dataL.Slope(use), 1);
		xFitLine = [min(dataL.Heterogeneity(use)), max(dataL.Heterogeneity(use))];
		plot(ax, xFitLine, polyval(fitP, xFitLine), '-', 'Color', colorFit);
	end
	title(ax, layerLabel);
	% 标注放左上角：右 panel 的 axes 右边缘几乎贴到画布，右上角标注会越界被裁
	text(ax, 0.03, 0.97, statLabel, 'Units', 'normalized', 'HorizontalAlignment', 'left', 'VerticalAlignment', 'top');
	axAll(iL) = ax;

	fprintf(['\n=== ', TransferLearning.FigureId(mfilename), ' %s ===\n'], layerLabel);
	fprintf('Transfer mice: %d\n', nnz(maskT));
	fprintf('R=%.3f, p=%.4g\n', rho, p);
end

title(tl,'💡');
MATLAB.Graphics.UnifyAxesLims(axAll(:), @ylim);
TransferLearning.ApplyStandardExportStyle(f, 1);
for pointHandle = pointHandles(:).'
	pointHandle.SizeData = 10;  % Half-scale visual size of Fig1K/Fig1I points.
end
svgPath = TransferLearning.Style.PrintSizedSvg(f, ['English_', TransferLearning.FigureId(mfilename), '_SigmoidSlopeVsHeterogeneity.svg'], CanvasSizeMm);