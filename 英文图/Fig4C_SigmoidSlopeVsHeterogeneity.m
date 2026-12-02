% 英文图4C：Transfer响应异质性与真正逐trial顺序Sigmoid学习斜率的相关性。
% 斜率为无惩罚、无平滑的二项logit MLE；自变量为累计trial序号/每block trial数。
% 排除LightWater/AudioWater混合鼠和完全阶跃鼠；异质性仍按MOp2/3与MOp5分层。

transferMouseAllow = ["vtf0233"; "vtf0352"; "vtf0353"; "vtf0354"; "vtf1233"; "yqn0133"; "yqn0411"; "yqn1018"];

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

trialSessions = TransferLearning.DelayComparison.CohortBlocks("UndelayedRecordingTransfer");
trialSessions.Mouse = string(trialSessions.Mouse);
trialSessions = trialSessions(ismember(trialSessions.Mouse, transferMouseAllow), :);
trialTable = ALB.TableQuery(["Mouse","DateTime","BlockUID","TrialUID","TrialIndex","Stimulus","Behavior"],Stimulus=["LightWater","AudioWater"]);
trialTable = trialTable(ismember(trialTable.DateTime,trialSessions.DateTime),:);
trialTable.Group = repmat("Transfer",height(trialTable),1);
trialTable.Source = repmat("AudioLightBaseline",height(trialTable),1);
[sigmoidFitTable,~,excludedMice] = TransferLearning.Metrics.ContinuousTrialSlopePerMouse(trialTable);
assert(isempty(excludedMice),'Fig4C:UnexpectedExcludedMice','Fig4C队列出现混合block或完全阶跃鼠，请检查筛选。');
assignin('base','Fig4C_ContinuousTrialSlopes',sigmoidFitTable);

layers = ["MOp2/3"; "MOp5"];
layerLabels = ["L2/3"; "L5"];
colorT = TransferLearning.Color12h / 255;
colorFit = [0.5 0.5 0.5];

dataParts = cell(numel(layers), 1);
statsRows = table();

heterogeneitySessions = iPreCeilingSessions(trialSessions);
heterogeneityTable = TransferLearning.Metrics.ResponseHeterogeneity(ALB, heterogeneitySessions, "LightWater");
heterogeneityTable = heterogeneityTable(ismember(string(heterogeneityTable.Layer), layers), :);
%% 

f = figure;
f.Units = 'centimeters';
f.Position(3:4) = [4.5,4];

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

	if ~isfinite(p)
		pLabel = 'p = NaN';
	elseif p < 0.001
		pLabel = 'p < 0.001';
	elseif p < 0.05
		% 0.001–0.05 用三位小数，避免临界值被 %.2f 抹成 0.05
		pLabel = sprintf('p = %.3f', p);
	else
		pLabel = sprintf('p = %.2f', p);
	end

	ax = nexttile(tl, iL);
	hold(ax, 'on');
	box(ax, 'off');

	maskT = use & (dataL.Group == "Transfer");
	scatter(ax, dataL.Heterogeneity(maskT), dataL.Slope(maskT), 10, colorT, 'filled');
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
	% 标注放左上角（同 Fig4D）：右 panel 的 axes 右边缘几乎贴到画布，右上角标注会越界被裁
	text(ax, 0.03, 0.97, pLabel, 'Units', 'normalized', 'HorizontalAlignment', 'left', 'VerticalAlignment', 'top');
	axAll(iL) = ax;

	fprintf('\n=== Fig4C %s ===\n', layerLabel);
	fprintf('Transfer mice: %d\n', nnz(maskT));
	fprintf('Spearman ρ=%.3f, p=%.4g\n', rho, p);
end

MATLAB.Graphics.UnifyAxesLims(axAll(:), @ylim);

svgName = 'English_Fig4C_SigmoidSlopeVsHeterogeneity.svg';

svgPath = TransferLearning.StandardFigureSvgPath(svgName);
allAxes = findall(f, 'Type', 'axes');
% 先结算散点padding，再统一轴限，最后直接导出SVG。
TransferLearning.ApplyStandardExportStyle(f, 1);
MATLAB.Graphics.UnifyAxesLims(axAll(:), @ylim);
print(f, svgPath, '-dsvg');

function SelectedSessions = iPreCeilingSessions(Sessions)
Sessions = sortrows(Sessions, {'Mouse', 'DateTime'});
Keep = false(height(Sessions), 1);
Mice = unique(string(Sessions.Mouse), 'stable');
for MouseIndex = 1:numel(Mice)
	SessionIndices = find(string(Sessions.Mouse) == Mice(MouseIndex));
	FirstCeiling = find(double(Sessions.Performance(SessionIndices)) >= 1 - 1e-12, 1, 'first');
	if isempty(FirstCeiling)
		AvailableIndices = SessionIndices;
	else
		AvailableIndices = SessionIndices(1:FirstCeiling - 1);
	end
	if numel(AvailableIndices) >= 2
		Keep(AvailableIndices) = true;
	end
end
SelectedSessions = Sessions(Keep, :);
end