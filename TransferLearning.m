classdef(Abstract)TransferLearning
	%全局常量
	properties(Constant)
		FullCalcium=memoize(@iFullCalcium);
		QueryNTATS=memoize(@iQueryNTATS);
		PcaTable=memoize(@iPcaTable);
		Xs=seconds(linspace(-3,3,48)).';
		MOpBaseline=memoize(@iMOpBaseline);
		AudioLightBaseline=memoize(@iAudioLightBaseline);
		LightAudioBaseline=memoize(@iLightAudioBaseline);
		RSPd=memoize(@iRSPd);
		THInhibit=memoize(@iTHInhibit);
		Vacation7=memoize(@iVacation7);
		ALInterspersed=memoize(@iALInterspersed);
		LAInterspersed=memoize(@iLAInterspersed);
		scFLARE=memoize(@iscFLARE);
		ALPureBehavior=memoize(@()UniExp.DataSet("\\data-server-2\个人数据\张天夫\202610\基本迁移行为 声水转光水.v3.mat"));
		LAPureBehavior=memoize(@()UniExp.DataSet("\\Data-Server-2\个人数据\张天夫\202610\基本迁移行为 光水转声水.v4.mat"));
		THBehavior=memoize(@()UniExp.DataSet("\\Data-Server-2\个人数据\张天夫\202610\化学遗传抑制PO.v2.mat"));
		ALDelayed=memoize(@iALDelayed);
		LADelayed=memoize(@iLADelayed);
		ALDelayedBehavior=memoize(@iALDelayedBehavior);
		LADelayedBehavior=memoize(@iLADelayedBehavior);
		%10 个常量直接取自 Mocha（Catppuccin）原色，按配对关系分配：
		%未使用 Maroon(353°，与 Red 仅差 10°) 与 Sapphire(199°，与 Sky 仅差 10°)
		%Naive↔Learned = Red 343° / Teal 170°（相隔 173°）
		ColorNaive=[243, 139, 168];%#F38BA8 Red    H343 L0.75 未学
		ColorLearned=[245, 194, 231];%#94E2D5 Teal H170 L0.73 学会
		%12h↔7d = Peach 23° / Pink 316°（相隔 67°，同为暖调浅色）
		Color12h=[250, 179, 135];%#FAB387 Peach  H23 L0.75 12h
		Color7d=[148, 226, 213];%#F5C2E7 Pink   H316 L0.86 7d
		%12h↔TH = Peach 23° / Mauve 267°（相隔 116°）
		ColorTH=[203, 166, 247];%#CBA6F7 Mauve  H267 L0.81 丘脑抑制
		%Hit↔Miss = Green 115° / Blue 217°（相隔 102°）
		ColorHit=[166, 227, 161];%#A6E3A1 Green  H115 L0.76 命中
		ColorMiss=[137, 180, 250];%#89B4FA Blue   H217 L0.76 未命中
		%模态 / 指标：Sky 189° / Yellow 41° / Lavender 232°
		ColorAudio=[137, 220, 235];%#89DCEB Sky    H189 L0.73 声音
		ColorLight=[249, 226, 175];%#F9E2AF Yellow H41 L0.83 光
		ColorcFos=[180, 190, 254];%#B4BEFE Lavender H232 L0.85 cFos
	end
	methods(Static)
		function MS=MeanSem(Data,ReduceDimension,ConcatDimension)
			[Mean,Sem]=MATLAB.DataFun.MeanSem(Data,ReduceDimension);
			MS=cat(ConcatDimension,Mean,Sem);
		end
		function P=ProjectPath(varargin)
			Root=fileparts(mfilename('fullpath'));
			P=fullfile(Root,varargin{:});
		end
		function SvgPath=ExportStandardFigure(Fig, Scale, FileName)
			arguments
				Fig (1,1) matlab.ui.Figure
				Scale (1,1) double {mustBePositive}
				FileName {mustBeTextScalar}
			end
			TransferLearning.ApplyStandardExportStyle(Fig, Scale);
			SvgPath=TransferLearning.StandardFigureSvgPath(FileName);
			print(Fig, SvgPath, '-dsvg');
		end
		function ApplyStandardExportStyle(Fig, Scale)
			arguments
				Fig (1,1) matlab.ui.Figure
				Scale (1,1) double {mustBePositive}
			end
			TransferLearning.Style.ApplyStandardFigureStyle(Fig, Scale);
			ScatterAxPadding(Fig);
			RetuneTaggedPLines(Fig);
		end
		function SvgPath=ExportStandardFigureTransparent(Fig, Scale, FileName)
			arguments
				Fig (1,1) matlab.ui.Figure
				Scale (1,1) double {mustBePositive}
				FileName {mustBeTextScalar}
			end
			TransferLearning.Style.ApplyStandardFigureStyle(Fig, Scale);
			ScatterAxPadding(Fig);
			
			RetuneTaggedPLines(Fig);
			
			Fig.Color='none';
			for Ax=findall(Fig,Type='axes').'
				Ax.Color='none';
			end
			SvgPath=TransferLearning.StandardFigureSvgPath(FileName);
			exportgraphics(Fig, SvgPath, 'ContentType', 'vector', 'BackgroundColor', 'none');
		end
		function SvgPath=StandardFigureSvgPath(FileName)
			OutDir=fullfile('\\Data-Server-2\个人数据',getenv('USERNAME'),char(datetime('now','Format','yyyyMM')));
			FileName=char(FileName);
			[parentDir,Name,Ext]=fileparts(FileName);
			if isempty(FileName) || isempty(Name) || ~isempty(parentDir) || ~isempty(regexp(FileName,'[<>:"/\\|?*]','once'))
				error('TransferLearning:InvalidExportFileName', 'ExportStandardFigure expects a .svg file name only, not a path: %s', FileName);
			end
			if ~strcmpi(Ext,'.svg')
				error('TransferLearning:InvalidExportFileName', 'ExportStandardFigure expects a .svg file name: %s', FileName);
			end
			if ~isfolder(OutDir)
				mkdir(OutDir);
			end
			SvgPath=fullfile(OutDir,[Name,Ext]);
		end
		function MatPath=CachePath(FileName)
			%结果缓存（*_Results.mat 等）统一放到数据服务器的个人缓存目录，
			%不放进代码工作区，避免被 git 追踪
			arguments
				FileName {mustBeTextScalar}
			end
			FileName=char(FileName);
			[parentDir,Name,Ext]=fileparts(FileName);
			if isempty(FileName) || isempty(Name) || ~isempty(parentDir) || ~isempty(regexp(FileName,'[<>:"/\\|?*]','once'))
				error('TransferLearning:InvalidCacheFileName', 'CachePath expects a .mat file name only, not a path: %s', FileName);
			end
			if ~strcmpi(Ext,'.mat')
				error('TransferLearning:InvalidCacheFileName', 'CachePath expects a .mat file name: %s', FileName);
			end
			OutDir=fullfile('\\Data-Server-2\个人数据',getenv('USERNAME'),'缓存');
			if ~isfolder(OutDir)
				mkdir(OutDir);
			end
			MatPath=fullfile(OutDir,[Name,Ext]);
		end
		function DrawCueWaterLines(Ax)
			if nargin
				Ax={Ax};
			else
				Ax={};
			end
			CueLine = xline(Ax{:},0,':');
			WaterLine = xline(Ax{:},1,'-');
			for h = [CueLine, WaterLine]
				h.HandleVisibility = 'off';
				h.Annotation.LegendInformation.IconDisplayStyle = 'off';
				h.PickableParts = 'none';
				h.HitTest = 'off';
			end
		end
		function c = DarkenColor(Color, VScale)
			% 同色系派生色：只按 VScale 缩放 HSV 明度，保持色相与饱和度。
			% Color 可传 0–255 或 0–1，返回 0–1。
			% 约定（与 Fig1C 一致）：散点填充 0.80、散点描边 0.55、误差棒 0.50。
			arguments
				Color (1,3) double
				VScale (1,1) double {mustBePositive} = 0.8
			end
			if any(Color > 1)
				Color = Color / 255;
			end
			h = rgb2hsv(Color);
			h(3) = min(h(3) * VScale, 1);
			c = hsv2rgb(h);
		end
		function h = MouseScatter(Ax, X, V, Color, Options)
			% 逐鼠散点：实心圆，填充=Color 降明度 0.80、描边=0.55，水平抖动。
			% 同色系但更深，落在不透明实色柱内仍可见（对比：空心同色描边几乎看不见）。
			arguments
				Ax (1,1)
				X (1,1) double
				V double
				Color (1,3) double
				Options.Jitter (1,1) double = 0.20
				Options.Size (1,1) double = 3.8
				Options.FillScale (1,1) double = 0.80
				Options.EdgeScale (1,1) double = 0.55
				Options.EdgeWidth (1,1) double = 0.15
			end
			v = V(:);
			v = v(isfinite(v));
			if isempty(v)
				h = gobjects(0,1);
				return;
			end
			jit = (rand(numel(v),1) - 0.5) * Options.Jitter;
			h = scatter(Ax, X + jit, v, Options.Size, 'o', 'filled', ...
				'MarkerFaceColor', TransferLearning.DarkenColor(Color, Options.FillScale), ...
				'MarkerEdgeColor', TransferLearning.DarkenColor(Color, Options.EdgeScale), ...
				'LineWidth', Options.EdgeWidth, 'HandleVisibility', 'off');
		end
		function h = OneWaySEM(Ax, X, V, Color, Options)
			% 单向（向上）SEM：mean → mean+SEM 的竖线 + 顶帽，颜色=Color 降明度 0.50。
			% 与 Fig1C 一致：只画上半段，压在散点之上，无白色光晕。
			arguments
				Ax (1,1)
				X (1,1) double
				V double
				Color (1,3) double
				Options.VScale (1,1) double = 0.50
				Options.LineWidth (1,1) double = 0.6
				Options.CapHalfWidth (1,1) double = 0.07
				Options.Mean (1,1) double = NaN
			end
			v = V(:);
			v = v(isfinite(v));
			if numel(v) < 2
				h = gobjects(1,0);
				return;
			end
			mu = Options.Mean;
			if ~isfinite(mu)
				mu = mean(v);
			end
			se = std(v) / sqrt(numel(v));
			c = TransferLearning.DarkenColor(Color, Options.VScale);
			h = [plot(Ax, [X X], [mu, mu + se], '-', 'Color', c, ...
				'LineWidth', Options.LineWidth, 'HandleVisibility', 'off'), ...
				plot(Ax, [X - Options.CapHalfWidth, X + Options.CapHalfWidth], ...
				[mu + se, mu + se], '-', 'Color', c, ...
				'LineWidth', Options.LineWidth, 'HandleVisibility', 'off')];
		end
		function H = MouseBarScatter(Ax, X, V, Color, Options)
			% 一步画完：柱（无边框）+ 逐鼠散点 + 单向 SEM（压在散点之上）。
			% 与 Fig1C 的 iMetricBar 完全同口径；Color 可直接传常用色（0–255 或 0–1）。
			% 用法：
			%   TransferLearning.MouseBarScatter(ax, 1, v, TransferLearning.Color12h);
			%   TransferLearning.MouseBarScatter(ax, 1, v, c, 'BarWidth', 0.5, 'FaceAlpha', 0.35);
			%   TransferLearning.MouseBarScatter(ax, 1, v, c, 'ShowBar', false);  % 只画散点+SEM
			arguments
				Ax (1,1)
				X (1,1) double
				V double
				Color (1,3) double
				Options.BarWidth (1,1) double = 0.50
				Options.Jitter (1,1) double = 0.20
				Options.Size (1,1) double = 3.8
				Options.ShowBar (1,1) logical = true
				Options.ShowError (1,1) logical = true
				Options.FaceAlpha (1,1) double = 1
				Options.EdgeColor = 'none'
			end
			v = V(:);
			v = v(isfinite(v));
			H = struct('bar', gobjects(0,1), 'scatter', gobjects(0,1), 'error', gobjects(1,0));
			if isempty(v)
				return;
			end
			c = Color;
			if any(c > 1)
				c = c / 255;
			end
			mu = mean(v);
			if Options.ShowBar
				H.bar = bar(Ax, X, mu, Options.BarWidth, 'FaceColor', c, ...
					'EdgeColor', Options.EdgeColor, 'HandleVisibility', 'off');
				if Options.FaceAlpha < 1
					H.bar.FaceAlpha = Options.FaceAlpha;
				end
			end
			H.scatter = TransferLearning.MouseScatter(Ax, X, v, c, ...
				'Jitter', Options.Jitter, 'Size', Options.Size);
			if Options.ShowError
				H.error = TransferLearning.OneWaySEM(Ax, X, v, c, 'Mean', mu);
			end
		end
	end
end

function FC=iFullCalcium
FC=UniExp.DataSet("\\Data-Server-2\个人数据\张天夫\202408\全钙大模型v6.mat");
FC.TrialSignals.ResampledSignal(:,41:end)=[];
end
function GroupNtats=iQueryNTATS(Sheetname,DifferentCells)
arguments
	Sheetname
	DifferentCells=TransferLearning.Flags.Different_cells_replenished;
end
GroupNtats=TransferLearning.FullCalcium.QueryNTATS(UniExp.ReadQueryTable(TransferLearning.ProjectPath('查询表.xlsx'),Sheetname),UniExp.Flags.dFdF0,1:24,UniExp.Flags.Median);
switch DifferentCells
	case TransferLearning.Flags.Different_cells_not_handled
	case TransferLearning.Flags.Different_cells_replenished
		try
			GroupNtats=UniExp.NtatsCellReplenish(GroupNtats);
		catch ME
			if ME.identifier~="UniExp:Exception:No_need_to_replenish"
				ME.rethrow;
			end
		end
	case TransferLearning.Flags.Different_cells_stripped
		GroupNtats=UniExp.NtatsCellStrip(GroupNtats);
	otherwise
		TransferLearning.Exception.Different_cell_processing_strategies_unknown.Throw;
end
end
function PT=iPcaTable(Sheetname)
PT=UniExp.LinearPca(TransferLearning.QueryNTATS(Sheetname,TransferLearning.Flags.Different_cells_replenished).NTATS,12);
end
function ScatterAxPadding(Fig)
for Ax=findall(Fig,Type='axes').'
	S=findall(Ax,Type='scatter').';
	if isempty(S) || ~isempty(findall(Ax,Type='bar'))
		continue;
	end
	XLim=xlim(Ax);
	YLim=ylim(Ax);
	XData=unique([S.XData]);
	[MinX,MaxX]=bounds(XData);
	Padding=std(XData)/sqrt(numel(XData));
	MinX=MinX-Padding;
	MaxX=MaxX+Padding;
	YData=unique([S.YData]);
	[MinY,MaxY]=bounds(YData);
	Padding=std(YData)/sqrt(numel(unique(YData)));
	MinY=MinY-Padding;
	MaxY=MaxY+Padding;
	if MinX<XLim(1) || MaxX>XLim(2)|| MinY<YLim(1) || MaxY>YLim(2)
		% 这里必须让 MATLAB 根据临时边界散点自动重算轴限。
		% 不要改成手算 xlim/ylim，否则会绕开 MATLAB 对刻度、padding 和布局的整体处理。
		HoldState=ishold(Ax);
		HoldState=onCleanup(@()hold(Ax,HoldState));
		hold(Ax,'on');
		TempScatter=scatter(Ax,[MinX,MaxX],[MinY,MaxY]);
		Ax.XLimMode='auto';
		Ax.YLimMode='auto';
		drawnow;
		Ax.XLimMode='manual';
		Ax.YLimMode='manual';
		delete(TempScatter);
	end
end
end
function RetuneTaggedPLines(Fig)
for Ax=findall(Fig,Type='axes').'
	allKids = findall(Ax);
	[numberedPairs, legacyPLines, legacyPTexts] = iClassifyPValueTags(allKids);

	% Collect all PLine/PText handles across both numbered and legacy pairs
	allPLines = vertcat(numberedPairs.PLine);
	allPTexts = vertcat(numberedPairs.PText);
	if ~isempty(legacyPLines) && ~isempty(legacyPTexts)
		[pLines, pTexts] = OrderTaggedPValuePairs(Ax, legacyPLines, legacyPTexts);
		allPLines = [allPLines; pLines(:)];
		allPTexts = [allPTexts; pTexts(:)];
	end
	if ~isempty(allPLines)
		MATLAB.Graphics.PLineRetune(allPLines, allPTexts);
	end
end
end
function [numberedPairs, legacyPLines, legacyPTexts] = iClassifyPValueTags(allKids)
numberedPairs = struct('PLine', {}, 'PText', {});
legacyPLines = gobjects(0);
legacyPTexts = gobjects(0);
usedNumbers = [];
for iK = 1:numel(allKids)
	h = allKids(iK);
	tag = h.Tag;
	num = iParseTaggedNumber(tag, 'PLine_');
	if ~isnan(num)
		idx = find(usedNumbers == num, 1);
		if isempty(idx)
			usedNumbers(end+1) = num;
			idx = numel(usedNumbers);
			numberedPairs(idx).PLine = h;
			numberedPairs(idx).PText = gobjects(1);
		else
			numberedPairs(idx).PLine = h;
		end
		continue;
	end
	num = iParseTaggedNumber(tag, 'PText_');
	if ~isnan(num)
		idx = find(usedNumbers == num, 1);
		if isempty(idx)
			usedNumbers(end+1) = num;
			idx = numel(usedNumbers);
			numberedPairs(idx).PText = h;
			numberedPairs(idx).PLine = gobjects(1);
		else
			numberedPairs(idx).PText = h;
		end
		continue;
	end
	if strcmp(tag, 'PLine')
		legacyPLines(end+1) = h;
	elseif strcmp(tag, 'PText')
		legacyPTexts(end+1) = h;
	end
end
% Filter out incomplete pairs
keep = false(size(numberedPairs));
for iP = 1:numel(numberedPairs)
	keep(iP) = isgraphics(numberedPairs(iP).PLine) && isgraphics(numberedPairs(iP).PText);
end
numberedPairs = numberedPairs(keep);
end
function num = iParseTaggedNumber(tag, prefix)
if ~startsWith(tag, prefix)
	num = NaN;
	return;
end
suffix = extractAfter(tag, strlength(prefix));
num = str2double(suffix);
if ~isfinite(num) || num <= 0 || num ~= round(num)
	num = NaN;
end
end
function [pLines,pTexts]=OrderTaggedPValuePairs(Ax,pLines,pTexts)
pLines=pLines(:);
pTexts=pTexts(:);
if numel(pLines)~=numel(pTexts)
	return;
end
pTexts=OrderPTextsByLineGeometry(Ax,pLines,pTexts);
end
function orderedPTexts=OrderPTextsByLineGeometry(Ax,pLines,pTexts)
orderedPTexts=pTexts;
if isempty(pLines)
	return;
end

axisRange=[diff(Ax.XLim),diff(Ax.YLim)];
axisRange(~isfinite(axisRange)|axisRange==0)=1;
lineCenters=zeros(numel(pLines),2);
textCenters=zeros(numel(pTexts),2);
for iLine=1:numel(pLines)
	lineCenters(iLine,:)=[mean(double(pLines(iLine).XData(:)),'omitnan'),mean(double(pLines(iLine).YData(:)),'omitnan')];
end
for iText=1:numel(pTexts)
	position=double(pTexts(iText).Position);
	textCenters(iText,:)=position(1:2);
end

remainingTextIndices=1:numel(pTexts);
for iLine=1:numel(pLines)
	delta=(textCenters(remainingTextIndices,:)-lineCenters(iLine,:))./axisRange;
	distances=sum(delta.^2,2);
	[~,nearestIndex]=min(distances);
	orderedPTexts(iLine)=pTexts(remainingTextIndices(nearestIndex));
	remainingTextIndices(nearestIndex)=[];
end
end
function MB=iMOpBaseline
MB=UniExp.DataSet("\\Data-Server-2\个人数据\张天夫\202512\MOp全钙.v4.mat");
MB.TagSplitTrial(seconds([-3,3]));
%由于行为和水混用CD2通道导致多拆出了一个假回合
MB.RemoveTrials(MB.TableQuery("TrialUID",DateTime=datetime('2022-08-06 20:26:00'),TrialIndex=31).TrialUID);

%该日期行为记录了99回合，标通道拆出100回合，每个回合的刺激类型对不上
MB.RemoveDateTimes(datetime('2023-01-13 09:39:00'));
TrialDuration=seconds(6);
LLP=MB.CheckForLightLeakage(seconds([0,0.2]),["LightOnly","LightWater"]);
MB.LightLeakageInterpolation(LLP.BlockUID(LLP.Probability>0.95),seconds([0,0.2]),["LightOnly","LightWater"]);
MB.ResampleTrials(milliseconds(125),TrialDuration);
MB.DateTimes.DateTime.TimeZone='';
MB.Blocks.DateTime.TimeZone='';
end
function AL=iAudioLightBaseline
AL=UniExp.DataSet("\\Data-Server-2\个人数据\张天夫\202610\声光迁移MOp成像（含学会后三次）.v6.mat");
AL.TagSplitTrial(seconds([-3,3]));

%该日期行为记录了99回合，标通道拆出100回合，每个回合的刺激类型对不上
AL.RemoveDateTimes(datetime('2023-01-13 09:39:00'));
TrialDuration=seconds(6);
LLP=AL.CheckForLightLeakage(seconds([0,0.2]),["LightOnly","LightWater"]);
AL.LightLeakageInterpolation(LLP.BlockUID(LLP.Probability>0.95),seconds([0,0.2]),["LightOnly","LightWater"]);
AL.ResampleTrials(milliseconds(125),TrialDuration);
end
function LA=iLightAudioBaseline
LA=UniExp.DataSet("\\Data-Server-2\个人数据\张天夫\202610\光声迁移无穿插MOp成像（含学会后三次）.v4.mat");
LA.TagSplitTrial(seconds([-3,3]));
%由于行为和水混用CD2通道导致多拆出了一个假回合
LA.RemoveTrials(LA.TableQuery("TrialUID",DateTime=datetime('2022-08-06 20:26:00'),TrialIndex=31).TrialUID);

%该日期行为记录了99回合，标通道拆出100回合，每个回合的刺激类型对不上
LA.RemoveDateTimes(datetime('2023-01-13 09:39:00'));
TrialDuration=seconds(6);
LLP=LA.CheckForLightLeakage(seconds([0,0.2]),["LightOnly","LightWater"]);
LA.LightLeakageInterpolation(LLP.BlockUID(LLP.Probability>0.95),seconds([0,0.2]),["LightOnly","LightWater"]);
LA.ResampleTrials(milliseconds(125),TrialDuration);
end
function RSP=iRSPd
RSP=UniExp.DataSet('\\data-server-2\个人数据\张天夫\202508\RSP-G6f观察RSP 声水转光水（含学会后三次和红参）.v2.mat');
RSP.TagSplitTrial(seconds([-3,3]));
TrialDuration=seconds(6);
LLP=RSP.CheckForLightLeakage(seconds([0,0.2]),["LightOnly","LightWater"]);
RSP.LightLeakageInterpolation(LLP.BlockUID(LLP.Probability>0.95),seconds([0,0.2]),["LightOnly","LightWater"]);
RSP.ResampleTrials(milliseconds(125),TrialDuration);
RSP.Mice=unique(RSP.DateTimes(:,"Mouse"));
RSP.Mice.Paradigm(:)="声光无穿插";
end
function Inhibit=iTHInhibit
Inhibit=UniExp.DataSet("\\Data-Server-2\个人数据\杨青宁\202603\PO抑制MOp成像.v5.mat");
Inhibit.TagSplitTrial(seconds([-3,3]));
TrialDuration=seconds(6);
LLP=Inhibit.CheckForLightLeakage(seconds([0,0.2]),["LightOnly","LightWater"]);
Inhibit.LightLeakageInterpolation(LLP.BlockUID(LLP.Probability>0.95),seconds([0,0.2]),["LightOnly","LightWater"]);
Inhibit.ResampleTrials(milliseconds(125),TrialDuration);
Inhibit.AddBehavior;
end
function V7Inhibit=iVacation7
V7Inhibit=UniExp.DataSet("\\Data-Server-2\个人数据\张天夫\202606\WT声光等待7天后迁移.v4.mat");
V7Inhibit.TagSplitTrial(seconds([-3,3]));
TrialDuration=seconds(6);
LLP=V7Inhibit.CheckForLightLeakage(seconds([0,0.2]),["LightOnly","LightWater"]);
V7Inhibit.LightLeakageInterpolation(LLP.BlockUID(LLP.Probability>0.95),seconds([0,0.2]),["LightOnly","LightWater"]);
V7Inhibit.ResampleTrials(milliseconds(125),TrialDuration);
end
function I=iALInterspersed
I=UniExp.DataSet("\\Data-Server-2\个人数据\张天夫\202610\声光穿插迁移MOp成像.v4.mat");
I.TagSplitTrial(seconds([-3,3]));
TrialDuration=seconds(6);
LLP=I.CheckForLightLeakage(seconds([0,0.2]),["LightOnly","LightWater"]);
I.LightLeakageInterpolation(LLP.BlockUID(LLP.Probability>0.95),seconds([0,0.2]),["LightOnly","LightWater"]);
I.ResampleTrials(milliseconds(125),TrialDuration);
I.AddRepeatIndex;
end
function I=iLAInterspersed
I=UniExp.DataSet("\\data-server-2\个人数据\张天夫\202610\光声迁移MOp成像有穿插.v6.mat");
I.TagSplitTrial(seconds([-3,3]));
TrialDuration=seconds(6);
LLP=I.CheckForLightLeakage(seconds([0,0.2]),["LightOnly","LightWater"]);
I.LightLeakageInterpolation(LLP.BlockUID(LLP.Probability>0.95),seconds([0,0.2]),["LightOnly","LightWater"]);
I.ResampleTrials(milliseconds(125),TrialDuration);
I.AddRepeatIndex;
I.Mice=unique(I.DateTimes(:,"Mouse"));
I.Mice.Paradigm(:)="光声有穿插";
end
function F=iscFLARE
F=UniExp.DataSet("\\Data-Server-2\个人数据\张天夫\202601\MOp+RSP scFLARE 化学抑制钙成像.v1.mat");
F.TagSplitTrial(seconds([-3,3]));
LLP=F.CheckForLightLeakage(seconds([0,0.2]),["LightOnly","LightWater"]);
F.LightLeakageInterpolation(LLP.BlockUID(LLP.Probability>0.95),seconds([0,0.2]),["LightOnly","LightWater"]);
F.AddRepeatIndex;
end
function ALDelayed=iALDelayed
ALDelayed=UniExp.DataSet("\\Data-Server-2\个人数据\张天夫\202609\有延迟不舔不给水钙成像.v1.mat");
ALDelayed.TagSplitTrial(seconds([-3,3]));
TrialDuration=seconds(6);
LLP=ALDelayed.CheckForLightLeakage(seconds([0,0.2]),["LightLearnWater","LightLearnWaterAlways"]);
ALDelayed.LightLeakageInterpolation(LLP.BlockUID(LLP.Probability>0.95),seconds([0,0.2]),["LightLearnWater","LightLearnWaterAlways"]);
ALDelayed.ResampleTrials(milliseconds(125),TrialDuration);
end
function ALDelayed=iLADelayed
ALDelayed=UniExp.DataSet("\\Data-Server-2\个人数据\张天夫\202610\有延迟光声钙成像.v1.mat");
ALDelayed.TagSplitTrial(seconds([-3,3]));
TrialDuration=seconds(6);
LLP=ALDelayed.CheckForLightLeakage(seconds([0,0.2]),["LightLearnWater","LightLearnWaterAlways"]);
ALDelayed.LightLeakageInterpolation(LLP.BlockUID(LLP.Probability>0.95),seconds([0,0.2]),["LightLearnWater","LightLearnWaterAlways"]);
ALDelayed.ResampleTrials(milliseconds(125),TrialDuration);
end
function ALDBehavior=iALDelayedBehavior
%有延迟纯行为 声水转光水（A2L）：A2L_A=声水阶段、A2L_L=光水阶段，仅内存临时合并不落盘
ALDBehavior=UniExp.DataSet.Merge( ...
	UniExp.DataSet("\\Data-Server-2\个人数据\杨青宁\202609\行为学数据\A2L_A_0928.mat"), ...
	UniExp.DataSet("\\Data-Server-2\个人数据\杨青宁\202609\行为学数据\A2L_L_0928.mat"));
end
function LADBehavior=iLADelayedBehavior
%有延迟纯行为 光水转声水（L2A）：L2A_L=光水阶段、L2A_A=声水阶段，仅内存临时合并不落盘
LADBehavior=UniExp.DataSet.Merge( ...
	UniExp.DataSet("\\Data-Server-2\个人数据\杨青宁\202609\行为学数据\L2A_L_0928.mat"), ...
	UniExp.DataSet("\\Data-Server-2\个人数据\杨青宁\202609\行为学数据\L2A_A_0928.mat"));
end