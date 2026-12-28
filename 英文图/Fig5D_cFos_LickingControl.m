% Fig5D: lick-positive trial fraction in the last LightWater block after MOp Fos-cell inhibition.
% The plotted window is 0-2 s after water delivery; mouse is the independent unit.

ThisDir = fileparts(mfilename('fullpath'));
if ~exist('UniExp.DataSet', 'class')
	matlab.project.loadProject(fullfile(ThisDir, '..', 'Transferlearning.prj'));
end

Result = TransferLearning.Metrics.CFosLickEventSummary();
Summary = Result.MouseSummary;
%% 
[Figure, Comparisons, RetuneCaps] = TransferLearning.Style.PlotCFosLickWindowRates(Summary);
TransferP = Comparisons.PValue;
fprintf('Transfer lick-positive rate: %s; cFos inhibition: %s; BarScatterCompare2 p=%g.\n', ...
	mat2str(round(Summary.PostWaterLickFraction(Summary.Group == "Transfer"), 3).'), ...
	mat2str(round(Summary.PostWaterLickFraction(Summary.Group == "cFos inhibition"), 3).'), TransferP);
TransferLearning.ApplyStandardExportStyle(Figure, 2);
if isfinite(TransferP)
	MATLAB.Graphics.PLineRetune(Comparisons.PLine, Comparisons.PText);
end
RetuneCaps();
SvgPath = TransferLearning.StandardFigureSvgPath('English_Fig5D_cFos_LickingControl.svg');
print(Figure, SvgPath, '-dsvg');
fprintf('Wrote: %s\n', SvgPath);
disp(Summary);
disp(Result.OutcomeAudit);
disp(Result.MissingLog);