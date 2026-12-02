function [Fit, Trials, Excluded] = ContinuousTrialSlopePerMouse(TrialTable, options)
%CONTINUOUSTRIALSLOPEPERMOUSE 按真实逐trial顺序拟合每鼠学习斜率。
% 输入表必须含Group、Mouse、DateTime、BlockUID、TrialIndex、Stimulus、Behavior、Source。
% ExcludeMixedStimulus=true时，任一BlockUID含多种Stimulus即整只鼠排除；
% 否则只排除同时含LightWater与AudioWater的混合block鼠。完全阶跃序列也排除。
% 自变量为累计trial序号/该鼠各有效block trial数的中位数，斜率单位为block^-1。
% 模型为p=1/(1+exp(-k(x-m)))，使用无惩罚、无平滑的二项logit极大似然。
arguments
	TrialTable table
	options.ExcludeMixedStimulus (1,1) logical = false
	options.LightStimuli (1,:) string = "LightWater"
end
required = {'Group','Mouse','DateTime','BlockUID','TrialIndex','Stimulus','Behavior','Source'};
assert(all(ismember(required,TrialTable.Properties.VariableNames)),'TransferLearning:ContinuousTrialMissingColumns','逐trial斜率输入缺少必要字段。');
T = TrialTable(:,required);
T.Group = string(T.Group);
T.Mouse = string(T.Mouse);
T.Source = string(T.Source);
T.Stimulus = string(T.Stimulus);
T.Behavior = double(T.Behavior);
T.TrialIndex = double(T.TrialIndex);
T.DateTime = iNormDateTime(T.DateTime);
T.BlockUID = uint64(T.BlockUID);
Fit = table(strings(0,1),strings(0,1),strings(0,1),zeros(0,1),zeros(0,1),zeros(0,1),zeros(0,1),false(0,1), ...
	'VariableNames',{'Group','Mouse','Source','Slope','Midpoint','NBlocks','NTrials','AtSlopeBoundary'});
Excluded = table(strings(0,1),strings(0,1),strings(0,1),strings(0,1), ...
	'VariableNames',{'Group','Mouse','Source','Reason'});
for Group = unique(T.Group,'stable').'
	for Mouse = unique(T.Mouse(T.Group==Group),'stable').'
		Q = T(T.Group==Group & T.Mouse==Mouse,:);
		Source = Q.Source(1);
		Mixed = false;
		Reason = "LightWaterAudioWaterMixed";
		for Block = unique(Q.BlockUID).'
			BlockStimuli = unique(Q.Stimulus(Q.BlockUID==Block));
			BlockStimuli = BlockStimuli(~ismember(BlockStimuli,["StartMonitor","StopMonitor"]));
			if options.ExcludeMixedStimulus
				Mixed = numel(BlockStimuli)>1;
				Reason = "MultipleStimuliInBlock";
			else
				Mixed = any(ismember(BlockStimuli,options.LightStimuli)) && any(BlockStimuli=="AudioWater");
			end
			if Mixed
				break;
			end
		end
		if Mixed
			Excluded = [Excluded;table(Group,Mouse,Source,Reason,'VariableNames',Excluded.Properties.VariableNames)]; %#ok<AGROW>
			continue;
		end
		Q = Q(ismember(Q.Stimulus,options.LightStimuli) & isfinite(Q.Behavior),:);
		if height(Q)<2 || numel(unique(Q.DateTime))<2
			Excluded = [Excluded;table(Group,Mouse,Source,"InsufficientBlocks",'VariableNames',Excluded.Properties.VariableNames)]; %#ok<AGROW>
			continue;
		end
		Q = sortrows(Q,{'DateTime','BlockUID','TrialIndex'});
		Y = Q.Behavior;
		FirstHit = find(Y==1,1,'first');
		LastMiss = find(Y==0,1,'last');
		if ~isempty(FirstHit) && ~isempty(LastMiss) && FirstHit>LastMiss
			Excluded = [Excluded;table(Group,Mouse,Source,"CompleteStep",'VariableNames',Excluded.Properties.VariableNames)]; %#ok<AGROW>
			continue;
		end
		TrialsPerBlock = median(groupcounts(Q.DateTime));
		X = ((0:height(Q)-1)'+Q.TrialIndex)/TrialsPerBlock;
		Model = fitglm(X,Y,'Distribution','binomial','Link','logit');
		Slope = Model.Coefficients.Estimate(2);
		Midpoint = -Model.Coefficients.Estimate(1)/Slope;
		Fit = [Fit;table(Group,Mouse,Source,Slope,Midpoint,numel(unique(Q.DateTime)),height(Q),Slope>=20,'VariableNames',Fit.Properties.VariableNames)]; %#ok<AGROW>
	end
end
Trials = T;
end

function DT = iNormDateTime(DT)
DT = datetime(DT);
if ~isempty(DT.TimeZone)
	DT.TimeZone = '';
end
end
