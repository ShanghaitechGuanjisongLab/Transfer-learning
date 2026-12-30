ThisDir = fileparts(mfilename('fullpath'));
addpath(fullfile(ThisDir, '..'));
if ~exist('UniExp.DataSet', 'class')
	matlab.project.loadProject(fullfile(ThisDir, '..', 'Transferlearning.prj'));
end

[~, TrialTable, Slopes] = TransferLearning.Metrics.Fig1BehaviorTrialData();
Candidates = Slopes(Slopes.Group == "Naive" & isfinite(Slopes.Slope) & isfinite(Slopes.Midpoint), :);
assert(~isempty(Candidates), [TransferLearning.FigureId(mfilename), ':MissingExample'], 'No valid Naive learning-speed fit.');
[~, ExampleIndex] = min(abs(Candidates.Slope - median(Candidates.Slope)));
Example = Candidates(ExampleIndex, :);

Use = string(TrialTable.Group) == Example.Group & string(TrialTable.Mouse) == Example.Mouse & ...
	string(TrialTable.Stimulus) == "LightWater" & isfinite(TrialTable.Behavior);
ExampleTrials = sortrows(TrialTable(Use, :), {'DateTime', 'BlockUID', 'TrialIndex'});
assert(height(ExampleTrials) == Example.NTrials, [TransferLearning.FigureId(mfilename), ':TrialCountMismatch'], ...
	'Trial count for %s does not match the official fit.', Example.Mouse);
TrialX = (1:height(ExampleTrials))' / median(groupcounts(ExampleTrials.DateTime));
BlockGroup = findgroups(ExampleTrials.DateTime);
BlockP = splitapply(@mean, double(ExampleTrials.Behavior), BlockGroup);
BlockX = (1:numel(BlockP))';

K = Example.Slope;
Midpoint = Example.Midpoint;
assert(K > 0 && Midpoint > TrialX(1) && Midpoint < TrialX(end), ...
	'Fig4C:InvalidMidpoint', 'The Naive example must have a rising fit crossing 0.5 within its observed trials.');
FitX = unique([linspace(TrialX(1), TrialX(end), 201), Midpoint]);
FitP = 1 ./ (1 + exp(-K * (FitX - Midpoint)));
TangentSlope = K / 4;
TangentHalfWidth = min([Midpoint - TrialX(1), TrialX(end) - Midpoint, 0.4 / TangentSlope]);
TangentX = Midpoint + [-TangentHalfWidth, TangentHalfWidth];
TangentP = 0.5 + TangentSlope * (TangentX - Midpoint);

PointColor = 0.25 + 0.75 * TransferLearning.ColorNaiveLight / 255;
TangentColor = [0.35, 0.35, 0.35];
%% 
Figure = figure(Color='w', Name='Naive learning speed example', Units='centimeters');
%% 
CanvasSizeMm = [45, 35];
Figure.Position(3:4) = CanvasSizeMm / 10;
plot(FitX, FitP, Color=PointColor);
hold on;
plot(TangentX, TangentP, '-', Color=TangentColor);
BlockPoints = scatter(BlockX, BlockP, TransferLearning.OtherScatterSize, PointColor, '.', MarkerFaceColor='none');
TangentPoint = plot(Midpoint, 0.5, '.', Color=TangentColor);
text(mean([Midpoint, TangentX(end)]), 0.5, '~Learning Speed', ...
	Interpreter='none', Color=TangentColor, VerticalAlignment='middle');
xlabel('Block');
ylabel('Hit rate');
box off;
SvgPath = TransferLearning.ExportStandardFigure(Figure,1, ['English_', TransferLearning.FigureId(mfilename), '_LearningSpeedExamples.svg']);