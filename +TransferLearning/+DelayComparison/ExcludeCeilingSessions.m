function T = ExcludeCeilingSessions(T, Options)
%EXCLUDECEILINGSESSIONS Drop training sessions from the first perfect session.
%   Same rule as Fig_SlopeVsHeterogeneity: for each mouse keep the sessions
%   before the first session whose hit rate reaches 1. MinSessions defaults
%   to 2 and can be set to 1 to include mice with a single eligible session.
arguments
	T table
	Options.MinSessions (1,1) double {mustBeInteger, mustBePositive} = 2
end
T = sortrows(T, {'Mouse','DateTime'});
mice = unique(T.Mouse);
keep = false(height(T), 1);
for i = 1:numel(mice)
	idx = find(T.Mouse == mice(i));
	perf = double(T.Performance(idx));
	firstPerfect = find(perf >= 1 - 1e-12, 1, 'first');
	if isempty(firstPerfect)
		endIdx = numel(idx);
	else
		endIdx = firstPerfect - 1;
	end
	if endIdx < Options.MinSessions
		continue;
	end
	keep(idx(1:endIdx)) = true;
end
T = T(keep, :);
end
