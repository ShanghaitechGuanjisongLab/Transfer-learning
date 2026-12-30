% 英文图1I：逐鼠配对比较Transfer光水Hit/Miss的Learned-active细胞重激活率。
%
% Reactivation = P(Transfer active | Learned active) at 1s
%   L = Learned AudioWater active at 1s
%   T_hit/T_miss = Transfer LightWater Hit/Miss active at 1s
% Paired test: signrank(Hit > Miss)


if ~exist('UniExp.DataSet','class')
	thisFile = mfilename('fullpath');
	thisDir = fileparts(thisFile);
	prjFile = fullfile(thisDir, '..', 'Transferlearning.prj');
	if exist(prjFile,'file')
		matlab.project.loadProject(prjFile);
	end
end

R = iBuildProb_TransferGivenLearnedAudio_1s_PerMouseLayer(DataSet=TransferLearning.AudioLightBaseline(), RequireHitMiss=true);
if isempty(R)
	error([TransferLearning.FigureId(mfilename), ':Empty'], 'No valid mice for Reactivation Hit/Miss.');
end

% 合并 2/3 与 5 层：按 learned-active 细胞数加权（= 两层细胞合并后重算 P(T|L)）
hit23 = R.ProbHit23;
miss23 = R.ProbMiss23;
hit5 = R.ProbHit5;
miss5 = R.ProbMiss5;

hit = iPooledProb(R.NLearnedActive23, hit23, R.NLearnedActive5, hit5);
miss = iPooledProb(R.NLearnedActive23, miss23, R.NLearnedActive5, miss5);
mask = isfinite(hit) & isfinite(miss);
learnedActiveCells = R.NLearnedActive23 + R.NLearnedActive5;
nCells = sum(learnedActiveCells(mask), 'omitnan');
%% 

f = figure('Color','w', 'Name',['English ', TransferLearning.FigureId(mfilename), ' Reactivation Hit vs Miss']);
f.Units = 'centimeters';
f.Position(3:4) = [4,6];   % 30 × 40 mm（与 Fig1J/1K 一致）
hold on;
ax = gca;   % 显式取当前轴（旧版依赖工作区残留的 ax，单独运行会报错）

p = NaN;
if nnz(mask) >= 4
	p = signrank(hit(mask), miss(mask), 'tail','right');
end

Y = [hit(mask), miss(mask)];
hitColor = TransferLearning.ColorHit / 255;
missColor = TransferLearning.ColorMiss / 255;
PairX = repmat([1; 2; NaN], 1, size(Y, 1));
PairY = [Y, nan(size(Y, 1), 1)].';
PairPatch = patch(ax, PairX(:), PairY(:), NaN, FaceColor='none', EdgeColor=TransferLearning.ColorPairLine, LineWidth=TransferLearning.ThinLine, Marker='.', MarkerSize=TransferLearning.OtherScatterSize*2, MarkerEdgeColor='flat', MarkerFaceColor='flat', HandleVisibility='off');
PairPatch.FaceVertexCData = repmat([hitColor; missColor; TransferLearning.ColorPairLine], size(Y, 1), 1);
setappdata(PairPatch, 'TransferLearningPreserveLineWidth', true);
% 轴样式：L 形、朝外刻度、无上/右框（与 Fig1K 一致）
box off;
ylabel(ax, 'Reactivation');
ttl = title( '💡💧Transfer');

% p-value line with asterisk (paired signrank) via MATLAB.Graphics.PLine
if isfinite(p)
	pText = TransferLearning.Style.FormatPValueText(p);
	[~, PeakIndices] = max(PairY, [], 2, 'linear');
	Descriptors = table(PairPatch, PeakIndices(1), PeakIndices(2), pText, 0, VariableNames={'ObjectA','IndexA','IndexB','Text','ExtraOffset'});
	[pLines, pTexts] = MATLAB.Graphics.PLine(Descriptors);
	for pl = pLines(:)'
		pl.LineWidth = 1;
		pl.Tag = 'PLine';
	end
	for pt = pTexts(:)'
		pt.FontSize = 6;
		pt.Tag = 'PText';
	end
end

svgName = "English_" + TransferLearning.FigureId(mfilename) + "_ReactivationRate_HitVsMiss.svg";
xticks([1,2]);
xticklabels({'Hit','Miss'});
xlim([0.5,2.5]);
% 统一样式（散点/配对线宽自己控制，不被覆盖），再重设轴位与范围
svgPath = TransferLearning.ExportStandardFigure(f,2,svgName);
function p = iPooledProb(n23, p23, n5, p5)
%按 learned-active 细胞数加权合并 L2/3 与 L5 的 P(T|L)：
%   (n23*p23 + n5*p5) / (n23 + n5)，等价于把两层细胞合并成一池后重算。
%   缺失( NaN )的一层按 0 权重计；两层都缺失则返回 NaN。
n23 = double(n23(:));  n5 = double(n5(:));
n23(~isfinite(n23)) = 0;  n5(~isfinite(n5)) = 0;
w23 = n23 .* double(p23(:));  w23(~isfinite(w23)) = 0;
w5  = n5  .* double(p5(:));   w5(~isfinite(w5))  = 0;
nT = n23 + n5;
p = (w23 + w5) ./ nT;
p(nT == 0) = NaN;
end
