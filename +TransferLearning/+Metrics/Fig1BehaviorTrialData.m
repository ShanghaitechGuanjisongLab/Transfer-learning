function [Curves, Trials, Slopes, Excluded] = Fig1BehaviorTrialData()
%FIG1BEHAVIORTRIALDATA Fig1B/C成像与纯行为光水学习数据。
% Naive包含LightAudioBaseline、LAPureBehavior、LAInterspersed；
% 12 h包含AudioLightBaseline、ALPureBehavior；7 d包含Vacation7。
% 曲线保留原各队列会话筛选；斜率另由ContinuousTrialSlopePerMouse统一排除混合鼠和完全阶跃鼠。
parts = { ...
	TransferLearning.LightAudioBaseline(),"Naive","Naive","Learned"; ...
	TransferLearning.LAPureBehavior(),"Naive","Naive","Learned"; ...
	TransferLearning.LAInterspersed(),"Naive","Naive","Learned"; ...
	TransferLearning.AudioLightBaseline(),"Transfer","Transfer","Final"; ...
	TransferLearning.ALPureBehavior(),"Transfer","Transfer","Final"; ...
	TransferLearning.Vacation7(),"7dayTransfer","Transfer","Final"};
Curves = table();
Trials = table();
for Index = 1:size(parts,1)
	DS = parts{Index,1};
	Group = parts{Index,2};
	StartPhase = parts{Index,3};
	EndPhase = parts{Index,4};
	Sessions = TransferLearning.DelayComparison.LightSessionTable(DS,"LightWater",StartPhase,EndPhase);
	Sessions = Sessions(isfinite(Sessions.Performance) & Sessions.NTrial>0,:);
	if isempty(Sessions)
		continue;
	end
	Source = string(class(DS));
	Source = erase(Source,"UniExp.");
	Sessions.Group = repmat(Group,height(Sessions),1);
	Sessions.Source = repmat(Source,height(Sessions),1);
	Sessions = TransferLearning.DelayComparison.AddBlockIndex(Sessions);
	Sessions = renamevars(Sessions,'Block','Session');
	Curves = [Curves;Sessions]; %#ok<AGROW>
	Q = DS.TableQuery(["Mouse","DateTime","BlockUID","TrialUID","TrialIndex","Stimulus","Behavior"]);
	Q.DateTime = iNormDateTime(Q.DateTime);
	Q = Q(ismember(Q.DateTime,Sessions.DateTime),:);
	Q.Group = repmat(Group,height(Q),1);
	Q.Source = repmat(Source,height(Q),1);
	Trials = [Trials;Q]; %#ok<AGROW>
end
Curves = sortrows(Curves,{'Group','Mouse','DateTime'});
[Slopes,~,Excluded] = TransferLearning.Metrics.ContinuousTrialSlopePerMouse(Trials,ExcludeMixedStimulus=true);
end

function DT = iNormDateTime(DT)
DT = datetime(DT);
if ~isempty(DT.TimeZone)
	DT.TimeZone = '';
end
end
