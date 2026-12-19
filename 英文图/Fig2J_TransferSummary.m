ThisDir = fileparts(mfilename('fullpath'));
if ~exist('TransferLearning', 'class')
	matlab.project.loadProject(fullfile(ThisDir, '..', 'Transferlearning.prj'));
end

CanvasMm = [60 40];
UnitsPerMm = 10;
LabelSize = 6*25.4/72*UnitsPerMm;
UpperColor = '#086D62';
DeepColor = '#586978';
LearnedX = 112;
TransferX = LearnedX + 320;
ArrowX = mean([LearnedX TransferX]);
ArrowEnds = ArrowX + [-76 76];
UpperY = 118.125;
DeepY = 295.583333;
DotRadius = 4.2;
TrialOffsets = [-21 -6; -15 10; -11 -16; -3 17; 4 -16; 10 13; 18 -9; 19 6];
TrialOffsets = TrialOffsets - mean(TrialOffsets, 1);
TransferOffsets = TrialOffsets.*[-1 1];
AcrossTrialsY = UpperY + 56.90834;
MemoryX = TransferX + 49.90833;

Lines = [
	"<?xml version=""1.0"" encoding=""UTF-8""?>"
	sprintf(['<svg xmlns="http://www.w3.org/2000/svg" width="%gmm" height="%gmm" viewBox="0 0 %g %g" ' ...
		'role="img" aria-labelledby="transfer-title transfer-desc">'], CanvasMm, CanvasMm*UnitsPerMm)
	"<title id=""transfer-title"">Layer-specific maintenance of low divergence during transfer</title>"
	"<desc id=""transfer-desc"">Each dot illustrates a population response on one trial, not raw data. Both layers show low divergence after learning. In the model, L2 (MOp layers 2/3) maintains low divergence and memory during transfer, whereas L5 does not maintain low divergence. The wider L5 cloud illustrates the model, not a measured increase from learning to transfer.</desc>"
	sprintf(['<style>text{font-family:Arial,Helvetica,sans-serif;font-size:%.8fpx;fill:#23343A}' ...
		'.strong{font-weight:700}.upper{fill:%s}.deep{fill:%s}.center{text-anchor:middle}</style>'], ...
		LabelSize, UpperColor, DeepColor)
	iLabel(LearnedX, 44, 'strong center', 'Learned')
	iLabel(TransferX, 44, 'strong center', 'Transfer')
	"<path d=""M26 63 H574 M26 216 H574"" stroke=""#DCE3E1"" stroke-width=""1.7""/>"
	"<g id=""layer-2"">"
	iLabel(32, UpperY + 7, 'strong upper', 'L2')
	iCloud('learned-l2', [LearnedX UpperY], TrialOffsets, DotRadius, UpperColor)
	iLabel(LearnedX, AcrossTrialsY, 'deep center', 'across trials')
	iArrow(ArrowEnds, UpperY, UpperColor)
	iLabel(ArrowX, UpperY + 37, 'center', 'Low divergence')
	iLabel(ArrowX, UpperY + 64, 'center', 'maintained')
	iCloud('transfer-l2', [TransferX UpperY], TransferOffsets, DotRadius, UpperColor)
	sprintf(['<text id="memory-maintained" x="%.10g" y="%.10g" class="strong upper">Memory ' ...
		'<tspan x="%.10g" dy="26">maintained</tspan></text>'], MemoryX, UpperY - 7, MemoryX)
	"</g>"
	"<g id=""layer-5"">"
	iLabel(32, DeepY + 7, 'strong deep', 'L5')
	iCloud('learned-l5', [LearnedX DeepY], TrialOffsets, DotRadius, DeepColor)
	iArrow(ArrowEnds, DeepY, DeepColor)
	iLabel(ArrowX, DeepY + 37, 'center', 'Low divergence')
	iLabel(ArrowX, DeepY + 64, 'center', 'not maintained')
	iCloud('transfer-l5', [TransferX DeepY], 2.55*TransferOffsets, DotRadius, DeepColor)
	"</g>"
	"</svg>"
];

SvgPath = TransferLearning.StandardFigureSvgPath('English_Fig2J_TransferSummary.svg');
FileID = fopen(SvgPath, 'w', 'n', 'UTF-8');
assert(FileID >= 0, 'Unable to write the transfer summary SVG: %s', SvgPath);
FileCleanup = onCleanup(@()fclose(FileID));
fprintf(FileID, '%s\n', Lines);
clear FileCleanup;
fprintf('Wrote: %s\n', SvgPath);

function Line = iLabel(X, Y, Class, Label)
Line = string(sprintf('<text x="%.10g" y="%.10g" class="%s">%s</text>', X, Y, Class, Label));
end

function Line = iArrow(Endpoints, Y, Color)
Line = string(sprintf(['<g class="transfer-arrow"><path d="M%g %.10g H%g" stroke="%s" stroke-width="3.2"/>' ...
	'<path d="M%g %.10g l-15 -6.5 v13 Z" fill="%s"/></g>'], ...
	Endpoints(1), Y, Endpoints(2) - 14, Color, Endpoints(2), Y, Color));
end

function Lines = iCloud(Id, Center, Offsets, DotRadius, Color)
Lines = strings(size(Offsets, 1) + 2, 1);
Lines(1) = sprintf('<g id="%s" class="trial-cloud" transform="translate(%.10g %.10g)" fill="%s">', ...
	Id, Center(1), Center(2), Color);
for TrialIndex = 1:size(Offsets, 1)
	Lines(TrialIndex + 1) = sprintf('<circle cx="%g" cy="%g" r="%g"/>', Offsets(TrialIndex, :), DotRadius);
end
Lines(end) = '</g>';
end